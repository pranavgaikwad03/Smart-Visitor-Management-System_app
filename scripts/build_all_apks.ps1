# Build all four VeriGo Flutter apps for the same API URL.
# Usage:
#   .\scripts\build_all_apks.ps1 -ApiUrl https://api.yourdomain.com

param(
    [Parameter(Mandatory = $true)]
    [string]$ApiUrl
)

$ErrorActionPreference = 'Stop'
$scriptDir = $PSScriptRoot

foreach ($app in @('guard', 'resident', 'society_admin', 'super_admin')) {
    & (Join-Path $scriptDir 'build_apk_release.ps1') -App $app -ApiUrl $ApiUrl
}

Write-Host "All APKs built." -ForegroundColor Green
