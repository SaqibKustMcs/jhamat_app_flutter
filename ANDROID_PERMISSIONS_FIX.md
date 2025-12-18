# Android Permissions Fix for Image Picker

## Issue
Getting error: "Android camera permissions not granted"

## Solution Applied

### 1. Updated AndroidManifest.xml
Added the following permissions to `/android/app/src/main/AndroidManifest.xml`:

```xml
<!-- Permissions for camera and gallery access -->
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" 
    android:maxSdkVersion="32" />
<!-- For Android 13+ (API 33+) -->
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
<uses-permission android:name="android.permission.READ_MEDIA_VIDEO" />

<uses-feature android:name="android.hardware.camera" android:required="false" />
<uses-feature android:name="android.hardware.camera.autofocus" android:required="false" />
```

### 2. Permissions Breakdown

- **CAMERA** - Required to take photos with camera
- **READ_EXTERNAL_STORAGE** - Required to read images from gallery (Android 12 and below)
- **WRITE_EXTERNAL_STORAGE** - Required to save images (Android 12 and below only)
- **READ_MEDIA_IMAGES** - Required for Android 13+ (API 33+) to access photos
- **READ_MEDIA_VIDEO** - Required for Android 13+ (API 33+) to access videos

### 3. Required Steps to Fix

#### Step 1: Clean Build
```bash
cd /Users/4star/Documents/shop_frontend_backend/cloth_shop_flutter
flutter clean
flutter pub get
```

#### Step 2: Rebuild the App
```bash
flutter run
```

OR if you want to completely rebuild:
```bash
cd android
./gradlew clean
cd ..
flutter run
```

#### Step 3: Uninstall Old App (Recommended)
For permissions to be properly registered, it's best to uninstall the old app first:

**On Device/Emulator:**
- Long press the app icon
- Select "Uninstall" or "App Info" → "Uninstall"

**Or via ADB:**
```bash
adb uninstall com.app.cloth_shop_flutter
```

Then reinstall:
```bash
flutter run
```

### 4. Testing Permissions

After rebuilding, when you tap on the image picker:
1. First time: Android will show permission dialogs
2. Grant Camera permission
3. Grant Photos/Storage permission
4. Image picker should now work!

### 5. If Still Not Working

Check runtime permission status in app:
- The `ImagePickerActionSheet` widget handles runtime permissions
- It uses `permission_handler` package (already in pubspec.yaml)
- If permissions are permanently denied, it shows dialog to open Settings

### 6. Verify Permissions Were Applied

Check if permissions are in the built APK:
```bash
cd android
./gradlew assembleDebug
aapt dump permissions app/build/outputs/apk/debug/app-debug.apk
```

You should see:
```
uses-permission: name='android.permission.CAMERA'
uses-permission: name='android.permission.READ_EXTERNAL_STORAGE'
uses-permission: name='android.permission.READ_MEDIA_IMAGES'
...
```

## Notes

- Permissions are only requested when the user tries to use camera/gallery
- The `ImagePickerActionSheet` widget handles all permission requests automatically
- If user denies permissions, they can grant them later via Settings
- For iOS, permissions are configured in `Info.plist` (should already be configured)

## Troubleshooting

### Permission Dialog Not Showing
- Make sure you've uninstalled the old app
- Rebuild the app completely
- Check Android version - different versions have different permission models

### Permission Permanently Denied
- User needs to go to Settings → Apps → Your App → Permissions
- Manually enable Camera and Photos permissions
- The app will show a dialog with "Open Settings" button if permissions are permanently denied

### Still Getting Errors
1. Check logcat for specific error:
   ```bash
   adb logcat | grep -i permission
   ```

2. Verify `permission_handler` package version in pubspec.yaml

3. Make sure target SDK is set correctly in `android/app/build.gradle`:
   ```gradle
   compileSdkVersion 34
   targetSdkVersion 34
   ```















