# APK Build Status Monitor
Write-Host "========================================"
Write-Host "APK Build Status Monitor"
Write-Host "========================================"
Write-Host ""

$apkPath = "build\app\outputs\flutter-apk\app-release.apk"
$unsignedPath = "build\app\outputs\apk\release\app-release-unsigned.apk"

# Check if build processes are running
$dartProcesses = Get-Process -Name "dart*" -ErrorAction SilentlyContinue | Measure-Object
$javaProcesses = Get-Process -Name "java*" -ErrorAction SilentlyContinue | Measure-Object

Write-Host "Build Processes:"
Write-Host "  Dart processes: $($dartProcesses.Count)"
Write-Host "  Java processes: $($javaProcesses.Count)"
Write-Host ""

# Check APK status
if (Test-Path $apkPath) {
    $apk = Get-Item $apkPath
    $age = (Get-Date) - $apk.LastWriteTime
    
    Write-Host "APK Status: ✓ EXISTS"
    Write-Host "  File: $($apk.Name)"
    Write-Host "  Size: $([math]::Round($apk.Length/1MB, 2)) MB"
    Write-Host "  Last Modified: $($apk.LastWriteTime)"
    Write-Host "  Age: $([math]::Round($age.TotalMinutes, 1)) minutes ago"
    
    if ($age.TotalMinutes -lt 5) {
        Write-Host ""
        Write-Host "✓ APK was recently updated - Build likely complete!"
    } else {
        Write-Host ""
        Write-Host "⚠ APK is old - Build may be in progress or failed"
    }
} else {
    Write-Host "APK Status: ⏳ NOT FOUND - Build in progress..."
}

# Check for unsigned APK (intermediate build step)
if (Test-Path $unsignedPath) {
    $unsigned = Get-Item $unsignedPath
    Write-Host ""
    Write-Host "Intermediate Build:"
    Write-Host "  Unsigned APK: $([math]::Round($unsigned.Length/1MB, 2)) MB"
    Write-Host "  Status: Build in progress (packaging stage)"
}

Write-Host ""
Write-Host "Estimated Time Remaining:"
if ($dartProcesses.Count -gt 0 -or $javaProcesses.Count -gt 0) {
    Write-Host "  Build is ACTIVE"
    Write-Host "  Estimated: 3-10 minutes remaining"
    Write-Host "  (Depends on: first build vs cached, system speed)"
} else {
    if (Test-Path $apkPath) {
        Write-Host "  Build appears COMPLETE"
    } else {
        Write-Host "  Build may have FAILED - check terminal output"
    }
}

Write-Host ""
Write-Host "========================================"
