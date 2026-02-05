# FIREBASE CONFIGURATION TODO

## Step-by-Step Firebase Setup Instructions

### 1. Create Firebase Project (5 minutes)

1. **Go to Firebase Console**
   - Visit: https://console.firebase.google.com/
   - Sign in with Google account

2. **Create New Project**
   - Click "Add project"
   - Enter project name: "Fragrance Dispenser" (or your choice)
   - Click "Continue"
   - (Optional) Enable Google Analytics
   - Click "Create project"
   - Wait for project to be ready
   - Click "Continue"

### 2. Enable Firestore Database (3 minutes)

1. **Navigate to Firestore**
   - In left sidebar, click "Firestore Database"
   - Click "Create database"

2. **Configure Database**
   - Select "Start in test mode" (for development)
   - Choose location (select closest to you)
   - Click "Enable"

3. **Set Security Rules**
   - Go to "Rules" tab
   - Replace existing rules with:
   ```
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       // Locations - read by all, write by admin only
       match /locations/{locationId} {
         allow read: if true;
         allow write: if request.auth != null;
       }
       
       // Scents - read by all, write by admin only
       match /scents/{scentId} {
         allow read: if true;
         allow write: if request.auth != null;
       }
       
       // Transactions - read/write by all (for demo)
       match /transactions/{transactionId} {
         allow read, write: if true;
       }
       
       // Users - read/write by all (for demo)
       match /users/{userId} {
         allow read, write: if true;
       }
     }
   }
   ```
   - Click "Publish"

### 3. Add Android App (5 minutes)

1. **Register App**
   - In Project Overview, click Android icon
   - Android package name: `com.example.fragrance` (or match your package)
   - App nickname: "Fragrance Dispenser Android"
   - Click "Register app"

2. **Download Config File**
   - Click "Download google-services.json"
   - **IMPORTANT**: Place file in: `android/app/google-services.json`

3. **Add Firebase SDK**
   - Open `android/build.gradle` (project level)
   - Add in `dependencies` block:
   ```gradle
   classpath 'com.google.gms:google-services:4.3.15'
   ```

   - Open `android/app/build.gradle`
   - Add at the **bottom** of the file:
   ```gradle
   apply plugin: 'com.google.gms.google-services'
   ```

4. **Verify**
   - Click "Next" through remaining steps
   - Click "Continue to console"

### 4. Add iOS App (5 minutes)

1. **Register App**
   - In Project Overview, click iOS icon
   - iOS bundle ID: `com.example.fragrance` (must match Xcode)
   - App nickname: "Fragrance Dispenser iOS"
   - Click "Register app"

2. **Download Config File**
   - Click "Download GoogleService-Info.plist"
   - **IMPORTANT**: Place file in: `ios/Runner/GoogleService-Info.plist`
   - Open Xcode and add file to project (right-click Runner folder → Add Files)

3. **Add Firebase SDK**
   - Open `ios/Podfile`
   - Ensure platform is iOS 13+:
   ```ruby
   platform :ios, '13.0'
   ```

4. **Install Pods**
   ```bash
   cd ios
   pod install
   cd ..
   ```

5. **Verify**
   - Click "Next" through remaining steps
   - Click "Continue to console"

### 5. Test Firebase Connection (2 minutes)

1. **Run the App**
   ```bash
   flutter run
   ```

2. **Check for Errors**
   - If app loads without Firebase error screen → SUCCESS!
   - If Firebase error appears → Check file locations

3. **Test Firestore**
   - Open admin panel in app
   - Try adding a location
   - Check Firebase Console → Firestore Database
   - Verify location document appears

## Verification Checklist

### Android
- [ ] `google-services.json` exists in `android/app/`
- [ ] Firebase plugin added to `android/build.gradle`
- [ ] Google services plugin applied in `android/app/build.gradle`
- [ ] App runs without Firebase initialization error

### iOS
- [ ] `GoogleService-Info.plist` exists in `ios/Runner/`
- [ ] File added to Xcode project
- [ ] Pods installed successfully
- [ ] App runs without Firebase initialization error

### Firestore
- [ ] Database created
- [ ] Security rules updated
- [ ] Can read/write from app
- [ ] Documents appear in Firebase Console

## Common Issues

### Issue: "Default FirebaseApp is not initialized"
**Solution**: 
- Check if config files are in correct locations
- Run `flutter clean` then `flutter pub get`
- Restart IDE

### Issue: "google-services.json not found"
**Solution**:
- Ensure file is in `android/app/` (NOT `android/`)
- File must be named exactly `google-services.json`

### Issue: "GoogleService-Info.plist not found"
**Solution**:
- Ensure file is in `ios/Runner/`
- Open Xcode and verify file is in project
- Clean and rebuild: `flutter clean && flutter run`

### Issue: "Permission denied" in Firestore
**Solution**:
- Check security rules in Firebase Console
- Ensure rules allow the operation you're trying

### Issue: Build fails after adding Firebase
**Solution**:
```bash
flutter clean
cd android && ./gradlew clean && cd ..
cd ios && pod deinstall && pod install && cd ..
flutter pub get
flutter run
```

## Security Notes (Before Production)

⚠️ **Current setup is for DEVELOPMENT ONLY**

For production, you must:

1. **Update Firestore Rules**
   - Add proper authentication checks
   - Restrict write access
   - Validate data structure

2. **Enable Firebase Authentication**
   - Replace demo admin password
   - Implement user authentication
   - Use Firebase Auth tokens in security rules

3. **Secure Admin Access**
   - Implement role-based access
   - Use custom claims for admin users
   - Add proper session management

## Next Configuration: Cloudinary

After Firebase is working, see `CLOUDINARY_SETUP.md` for image upload configuration.

---

**Need help?** Check Firebase documentation: https://firebase.google.com/docs/flutter/setup
