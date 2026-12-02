#include <Arduino.h>
#include <bluefruit.h>

BLEService ledService("19B10000-E8F2-537E-4F6C-D104768A1214");
BLECharacteristic ledChar("19B10001-E8F2-537E-4F6C-D104768A1214");

const int LED_PIN = D0;

void writeCallback(uint16_t conn_hdl, BLECharacteristic* chr, uint8_t* data, uint16_t len) {
  digitalWrite(LED_PIN, data[0] ? HIGH : LOW);
}

void setup() {
  pinMode(LED_PIN, OUTPUT);
  Bluefruit.begin();
  Bluefruit.setName("XIAO-LED");
  ledService.begin();
  ledChar.setProperties(CHR_PROPS_WRITE);
  ledChar.setPermission(SECMODE_NO_ACCESS, SECMODE_OPEN);
  ledChar.setFixedLen(1);
  ledChar.setWriteCallback(writeCallback);
  ledChar.begin();

  Bluefruit.Advertising.addFlags(BLE_GAP_ADV_FLAGS_LE_ONLY_GENERAL_DISC_MODE);
  Bluefruit.Advertising.addTxPower();
  Bluefruit.Advertising.addService(ledService);
  Bluefruit.ScanResponse.addName();
  Bluefruit.Advertising.restartOnDisconnect(true);
  Bluefruit.Advertising.start(0);
}

void loop() {}