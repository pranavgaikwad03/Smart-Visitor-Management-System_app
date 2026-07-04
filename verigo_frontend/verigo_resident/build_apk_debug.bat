@echo off
echo ========================================
echo Building VeriGo Resident App (Debug APK)
echo ========================================
echo.

echo Step 1: Getting dependencies...
call flutter pub get
if errorlevel 1 (
    echo ERROR: Failed to get dependencies
    pause
    exit /b 1
)
echo.

echo Step 2: Building debug APK...
call flutter build apk --debug
if errorlevel 1 (
    echo ERROR: Build failed
    pause
    exit /b 1
)
echo.

echo Step 3: Creating releases folder...
if not exist "releases" mkdir releases
echo.

echo Step 4: Copying APK to releases folder...
set "timestamp=%date:~-4,4%%date:~-10,2%%date:~-7,2%_%time:~0,2%%time:~3,2%%time:~6,2%"
set "timestamp=%timestamp: =0%"
set "apk_name=verigo_resident_debug_%timestamp%.apk"
copy "build\app\outputs\flutter-apk\app-debug.apk" "releases\%apk_name%"
if errorlevel 1 (
    echo ERROR: Failed to copy APK
    pause
    exit /b 1
)
echo.

echo ========================================
echo Build Complete!
echo.
echo APK Location: releases\%apk_name%
echo Original Location: build\app\outputs\flutter-apk\app-debug.apk
echo ========================================
pause
