@echo off
echo ========================================
echo Fixing Stuck Build
echo ========================================
echo.

cd /d "%~dp0"

echo Step 1: Stopping stuck Dart processes...
taskkill /F /IM dart.exe /T >nul 2>&1
taskkill /F /IM dartaotruntime.exe /T >nul 2>&1
timeout /t 2 /nobreak >nul

echo Step 2: Stopping Gradle daemon...
cd android
call gradlew --stop >nul 2>&1
cd ..

echo Step 3: Cleaning build cache...
call flutter clean

echo.
echo ========================================
echo Cleanup Complete!
echo ========================================
echo.
echo Now you can run: build_apk_new_folder.bat
echo.
pause
