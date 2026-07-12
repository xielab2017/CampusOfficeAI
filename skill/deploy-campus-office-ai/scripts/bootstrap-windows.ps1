[CmdletBinding()]
param(
  [string]$BundlePath = (Split-Path -Parent $PSScriptRoot),
  [string]$TargetRoot = 'D:\CampusOfficeAI',
  [switch]$InstallObsidian
)
$ErrorActionPreference = 'Stop'

if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT) {
  throw 'This bootstrap script only supports Windows 10/11.'
}

function Test-Command([string]$Name) {
  return [bool](Get-Command $Name -ErrorAction SilentlyContinue)
}

Write-Host 'Campus Office AI bootstrap: checking Windows prerequisites...'

$drive = Split-Path -Qualifier $TargetRoot
if (-not $drive -or -not (Test-Path $drive)) {
  throw "Target drive does not exist: $drive. Use -TargetRoot with an existing drive, for example E:\CampusOfficeAI."
}
New-Item -ItemType Directory -Force -Path $TargetRoot | Out-Null
$hermesHome = Join-Path $TargetRoot 'hermes-data'
$hermesInstall = Join-Path $TargetRoot 'hermes-agent'
New-Item -ItemType Directory -Force -Path $hermesHome | Out-Null

if (-not (Test-Command 'winget')) {
  throw 'winget is unavailable. Install or update Microsoft App Installer from Microsoft Store, then run this script again.'
}

if (-not (Test-Command 'pwsh')) {
  Write-Host 'Installing PowerShell 7...'
  winget install --id Microsoft.PowerShell --exact --accept-source-agreements --accept-package-agreements
  if ($LASTEXITCODE -ne 0) { throw 'PowerShell 7 installation failed.' }
}

$pwsh = (Get-Command pwsh -ErrorAction SilentlyContinue).Source
if (-not $pwsh) {
  $candidate = Join-Path $env:ProgramFiles 'PowerShell\7\pwsh.exe'
  if (Test-Path $candidate) { $pwsh = $candidate }
}
if (-not $pwsh) { throw 'PowerShell 7 was installed but pwsh.exe could not be located. Open a new terminal and retry.' }

if (-not (Test-Command 'hermes')) {
  Write-Host 'Installing Hermes Agent from the official NousResearch installer...'
  $bootstrapCommand = "& ([scriptblock]::Create((irm https://raw.githubusercontent.com/NousResearch/hermes-agent/main/scripts/install.ps1))) -SkipSetup -HermesHome '$hermesHome' -InstallDir '$hermesInstall'"
  & $pwsh -NoProfile -Command $bootstrapCommand
  if ($LASTEXITCODE -ne 0) { throw 'Hermes installation failed.' }
}

[Environment]::SetEnvironmentVariable('HERMES_HOME', $hermesHome, 'User')
[Environment]::SetEnvironmentVariable('CAMPUS_OFFICE_AI_HOME', $TargetRoot, 'User')
[Environment]::SetEnvironmentVariable('HF_HOME', (Join-Path $TargetRoot 'model-cache\huggingface'), 'User')
[Environment]::SetEnvironmentVariable('OLLAMA_MODELS', (Join-Path $TargetRoot 'model-cache\ollama'), 'User')

if ($InstallObsidian -and -not (Test-Command 'obsidian')) {
  Write-Host 'Installing Obsidian...'
  winget install --id Obsidian.Obsidian --exact --accept-source-agreements --accept-package-agreements
  if ($LASTEXITCODE -ne 0) { throw 'Obsidian installation failed.' }
}

$hermesSkills = Join-Path $hermesHome 'skills\deploy-campus-office-ai'
if (Test-Path (Join-Path $BundlePath 'SKILL.md')) {
  New-Item -ItemType Directory -Force -Path $hermesSkills | Out-Null
  Copy-Item -Path (Join-Path $BundlePath '*') -Destination $hermesSkills -Recurse -Force
  Write-Host "Skill copied to: $hermesSkills"
} else {
  Write-Warning 'Skill bundle was not found next to this script. Install Hermes now, then copy the complete deploy-campus-office-ai folder into the Hermes skills directory.'
}

Write-Host ''
Write-Host 'Bootstrap completed.'
Write-Host "Installation root: $TargetRoot"
Write-Host "Hermes program: $hermesInstall"
Write-Host "Hermes data and skills: $hermesHome"
Write-Host '1. Close this window and open PowerShell 7.'
Write-Host '2. Run: hermes setup'
Write-Host '3. Start Hermes and request: use deploy-campus-office-ai to run preflight for this Windows computer.'
Write-Host '4. Do not paste an API key into chat; set it as a Windows user environment variable.'
