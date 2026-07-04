@echo off
echo ========================================
echo Building Both Apps (Debug APKs)
echo ========================================
echo.

echo ========================================
echo [1/2] Building VeriGo Resident App
echo ========================================
cd verigo_frontend\verigo_resident
call flutter pub get
call flutter build apk --debug
cd ..
echo.
echo Resident APK: verigo_frontend\verigo_resident\build\app\outputs\flutter-apk\app-debug.apk
echo.

echo ========================================
echo [2/2] Building VeriGo Guard App
echo ========================================
cd verigo_frontend\verigo_guard
call flutter pub get
call flutter build apk --debug
cd ..
echo.
echo Guard APK: verigo_frontend\verigo_guard\build\app\outputs\flutter-apk\app-debug.apk
echo.

echo ========================================
echo Both APKs Built Successfully!
echo ========================================
echo Resident: verigo_frontend\verigo_resident\build\app\outputs\flutter-apk\app-debug.apk
echo Guard: verigo_frontend\verigo_guard\build\app\outputs\flutter-apk\app-debug.apk
echo ========================================
pause
