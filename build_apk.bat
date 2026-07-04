@echo off
echo ========================================
echo Building VeriGo APK (Release)
echo ========================================
echo.

cd /d "%~dp0"

echo Step 1: Getting dependencies...
call flutter pub get
if errorlevel 1 (
    echo ERROR: Failed to get dependencies!
    pause
    exit /b 1
)

echo.
echo Step 2: Building release APK...
echo This may take 5-15 minutes on first build...
echo Subsequent builds will be faster (2-5 minutes)
echo.
call flutter build apk --release
if errorlevel 1 (
    echo ERROR: Build failed!
    pause
    exit /b 1
)

echo.
echo ========================================
echo APK Build Complete!
echo ========================================
echo.
echo Your APK is located at:
echo build\app\outputs\flutter-apk\app-release.apk
echo.
echo File size: 
dir "build\app\outputs\flutter-apk\app-release.apk" | find "app-release.apk"
echo.
pause
