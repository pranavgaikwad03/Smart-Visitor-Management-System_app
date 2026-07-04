@echo off
echo ========================================
echo Building VeriGo Resident App (Debug APK)
echo ========================================
cd verigo_frontend\verigo_resident
echo.
echo Step 1: Getting dependencies...
call flutter pub get
echo.
echo Step 2: Building debug APK...
call flutter build apk --debug
echo.
echo ========================================
echo Build Complete!
echo APK Location: verigo_frontend\verigo_resident\build\app\outputs\flutter-apk\app-debug.apk
echo ========================================
pause
