import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart'; // GERÇEK BLUETOOTH EKLENDİ
import 'package:moto_diag_app/core/theme/app_colors.dart';
import 'package:moto_diag_app/l10n/app_localizations.dart';

class DeviceScanScreen extends StatefulWidget {
  const DeviceScanScreen({super.key});

  @override
  State<DeviceScanScreen> createState() => _DeviceScanScreenState();
}

class _DeviceScanScreenState extends State<DeviceScanScreen> {
  bool _isLoading = true;

  // Sahte mock cihazı sildik, yerine gerçek cihazları tutacak bir liste oluşturduk
  List<BluetoothDevice> _devicesList = [];

  @override
  void initState() {
    super.initState();
    _getBondedDevices();
  }

  // GERÇEK BLUETOOTH CİHAZLARINI GETİREN FONKSİYON
  Future<void> _getBondedDevices() async {
    try {
      // Telefonun Bluetooth hafızasında eşleşmiş olan tüm cihazları getirir
      List<BluetoothDevice> bondedDevices =
      await FlutterBluetoothSerial.instance.getBondedDevices();

      if (mounted) {
        setState(() {
          _devicesList = bondedDevices;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Bluetooth cihazları alınırken hata: $e");
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Eşleşmiş Cihazlar'), // Mock yazısını kaldırdık
      ),
      body: _isLoading
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Cihazlar taranıyor...',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      )
          : _devicesList.isEmpty
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Text(
            'Hiç eşleşmiş cihaz bulunamadı.\n\nLütfen telefonunuzun Bluetooth ayarlarından OBD-II (ELM327) cihazı ile eşleşin ve tekrar deneyin.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: AppColors.danger,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _devicesList.length,
        itemBuilder: (context, index) {
          final device = _devicesList[index];

          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: Icon(
                device.isConnected
                    ? Icons.bluetooth_connected
                    : Icons.bluetooth,
                color: device.isConnected
                    ? AppColors.success
                    : AppColors.secondary,
                size: 36,
              ),
              title: Text(
                device.name ?? 'Bilinmeyen Cihaz',
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(
                device.address,
                style: theme.textTheme.bodySmall,
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                color: AppColors.primary,
                size: 18,
              ),
              onTap: () {
                // Tıklanan gerçek cihazın MAC adresini geri döndür ve bağlan!
                Navigator.pop(context, device.address);
              },
            ),
          );
        },
      ),
    );
  }
}