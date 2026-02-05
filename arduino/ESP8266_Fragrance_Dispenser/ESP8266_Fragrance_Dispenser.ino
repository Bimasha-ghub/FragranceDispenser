/*
 * ESP8266 Fragrance Dispenser System
 * 
 * Features:
 * - 3 Ultrasonic sensors (HC-SR04) for hand detection
 * - 3 Water pumps controlled via relay module
 * - Firebase Firestore integration
 * - Optimized for minimal RAM usage
 * 
 * Hardware Setup:
 * - Board: ESP8266 (NodeMCU/Wemos D1 Mini)
 * - 3x HC-SR04 Ultrasonic Sensors
 * - 3-Channel Relay Module (Active LOW)
 * - 3x 12V Water Pumps
 * 
 * Pin Configuration:
 * Slot 1: Trig=D1(5), Echo=D2(4), Pump=D5(14)
 * Slot 2: Trig=D3(0), Echo=D4(2), Pump=D6(12)
 * Slot 3: Trig=D0(16), Echo=D8(15), Pump=D7(13)
 */

#include <ESP8266WiFi.h>
#include <ESP8266HTTPClient.h>
#include <WiFiClientSecure.h>
#include <ArduinoJson.h>

// ============================================================================
// CONFIGURATION - UPDATE THESE VALUES
// ============================================================================

// WiFi Credentials
#define WIFI_SSID "YOUR_WIFI_SSID"
#define WIFI_PASSWORD "YOUR_WIFI_PASSWORD"

// Firebase Configuration (No API key needed - using public Firestore rules)
#define FIREBASE_PROJECT_ID "fragrance-86fce"  // Your Firebase project ID

// ============================================================================
// PIN DEFINITIONS
// ============================================================================

// Ultrasonic Sensors - Slot 1
#define TRIG_PIN_1 D1  // GPIO5
#define ECHO_PIN_1 D2  // GPIO4

// Ultrasonic Sensors - Slot 2
#define TRIG_PIN_2 D3  // GPIO0
#define ECHO_PIN_2 D4  // GPIO2

// Ultrasonic Sensors - Slot 3
#define TRIG_PIN_3 D0  // GPIO16
#define ECHO_PIN_3 D8  // GPIO15

// Relay/Pump Control Pins (Active LOW)
#define PUMP_PIN_1 D5  // GPIO14 - Slot 1
#define PUMP_PIN_2 D6  // GPIO12 - Slot 2
#define PUMP_PIN_3 D7  // GPIO13 - Slot 3

// ============================================================================
// SYSTEM CONSTANTS
// ============================================================================

#define HAND_DETECTION_DISTANCE 15  // cm - Distance to detect hand
#define PUFF_DURATION 2000          // ms - Duration of one puff (2 seconds)
#define PUFF_DELAY 500              // ms - Delay between puffs
#define SENSOR_CHECK_INTERVAL 200   // ms - How often to check sensors
#define FIREBASE_CHECK_INTERVAL 1000 // ms - How often to check Firebase

// ============================================================================
// GLOBAL VARIABLES (Minimized for RAM optimization)
// ============================================================================

WiFiClientSecure wifiClient;

// Current active transaction data
struct ActiveTransaction {
  char transactionId[32];
  uint8_t slotNumber;
  uint8_t numberOfPuffs;
  uint8_t puffsRemaining;
  bool isActive;
  bool handDetected;
  uint32_t lastUpdate;
} activeTx = {"", 0, 0, 0, false, false, 0};

uint32_t lastSensorCheck = 0;
uint32_t lastFirebaseCheck = 0;

// ============================================================================
// SETUP FUNCTION
// ============================================================================

void setup() {
  Serial.begin(115200);
  Serial.println(F("\n\n================================="));
  Serial.println(F("ESP8266 Fragrance Dispenser v2.0"));
  Serial.println(F("================================="));
  
  // Initialize pins
  initializePins();
  
  // Connect to WiFi
  connectToWiFi();
  
  // Configure secure client
  wifiClient.setInsecure(); // For testing - use proper certificates in production
  
  Serial.println(F("System ready!"));
  Serial.println(F("Monitoring for new transactions..."));
}

// ============================================================================
// MAIN LOOP
// ============================================================================

void loop() {
  uint32_t currentMillis = millis();
  
  // Check Firebase for new transactions
  if (currentMillis - lastFirebaseCheck >= FIREBASE_CHECK_INTERVAL) {
    lastFirebaseCheck = currentMillis;
    checkForNewTransaction();
  }
  
  // If there's an active transaction, check sensors
  if (activeTx.isActive && !activeTx.handDetected) {
    if (currentMillis - lastSensorCheck >= SENSOR_CHECK_INTERVAL) {
      lastSensorCheck = currentMillis;
      checkHandDetection();
    }
  }
  
  // Maintain WiFi connection
  if (WiFi.status() != WL_CONNECTED) {
    Serial.println(F("WiFi disconnected! Reconnecting..."));
    connectToWiFi();
  }
  
  yield(); // Allow ESP8266 to handle background tasks
}

// ============================================================================
// INITIALIZATION FUNCTIONS
// ============================================================================

void initializePins() {
  Serial.println(F("Initializing pins..."));
  
  // Configure ultrasonic sensors
  pinMode(TRIG_PIN_1, OUTPUT);
  pinMode(ECHO_PIN_1, INPUT);
  pinMode(TRIG_PIN_2, OUTPUT);
  pinMode(ECHO_PIN_2, INPUT);
  pinMode(TRIG_PIN_3, OUTPUT);
  pinMode(ECHO_PIN_3, INPUT);
  
  // Configure pump relays (Active LOW - HIGH = OFF)
  pinMode(PUMP_PIN_1, OUTPUT);
  pinMode(PUMP_PIN_2, OUTPUT);
  pinMode(PUMP_PIN_3, OUTPUT);
  
  // Turn off all pumps initially
  digitalWrite(PUMP_PIN_1, HIGH);
  digitalWrite(PUMP_PIN_2, HIGH);
  digitalWrite(PUMP_PIN_3, HIGH);
  
  Serial.println(F("Pins initialized."));
}

void connectToWiFi() {
  Serial.print(F("Connecting to WiFi: "));
  Serial.println(WIFI_SSID);
  
  WiFi.mode(WIFI_STA);
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  
  uint8_t attempts = 0;
  while (WiFi.status() != WL_CONNECTED && attempts < 30) {
    delay(500);
    Serial.print(F("."));
    attempts++;
  }
  
  if (WiFi.status() == WL_CONNECTED) {
    Serial.println(F("\nWiFi connected!"));
    Serial.print(F("IP Address: "));
    Serial.println(WiFi.localIP());
  } else {
    Serial.println(F("\nWiFi connection failed!"));
  }
}

// ============================================================================
// FIREBASE FIRESTORE FUNCTIONS
// ============================================================================

void checkForNewTransaction() {
  // Skip if already processing a transaction
  if (activeTx.isActive) {
    return;
  }
  
  HTTPClient http;
  
  // Query Firestore for the most recent transaction with paymentStatus = "completed"
  String url = "https://firestore.googleapis.com/v1/projects/" + String(FIREBASE_PROJECT_ID) + 
               "/databases/(default)/documents:runQuery";
  
  http.begin(wifiClient, url);
  http.addHeader("Content-Type", "application/json");
  http.setTimeout(10000); // 10 second timeout
  
  // Simplified approach: Get latest transactions without filter (avoids index requirement)
  // Then filter by paymentStatus in code
  String query = "{\"structuredQuery\":{";
  query += "\"from\":[{\"collectionId\":\"transactions\"}],";
  query += "\"orderBy\":[{\"field\":{\"fieldPath\":\"timestamp\"},\"direction\":\"DESCENDING\"}],";
  query += "\"limit\":5";  // Get last 5, filter in code
  query += "}}";
  
  Serial.println(F("Querying Firestore..."));
  
  int httpCode = http.POST(query);
  
  if (httpCode == HTTP_CODE_OK) {
    String payload = http.getString();
    Serial.print(F("Response length: "));
    Serial.println(payload.length());
    
    // Parse JSON response
    DynamicJsonDocument doc(2048);
    DeserializationError error = deserializeJson(doc, payload);
    
    if (!error) {
      // Check if we got results - Firestore returns array with "document" key
      JsonArray results = doc.as<JsonArray>();
      
      // Loop through results to find first completed transaction
      for (size_t i = 0; i < results.size(); i++) {
        if (results[i].containsKey("document")) {
          JsonObject document = results[i]["document"];
          JsonObject fields = document["fields"];
          
          // Check if paymentStatus is "completed"
          if (fields.containsKey("paymentStatus")) {
            String paymentStatus = fields["paymentStatus"]["stringValue"].as<String>();
            
            if (paymentStatus == "completed") {
              // Found a completed transaction
              String docPath = document["name"].as<String>();
              
              // Extract transaction ID from path
              int lastSlash = docPath.lastIndexOf('/');
              String txId = docPath.substring(lastSlash + 1);
              
              // Check if this is a new transaction
              if (txId != activeTx.transactionId) {
                // Check if "status" field exists and is "completed"
                bool hasCompletedStatus = false;
                if (fields.containsKey("status")) {
                  String status = fields["status"]["stringValue"].as<String>();
                  if (status == "completed") {
                    hasCompletedStatus = true;
                  }
                }
                
                // Only process if status is not "completed"
                if (!hasCompletedStatus) {
                  // Extract transaction details
                  uint8_t slotNum = fields["slotNumber"]["integerValue"].as<uint8_t>();
                  uint8_t puffs = fields["numberOfPuffs"]["integerValue"].as<uint8_t>();
                  
                  // Validate slot number
                  if (slotNum >= 1 && slotNum <= 3 && puffs > 0) {
                    Serial.println(F("\n--- New Transaction Found ---"));
                    Serial.print(F("Transaction ID: "));
                    Serial.println(txId);
                    Serial.print(F("Slot: "));
                    Serial.println(slotNum);
                    Serial.print(F("Puffs: "));
                    Serial.println(puffs);
                    
                    // Set active transaction
                    strncpy(activeTx.transactionId, txId.c_str(), 31);
                    activeTx.transactionId[31] = '\0';
                    
                    activeTx.slotNumber = slotNum;
                    activeTx.numberOfPuffs = puffs;
                    activeTx.puffsRemaining = puffs;
                    activeTx.isActive = true;
                    activeTx.handDetected = false;
                    activeTx.lastUpdate = millis();
                    
                    // Add "status" field as "pending" if it doesn't exist
                    if (!fields.containsKey("status")) {
                      addStatusField(txId, "pending");
                    }
                    
                    Serial.println(F("Waiting for hand at slot sensor..."));
                    break; // Stop after finding first valid transaction
                  } else {
                    Serial.println(F("Invalid slot number or puffs!"));
                  }
                } else {
                  // This transaction is already completed, keep looking
                  continue;
                }
              } else {
                // Same transaction ID, stop searching
                break;
              }
            }
          }
        }
      }
      
      if (results.size() == 0) {
        Serial.println(F("No transactions found."));
      }
    } else {
      Serial.print(F("JSON parse error: "));
      Serial.println(error.c_str());
      Serial.println(F("Response: "));
      Serial.println(payload.substring(0, 200)); // Print first 200 chars
    }
  } else if (httpCode == 400) {
    Serial.println(F("HTTP 400 - Bad Request. Check Firestore query format."));
    String response = http.getString();
    Serial.println(response.substring(0, 200));
  } else if (httpCode == -11) {
    Serial.println(F("HTTP -11 - Connection timeout. Check WiFi/Internet."));
  } else {
    Serial.print(F("HTTP error: "));
    Serial.println(httpCode);
    if (httpCode > 0) {
      String response = http.getString();
      Serial.println(response.substring(0, 200));
    }
  }
  
  http.end();
}

void addStatusField(String txId, String status) {
  HTTPClient http;
  
  String url = "https://firestore.googleapis.com/v1/projects/" + String(FIREBASE_PROJECT_ID) + 
               "/databases/(default)/documents/transactions/" + txId + 
               "?updateMask.fieldPaths=status";
  
  http.begin(wifiClient, url);
  http.addHeader("Content-Type", "application/json");
  
  String body = "{\"fields\":{\"status\":{\"stringValue\":\"" + status + "\"}}}";
  
  int httpCode = http.PATCH(body);
  
  if (httpCode == HTTP_CODE_OK) {
    Serial.print(F("Status field added: "));
    Serial.println(status);
  } else {
    Serial.print(F("Failed to add status: "));
    Serial.println(httpCode);
  }
  
  http.end();
}

void updateTransactionStatus(String status) {
  HTTPClient http;
  
  String url = "https://firestore.googleapis.com/v1/projects/" + String(FIREBASE_PROJECT_ID) + 
               "/databases/(default)/documents/transactions/" + String(activeTx.transactionId) + 
               "?updateMask.fieldPaths=status";
  
  http.begin(wifiClient, url);
  http.addHeader("Content-Type", "application/json");
  
  String body = "{\"fields\":{\"status\":{\"stringValue\":\"" + status + "\"}}}";
  
  int httpCode = http.PATCH(body);
  
  if (httpCode == HTTP_CODE_OK) {
    Serial.print(F("Status updated to: "));
    Serial.println(status);
  } else {
    Serial.print(F("Failed to update status: "));
    Serial.println(httpCode);
  }
  
  http.end();
}

void completeTransaction() {
  // Update transaction status to completed
  updateTransactionStatus("completed");
  
  Serial.println(F("\n=== Transaction Completed ==="));
  
  // Reset active transaction
  activeTx.isActive = false;
  activeTx.handDetected = false;
  activeTx.transactionId[0] = '\0';
  activeTx.slotNumber = 0;
  activeTx.numberOfPuffs = 0;
  activeTx.puffsRemaining = 0;
}

// ============================================================================
// SENSOR & PUMP CONTROL FUNCTIONS
// ============================================================================

void checkHandDetection() {
  float distance = 0;
  uint8_t targetSlot = activeTx.slotNumber;
  
  // Only check the sensor for the active slot
  switch (targetSlot) {
    case 1:
      distance = getDistance(TRIG_PIN_1, ECHO_PIN_1);
      break;
    case 2:
      distance = getDistance(TRIG_PIN_2, ECHO_PIN_2);
      break;
    case 3:
      distance = getDistance(TRIG_PIN_3, ECHO_PIN_3);
      break;
    default:
      Serial.println(F("Invalid slot number!"));
      activeTx.isActive = false;
      return;
  }
  
  // Check if hand is detected at the correct slot sensor
  if (distance > 0 && distance <= HAND_DETECTION_DISTANCE) {
    Serial.print(F("✓ Hand detected at Slot "));
    Serial.print(targetSlot);
    Serial.print(F(" sensor ("));
    Serial.print(distance);
    Serial.println(F(" cm)"));
    
    // Mark hand as detected
    activeTx.handDetected = true;
    
    // Update status to dispensing
    updateTransactionStatus("dispensing");
    
    // Dispense the puffs for this slot only
    dispensePuffs();
    
    // Complete the transaction
    completeTransaction();
  }
  
  // Timeout after 5 minutes of waiting for hand detection
  if (millis() - activeTx.lastUpdate > 300000) {
    Serial.println(F("⏱ Transaction timeout - no hand detected!"));
    updateTransactionStatus("timeout");
    activeTx.isActive = false;
    activeTx.handDetected = false;
  }
}

float getDistance(uint8_t trigPin, uint8_t echoPin) {
  // Send trigger pulse
  digitalWrite(trigPin, LOW);
  delayMicroseconds(2);
  digitalWrite(trigPin, HIGH);
  delayMicroseconds(10);
  digitalWrite(trigPin, LOW);
  
  // Read echo pulse
  long duration = pulseIn(echoPin, HIGH, 30000); // 30ms timeout
  
  if (duration == 0) {
    return -1; // No echo received
  }
  
  // Calculate distance in cm
  float distance = duration * 0.034 / 2.0;
  
  return distance;
}

void dispensePuffs() {
  uint8_t targetSlot = activeTx.slotNumber;
  uint8_t totalPuffs = activeTx.numberOfPuffs;
  
  Serial.println(F("\n=== Starting Dispense ==="));
  Serial.print(F("Slot: "));
  Serial.println(targetSlot);
  Serial.print(F("Total Puffs: "));
  Serial.println(totalPuffs);
  
  uint8_t pumpPin = getPumpPin(targetSlot);
  
  // Dispense each puff
  for (uint8_t i = 0; i < totalPuffs; i++) {
    Serial.print(F("💨 Puff "));
    Serial.print(i + 1);
    Serial.print(F("/"));
    Serial.print(totalPuffs);
    Serial.print(F(" - Slot "));
    Serial.println(targetSlot);
    
    // Turn ON pump for this slot (Active LOW - set to LOW)
    digitalWrite(pumpPin, LOW);
    delay(PUFF_DURATION);
    
    // Turn OFF pump
    digitalWrite(pumpPin, HIGH);
    
    // Update remaining puffs
    activeTx.puffsRemaining--;
    
    // Delay between puffs (except after last puff)
    if (i < totalPuffs - 1) {
      Serial.println(F("⏸ Pause between puffs..."));
      delay(PUFF_DELAY);
    }
    
    yield(); // Allow ESP8266 background tasks
  }
  
  Serial.println(F("✅ All puffs dispensed!"));
}

uint8_t getPumpPin(uint8_t slotNumber) {
  switch (slotNumber) {
    case 1: return PUMP_PIN_1;
    case 2: return PUMP_PIN_2;
    case 3: return PUMP_PIN_3;
    default: return PUMP_PIN_1;
  }
}

// ============================================================================
// END OF CODE
// ============================================================================
