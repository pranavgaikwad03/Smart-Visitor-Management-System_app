# How to Monitor APK Build Progress

## Quick Status Check

### Method 1: Use the Monitor Script (Easiest)
```powershell
powershell -ExecutionPolicy Bypass -File monitor_build.ps1
```

Or simply:
```batch
monitor_build.ps1
```

This shows:
- Active build processes
- APK file status and size
- Files in apk_releases folder
- Build completion status

### Method 2: Check Processes Manually
```powershell
Get-Process -Name "dart*","java*" | Select-Object ProcessName, Id, CPU
```

If processes are running = build in progress
If no processes = build complete or failed

### Method 3: Check APK Files Directly
```powershell
# Check debug APK
Get-Item "build\app\outputs\flutter-apk\app-debug.apk" | Select-Object Name, Length, LastWriteTime

# Check release APK
Get-Item "build\app\outputs\flutter-apk\app-release.apk" | Select-Object Name, Length, LastWriteTime

# Check apk_releases folder
Get-ChildItem "apk_releases" -Filter "*.apk" | Sort-Object LastWriteTime -Descending
```

### Method 4: Watch the Output Folder
Open File Explorer and navigate to:
```
d:\flutter_projects\first_app\apk_releases
```

Watch for new APK files appearing. When a new file appears, the build is complete!

### Method 5: Check Build Logs
The build script output is saved. You can check:
- Terminal output in your IDE
- The batch file window (if running manually)

## Real-Time Monitoring

### Continuous Monitoring (Updates every 5 seconds)
```powershell
while ($true) {
    Clear-Host
    powershell -ExecutionPolicy Bypass -File monitor_build.ps1
    Start-Sleep -Seconds 5
}
```

Press `Ctrl+C` to stop.

### Quick Status Check
```powershell
# One-line status
$dart = (Get-Process -Name "dart*" -ErrorAction SilentlyContinue).Count; $apk = Test-Path "build\app\outputs\flutter-apk\app-debug.apk"; Write-Host "Processes: $dart | APK exists: $apk"
```

## What to Look For

### Build In Progress:
- ✅ Dart/Java processes running
- ⏳ No APK file yet (or old APK)
- ⏳ apk_releases folder empty

### Build Complete:
- ✅ No build processes running
- ✅ New APK file in `build\app\outputs\flutter-apk\`
- ✅ New APK file in `apk_releases\` (if using new folder script)
- ✅ File modified time is recent (< 5 minutes)

### Build Failed:
- ❌ No processes running
- ❌ No new APK file
- ❌ Error messages in terminal

## Expected Build Times

- **Debug APK:** 1-3 minutes
- **Release APK:** 5-15 minutes (first time), 2-5 minutes (subsequent)

## Troubleshooting

If build seems stuck:
1. Check if processes are actually using CPU
2. Check disk space (need at least 5GB free)
3. Check internet connection (Gradle downloads dependencies)
4. Run `fix_stuck_build.bat` to clean up
