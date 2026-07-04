@echo off
REM Usage: build_apk_release.bat [API_URL]
REM Example: build_apk_release.bat https://api.yourdomain.com
set "API_URL=%~1"
if "%API_URL%"=="" set "API_URL=%VERIGO_API_URL%"
if "%API_URL%"=="" set "API_URL=http://127.0.0.1:8000"

echo ========================================
echo Building VeriGo Guard (Release APK)
echo API: %API_URL%
echo ========================================
echo.

call flutter pub get
if errorlevel 1 goto :fail

call flutter build apk --release --dart-define=API_BASE_URL=%API_URL%
if errorlevel 1 goto :fail

if not exist "releases" mkdir releases
set "timestamp=%date:~-4,4%%date:~-10,2%%date:~-7,2%_%time:~0,2%%time:~3,2%%time:~6,2%"
set "timestamp=%timestamp: =0%"
set "apk_name=verigo_guard_%timestamp%.apk"
copy "build\app\outputs\flutter-apk\app-release.apk" "releases\%apk_name%"
echo.
echo APK: releases\%apk_name%
goto :done

:fail
echo ERROR: Build failed
pause
exit /b 1

:done
pause
