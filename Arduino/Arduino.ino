// #include <SoftwareSerial.h>

// const byte bluetoothRx = 11;  // HC-05 TX → Arduino
// const byte bluetoothTx = 10;  // HC-05 RX ← Arduino
// SoftwareSerial bluetooth(bluetoothRx, bluetoothTx);  // RX, TX

// void setup() {
//   Serial.begin(9600);          
//   bluetooth.begin(9600);       
//   Serial.println("Bridge ready"); // Debug message
// }

// void loop() {
//   if (bluetooth.available()) {
//     char c = bluetooth.read();
//     Serial.write(c);               // Phone → PC (Serial Monitor)
//   }

//   if (Serial.available()) {
//     // char c = Serial.read();
//     // bluetooth.write(c);            // PC (MATLAB) → Phone
//     char c = Serial.read();
//     bluetooth.write(c);
//     Serial.print("Sent to phone: ");
//     Serial.println(c);

//   }
// }


// #include <SoftwareSerial.h>

// const byte bluetoothRx = 11;  // HC-05 TX → Arduino
// const byte bluetoothTx = 10;  // HC-05 RX ← Arduino (via voltage divider)
// SoftwareSerial bluetooth(bluetoothRx, bluetoothTx);  // RX, TX

// void setup() {
//   Serial.begin(9600);          
//   bluetooth.begin(9600);       
//   Serial.println("Bridge ready");
// }

// void loop() {
//   if (bluetooth.available()) {
//     char c = bluetooth.read();
//     Serial.write(c);  // HC-05 → PC (MATLAB or Serial Monitor)
//   }

//   if (Serial.available()) {
//     char c = Serial.read();
//     bluetooth.write(c);  // PC → HC-05 → Phone
//   }
// }

#include <SoftwareSerial.h>

const byte bluetoothRx = 11;  // HC-05 TX → Arduino
const byte bluetoothTx = 10;  // HC-05 RX ← Arduino
SoftwareSerial bluetooth(bluetoothRx, bluetoothTx);  // RX, TX

void setup() {
  Serial.begin(9600);          
  bluetooth.begin(9600);       
  Serial.println("Bridge ready"); // Debug message
}

void loop() {
  if (bluetooth.available()) {
    Serial.write(bluetooth.read());  // Phone → MATLAB
  }

  if (Serial.available()) {
    bluetooth.write(Serial.read());  // MATLAB → Phone
  }
}
