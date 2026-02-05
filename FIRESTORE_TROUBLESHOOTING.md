# Firestore Connection Troubleshooting Guide

## Issue: Data not saving to Firestore

### Step 1: Verify Firestore is Enabled

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: **fragrance-774f2**
3. Click **Firestore Database** in the left menu
4. If you see "Get Started", click it and choose:
   - **Start in test mode** (for development)
   - Select a location (closest to you)
   - Click **Enable**

### Step 2: Check Security Rules

Your Firestore must have the following security rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Allow read/write for all documents (TEST MODE - NOT FOR PRODUCTION)
    match /{document=**} {
      allow read, write: if true;
    }
  }
}
```

**To update security rules:**
1. In Firebase Console → Firestore Database
2. Click the **Rules** tab
3. Paste the above rules
4. Click **Publish**

### Step 3: Verify Firebase Configuration

Run the app with debug logging enabled. You should see:
```
✅ Firebase initialized successfully
🔵 FirebaseService: Adding location to Firestore...
🔵 Location data: {...}
✅ FirebaseService: Location added successfully with ID: xyz123
```

If you see errors like:
- `PERMISSION_DENIED` → Check security rules (Step 2)
- `NOT_FOUND` → Firestore not enabled (Step 1)
- `Network error` → Check internet connection

### Step 4: Test Firestore Connection

Add this test code to verify Firestore works:

```dart
// In main.dart after Firebase.initializeApp()
import 'package:cloud_firestore/cloud_firestore.dart';

// Test Firestore connection
try {
  final testDoc = await FirebaseFirestore.instance
      .collection('test')
      .add({'message': 'Hello Firestore', 'timestamp': DateTime.now()});
  print('✅ Firestore test write successful: ${testDoc.id}');
} catch (e) {
  print('❌ Firestore test write failed: $e');
}
```

### Step 5: Check Console Output

When you add a location, watch the console for:

🟡 **AdminProvider logs:**
```
🟡 AdminProvider: addLocation called with name="...", address="..."
🟡 AdminProvider: Creating LocationModel...
🟡 AdminProvider: Calling FirebaseService.addLocation...
```

🔵 **FirebaseService logs:**
```
🔵 FirebaseService: Adding location to Firestore...
🔵 Location data: {locationName: ..., address: ..., ...}
✅ FirebaseService: Location added successfully with ID: abc123
```

### Step 6: Common Issues

#### Issue: "Missing or insufficient permissions"
**Solution:** Update Firestore security rules to test mode (see Step 2)

#### Issue: "Firestore has not been initialized"
**Solution:** Make sure `Firebase.initializeApp()` completes before accessing Firestore

#### Issue: "Network error"
**Solution:** 
- Check internet connection
- Disable VPN if using one
- Check Firebase project billing (free tier limits)

#### Issue: Data appears in console logs but not in Firebase Console
**Solution:**
- Wait 5-10 seconds and refresh Firebase Console
- Check you're viewing the correct Firebase project
- Clear browser cache

### Step 7: Verify in Firebase Console

After adding a location:
1. Go to Firebase Console → Firestore Database
2. Click **Data** tab
3. You should see a `locations` collection
4. Click to expand and see your documents

### Step 8: Enable Offline Persistence (Optional)

Add this after Firebase initialization:

```dart
// Enable offline persistence
FirebaseFirestore.instance.settings = const Settings(
  persistenceEnabled: true,
);
```

## Debug Checklist

- [ ] Firestore is enabled in Firebase Console
- [ ] Security rules are set to test mode
- [ ] `firebase_options.dart` exists and is imported
- [ ] Console shows "✅ Firebase initialized successfully"
- [ ] No red error messages in console during add operation
- [ ] Internet connection is active
- [ ] Firebase project matches (fragrance-774f2)

## Get More Help

If still not working:
1. Run the app with `flutter run -v` for verbose logs
2. Check the full error message in console
3. Share console output for debugging
