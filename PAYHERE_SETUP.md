# PayHere Payment Integration Guide

This document provides instructions for setting up PayHere sandbox payment integration in the Fragrance Dispenser app.

## PayHere Sandbox Setup

### 1. Create PayHere Sandbox Account

1. Go to [PayHere Sandbox](https://sandbox.payhere.lk/merchant/admin)
2. Sign up for a sandbox merchant account
3. After login, note down your:
   - **Merchant ID** (e.g., `1211149`)
   - **Merchant Secret** (found in Settings > Domains & Credentials)

### 2. Update App Configuration

Open `lib/services/payhere_service.dart` and update the credentials:

```dart
class PayHereConfig {
  static const String merchantId = 'YOUR_MERCHANT_ID';     // Replace with your Merchant ID
  static const String merchantSecret = 'YOUR_MERCHANT_SECRET'; // Replace with your Merchant Secret
  static const bool isSandbox = true; // Set to false for production
}
```

### 3. Test Card Details for Sandbox

Use these test card details in the PayHere sandbox:

| Card Type | Card Number | CVV | Expiry |
|-----------|-------------|-----|--------|
| Visa | 4916217501611292 | 123 | Any future date |
| Master | 5307732125531191 | 123 | Any future date |

### 4. Android Configuration

The Android manifest is already configured with:
- `android:usesCleartextTraffic="true"` for sandbox HTTP calls

### 5. iOS Configuration

For iOS, add the following to `ios/Runner/Info.plist`:

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```

### 6. Production Checklist

Before going to production:

1. **Get Production Credentials**
   - Register at [PayHere Production](https://www.payhere.lk/merchant)
   - Complete KYC verification
   - Get production Merchant ID and Secret

2. **Update Configuration**
   ```dart
   static const bool isSandbox = false;
   static const String merchantId = 'PRODUCTION_MERCHANT_ID';
   static const String merchantSecret = 'PRODUCTION_MERCHANT_SECRET';
   ```

3. **Set up Server Notify URL**
   - Create a server endpoint to receive payment notifications
   - Update `notify_url` in the payment object

4. **Remove cleartext traffic (Android)**
   - Set `android:usesCleartextTraffic="false"` in AndroidManifest.xml

5. **Configure iOS App Transport Security**
   - Remove or restrict `NSAllowsArbitraryLoads`

## Payment Flow

1. User selects scent and number of puffs
2. User taps "Proceed to Payment"
3. Confirmation dialog shows order summary
4. User taps "Pay Now"
5. PayHere payment interface opens
6. User enters card details and completes payment
7. On success:
   - Transaction is saved to Firestore
   - User's total spent is updated
   - Invoice PDF is generated
   - User is redirected to history

## Supported Currencies

The app uses USD by default. PayHere supports:
- LKR (Sri Lankan Rupee)
- USD (US Dollar)
- EUR (Euro)
- GBP (British Pound)
- AUD (Australian Dollar)

## Troubleshooting

### Payment Not Working

1. Check Merchant ID and Secret are correct
2. Verify sandbox mode is enabled
3. Check internet connectivity
4. View debug logs for PayHere errors

### Transaction Not Saving

1. Check Firestore rules allow write operations
2. Verify user is logged in
3. Check Firebase connection

## Support

For PayHere support: https://support.payhere.lk/
For app issues: Contact developer
