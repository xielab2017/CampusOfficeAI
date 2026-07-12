[CmdletBinding(SupportsShouldProcess=$true)]
param(
  [Parameter(Mandatory=$true)][string]$ConfigPath,
  [switch]$Apply
)
$ErrorActionPreference = 'Stop'
if (-not $Apply) { throw 'Dry-run only. Re-run with -Apply after explicit approval.' }
if (-not $IsWindows -or $PSVersionTable.PSVersion.Major -lt 7) { throw 'Windows PowerShell 7+ is required.' }
$cfg = Get-Content -Raw -LiteralPath $ConfigPath | ConvertFrom-Json
$root = [Environment]::ExpandEnvironmentVariables($cfg.install_root)
New-Item -ItemType Directory -Force -Path $root | Out-Null

& "$PSScriptRoot\preflight.ps1" -ConfigPath $ConfigPath | Out-Host
if ($LASTEXITCODE -ne 0) { throw 'Preflight failed.' }

if (-not (Get-Command hermes -ErrorAction SilentlyContinue)) {
  if ($PSCmdlet.ShouldProcess('Hermes Agent','Install from official NousResearch script')) {
    $installer = Invoke-RestMethod 'https://raw.githubusercontent.com/NousResearch/hermes-agent/main/scripts/install.ps1'
    & ([scriptblock]::Create($installer)) -SkipSetup
  }
}

if (-not (Get-Command uv -ErrorAction SilentlyContinue)) {
  if ($PSCmdlet.ShouldProcess('uv','Install with official Astral installer')) {
    powershell -ExecutionPolicy Bypass -Command "irm https://astral.sh/uv/install.ps1 | iex"
  }
}

if (-not (Get-Command opensquilla -ErrorAction SilentlyContinue)) {
  if ($PSCmdlet.ShouldProcess('OpenSquilla','Install from official GitHub repository')) {
    $src = Join-Path $root 'opensquilla-src'
    if (-not (Test-Path $src)) { git clone --depth 1 https://github.com/opensquilla/opensquilla $src }
    uv tool install --force $src
  }
}

if ($cfg.windows.install_obsidian -and -not (Get-Command obsidian -ErrorAction SilentlyContinue)) {
  if ($PSCmdlet.ShouldProcess('Obsidian','Install using winget')) {
    winget install --id Obsidian.Obsidian --exact --accept-source-agreements --accept-package-agreements
  }
}

$safeConfig = Join-Path $root 'campus-office-ai.json'
Copy-Item -LiteralPath $ConfigPath -Destination $safeConfig -Force
Write-Output "Installed configuration: $safeConfig"
Write-Warning 'Model-provider-specific Hermes and OpenSquilla fields can change across releases. Run validation, inspect current schemas, and generate adapters without copying API keys into config files.'
