# Build Monitor Script
Write-Host "========================================"
Write-Host "APK Build Monitor"
Write-Host "========================================"
Write-Host ""

# Check processes
$dart = (Get-Process -Name "dart*" -ErrorAction SilentlyContinue).Count
$java = (Get-Process -Name "java*" -ErrorAction SilentlyContinue).Count

Write-Host "Active Processes:"
Write-Host "  Dart: $dart"
Write-Host "  Java: $java"
Write-Host ""

# Check debug APK
$debugApk = "build\app\outputs\flutter-apk\app-debug.apk"
if (Test-Path $debugApk) {
    $f = Get-Item $debugApk
    $age = (Get-Date) - $f.LastWriteTime
    Write-Host "Debug APK Status: EXISTS"
    Write-Host "  Size: $([math]::Round($f.Length/1MB, 2)) MB"
    Write-Host "  Last Modified: $([math]::Round($age.TotalMinutes, 1)) minutes ago"
    if ($age.TotalMinutes -lt 5) {
        Write-Host "  Status: RECENTLY BUILT!"
    }
} else {
    Write-Host "Debug APK Status: Building..."
}

Write-Host ""

# Check release APK
$releaseApk = "build\app\outputs\flutter-apk\app-release.apk"
if (Test-Path $releaseApk) {
    $f = Get-Item $releaseApk
    $age = (Get-Date) - $f.LastWriteTime
    Write-Host "Release APK Status: EXISTS"
    Write-Host "  Size: $([math]::Round($f.Length/1MB, 2)) MB"
    Write-Host "  Last Modified: $([math]::Round($age.TotalMinutes, 1)) minutes ago"
} else {
    Write-Host "Release APK Status: Not found"
}

Write-Host ""

# Check apk_releases folder
if (Test-Path "apk_releases") {
    $files = Get-ChildItem "apk_releases" -Filter "*.apk" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending
    if ($files.Count -gt 0) {
        Write-Host "APKs in apk_releases:"
        $files | Select-Object -First 3 | ForEach-Object {
            $age = (Get-Date) - $_.LastWriteTime
            Write-Host "  $($_.Name)"
            Write-Host "    Size: $([math]::Round($_.Length/1MB, 2)) MB"
            Write-Host "    Created: $([math]::Round($age.TotalMinutes, 1)) min ago"
        }
    } else {
        Write-Host "apk_releases: Empty (waiting for build)"
    }
} else {
    Write-Host "apk_releases: Folder not found"
}

Write-Host ""
Write-Host "========================================"

# Build status summary
if ($dart -gt 0 -or $java -gt 0) {
    Write-Host "Status: BUILD IN PROGRESS"
    Write-Host "Estimated: 1-3 minutes remaining"
} else {
    if (Test-Path $debugApk) {
        $f = Get-Item $debugApk
        $age = (Get-Date) - $f.LastWriteTime
        if ($age.TotalMinutes -lt 5) {
            Write-Host "Status: BUILD COMPLETE!"
        } else {
            Write-Host "Status: Build may have finished earlier"
        }
    } else {
        Write-Host "Status: Build may have failed"
    }
}

Write-Host ""
