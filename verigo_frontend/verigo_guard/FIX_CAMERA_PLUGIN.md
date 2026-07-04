# Fix MissingPluginException for Camera

If you're getting a `MissingPluginException` when using the camera, follow these steps:

## Solution Steps:

1. **Stop the app completely** - Make sure the app is not running (not even in background)

2. **Navigate to the verigo_guard directory:**
   ```bash
   cd verigo_guard
   ```

3. **Clean the Flutter build:**
   ```bash
   flutter clean
   ```

4. **Get dependencies:**
   ```bash
   flutter pub get
   ```

5. **If you're running from the main app directory, also run:**
   ```bash
   cd ..
   flutter clean
   flutter pub get
   ```

6. **Rebuild and run the app** - Do NOT use hot reload or hot restart. You must do a full rebuild:
   - In VS Code/Android Studio: Stop the app, then run it again
   - From command line: `flutter run`

## Why this happens:

The `MissingPluginException` occurs when:
- The native plugin code hasn't been properly linked
- Hot reload/hot restart doesn't work for native plugins
- The app needs a full rebuild after adding/updating plugins

## Alternative: If running on Desktop (Windows/Mac/Linux)

The camera plugin may have limited support on desktop platforms. If you're testing on a laptop desktop app, consider:
- Testing on a mobile device/emulator instead
- Or use a file picker as an alternative for desktop

## Verify the fix:

After rebuilding, the camera should initialize without the MissingPluginException error.
