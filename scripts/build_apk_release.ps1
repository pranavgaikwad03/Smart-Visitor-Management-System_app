# Build a release APK with production API URL.
# Usage:
#   .\scripts\build_apk_release.ps1 -App guard -ApiUrl https://api.yourdomain.com
#   .\scripts\build_apk_release.ps1 -App resident
#   .\scripts\build_apk_release.ps1 -App society_admin -ApiUrl http://192.168.1.10:8000

param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('guard', 'resident', 'society_admin', 'super_admin')]
    [string]$App,

    [string]$ApiUrl = $env:VERIGO_API_URL
)

$ErrorActionPreference = 'Stop'

if (-not $ApiUrl) {
    $ApiUrl = 'http://127.0.0.1:8000'
    Write-Host "No -ApiUrl or VERIGO_API_URL set; using $ApiUrl" -ForegroundColor Yellow
}

$appDirs = @{
    guard         = 'verigo_frontend\verigo_guard'
    resident      = 'verigo_frontend\verigo_resident'
    society_admin = 'verigo_frontend\verigo_society_admin'
    super_admin   = 'verigo_frontend\verigo_super_admin'
}

$root = Split-Path -Parent $PSScriptRoot

$projectDir = Join-Path $root $appDirs[$App]
if (-not (Test-Path $projectDir)) {
    throw "App folder not found: $projectDir"
}

Write-Host "Building $App -> API $ApiUrl" -ForegroundColor Cyan
Push-Location $projectDir
try {
    flutter pub get
    flutter build apk --release --dart-define=API_BASE_URL=$ApiUrl

    $releases = Join-Path $projectDir 'releases'
    New-Item -ItemType Directory -Force -Path $releases | Out-Null
    $stamp = Get-Date -Format 'yyyyMMdd_HHmmss'
    $apkName = "verigo_${App}_${stamp}.apk"
    $src = Join-Path $projectDir 'build\app\outputs\flutter-apk\app-release.apk'
    $dest = Join-Path $releases $apkName
    Copy-Item $src $dest -Force
    Write-Host "APK: $dest" -ForegroundColor Green
}
finally {
    Pop-Location
}
