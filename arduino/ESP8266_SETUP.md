# Fragrance Dispenser - ESP8266 with Firebase

## Complete Setup Guide

This version uses ESP8266 with direct Firebase Firestore integration for automatic transaction processing.

## Hardware Requirements

### Components
- **ESP8266** (NodeMCU v1.0 or Wemos D1 Mini)
- **3x HC-SR04 Ultrasonic Sensors**
- **3-Channel Relay Module** (5V, Active LOW)
- **3x Water Pumps** (12V DC)
- **12V Power Supply** (2A+ recommended)
- **5V Power Supply** for ESP8266 (can use USB)
- Jumper wires

## Pin Mapping for ESP8266

### NodeMCU Pin Layout
```
Sensor Slot 1:
  TRIG  -->  D1 (GPIO5)
  ECHO  -->  D2 (GPIO4)

Sensor Slot 2:
  TRIG  -->  D3 (GPIO0)
  ECHO  -->  D4 (GPIO2)

Sensor Slot 3:
  TRIG  -->  D5 (GPIO14)
  ECHO  -->  D6 (GPIO12)

Water Pumps (via Relay):
  Slot 1 Motor  -->  D7 (GPIO13)
  Slot 2 Motor  -->  D8 (GPIO15)
  Slot 3 Motor  -->  D0 (GPIO16)

Status LED  -->  Built-in LED (GPIO2)
```

### Power Connections
```
All Sensors:
  VCC  -->  3.3V (ESP8266)
  GND  -->  GND

Relay Module:
  VCC  -->  5V (external or VIN pin)
  GND  -->  GND
  
Water Pumps:
  Powered by separate 12V supply
  Controlled through relay module
```

## Software Setup

### 1. Install Arduino IDE Libraries

Open Arduino IDE and install these libraries via Library Manager:

1. **ESP8266WiFi** (Built-in with ESP8266 board package)
2. **ESP8266HTTPClient** (Built-in)
3. **ArduinoJson** by Benoit Blanchon (v6.x)

To install ESP8266 board:
- Go to **File → Preferences**
- Add to "Additional Boards Manager URLs":
  ```
  http://arduino.esp8266.com/stable/package_esp8266com_index.json
  ```
- Go to **Tools → Board → Boards Manager**
- Search for "ESP8266" and install

### 2. Configure WiFi Credentials

Edit in the code:
```cpp
const char* WIFI_SSID = "YOUR_WIFI_SSID";        // Your WiFi name
const char* WIFI_PASSWORD = "YOUR_WIFI_PASSWORD"; // Your WiFi password
```

### 3. Configure Firebase

Edit in the code:
```cpp
const char* FIREBASE_PROJECT_ID = "fragrance-86fce";  // Your project ID
const char* FIREBASE_API_KEY = "YOUR_FIREBASE_API_KEY"; // Your Web API Key
```

#### How to Get Firebase Credentials:

1. **Project ID**: Already set to `fragrance-86fce`

2. **API Key**:
   - Go to Firebase Console: https://console.firebase.google.com/
   - Select your project
   - Click gear icon → Project Settings
   - Under "General" tab, find "Web API Key"
   - Copy and paste into code

### 4. Firebase Firestore Structure

Your Firestore database should have a `transactions` collection with documents structured like:

```javascript
{
  "scentId": "scent_id_here",
  "locationId": "location_id_here",
  "slot": 1,                    // Slot number (1, 2, or 3)
  "puffs": 5,                   // Number of puffs (1-10)
  "status": "pending",          // Status: "pending", "processing", "completed"
  "timestamp": Timestamp,       // Firestore timestamp
  "userId": "user_id_here"      // Optional
}
```

### 5. Firestore Security Rules

Set these rules in Firebase Console → Firestore Database → Rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Allow read/write for testing (adjust for production)
    match /transactions/{transactionId} {
      allow read, write: if true;
    }
    
    match /scents/{scentId} {
      allow read: if true;
      allow write: if request.auth != null;
    }
    
    match /locations/{locationId} {
      allow read: if true;
      allow write: if request.auth != null;
    }
  }
}
```

## Upload to ESP8266

1. Connect ESP8266 to computer via USB
2. In Arduino IDE:
   - **Tools → Board** → Select "NodeMCU 1.0 (ESP-12E Module)" or your board
   - **Tools → Port** → Select the COM port
   - **Tools → Upload Speed** → 115200
3. Click **Upload** button
4. Open **Serial Monitor** (115200 baud) to see logs

## How It Works

### Automatic Operation Flow:

1. **ESP8266 boots up** → Connects to WiFi
2. **Every 3 seconds** → Polls Firebase for pending transactions
3. **Transaction found** → Updates status to "processing"
4. **Waits for hand** at the specified slot sensor
5. **Hand detected** → Dispenses the fragrance
6. **Dispensing complete** → Updates status to "completed"
7. **Returns to polling** for next transaction

### Transaction Lifecycle:

```
Flutter App Creates Transaction
         ↓
   status: "pending"
         ↓
ESP8266 Polls Firestore ←─────┐
         ↓                     │
   Found Transaction           │
         ↓                     │
   status: "processing"        │
         ↓                     │
   Waits for Hand              │
         ↓                     │
   Hand Detected               │
         ↓                     │
   Dispenses Scent             │
         ↓                     │
   status: "completed"         │
         ↓                     │
   Never Processed Again ──────┘
```

## Testing

### 1. Test WiFi Connection
```
Upload code → Check Serial Monitor
Should see: "WiFi Connected!" and IP address
```

### 2. Create Test Transaction

Use Firebase Console or Flutter app to create a test document:

```javascript
// In Firestore Console, create a document in 'transactions':
{
  "scentId": "test_scent_1",
  "locationId": "test_location",
  "slot": 1,
  "puffs": 2,
  "status": "pending",
  "timestamp": (use Firestore timestamp)
}
```

### 3. Monitor Serial Output

```
Fragrance Dispenser System - ESP8266
=====================================

Connecting to WiFi: YourWiFi
.....
WiFi Connected!
IP Address: 192.168.1.100
System Ready!
Waiting for transactions...

Checking for pending transactions...
>>> NEW TRANSACTION FOUND <<<
Transaction ID: abc123xyz
Slot: 1
Puffs: 2
Waiting for hand at Slot 1...

Hand detected at Slot 1

>>> DISPENSING STARTED <<<
Slot: 1
Puffs: 2
Puff 1/2
Puff 2/2
>>> DISPENSING COMPLETED <<<
Transaction status updated to: completed
```

## Flutter App Integration

No changes needed to your Flutter app! The ESP8266 operates independently:

1. Flutter app creates transactions with `status: "pending"`
2. ESP8266 automatically processes them
3. Flutter app can monitor status changes in real-time

### Example Flutter Code (Optional Monitoring):

```dart
// Listen to transaction status changes
Stream<DocumentSnapshot> transactionStream(String transactionId) {
  return FirebaseFirestore.instance
    .collection('transactions')
    .doc(transactionId)
    .snapshots();
}

// Usage
transactionStream(transactionId).listen((snapshot) {
  String status = snapshot.data()!['status'];
  
  if (status == 'processing') {
    print('ESP8266 is processing...');
  } else if (status == 'completed') {
    print('Dispensing completed!');
  }
});
```

## Troubleshooting

### WiFi Not Connecting
- Check SSID and password
- Ensure 2.4GHz network (ESP8266 doesn't support 5GHz)
- Check signal strength
- Try moving closer to router

### Firebase Errors
- Verify Project ID is correct
- Check API Key
- Ensure Firestore rules allow read/write
- Check internet connectivity

### No Transactions Found
- Verify collection name is "transactions"
- Check document has `status: "pending"`
- Ensure document has all required fields
- Check Firebase Console for error logs

### Motors Not Running
- Check relay connections
- Verify 12V power supply is connected
- Test relay module separately
- Check if relay is Active LOW or HIGH

### Sensors Not Detecting
- Verify 3.3V power to sensors
- Check TRIG and ECHO pin connections
- Test each sensor individually
- Adjust `HAND_DETECTION_DISTANCE` if needed

## Configuration Options

### Adjust Polling Interval
```cpp
#define FIREBASE_POLL_INTERVAL 3000  // Check every 3 seconds
```

### Change Detection Distance
```cpp
#define HAND_DETECTION_DISTANCE 15   // Distance in cm
```

### Modify Puff Settings
```cpp
#define PUFF_DURATION 2000  // 2 seconds per puff
#define PUFF_DELAY 500      // 500ms between puffs
```

## Production Considerations

### 1. SSL Certificates
For production, use proper SSL certificates instead of `setInsecure()`:

```cpp
// Add certificate
const char* rootCACertificate = "-----BEGIN CERTIFICATE-----\n"
                                "...\n"
                                "-----END CERTIFICATE-----\n";

// In setup()
client.setTrustAnchors(new X509List(rootCACertificate));
```

### 2. Error Recovery
The code includes automatic WiFi reconnection. For robust operation:
- Add watchdog timer
- Implement transaction retry logic
- Add offline queue for failed updates

### 3. Security
- Use Firebase Authentication
- Implement proper Firestore security rules
- Don't hardcode credentials (use EEPROM or config file)

### 4. Monitoring
- Send status updates to Firestore
- Log errors to Firebase
- Implement health check endpoint

## Advantages of This Approach

✅ **No Bluetooth needed** - Works over WiFi  
✅ **No Flutter app required** - ESP8266 works independently  
✅ **Automatic processing** - Polls and processes transactions  
✅ **Multiple devices** - Can have multiple ESP8266 units  
✅ **Remote monitoring** - Check status from Firebase Console  
✅ **Scalable** - Easy to add more features  
✅ **Status tracking** - Prevents duplicate processing  

## Next Steps

1. Upload code to ESP8266
2. Test with manual Firestore entries
3. Integrate with your Flutter app
4. Add error handling as needed
5. Implement production security

Need help? Check Serial Monitor output for detailed debugging information!
