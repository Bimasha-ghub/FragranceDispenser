# SETUP GUIDE - Fragrance Dispenser App

## Quick Start (5 minutes)

### Step 1: Install Dependencies
```bash
flutter pub get
```

### Step 2: Firebase Setup

#### Option A: Quick Test (Skip Firebase)
Run the app to see the Firebase setup error screen with instructions:
```bash
flutter run
```

#### Option B: Full Setup
1. Create Firebase project at https://console.firebase.google.com/
2. Download configuration files:
   - **Android**: `google-services.json` → place in `android/app/`
   - **iOS**: `GoogleService-Info.plist` → place in `ios/Runner/`
3. Enable Firestore Database in Firebase Console
4. Copy security rules from `main.dart` comments

### Step 3: Cloudinary Setup (Required for Admin Features)

1. Create free account: https://cloudinary.com/
2. Get credentials from Dashboard
3. Create unsigned upload preset:
   - Settings → Upload → Add upload preset
   - Set "Signing Mode" to "Unsigned"
4. Update `lib/services/cloudinary_service.dart`:
```dart
static const String cloudName = 'your_cloud_name_here';
static const String uploadPreset = 'your_preset_name_here';
```

### Step 4: Run the App
```bash
# Android
flutter run

# iOS
flutter run -d ios
```

## Features Walkthrough

### As Admin

1. **Login**
   - Tap admin icon (top right on home screen)
   - Password: `admin123`

2. **Add Location**
   - Go to "Locations" tab
   - Tap "Add Location" button
   - Enter name and address
   - Location is saved with auto-generated QR data

3. **Add Scent**
   - Go to "Scents" tab
   - Tap "Add Scent" button
   - Select image from gallery (uploads to Cloudinary)
   - Enter scent details
   - Select location
   - Save

4. **Generate QR Code**
   - Go to "QR Codes" tab
   - Select location from dropdown
   - QR code appears
   - Tap "Save to Gallery" to download

### As User

1. **Scan QR Code**
   - Tap "Scan QR Code" on home screen
   - Point camera at QR code
   - Automatically navigates to scent selection

2. **Purchase Scent**
   - Browse available scents
   - Tap on scent card
   - Select number of puffs (1-100)
   - Tap "Proceed to Payment"
   - Confirm payment (simulated)
   - PDF invoice auto-generates and opens share dialog

3. **View History**
   - Tap "View History" on home screen
   - See all past transactions
   - Tap transaction to view details
   - Share or save invoice PDF

## Testing Without Physical QR Codes

### Option 1: Use Screenshots
1. Generate QR code as admin
2. Take screenshot
3. Scan the screenshot with another device

### Option 2: Direct Navigation (for testing)
Temporarily add a test button in `home_screen.dart`:
```dart
ElevatedButton(
  onPressed: () async {
    final provider = Provider.of<ScannerProvider>(context, listen: false);
    // Use any locationId from your Firestore
    await provider.processLocationId('YOUR_LOCATION_ID');
    Navigator.pushNamed(context, '/scent_selection', arguments: provider.scannedLocation);
  },
  child: Text('Test Scent Selection'),
)
```

## Common Issues & Solutions

### "Firebase initialization failed"
- **Cause**: Missing Firebase configuration files
- **Solution**: Download and place `google-services.json` (Android) or `GoogleService-Info.plist` (iOS)

### "Cloudinary upload failed"
- **Cause**: Invalid credentials or preset not configured
- **Solution**: 
  1. Check cloud name spelling
  2. Ensure upload preset is "Unsigned"
  3. Test credentials in Cloudinary dashboard

### "Camera permission denied"
- **Cause**: App doesn't have camera permission
- **Solution**: 
  - Android: Add to `AndroidManifest.xml`:
    ```xml
    <uses-permission android:name="android.permission.CAMERA"/>
    ```
  - iOS: Add to `Info.plist`:
    ```xml
    <key>NSCameraUsageDescription</key>
    <string>Need camera to scan QR codes</string>
    ```

### "PDF not generating"
- **Cause**: Storage permissions or path_provider issue
- **Solution**: Check storage permissions and test on physical device

### Build errors after `pub get`
- **Solution**: 
```bash
flutter clean
flutter pub get
flutter pub upgrade
```

## Development Tips

### Hot Reload
Press `r` in terminal or click hot reload icon to see changes instantly

### Debug Mode
Run with:
```bash
flutter run --debug
```

### View Logs
```bash
flutter logs
```

### Firestore Data
View/edit data in Firebase Console → Firestore Database

### Reset Demo Data
Delete collections in Firestore and restart app

## File Structure Reference

```
lib/
├── main.dart                    # Entry point, Firebase init, routes
├── models/                      # Data structures
├── providers/                   # State management (Provider pattern)
├── services/                    # Firebase, Cloudinary, PDF services
├── screens/
│   ├── admin/                   # Admin-only screens
│   └── user/                    # User-facing screens
└── widgets/                     # Reusable UI components
```

## Next Steps

### For Development
1. Customize theme in `main.dart`
2. Add more scent fields (notes, size, etc.)
3. Implement search and filters
4. Add user profiles
5. Integrate real payment gateway

### For Production
1. Replace demo password with proper auth
2. Implement Firebase Authentication
3. Update Firestore security rules
4. Add error tracking (Sentry)
5. Add analytics
6. Create app icons and splash screen
7. Test on multiple devices
8. Deploy to App Store / Play Store

## Support Resources

- **Flutter Docs**: https://docs.flutter.dev/
- **Firebase Docs**: https://firebase.google.com/docs
- **Cloudinary Docs**: https://cloudinary.com/documentation
- **Provider Package**: https://pub.dev/packages/provider

## Demo Credentials

- **Admin Password**: `admin123`
- **User Email**: `demo@fragrance.com` (auto-created)

---

**Ready to start?** Run `flutter pub get` and then `flutter run`!
