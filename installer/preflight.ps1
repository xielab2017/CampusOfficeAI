[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$ConfigPath)
$ErrorActionPreference = 'Stop'
$result = [ordered]@{ ok=$true; blocking=@(); warnings=@(); facts=[ordered]@{} }
try {
  if (-not (Test-Path -LiteralPath $ConfigPath)) { throw "Config not found: $ConfigPath" }
  $cfg = Get-Content -Raw -LiteralPath $ConfigPath | ConvertFrom-Json
  $result.facts.windows = [Environment]::OSVersion.VersionString
  $result.facts.powershell = $PSVersionTable.PSVersion.ToString()
  if (-not $IsWindows) { $result.blocking += 'Installation requires Windows 10/11 PowerShell 7.' }
  if ($PSVersionTable.PSVersion.Major -lt 7) { $result.blocking += 'PowerShell 7 or newer is required.' }
  foreach ($cmd in @('git','curl.exe')) {
    $found = Get-Command $cmd -ErrorAction SilentlyContinue
    $result.facts[$cmd] = if ($found) { $found.Source } else { $null }
  }
  if (-not $cfg.backend.base_url.StartsWith('https://')) { $result.blocking += 'Backend base_url must use HTTPS.' }
  if ($cfg.backend.base_url -match 'YOUR-|example\.edu') { $result.blocking += 'Replace the placeholder backend base_url.' }
  $key = [Environment]::GetEnvironmentVariable($cfg.backend.api_key_env, 'Process')
  if (-not $key) { $key = [Environment]::GetEnvironmentVariable($cfg.backend.api_key_env, 'User') }
  if (-not $key) { $result.blocking += "Missing API key environment variable: $($cfg.backend.api_key_env)" }
  if (-not (Test-Path -LiteralPath $cfg.obsidian.vault_path)) { $result.blocking += 'Obsidian Vault path does not exist.' }
  if ($cfg.windows.create_firewall_rule) { $result.warnings += 'Configuration requests a firewall change; require separate approval.' }
  if ($cfg.windows.enable_startup) { $result.warnings += 'Configuration requests startup registration; require separate approval.' }
} catch { $result.blocking += $_.Exception.Message }
$result.ok = ($result.blocking.Count -eq 0)
$result | ConvertTo-Json -Depth 8
if (-not $result.ok) { exit 2 }
