import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';

// Providers
import 'providers/admin_provider.dart';
import 'providers/user_provider.dart';
import 'providers/scanner_provider.dart';
import 'providers/auth_provider.dart';

// Services
import 'services/auth_service.dart';

// Screens - Admin
import 'screens/admin/admin_login_screen_new.dart';
import 'screens/admin/admin_dashboard_screen.dart';

// Screens - Auth
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';

// Screens - User
import 'screens/user/home_screen.dart';
import 'screens/user/qr_scanner_screen.dart';
import 'screens/user/scent_selection_screen.dart';
import 'screens/user/purchase_screen.dart';
import 'screens/user/history_screen.dart';

// TODO: Firebase Setup Instructions
// 1. Go to https://console.firebase.google.com/
// 2. Create a new Firebase project or select existing one
// 3. Add an Android app:
//    - Download google-services.json
//    - Place it in android/app/ directory
// 4. Add an iOS app:
//    - Download GoogleService-Info.plist
//    - Place it in ios/Runner/ directory
// 5. Enable Firestore Database in Firebase Console
// 6. Set up Firestore Security Rules (see below)
// 7. Run: flutter pub get
// 8. Run: flutter run

/// Test Firestore connection
Future<void> _testFirestoreConnection() async {
  try {
    print('🔍 Testing Firestore connection...');
    
    // Try to write a test document
    final testDoc = await FirebaseFirestore.instance
        .collection('_connection_test')
        .add({
      'message': 'Connection test',
      'timestamp': FieldValue.serverTimestamp(),
    });
    
    print('✅ Firestore WRITE test successful: ${testDoc.id}');
    
    // Try to read it back
    final doc = await testDoc.get();
    if (doc.exists) {
      print('✅ Firestore READ test successful');
      // Clean up test document
      await testDoc.delete();
      print('✅ Firestore DELETE test successful');
    }
    
    print('🎉 Firestore is fully operational!');
  } catch (e) {
    print('❌ Firestore connection test FAILED: $e');
    print('📋 Please check FIRESTORE_TROUBLESHOOTING.md for solutions');
  }
}

// Firestore Security Rules (paste in Firebase Console):
/*
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Locations - read by all, write by admin only
    match /locations/{locationId} {
      allow read: if true;
      allow write: if request.auth != null; // Add proper admin auth
    }
    
    // Scents - read by all, write by admin only
    match /scents/{scentId} {
      allow read: if true;
      allow write: if request.auth != null; // Add proper admin auth
    }
    
    // Transactions - read/write by authenticated users
    match /transactions/{transactionId} {
      allow read: if true;
      allow write: if true; // In production, add proper user auth
    }
    
    // Users - read/write by authenticated users
    match /users/{userId} {
      allow read: if true;
      allow write: if true; // In production, add proper user auth
    }
  }
}
*/

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Initialize Firebase with auto-generated configuration
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    
    print('✅ Firebase initialized successfully');
    print('📱 Platform: ${DefaultFirebaseOptions.currentPlatform}');
    
    // Test Firestore connection
    await _testFirestoreConnection();
    
    // Ensure default admin exists
    final authService = AuthService();
    await authService.ensureAdminExists();
    
    runApp(const MyApp());
  } catch (e) {
    // If Firebase initialization fails, show error screen
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text(
                    'Firebase Initialization Error',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error: $e',
                    style: const TextStyle(fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Please follow Firebase setup instructions in main.dart',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => ScannerProvider()),
      ],
      child: MaterialApp(
        title: 'Fragrance Dispenser',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.teal,
            brightness: Brightness.light,
          ),
          cardTheme: CardThemeData(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 0,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
          ),
        ),
        // Define routes
        initialRoute: '/login',
        routes: {
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/home': (context) => const HomeScreen(),
          '/admin_login': (context) => const AdminLoginScreen(),
          '/admin_dashboard': (context) => const AdminDashboardScreen(),
          '/qr_scanner': (context) => const QRScannerScreen(),
          '/scent_selection': (context) => const ScentSelectionScreen(),
          '/purchase': (context) => const PurchaseScreen(),
          '/history': (context) => const HistoryScreen(),
        },
      ),
    );
  }
}
