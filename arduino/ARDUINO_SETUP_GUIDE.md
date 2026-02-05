# ESP8266 Fragrance Dispenser - Complete Setup Guide

## 📋 Hardware Requirements

### Components Needed
- **ESP8266 Board** (NodeMCU or Wemos D1 Mini)
- **3x HC-SR04 Ultrasonic Sensors**
- **3-Channel Relay Module** (5V, Active LOW)
- **3x 12V Water/Motor Pumps**
- **12V Power Supply** (2A minimum)
- **5V Power Supply** (for ESP8266)
- Jumper wires
- Breadboard (optional)

---

## 🔌 Wiring Connections

### Ultrasonic Sensors

| Sensor | Component | ESP8266 Pin | GPIO |
|--------|-----------|-------------|------|
| **Slot 1** | VCC | 3.3V/5V | - |
| | TRIG | D1 | GPIO5 |
| | ECHO | D2 | GPIO4 |
| | GND | GND | - |
| **Slot 2** | VCC | 3.3V/5V | - |
| | TRIG | D3 | GPIO0 |
| | ECHO | D4 | GPIO2 |
| | GND | GND | - |
| **Slot 3** | VCC | 3.3V/5V | - |
| | TRIG | D0 | GPIO16 |
| | ECHO | D8 | GPIO15 |
| | GND | GND | - |

### Relay Module & Pumps

| Component | ESP8266 Pin | GPIO | Connected To |
|-----------|-------------|------|--------------|
| Relay VCC | 5V | - | - |
| Relay GND | GND | - | - |
| **Relay IN1** | D5 | GPIO14 | Slot 1 Pump |
| **Relay IN2** | D6 | GPIO12 | Slot 2 Pump |
| **Relay IN3** | D7 | GPIO13 | Slot 3 Pump |

### Power Connections

```
12V Power Supply:
├── Positive (+) → Relay COM pins (all 3)
└── Negative (-) → Common GND

Pumps:
├── Slot 1 Pump (+) → Relay 1 NO (Normally Open)
├── Slot 1 Pump (-) → Common GND
├── Slot 2 Pump (+) → Relay 2 NO
├── Slot 2 Pump (-) → Common GND
├── Slot 3 Pump (+) → Relay 3 NO
└── Slot 3 Pump (-) → Common GND

⚠️ IMPORTANT: Connect all GND together (ESP8266, Relay, 12V Supply)
```

---

## 💻 Software Setup

### 1. Install Arduino IDE
1. Download from: https://www.arduino.cc/en/software
2. Install the IDE

### 2. Install ESP8266 Board Support
1. Open Arduino IDE
2. Go to **File → Preferences**
3. Add this URL to "Additional Board Manager URLs":
   ```
   http://arduino.esp8266.com/stable/package_esp8266com_index.json
   ```
4. Go to **Tools → Board → Boards Manager**
5. Search for "ESP8266" and install **"esp8266 by ESP8266 Community"**

### 3. Install Required Libraries
Go to **Tools → Manage Libraries** and install:

- **ArduinoJson** (by Benoit Blanchon) - Version 6.x
- **ESP8266WiFi** (included with ESP8266 board package)
- **ESP8266HTTPClient** (included with ESP8266 board package)

### 4. Configure the Code

Open `ESP8266_Fragrance_Dispenser.ino` and update these values:

```cpp
// WiFi Credentials
#define WIFI_SSID "YOUR_WIFI_SSID"          // Your WiFi network name
#define WIFI_PASSWORD "YOUR_WIFI_PASSWORD"   // Your WiFi password

// Firebase Configuration
#define FIREBASE_PROJECT_ID "your-project-id"     // Firebase project ID
#define FIREBASE_API_KEY "YOUR_FIREBASE_API_KEY"  // Firebase Web API Key
```

**Where to find these values:**

1. **Firebase Project ID:**
   - Go to Firebase Console: https://console.firebase.google.com
   - Select your project
   - Click gear icon → Project settings
   - Find "Project ID"

2. **Firebase API Key:**
   - Same location as above
   - Under "Web API Key"

### 5. Upload to ESP8266

1. Connect ESP8266 to computer via USB
2. In Arduino IDE:
   - **Tools → Board** → Select your ESP8266 board (NodeMCU 1.0 or Wemos D1 Mini)
   - **Tools → Port** → Select the COM port
   - **Tools → Upload Speed** → 115200
3. Click **Upload** button (→)
4. Wait for upload to complete

---

## 🔄 How It Works

### Transaction Flow

1. **User scans QR code** in Flutter app
   - App reads location ID from QR code
   - Can optionally send to ESP8266: `LOCATION:LOC001`

2. **User selects scent and purchases**
   - Transaction created in Firestore with:
     - `slotNumber`: 1, 2, or 3
     - `numberOfPuffs`: 1-10
     - `paymentStatus`: "completed"
     - `locationName`: matches QR location

3. **ESP8266 polls Firestore**
   - Checks every 1 second for new transactions
   - Filters by location and paymentStatus="completed"
   - Gets most recent transaction

4. **Status field check**
   - If transaction has no `status` field → Adds `status: "pending"`
   - If transaction has `status: "completed"` → Ignores it
   - Only processes transactions without completed status

5. **Hand detection**
   - ESP8266 monitors **only the sensor for the selected slot**
   - Example: Slot 2 selected → Only Slot 2 sensor monitored
   - Detection distance: 15cm or less

6. **Dispensing**
   - When hand detected at correct slot:
     - Updates status to "dispensing"
     - Activates **only that slot's pump**
     - Each puff: 2 seconds ON, 0.5 seconds OFF
     - After all puffs completed → Updates status to "completed"

### Example Scenario

```
User Action: Selects "Lavender" (Slot 2), 3 puffs, pays $1.50
Firestore: Creates transaction with slotNumber=2, numberOfPuffs=3

ESP8266:
1. Finds new transaction for Slot 2
2. Adds status="pending" to document
3. Waits for hand at Slot 2 sensor only
4. User places hand near Slot 2
5. Slot 2 sensor detects hand (12cm)
6. Updates status="dispensing"
7. Slot 2 pump activates:
   - Puff 1: 2 sec ON, 0.5 sec OFF
   - Puff 2: 2 sec ON, 0.5 sec OFF
   - Puff 3: 2 sec ON
8. Updates status="completed"
9. Ready for next transaction
```

---

## 🧪 Testing

### Serial Monitor Testing

1. Open **Tools → Serial Monitor**
2. Set baud rate to **115200**
3. You should see:

```
=================================
ESP8266 Fragrance Dispenser v2.0
=================================
Initializing pins...
Pins initialized.
Connecting to WiFi: YourWiFi
.....
WiFi connected!
IP Address: 192.168.1.100
System ready!
Waiting for location scan...
```

### Manual Location Update (Optional)

If your app doesn't send location updates, you can manually set it:

1. In Serial Monitor, type: `LOCATION:YOUR_LOCATION_ID`
2. Press Enter
3. ESP8266 will start monitoring transactions for that location

### Test Hand Detection

- Place hand near sensor (within 15cm)
- Serial Monitor should show distance readings
- If active transaction exists for that slot, pump will activate

### Test Individual Sensors

Temporarily add this to `loop()` function to test sensors:

```cpp
// Test code - remove after testing
Serial.print("S1: "); Serial.print(getDistance(TRIG_PIN_1, ECHO_PIN_1));
Serial.print(" S2: "); Serial.print(getDistance(TRIG_PIN_2, ECHO_PIN_2));
Serial.print(" S3: "); Serial.println(getDistance(TRIG_PIN_3, ECHO_PIN_3));
delay(500);
```

---

## 🐛 Troubleshooting

### WiFi Connection Issues
- ✓ Check SSID and password are correct
- ✓ Ensure 2.4GHz WiFi (ESP8266 doesn't support 5GHz)
- ✓ Check WiFi signal strength near device

### Firebase Connection Issues
- ✓ Verify Firebase Project ID is correct
- ✓ Verify API Key is correct
- ✓ Check Firestore security rules allow read/write
- ✓ Ensure internet connection is stable

### Sensor Not Detecting
- ✓ Check wiring connections
- ✓ Test each sensor individually
- ✓ Adjust `HAND_DETECTION_DISTANCE` (default 15cm)
- ✓ Ensure sensor has clear line of sight

### Pump Not Activating
- ✓ Check relay wiring (Active LOW)
- ✓ Verify 12V power supply is connected
- ✓ Test relay by manually connecting IN pin to GND
- ✓ Check pump connections to relay NO pins
- ✓ Ensure all GND are connected together

### Transaction Not Found
- ✓ Verify `locationName` in transaction matches location ID
- ✓ Check `paymentStatus` is "completed"
- ✓ Ensure transaction exists in Firestore
- ✓ Check Serial Monitor for Firebase query errors

---

## 📊 Firestore Structure

Your transactions should look like this:

```javascript
transactions/{transactionId}
{
  transactionId: "abc123",
  userId: "user_xyz",
  scentId: "scent_001",
  scentName: "Lavender Dream",
  locationName: "LOC001",        // Must match device location
  slotNumber: 2,                 // 1, 2, or 3
  numberOfPuffs: 3,              // 1-10
  pricePerPuff: 0.50,
  totalAmount: 1.50,
  timestamp: Timestamp,
  paymentStatus: "completed",    // Must be "completed"
  status: "pending"              // Added by ESP8266 if missing
}
```

---

## ⚙️ Configuration Options

You can adjust these in the code:

```cpp
#define HAND_DETECTION_DISTANCE 15   // cm - Trigger distance
#define PUFF_DURATION 2000           // ms - How long pump runs (2 sec)
#define PUFF_DELAY 500               // ms - Pause between puffs
#define SENSOR_CHECK_INTERVAL 200    // ms - Sensor polling rate
#define FIREBASE_CHECK_INTERVAL 1000 // ms - Firebase polling rate
```

---

## 🔒 Security Notes

**Current Implementation (Testing):**
```cpp
wifiClient.setInsecure(); // No SSL verification
```

**Production Implementation:**
- Use proper SSL certificates
- Implement authentication token refresh
- Add Firebase Functions for secure transactions
- Encrypt sensitive data

---

## 📝 Additional Notes

- **RAM Optimization**: Code uses minimal RAM for ESP8266 (80KB limit)
- **Multiple Machines**: Each machine needs unique location ID
- **Transaction Queue**: Only processes most recent transaction per location
- **Timeout**: Transactions expire after 5 minutes if no hand detected
- **Concurrent**: Only one transaction processed at a time per machine

---

## 🆘 Support

If you encounter issues:

1. Check Serial Monitor output
2. Verify all wiring connections
3. Test components individually
4. Check Firebase Console for transaction data
5. Review troubleshooting section above

---

**Version:** 2.0  
**Last Updated:** December 8, 2025  
**Board:** ESP8266 (NodeMCU/Wemos D1 Mini)
