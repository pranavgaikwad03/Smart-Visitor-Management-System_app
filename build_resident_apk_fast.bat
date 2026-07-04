@echo off
echo ========================================
echo Building VeriGo Resident App (Release APK - Fast Build)
echo ========================================
echo.
echo Using split-per-abi for faster builds (50-70%% faster)
echo This builds APK for your device's architecture only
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
echo Step 2: Building release APK (split per ABI)...
echo This may take 3-8 minutes on first build...
echo Subsequent builds will be faster (1-3 minutes)
echo.

call flutter build apk --release --split-per-abi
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
echo Your APK files are located at:
echo verigo_frontend\verigo_resident\build\app\outputs\flutter-apk\
echo.
echo Available APKs:
dir /b "build\app\outputs\flutter-apk\*.apk" 2>nul
echo.

REM Display file sizes
if exist "build\app\outputs\flutter-apk" (
    echo File sizes:
    dir "build\app\outputs\flutter-apk\*.apk" | find ".apk"
) else (
    echo WARNING: APK files not found at expected location!
)

echo.
echo Note: Split APKs are architecture-specific.
echo Choose the one matching your device's architecture.
echo.
pause
