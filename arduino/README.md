# Fragrance Dispenser Arduino System

## Hardware Requirements

### Components
- **Arduino Board** (Uno/Mega/Nano or ESP8266/ESP32 for WiFi)
- **3x HC-SR04 Ultrasonic Sensors** (One per slot for hand detection)
- **3-Channel Relay Module** (5V, Active LOW)
- **3x Water/Motor Pumps** (12V DC recommended)
- **12V Power Supply** (for motor pumps)
- **Bluetooth Module** (HC-05/HC-06) or WiFi Module (ESP8266/ESP32)
- Jumper wires and breadboard

## Wiring Diagram

### Ultrasonic Sensors (3x HC-SR04)
```
Sensor Slot 1    Arduino
-------------    -------
VCC       -->    5V
TRIG      -->    D2
ECHO      -->    D3
GND       -->    GND

Sensor Slot 2    Arduino
-------------    -------
VCC       -->    5V
TRIG      -->    D4
ECHO      -->    D8
GND       -->    GND

Sensor Slot 3    Arduino
-------------    -------
VCC       -->    5V
TRIG      -->    D9
ECHO      -->    D10
GND       -->    GND
```

### Relay Module (3-Channel)
```
Relay Module     Arduino
------------     -------
VCC       -->    5V
GND       -->    GND
IN1       -->    D5 (Slot 1 Motor)
IN2       -->    D6 (Slot 2 Motor)
IN3       -->    D7 (Slot 3 Motor)
```

### Motor Pumps Connection
```
Relay Module                Water Pumps
------------                -----------
COM1      -->  12V+    -->  Slot 1 Pump (+)
NO1       -->  12V-    -->  Slot 1 Pump (-)

COM2      -->  12V+    -->  Slot 2 Pump (+)
NO2       -->  12V-    -->  Slot 2 Pump (-)

COM3      -->  12V+    -->  Slot 3 Pump (+)
NO3       -->  12V-    -->  Slot 3 Pump (-)
```

### Bluetooth Module (Optional - HC-05/HC-06)
```
Bluetooth        Arduino
---------        -------
VCC       -->    5V
GND       -->    GND
TX        -->    RX (D0)
RX        -->    TX (D1) via voltage divider (5V to 3.3V)
```

**Note**: Most Bluetooth modules operate at 3.3V logic level for RX pin. Use a voltage divider (1kΩ and 2kΩ resistors) to step down Arduino's 5V TX to 3.3V.

### Power Supply
- **Arduino**: USB (5V) or external 7-12V DC via barrel jack
- **Water Pumps**: External 12V DC power supply (2A+ recommended)
- **Important**: Connect all GND together (Arduino GND, Relay GND, 12V Power Supply GND)

## System Overview

Each slot has:
- **1x Ultrasonic Sensor** - Detects hand presence at that specific slot
- **1x Water Pump** - Dispenses fragrance from that slot
- **Independent operation** - Each slot works independently

### How It Works:
1. User selects a scent from the Flutter app (Slot 1, 2, or 3)
2. App sends command: `DISPENSE:2:5` (Slot 2, 5 puffs)
3. Arduino waits for hand detection at **Slot 2 sensor only**
4. When hand detected at Slot 2, **Slot 2 pump** activates
5. Pump runs for specified puffs, then stops

## Communication Protocol

### Commands from Flutter App to Arduino

#### 1. Dispense Command
```
Format: DISPENSE:<slot>:<puffs>\n
Example: DISPENSE:1:3\n
```
- `<slot>`: Slot number (1, 2, or 3)
- `<puffs>`: Number of puffs (1-10)
- Triggers dispensing when hand is detected

#### 2. Status Query
```
Format: STATUS\n
```
- Returns current system status

#### 3. Cancel Command
```
Format: CANCEL\n
#### Event Messages
```
EVENT:HAND_DETECTED_SLOT_1   - Hand detected at Slot 1
EVENT:HAND_DETECTED_SLOT_2   - Hand detected at Slot 2
EVENT:HAND_DETECTED_SLOT_3   - Hand detected at Slot 3
EVENT:HAND_REMOVED_SLOT_1    - Hand removed from Slot 1
EVENT:HAND_REMOVED_SLOT_2    - Hand removed from Slot 2
EVENT:HAND_REMOVED_SLOT_3    - Hand removed from Slot 3
COMMAND_RECEIVED:...         - Command received and queued
WAITING:Place hand at Slot X - Waiting for hand at specific slot
```
STATUS:READY             - System ready for new command
STATUS:WAITING           - Waiting for hand detection
STATUS:DISPENSING        - Currently dispensing
STATUS:COMPLETE          - Dispensing completed
STATUS:CANCELLED         - Command cancelled
```

#### Event Messages
```
EVENT:HAND_DETECTED      - Hand detected by sensor
EVENT:HAND_REMOVED       - Hand removed from sensor
COMMAND_RECEIVED:...     - Command received and queued
WAITING:...              - Waiting for user action
```

#### Progress Messages
```
DISPENSING:Slot X, Puffs Y  - Started dispensing
PUFF:X/Y                    - Current puff progress
DISPENSING:Complete         - Finished dispensing
```

#### Error Messages
```
## Usage Flow

1. **Flutter app sends command**: `DISPENSE:2:5` (Slot 2, 5 puffs)
2. **Arduino responds**: `COMMAND_RECEIVED:Slot 2, Puffs 5`
3. **Arduino waits**: `WAITING:Place hand at Slot 2`
4. **User places hand under Slot 2 sensor**
5. **Arduino detects**: `EVENT:HAND_DETECTED_SLOT_2`
6. **Arduino starts**: `DISPENSING:Slot 2, Puffs 5`
7. **Progress updates**: `PUFF:1/5`, `PUFF:2/5`, etc.
8. **Completion**: `DISPENSING:Complete`
9. **Ready again**: `STATUS:READY`
#define HAND_DETECTION_DISTANCE 15  // Detection distance (cm)
#define PUFF_DURATION 2000          // One puff duration (ms)
#define PUFF_DELAY 500              // Delay between puffs (ms)
#define MAX_PUFFS 10                // Maximum puffs per dispense
#define SENSOR_READ_INTERVAL 100    // Sensor check frequency (ms)
```

## Usage Flow

1. **Flutter app sends command**: `DISPENSE:2:5` (Slot 2, 5 puffs)
2. **Arduino responds**: `COMMAND_RECEIVED:Slot 2, Puffs 5`
3. **Arduino waits**: `WAITING:Place hand to dispense`
4. **User places hand under sensor**
5. **Arduino detects**: `EVENT:HAND_DETECTED`
6. **Arduino starts**: `DISPENSING:Slot 2, Puffs 5`
7. **Progress updates**: `PUFF:1/5`, `PUFF:2/5`, etc.
8. **Completion**: `DISPENSING:Complete`
9. **Ready again**: `STATUS:READY`

## Flutter Integration Example

### Sending Commands (Dart/Flutter)
```dart
// Assuming you have a Bluetooth/Serial connection
void dispenseScent(int slot, int puffs) {
  String command = 'DISPENSE:$slot:$puffs\n';
  connection.output.add(utf8.encode(command));
  await connection.output.allSent;
}

void checkStatus() {
  connection.output.add(utf8.encode('STATUS\n'));
  await connection.output.allSent;
}

void cancelDispense() {
  connection.output.add(utf8.encode('CANCEL\n'));
  await connection.output.allSent;
}
```

### Receiving Responses (Dart/Flutter)
```dart
void listenToArduino() {
  connection.input!.listen((Uint8List data) {
    String message = utf8.decode(data).trim();
    
    if (message.startsWith('STATUS:')) {
      String status = message.substring(7);
      // Update UI with status
      updateStatus(status);
    } 
    else if (message.startsWith('ERROR:')) {
      String error = message.substring(6);
      // Show error to user
### Test Individual Components

Uncomment these functions in `setup()` to test:

```cpp
void setup() {
  // ... existing setup code ...
  
  // Uncomment to test:
  // testUltrasonicSensors();  // Test all 3 distance sensors
  // testMotors();             // Test all 3 motors
  // testAllComponents();      // Full system test
}
```
```

## Testing

### Test Individual Components

Uncomment these functions in `setup()` to test:

```cpp
void setup() {
  // ... existing setup code ...
  
  // Uncomment to test:
  // testUltrasonicSensor();  // Test distance sensor
  // testMotors();            // Test all motors
  // testAllComponents();     // Full system test
}
```

### Manual Testing via Serial Monitor
### Ultrasonic Sensor Not Working
- Check wiring for each sensor (especially TRIG and ECHO pins)
- Ensure all sensors have 5V power
- Test with `testUltrasonicSensors()` function
- Adjust `HAND_DETECTION_DISTANCE` constant
- Make sure sensors aren't too close to each other (interference)
   STATUS
   DISPENSE:2:3
   CANCEL
   ```

## Troubleshooting

### Motors Not Running
- Check relay connections (should be Active LOW)
- Verify 12V power supply is connected
- Ensure all GNDs are connected together
- Try inverting relay logic (change LOW to HIGH, HIGH to LOW)

### Ultrasonic Sensor Not Working
- Check wiring (especially TRIG and ECHO pins)
- Ensure sensor has 5V power
- Test with `testUltrasonicSensor()` function
- Adjust `HAND_DETECTION_DISTANCE` constant

### No Serial Communication
- Check baud rate matches (9600)
- Verify TX/RX connections
- For Bluetooth: Check pairing and voltage levels
- Test with Arduino Serial Monitor first

### Relay Always On/Off
- Most relay modules are **Active LOW**
- HIGH = OFF, LOW = ON
- If inverted, change in code:
  ```cpp
  digitalWrite(motorPin, HIGH); // Turn ON
  digitalWrite(motorPin, LOW);  // Turn OFF
  ```

## Safety Features

- **Maximum puffs limit**: Prevents excessive dispensing
- **Command validation**: Rejects invalid slot/puff values
- **Busy checking**: Prevents commands during dispensing
- **Timeout protection**: 30ms ultrasonic timeout prevents hanging

## Customization

### Adjust Puff Duration
```cpp
#define PUFF_DURATION 2000  // Change to desired milliseconds
```

### Change Detection Distance
```cpp
#define HAND_DETECTION_DISTANCE 15  // Change to desired cm
```

### Add More Slots
1. Add more motor pin definitions
2. Update `getMotorPin()` function
3. Update validation in `parseCommand()`

## License

This code is provided as-is for the Fragrance Dispenser project.
