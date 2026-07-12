[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$ConfigPath)
$ErrorActionPreference = 'Stop'
$cfg = Get-Content -Raw -LiteralPath $ConfigPath | ConvertFrom-Json
$report = [ordered]@{ timestamp=(Get-Date).ToString('o'); passed=@(); failed=@(); models=@{} }
foreach ($cmd in @('hermes','opensquilla')) {
  if (Get-Command $cmd -ErrorAction SilentlyContinue) { $report.passed += "$cmd command found" }
  else { $report.failed += "$cmd command not found" }
}
if (Test-Path -LiteralPath $cfg.obsidian.vault_path) { $report.passed += 'Obsidian Vault found' }
else { $report.failed += 'Obsidian Vault not found' }
$key = [Environment]::GetEnvironmentVariable($cfg.backend.api_key_env, 'Process')
if (-not $key) { $key = [Environment]::GetEnvironmentVariable($cfg.backend.api_key_env, 'User') }
if (-not $key) { $report.failed += 'API key environment variable missing' }
else {
  $headers = @{ Authorization = "Bearer $key"; 'Content-Type'='application/json' }
  try {
    $models = Invoke-RestMethod -Method Get -Uri ($cfg.backend.base_url.TrimEnd('/') + '/models') -Headers $headers -TimeoutSec $cfg.backend.timeout_seconds
    $ids = @($models.data | ForEach-Object { $_.id })
    $report.passed += 'Model endpoint reachable'
    foreach ($role in @('qwen_fast','qwen_main','deepseek_reasoning')) {
      $id = $cfg.models.$role
      $report.models[$role] = [ordered]@{ id=$id; advertised=($ids -contains $id) }
      if (-not ($ids -contains $id)) { $report.failed += "Model ID not advertised: $id" }
    }
  } catch { $report.failed += "Model endpoint error: $($_.Exception.Message)" }
}
$report.ok = ($report.failed.Count -eq 0)
$report | ConvertTo-Json -Depth 8
if (-not $report.ok) { exit 2 }
