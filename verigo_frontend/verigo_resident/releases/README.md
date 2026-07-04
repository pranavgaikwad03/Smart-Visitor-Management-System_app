# VeriGo Resident - APK Releases

This folder contains built APK files for the VeriGo Resident application.

## Build Scripts

Use the following scripts in the parent directory to build and automatically copy APKs here:

- **`build_apk_debug.bat`** - Builds a debug APK for testing
- **`build_apk_release.bat`** - Builds a release APK for production

## APK Files

APK files in this folder are automatically timestamped:
- Debug APKs: `verigo_resident_debug_YYYYMMDD_HHMMSS.apk`
- Release APKs: `verigo_resident_YYYYMMDD_HHMMSS.apk`

## Manual Build

If you prefer to build manually:

```powershell
cd d:\flutter_projects\first_app\verigo_resident
flutter build apk --debug    # For debug APK
flutter build apk --release  # For release APK
```

Then copy the APK from `build\app\outputs\flutter-apk\` to this folder.
