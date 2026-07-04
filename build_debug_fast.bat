@echo off
echo ========================================
echo Fast Debug APK Build (Optimized)
echo ========================================
echo.

REM Stop any stuck processes first
echo Checking for stuck processes...
tasklist /FI "IMAGENAME eq dart.exe" 2>NUL | find /I /N "dart.exe">NUL
if "%ERRORLEVEL%"=="0" (
    echo Warning: Dart processes detected. Consider running fix_stuck_build.bat first.
)

echo.
echo Building debug APK with optimizations...
echo This will use split APKs for faster builds (ARM64 only)
echo.

REM Use split APKs for faster debug builds (only builds your device architecture)
flutter build apk --debug --split-per-abi

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================
    echo Build Successful!
    echo ========================================
    echo APK Location: build\app\outputs\flutter-apk\
    echo.
    echo Note: Split APKs are smaller and faster to build.
    echo Install the one matching your device architecture.
) else (
    echo.
    echo ========================================
    echo Build Failed!
    echo ========================================
    echo Try running: fix_stuck_build.bat
    echo Then rebuild.
)

pause
