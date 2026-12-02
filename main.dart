import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(useMaterial3: true),
    home: const LedPage(),
  );
}

class LedPage extends StatefulWidget {
  const LedPage({super.key});
  @override
  State<LedPage> createState() => _LedPageState();
}

class _LedPageState extends State<LedPage> {
  static final serviceUuid = Guid('19B10000-E8F2-537E-4F6C-D104768A1214');
  static final charUuid = Guid('19B10001-E8F2-537E-4F6C-D104768A1214');

  BluetoothDevice? device;
  BluetoothCharacteristic? ledChar;
  bool isOn = false;
  String status = 'Not connected';

  Future<void> connect() async {
    setState(() => status = 'Scanning...');
    try {
      await [
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
        Permission.locationWhenInUse,
      ].request();

      await FlutterBluePlus.startScan(
        withNames: ['XIAO-LED'],
        timeout: const Duration(seconds: 10),
      );
      final results = await FlutterBluePlus.scanResults
          .firstWhere((r) => r.isNotEmpty)
          .timeout(const Duration(seconds: 10));
      await FlutterBluePlus.stopScan();

      device = results.first.device;
      setState(() => status = 'Connecting...');
      await device!.connect(license: License.free);
      final services = await device!.discoverServices();
      for (final s in services) {
        if (s.uuid == serviceUuid) {
          for (final c in s.characteristics) {
            if (c.uuid == charUuid) ledChar = c;
          }
        }
      }
      setState(() =>
      status = ledChar != null ? 'Connected' : 'LED service not found');
    } catch (e) {
      setState(() => status = 'Failed: $e');
    }
  }

  Future<void> toggle() async {
    if (ledChar == null) return;
    final next = !isOn;
    await ledChar!.write([next ? 1 : 0]);
    setState(() => isOn = next);
  }

  @override
  Widget build(BuildContext context) {
    final connected = ledChar != null;
    return Scaffold(
      appBar: AppBar(title: const Text('XIAO LED Control')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: toggle,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isOn ? Colors.amber : Colors.grey.shade800,
                  boxShadow: isOn
                      ? [BoxShadow(color: Colors.amber.withOpacity(0.6), blurRadius: 40, spreadRadius: 8)]
                      : [],
                ),
                child: Icon(Icons.power_settings_new,
                    size: 70, color: isOn ? Colors.black : Colors.white54),
              ),
            ),
            const SizedBox(height: 32),
            Text(status),
            const SizedBox(height: 16),
            if (!connected)
              FilledButton(onPressed: connect, child: const Text('Connect')),
          ],
        ),
      ),
    );
  }
}