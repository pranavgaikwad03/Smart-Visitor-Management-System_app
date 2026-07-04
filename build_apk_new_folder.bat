@echo off
echo ========================================
echo Building VeriGo APK (Release) - New Folder
echo ========================================
echo.

cd /d "%~dp0"

REM Create new output folder with timestamp
set "OUTPUT_FOLDER=apk_releases"
set "TIMESTAMP=%date:~-4,4%%date:~-7,2%%date:~-10,2%_%time:~0,2%%time:~3,2%%time:~6,2%"
set "TIMESTAMP=%TIMESTAMP: =0%"
set "APK_NAME=VeriGo_%TIMESTAMP%.apk"

if not exist "%OUTPUT_FOLDER%" mkdir "%OUTPUT_FOLDER%"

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
echo Step 3: Copying APK to new folder...
set "SOURCE_APK=build\app\outputs\flutter-apk\app-release.apk"
set "DEST_APK=%OUTPUT_FOLDER%\%APK_NAME%"

if exist "%SOURCE_APK%" (
    copy "%SOURCE_APK%" "%DEST_APK%" >nul
    if errorlevel 1 (
        echo ERROR: Failed to copy APK!
        pause
        exit /b 1
    )
    echo APK copied successfully!
) else (
    echo ERROR: Source APK not found at %SOURCE_APK%
    pause
    exit /b 1
)

echo.
echo ========================================
echo APK Build Complete!
echo ========================================
echo.
echo Your APK has been copied to:
echo %OUTPUT_FOLDER%\%APK_NAME%
echo.
echo Original location:
echo %SOURCE_APK%
echo.
echo File size: 
dir "%DEST_APK%" | find "%APK_NAME%"
echo.
pause
