# NAVIS BUILD - QUICK START COMMANDS

## Copy-Paste Ready Commands

### Step 1: Project Setup (Run Once)

```powershell
# Navigate to project directory
cd "c:\Users\Alpha\Downloads\traccar-client-main\traccar-client-main"

# Clean and setup
flutter clean
flutter pub get

# Generate localizations (if needed)
flutter gen-l10n
```

### Step 2: Create Signing Key (One Time Setup)

#### For Android Release Signing

```powershell
# Create keystore
keytool -genkey -v -keystore "c:\Users\Alpha\Downloads\traccar-client-main\traccar-client-main\android\app-release-key.jks" `
  -keyalg RSA `
  -keysize 2048 `
  -validity 10000 `
  -alias navis-key `
  -storepass "navis@2024" `
  -keypass "navis@2024" `
  -dname "CN=Navis,OU=Development,O=Navis,L=World,ST=World,C=US"

# Verify keystore was created
Test-Path "c:\Users\Alpha\Downloads\traccar-client-main\traccar-client-main\android\app-release-key.jks"
```

#### Create key.properties file:

```powershell
# Create environment directory
mkdir "c:\Users\Alpha\Downloads\traccar-client-main\environment" -Force

# Create key.properties file
@"
storeFile=..\android\app-release-key.jks
storePassword=navis@2024
keyAlias=navis-key
keyPassword=navis@2024
"@ | Out-File -FilePath "c:\Users\Alpha\Downloads\traccar-client-main\environment\key.properties" -Encoding UTF8
```

### Step 3: Build Android APK (Release)

```powershell
# Navigate to project
cd "c:\Users\Alpha\Downloads\traccar-client-main\traccar-client-main"

# Build APK
flutter build apk --release

# Verify output
Test-Path "build\app\outputs\flutter-apk\app-release.apk"

# APK location: build/app/outputs/flutter-apk/app-release.apk
```

### Step 4: Build Android App Bundle (for Play Store)

```powershell
# Navigate to project
cd "c:\Users\Alpha\Downloads\traccar-client-main\traccar-client-main"

# Build AAB
flutter build appbundle --release

# Verify output
Test-Path "build\app\outputs\bundle\release\app-release.aab"

# AAB location: build/app/outputs/bundle/release/app-release.aab
```

### Step 5: Install APK on Device

```powershell
# List connected devices
adb devices

# Install APK
adb install "build\app\outputs\flutter-apk\app-release.apk"

# Launch app
adb shell am start -n "com.navis.location/com.navis.location.MainActivity"
```

### Step 6: Verify Installation

```powershell
# Check if app is installed
adb shell pm list packages | Select-String "com.navis.location"

# Uninstall (if needed)
adb uninstall "com.navis.location"
```

---

## iOS Build (Requires Mac)

### On Mac Terminal:

```bash
# Navigate to project
cd /path/to/traccar-client-main

# Build iOS
flutter build ios --release

# Create IPA
cd build/ios/iphoneos
mkdir -p Payload
mv Runner.app Payload/
zip -r ../../../app-release.ipa Payload/
cd ../../..

# IPA location: app-release.ipa
```

---

## Build Verification Checklist

```powershell
# Run all verification commands
$projectPath = "c:\Users\Alpha\Downloads\traccar-client-main\traccar-client-main"
cd $projectPath

# Verify package name
Write-Host "=== Checking package name ==="
Select-String "^name: navis" pubspec.yaml

# Verify app title
Write-Host "=== Checking app title ==="
Select-String "const Text\('Navis'\)" lib/main_screen.dart

# Verify theme color
Write-Host "=== Checking theme color ==="
Select-String "0xFF1E2A47" lib/main.dart

# Verify Android namespace
Write-Host "=== Checking Android namespace ==="
Select-String "com.navis.location" android/app/build.gradle.kts

# Verify Android label
Write-Host "=== Checking Android label ==="
Select-String "Navis" android/app/src/main/AndroidManifest.xml

# Verify iOS display name
Write-Host "=== Checking iOS display name ==="
Select-String "Navis" ios/Runner/Info.plist

Write-Host "✓ All verifications complete!"
```

---

## Troubleshooting Commands

```powershell
# If imports fail, run:
flutter clean
flutter pub get
flutter pub run flutter_gen:generate

# If build fails, try:
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get

# Check Flutter status
flutter doctor -v

# List all devices
flutter devices

# Run in debug mode (for testing)
flutter run -v

# Get build info
flutter info
```

---

## File Locations Summary

| File | Location |
|------|----------|
| Keystore | `android/app-release-key.jks` |
| Key Properties | `environment/key.properties` |
| APK Output | `build/app/outputs/flutter-apk/app-release.apk` |
| AAB Output | `build/app/outputs/bundle/release/app-release.aab` |
| Dart Main | `lib/main.dart` |
| Android Manifest | `android/app/src/main/AndroidManifest.xml` |
| iOS Info | `ios/Runner/Info.plist` |

---

## Installation Methods

### Method 1: Direct APK Install (Easiest for Testing)

```powershell
# Connect device via USB
adb install "build\app\outputs\flutter-apk\app-release.apk"
```

### Method 2: Google Play Store

1. Build AAB: `flutter build appbundle --release`
2. Upload to Play Console
3. Follow store listing requirements

### Method 3: Apple App Store (Mac Only)
1. Build iOS: `flutter build ios --release`
2. Upload to App Store Connect
3. Submit for review

---

## Debug Output

```powershell
# Capture build logs
flutter build apk --release 2>&1 | Tee-Object -FilePath "build.log"

# View detailed output
Get-Content "build.log" | Out-Host
```

---

## Essential Settings

**Package Name (Bundle ID):**
- Android: `com.navis.location`
- iOS: `com.navis.location`

**App Display Name:**
- Android: `Navis`
- iOS: `Navis`

**Deep Link Scheme:**
- Android: `com.navis.location://`
- iOS: `com.navis.location://`

**Primary Color:**
- Value: `#1E2A47` (Navy Blue)
- Used in: AppBar, Theme

---

## Release Checklist

- [ ] Flutter upgraded (`flutter upgrade`)
- [ ] Dependencies installed (`flutter pub get`)
- [ ] Keystore created
- [ ] key.properties configured
- [ ] APK/AAB built successfully
- [ ] App installed on test device
- [ ] All functionality tested
- [ ] App name shows "Navis"
- [ ] Colors match navy blue theme
- [ ] Icons display correctly
- [ ] No "Traccar" references visible

---

## Common Issues & Solutions

### Issue: "Could not find package navis"
**Solution:**
```powershell
flutter clean
flutter pub get
```

### Issue: "Failed to find Build Tools"
**Solution:**
```powershell
# Update Android SDK
# Open Android Studio → SDK Manager
# Ensure latest Build Tools installed
```

### Issue: "Keystore not found"
**Solution:**
```powershell
# Recreate keystore with exact path
keytool -genkey -v -keystore "c:\Users\Alpha\Downloads\traccar-client-main\traccar-client-main\android\app-release-key.jks" ...
```

### Issue: "App crashes on launch"
**Solution:**
1. Check logcat: `adb logcat`
2. Verify Firebase configuration
3. Check permissions in AndroidManifest.xml
4. Run in debug mode for detailed errors

---

## Next Steps After Build

1. **Test Installation**: Install APK on device
2. **Verify Functionality**:
   - App opens with "Navis" title
   - NavyBlue theme applied
   - GPS tracking works
   - Settings accessible
   - No crashes
3. **Update Firebase**: Configure your Firebase project
4. **Create Icons**: Custom logo/icon
5. **Submit to Stores**: Play Store and App Store

---

## Build Time Estimates

- Clean Build: 2-3 minutes
- Incremental Build: 30 seconds
- APK Build (Release): 1-2 minutes
- AAB Build (Release): 1-2 minutes
- iOS Build: 3-5 minutes (Mac)

---

## Support Resources

- Flutter: https://flutter.dev
- Android Docs: https://developer.android.com
- iOS Docs: https://developer.apple.com
- PlayStore Console: https://play.google.com/console
- App Store Connect: https://appstoreconnect.apple.com

---

**All Navis white-label changes are complete and ready to build!**

Run: `flutter build apk --release` to create your first release APK.
