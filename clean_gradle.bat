@echo off
echo ========================================
echo Cleaning Gradle Build
echo ========================================
echo.

cd /d "%~dp0"

echo Step 1: Stopping stuck processes...
taskkill /F /IM dart.exe /T >nul 2>&1
taskkill /F /IM dartaotruntime.exe /T >nul 2>&1
timeout /t 2 /nobreak >nul

echo Step 2: Cleaning local Gradle build directories...
if exist "android\build" (
    echo   Removing android\build...
    rmdir /s /q "android\build" >nul 2>&1
)
if exist "android\app\build" (
    echo   Removing android\app\build...
    rmdir /s /q "android\app\build" >nul 2>&1
)
if exist ".gradle" (
    echo   Removing .gradle...
    rmdir /s /q ".gradle" >nul 2>&1
)

echo Step 3: Cleaning Flutter build...
call flutter clean

echo.
echo ========================================
echo Local Gradle Clean Complete!
echo ========================================
echo.
echo Note: To clean Gradle cache (2.3GB), run:
echo   rmdir /s /q "%USERPROFILE%\.gradle\caches"
echo.
echo This will free up space but will require re-downloading
echo dependencies on next build.
echo.
pause
