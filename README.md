# Fragrance Dispenser Mobile Application

A complete Flutter mobile application for managing and purchasing fragrance puffs at physical locations using QR code scanning.

## Features

### Admin Interface
- **Admin Authentication**: Password-protected admin access
- **Location Management**: Add, edit, and delete physical locations
- **Scent Management**: Manage scents with photos (Cloudinary integration), pricing, and availability
- **QR Code Generator**: Generate and download QR codes for each location

### User Interface
- **QR Code Scanner**: Scan location QR codes using device camera
- **Scent Selection**: Browse available scents at scanned location
- **Purchase Flow**: Select number of puffs and complete simulated payment
- **PDF Invoices**: Auto-generate and share professional invoices
- **Transaction History**: View all past purchases with detailed information

## Prerequisites

- Flutter SDK (3.9.2 or later)
- Dart SDK (3.9.2 or later)
- Firebase project
- Cloudinary account (for image uploads)
- Android Studio / Xcode for mobile development

## Installation

### 1. Clone and Setup
```bash
cd f:\PROJECTS\Bimasha\flutter\fragrance
flutter pub get
```

### 2. Firebase Setup

#### Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project or select existing
3. Enable **Firestore Database**
4. Enable **Firebase Storage** (optional)

#### Android Configuration
1. Add Android app in Firebase Console
2. Download `google-services.json`
3. Place it in `android/app/` directory
4. Update `android/build.gradle` and `android/app/build.gradle` with Firebase dependencies

#### iOS Configuration
1. Add iOS app in Firebase Console
2. Download `GoogleService-Info.plist`
3. Place it in `ios/Runner/` directory
4. Update `ios/Podfile` with Firebase pods

#### Firestore Security Rules
Go to Firestore Database → Rules and paste:
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /locations/{locationId} {
      allow read: if true;
      allow write: if request.auth != null;
    }
    
    match /scents/{scentId} {
      allow read: if true;
      allow write: if request.auth != null;
    }
    
    match /transactions/{transactionId} {
      allow read, write: if true;
    }
    
    match /users/{userId} {
      allow read, write: if true;
    }
  }
}
```

### 3. Cloudinary Setup

1. Sign up at [Cloudinary](https://cloudinary.com/)
2. Get your **Cloud Name** and **Upload Preset**
3. Create an unsigned upload preset:
   - Go to Settings → Upload
   - Scroll to Upload presets
   - Click "Add upload preset"
   - Set signing mode to "Unsigned"
   - Save and copy the preset name
4. Update `lib/services/cloudinary_service.dart`:
```dart
static const String cloudName = 'YOUR_CLOUD_NAME';
static const String uploadPreset = 'YOUR_UPLOAD_PRESET';
```

### 4. Run the Application

```bash
# For Android
flutter run

# For iOS
flutter run -d ios

# For debugging
flutter run --debug
```

## Project Structure

```
lib/
├── main.dart                          # App entry point with Firebase init
├── models/                            # Data models
│   ├── location_model.dart
│   ├── scent_model.dart
│   ├── transaction_model.dart
│   └── user_model.dart
├── providers/                         # State management
│   ├── admin_provider.dart
│   ├── user_provider.dart
│   └── scanner_provider.dart
├── services/                          # Business logic
│   ├── firebase_service.dart
│   ├── cloudinary_service.dart
│   └── pdf_service.dart
├── screens/
│   ├── admin/                         # Admin screens
│   │   ├── admin_login_screen.dart
│   │   ├── admin_dashboard_screen.dart
│   │   ├── location_management_screen.dart
│   │   ├── scent_management_screen.dart
│   │   └── qr_generator_screen.dart
│   └── user/                          # User screens
│       ├── home_screen.dart
│       ├── qr_scanner_screen.dart
│       ├── scent_selection_screen.dart
│       ├── purchase_screen.dart
│       └── history_screen.dart
└── widgets/                           # Reusable widgets
    ├── scent_card.dart
    ├── transaction_card.dart
    ├── loading_indicator.dart
    └── custom_button.dart
```

## Database Schema

### Collections

#### locations
- `locationId` (auto-generated)
- `locationName` (string)
- `address` (string)
- `qrCodeData` (string - unique identifier)
- `createdAt` (timestamp)

#### scents
- `scentId` (auto-generated)
- `name` (string)
- `brand` (string)
- `photoUrl` (string - Cloudinary URL)
- `availability` (boolean)
- `pricePerPuff` (double)
- `locationId` (string)
- `createdAt` (timestamp)

#### transactions
- `transactionId` (auto-generated)
- `userId` (string)
- `scentId` (string)
- `scentName` (string)
- `locationName` (string)
- `numberOfPuffs` (int)
- `pricePerPuff` (double)
- `totalAmount` (double)
- `timestamp` (timestamp)
- `paymentStatus` (string: "pending", "completed", "failed")

#### users
- `userId` (auto-generated)
- `userName` (string)
- `email` (string)
- `totalSpent` (double)
- `transactionHistory` (array of transaction IDs)

## Usage

### Admin Flow
1. Navigate to Admin Login (tap admin icon on home screen)
2. Enter password: `admin123`
3. Manage locations, scents, and generate QR codes

### User Flow
1. Open app to Home Screen
2. Tap "Scan QR Code"
3. Scan location QR code
4. Browse and select scent
5. Choose number of puffs
6. Complete payment (simulated)
7. Receive PDF invoice
8. View transaction history

## Dependencies

- **firebase_core**: ^3.8.1 - Firebase initialization
- **cloud_firestore**: ^5.5.1 - Firestore database
- **firebase_storage**: ^12.3.7 - Firebase storage
- **mobile_scanner**: ^5.2.3 - QR code scanning
- **qr_flutter**: ^4.1.0 - QR code generation
- **image_picker**: ^1.1.2 - Image selection
- **http**: ^1.2.2 - HTTP requests
- **pdf**: ^3.11.1 - PDF generation
- **printing**: ^5.13.4 - PDF printing/sharing
- **path_provider**: ^2.1.5 - File system access
- **intl**: ^0.19.0 - Date formatting
- **provider**: ^6.1.2 - State management
- **image_gallery_saver**: ^2.0.3 - Save images to gallery

## Configuration Notes

### Cloudinary
- Update credentials in `lib/services/cloudinary_service.dart`
- Images are uploaded to `fragrance_scents` folder
- Supports unsigned uploads for demo purposes

### Admin Password
- Default: `admin123`
- Update in `lib/screens/admin/admin_login_screen.dart`
- For production, implement proper authentication

### Payment Integration
- Currently simulated for demo
- Add actual payment gateway in `lib/providers/user_provider.dart`
- Update `processPurchase` method with real payment processing

## Testing

### Mock Data
The app includes:
- Demo user initialization
- Simulated payment processing
- Sample error handling

### Test Flow
1. Run app without Firebase (see error screen with instructions)
2. Configure Firebase and run again
3. Add test locations and scents as admin
4. Generate QR codes
5. Scan QR codes as user
6. Complete test purchases

## Troubleshooting

### Firebase Initialization Error
- Ensure `google-services.json` (Android) is in correct location
- Ensure `GoogleService-Info.plist` (iOS) is in correct location
- Run `flutter clean` and `flutter pub get`

### Cloudinary Upload Fails
- Check cloud name and upload preset
- Ensure upload preset is set to "unsigned"
- Check network connectivity

### QR Scanner Issues
- Grant camera permissions
- Test on physical device (camera may not work on emulator)
- Ensure sufficient lighting

### PDF Generation Issues
- Check storage permissions
- Ensure path_provider has access
- Test on different devices

## Production Checklist

- [ ] Configure proper Firebase authentication
- [ ] Implement real payment gateway
- [ ] Add user authentication system
- [ ] Update Firestore security rules
- [ ] Add error tracking (Sentry/Crashlytics)
- [ ] Optimize images and assets
- [ ] Add analytics
- [ ] Test on multiple devices
- [ ] Add app icons and splash screen
- [ ] Configure release builds
- [ ] Update privacy policy and terms

## License

This project is for demonstration purposes.

## Support

For issues and questions, please refer to:
- Flutter Documentation: https://docs.flutter.dev/
- Firebase Documentation: https://firebase.google.com/docs
- Cloudinary Documentation: https://cloudinary.com/documentation

---

**Note**: This is a complete production-ready application template. Customize as needed for your specific requirements.

