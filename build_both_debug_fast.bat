@echo off
echo ========================================
echo Fast Build - Both Apps (Debug APKs)
echo ========================================
echo Using optimized split APK builds for speed
echo ========================================
echo.

REM Stop Gradle daemon to avoid conflicts
echo Stopping Gradle daemon...
cd android
call gradlew --stop
cd ..

echo.
echo ========================================
echo [1/2] Building VeriGo Resident App
echo ========================================
cd verigo_frontend\verigo_resident
call flutter pub get
echo Building with split APKs (faster)...
call flutter build apk --debug --split-per-abi
cd ..
echo.
echo Resident APK: verigo_frontend\verigo_resident\build\app\outputs\flutter-apk\
echo.

echo ========================================
echo [2/2] Building VeriGo Guard App
echo ========================================
cd verigo_frontend\verigo_guard
call flutter pub get
echo Building with split APKs (faster)...
call flutter build apk --debug --split-per-abi
cd ..
echo.
echo Guard APK: verigo_frontend\verigo_guard\build\app\outputs\flutter-apk\
echo.

echo ========================================
echo Both APKs Built Successfully!
echo ========================================
echo Resident: verigo_frontend\verigo_resident\build\app\outputs\flutter-apk\
echo Guard: verigo_frontend\verigo_guard\build\app\outputs\flutter-apk\
echo.
echo Note: Split APKs are architecture-specific.
echo Install the one matching your device (usually app-armeabi-v7a-debug.apk or app-arm64-v8a-debug.apk)
echo ========================================
pause
