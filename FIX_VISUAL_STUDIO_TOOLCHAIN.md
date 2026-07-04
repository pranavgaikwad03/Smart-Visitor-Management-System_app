# Fix Visual Studio Toolchain Error

## Problem
```
Error: Unable to find suitable Visual Studio toolchain. 
Please run `flutter doctor` for more details.
```

## Solution Options

### Option 1: Install Visual Studio Build Tools (Recommended - Smaller Download)

1. **Download Visual Studio Build Tools:**
   - Go to: https://visualstudio.microsoft.com/downloads/
   - Scroll down to "All downloads" → "Tools for Visual Studio"
   - Download "Build Tools for Visual Studio 2022"

2. **Install with Required Components:**
   - Run the installer
   - Select "Desktop development with C++" workload
   - Make sure these are checked:
     - MSVC v143 - VS 2022 C++ x64/x86 build tools
     - Windows 10/11 SDK (latest version)
     - C++ CMake tools for Windows

3. **Restart your computer** after installation

4. **Verify installation:**
   ```bash
   flutter doctor -v
   ```

### Option 2: Install Full Visual Studio (If you need IDE)

1. **Download Visual Studio Community 2022:**
   - Go to: https://visualstudio.microsoft.com/vs/community/
   - Download and install

2. **During installation, select:**
   - "Desktop development with C++" workload
   - Windows 10/11 SDK (latest)

3. **Restart and verify:**
   ```bash
   flutter doctor -v
   ```

### Option 3: Quick Fix (If you only need web/Android)

If you only want to run on Chrome (web) or build Android APKs, you can skip Windows desktop development:

**For Web (Chrome):**
```bash
flutter run -d chrome
```

**For Android APK:**
```bash
flutter build apk --release
```

These don't require Visual Studio toolchain.

## Verify Fix

After installing, run:
```bash
flutter doctor
```

You should see:
```
[✓] Visual Studio - develop for Windows (Visual Studio Build Tools 2022 17.x.x)
```

## Alternative: Use WSL2 (Windows Subsystem for Linux)

If Visual Studio installation is problematic, you can use WSL2:
1. Install WSL2
2. Install Flutter in WSL2
3. Run Flutter from WSL2 terminal

## Current Status

Since you're running on Chrome, you don't actually need Visual Studio toolchain for web builds. The error might appear but won't affect web/Android builds.

To run on Chrome without the error:
```bash
flutter run -d chrome --web-renderer html
```
