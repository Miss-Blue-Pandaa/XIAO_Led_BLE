# XIAO_Led_BLE

# XIAO nRF52840 BLE LED Control

Control an LED from a Flutter app over Bluetooth Low Energy.

- `xiao-led/`: PlatformIO firmware (C++) for the XIAO nRF52840
- `led_app/`: Flutter Android app

## Wiring
D0 → 220–330 Ω resistor → LED anode, LED cathode → GND

## Usage
1. Flash the firmware (`pio run -t upload`)
2. Run the app (`flutter run`) and tap Connect
