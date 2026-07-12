$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
$scripts=Get-ChildItem $root -Recurse -Filter *.ps1
$errors=@()
foreach($file in $scripts){
  $tokens=$null; $parseErrors=$null
  [void][System.Management.Automation.Language.Parser]::ParseFile($file.FullName,[ref]$tokens,[ref]$parseErrors)
  if($parseErrors){ $errors += $parseErrors | ForEach-Object { "$($file.FullName): $($_.Message)" } }
}
$secretPatterns=@('sk-[A-Za-z0-9]{20,}','nvapi-[A-Za-z0-9_-]{20,}','Bearer\s+[A-Za-z0-9._-]{20,}')
foreach($pattern in $secretPatterns){
  $hits=Get-ChildItem $root -Recurse -File | Select-String -Pattern $pattern
  if($hits){ $errors += "Potential secret pattern: $pattern" }
}
if($errors){ $errors | ForEach-Object { Write-Error $_ }; exit 2 }
Write-Host "Static checks passed for $($scripts.Count) PowerShell files."
