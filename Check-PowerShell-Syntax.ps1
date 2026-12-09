$ErrorActionPreference = "Stop"
$target = Join-Path $PSScriptRoot "USB-Internet-Pro-Plus.ps1"
if (-not (Test-Path -LiteralPath $target)) { throw "Main application script was not found: $target" }
$tokens = $null
$errors = $null
[System.Management.Automation.Language.Parser]::ParseFile($target, [ref]$tokens, [ref]$errors) | Out-Null
if ($errors.Count -eq 0) {
    Write-Host "Syntax check passed." -ForegroundColor Green
    exit 0
}
Write-Host "Syntax errors found:" -ForegroundColor Red
$errors | ForEach-Object { Write-Host ("Line {0}: {1}" -f $_.Extent.StartLineNumber, $_.Message) }
exit 1
