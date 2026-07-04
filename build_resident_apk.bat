@echo off
echo ========================================
echo Building VeriGo Resident App (Release APK)
echo ========================================
echo.

cd /d "%~dp0"

REM Check if verigo_resident directory exists
if not exist "verigo_frontend\verigo_resident" (
    echo ERROR: verigo_frontend\verigo_resident directory not found!
    pause
    exit /b 1
)

cd verigo_frontend\verigo_resident

REM Check if android folder exists, if not create it
if not exist "android" (
    echo Android folder not found. Creating Android project structure...
    call flutter create --platforms=android .
    if errorlevel 1 (
        echo ERROR: Failed to create Android project structure!
        pause
        exit /b 1
    )
    echo Android project structure created successfully!
    echo.
)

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
echo verigo_frontend\verigo_resident\build\app\outputs\flutter-apk\app-release.apk
echo.

REM Display file size
if exist "build\app\outputs\flutter-apk\app-release.apk" (
    echo File size:
    dir "build\app\outputs\flutter-apk\app-release.apk" | find "app-release.apk"
) else (
    echo WARNING: APK file not found at expected location!
)

echo.
pause
