[CmdletBinding(SupportsShouldProcess=$true, ConfirmImpact='High')]
param(
  [Parameter(Mandatory=$true)][string]$TargetRoot,
  [switch]$RemoveHermesProgram,
  [switch]$RemoveHermesData,
  [switch]$RemoveModelCache
)
$ErrorActionPreference='Stop'
$root=[IO.Path]::GetFullPath($TargetRoot)
if ($root.Length -lt 6 -or $root -match '^[A-Za-z]:\\?$') { throw 'Refusing unsafe root path.' }
Write-Host "Target root: $root"
Write-Host 'Obsidian Vaults, workspaces and backups are never removed by this script.'
if ($RemoveHermesProgram) {
  $p=Join-Path $root 'hermes-agent'
  if (Test-Path $p -and $PSCmdlet.ShouldProcess($p,'Remove Hermes program')) { Remove-Item $p -Recurse -Force }
}
if ($RemoveHermesData) {
  $p=Join-Path $root 'hermes-data'
  if (Test-Path $p -and $PSCmdlet.ShouldProcess($p,'Remove Hermes data and skills')) { Remove-Item $p -Recurse -Force }
}
if ($RemoveModelCache) {
  $p=Join-Path $root 'model-cache'
  if (Test-Path $p -and $PSCmdlet.ShouldProcess($p,'Remove model cache')) { Remove-Item $p -Recurse -Force }
}
Write-Host 'Review user environment variables manually after confirming no other installation uses them.'
