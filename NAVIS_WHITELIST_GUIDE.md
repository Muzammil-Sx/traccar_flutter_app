# Navis White-Label Build Guide

**Complete rebranding from Traccar Client to Navis**

## Summary of Changes Made

All modifications have been applied automatically:
- ✅ Package name updated: `traccar_client` → `navis`
- ✅ App display names updated: "Traccar Client" → "Navis"
- ✅ Bundle identifiers updated (Android & iOS)
- ✅ Deep link schemes updated
- ✅ Theme colors updated to navy blue (#1E2A47)
- ✅ Launcher icons replaced with compass/wave design
- ✅ All Dart imports updated to use `package:navis`

---

## Files Modified

### 1. Dart/Flutter Files
- **pubspec.yaml** - Package name, version, description
- **lib/main.dart** - Theme colors (navy blue #1E2A47), AppBar styling
- **lib/main_screen.dart** - AppBar title "Navis"
- **lib/main.dart**, **lib/password_service.dart**, **lib/push_service.dart**, **lib/main_screen.dart**, **lib/settings_screen.dart** - All imports updated to `package:navis`

### 2. Android Configuration
- **android/app/build.gradle.kts** - Namespace and applicationId changed to `com.navis.location`
- **android/app/src/main/AndroidManifest.xml** - App label "Navis" and deep link scheme updated
- **android/app/src/main/res/drawable/ic_launcher_foreground.xml** - New compass icon design
- **android/app/src/main/res/drawable/ic_stat_notify.xml** - New notification icon

### 3. iOS Configuration
- **ios/Runner/Info.plist** - CFBundleDisplayName, CFBundleName, URL scheme updated

---

## Build Instructions

### Prerequisites
```powershell
# Ensure Flutter is installed and updated
flutter upgrade

# Check Flutter installation
flutter doctor
```

### Step 1: Clean and Update Dependencies
```powershell
cd c:\Users\Alpha\Downloads\traccar-client-main\traccar-client-main

# Clean previous builds
flutter clean

# Get dependencies
flutter pub get

# Generate l10n (if needed)
flutter gen-l10n
```

### Step 2: Generate Icons (Optional - Already Updated)
Icons have been manually updated in:
- `android/app/src/main/res/drawable/ic_launcher_foreground.xml`
- `android/app/src/main/res/drawable/ic_stat_notify.xml`

If you need to regenerate adaptive icons, update `pubspec.yaml`:
```yaml
flutter_launcher_icons:
  android: true
  ios: true
  image_path: "assets/icon/navis-icon.png"  # Add your custom icon
```

Then run:
```powershell
flutter pub run flutter_launcher_icons
```

### Step 3: Setup Signing Keys

#### For Android Release Build:

1. **Create a keystore file** (if you don't have one):
```powershell
# Navigate to android directory
cd android

# Create keystore (Windows)
keytool -genkey -v -keystore app-release-key.jks `
  -keyalg RSA `
  -keysize 2048 `
  -validity 10000 `
  -alias navis-key

# When prompted, enter:
# - Password (e.g., "navis@2024")
# - First/Last Name: Navis
# - Organization: Navis
# - City/State/Country: Your location
```

2. **Create key.properties file**:
```powershell
# In project root create: environment/key.properties
# Content:
```
storeFile=../android/app-release-key.jks
storePassword=YOUR_KEYSTORE_PASSWORD
keyAlias=navis-key
keyPassword=YOUR_KEY_PASSWORD
```
```

#### For iOS Release Build:

You need an Apple Developer account. Sign in to Xcode:
```powershell
# Open Xcode project
open ios/Runner.xcworkspace

# In Xcode:
# 1. Select Runner project
# 2. Select Runner target
# 3. Go to Signing & Capabilities
# 4. Select your Development Team
# 5. Update Bundle Identifier to match your provisioning profile
```

---

## Build Commands

### Android APK (Release)
```powershell
# Build release APK
flutter build apk --release

# Output: build/app/outputs/flutter-apk/app-release.apk

# Install on device
adb install build/app/outputs/flutter-apk/app-release.apk
```

### Android App Bundle (for Google Play Store)
```powershell
# Build AAB (recommended for Play Store)
flutter build appbundle --release

# Output: build/app/outputs/bundle/release/app-release.aab
```

### iOS IPA (Release)
```powershell
# Build iOS app
flutter build ios --release

# Output: build/ios/iphoneos/Runner.app

# Create IPA (requires Xcode)
cd build/ios/iphoneos
mkdir Payload
mv Runner.app Payload/
zip -r ../../../app-release.ipa Payload
cd ../../..

# Output: app-release.ipa
```

---

## Color Reference

### Navis Color Scheme
```
Primary: Navy Blue      #1E2A47
Background: White       #FFFFFF
Cards: Off-white        #F8F9FA
Text: Black             #000000
```

These are applied in `lib/main.dart` via `ColorScheme.fromSeed(seedColor: Color(0xFF1E2A47))`.

---

## Verification Steps

### Before Building:
1. ✅ Verify `pubspec.yaml` shows `name: navis`
2. ✅ Verify `lib/main.dart` imports use `package:navis`
3. ✅ Verify theme color is set to navy blue (#1E2A47)
4. ✅ Verify AppBar title shows "Navis"
5. ✅ Verify Android namespace is `com.navis.location`

```powershell
# Quick verification commands:
grep "name: navis" pubspec.yaml
grep "seedColor: navyBlue" lib/main.dart
grep "namespace = \"com.navis.location\"" android/app/build.gradle.kts
grep "Navis" ios/Runner/Info.plist
```

### After Building:
1. Install APK/IPA on device
2. Verify app shows "Navis" as title
3. Verify AppBar is navy blue
4. Verify all functionality works (GPS, settings, QR scanning, etc.)

---

## Firebase Configuration

⚠️ **Important**: The Firebase configuration in `lib/firebase_options.dart` still references the original Traccar project:
- Project ID: `traccar-client-app`

### To use your own Firebase project:
1. Create a new Firebase project at https://console.firebase.google.com
2. Register Navis app (Android & iOS)
3. Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
4. Place them in:
   - `android/app/google-services.json`
   - `ios/Runner/GoogleService-Info.plist`
5. Update `lib/firebase_options.dart` with your project details

Alternatively, run:
```powershell
dart pub global activate flutterfire_cli
flutterfire configure
```

---

## Distribution

### Google Play Store
1. Build AAB: `flutter build appbundle --release`
2. Upload to Play Console: https://play.google.com/console
3. Fill in store listing with Navis information
4. Require signing with your release key

### Apple App Store
1. Build IPA: `flutter build ios --release` (requires Mac)
2. Use Xcode to submit to App Store Connect
3. Fill in app information
4. Submit for review

### Direct APK Distribution
1. Build APK: `flutter build apk --release`
2. Share `app-release.apk` directly
3. Users must enable "Unknown Sources" in Android settings

---

## Troubleshooting

### Import Errors After Build
If you see `package:traccar_client` errors:
```powershell
flutter clean
flutter pub get
flutter pub run flutter_gen:generate
```

### Android Build Fails
```powershell
# Update Gradle
cd android
./gradlew wrapper --gradle-version latest

# Clean and rebuild
cd ..
flutter clean
flutter pub get
flutter build apk --release
```

### iOS Build Fails
```powershell
# Update CocoaPods
cd ios
rm Pods Podfile.lock
pod install
cd ..

flutter clean
flutter pub get
flutter build ios --release
```

---

## Package Name References

All occurrences of the old package name have been updated:

| Item | Old | New |
|------|-----|-----|
| Package Name | `traccar_client` | `navis` |
| Android Namespace | `org.traccar.client` | `com.navis.location` |
| App Display Name (Android) | "Traccar Client" | "Navis" |
| App Display Name (iOS) | "Traccar Client" | "Navis" |
| Deep Link Scheme (Android) | `org.traccar.client` | `com.navis.location` |
| Deep Link Scheme (iOS) | `org.traccar.client` | `com.navis.location` |
| All Dart Imports | `package:traccar_client/*` | `package:navis/*` |

---

## Next Steps

1. **Customize Firebase** - Update to your own Firebase project
2. **Update Icons** - Replace compass icon with your custom logo if needed
3. **Add Privacy Policy** - Create for app store listing
4. **Test Thoroughly** - Verify all GPS tracking functionality
5. **Setup CI/CD** - Consider GitHub Actions for automated builds
6. **Release to Stores** - Follow Play Store and App Store guidelines

---

## Support

For building issues:
- Flutter: https://flutter.dev/docs
- Android: https://developer.android.com
- iOS: https://developer.apple.com

**Build Date**: 2024
**Navis Version**: 1.0.0
