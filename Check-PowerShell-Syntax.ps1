$ErrorActionPreference = "Stop"
$targets = @(
    (Join-Path $PSScriptRoot "USB-Internet-Pro-Plus.ps1"),
    (Join-Path $PSScriptRoot "Route-Manager.ps1")
)
$failed = $false
foreach ($target in $targets) {
    if (-not (Test-Path -LiteralPath $target)) {
        Write-Host "Missing PowerShell file: $target" -ForegroundColor Red
        $failed = $true
        continue
    }
    $tokens = $null
    $errors = $null
    [System.Management.Automation.Language.Parser]::ParseFile($target, [ref]$tokens, [ref]$errors) | Out-Null
    if ($errors.Count -eq 0) {
        Write-Host ("Syntax check passed: {0}" -f (Split-Path $target -Leaf)) -ForegroundColor Green
    } else {
        Write-Host ("Syntax errors in {0}:" -f (Split-Path $target -Leaf)) -ForegroundColor Red
        $errors | ForEach-Object { Write-Host ("Line {0}: {1}" -f $_.Extent.StartLineNumber, $_.Message) }
        $failed = $true
    }
}
if ($failed) { exit 1 }
exit 0
