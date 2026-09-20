import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';

// main.dart'ı import ediyoruz ki isMockModeNotifier'a erişebilelim
// (Kendi proje klasör yapına göre import yolunu düzenleyebilirsin)
import 'package:moto_diag_app/main.dart';

import 'package:moto_diag_app/core/theme/app_colors.dart';
import 'package:moto_diag_app/l10n/app_localizations.dart';
import 'package:moto_diag_app/presentation/cubit/obd_data_state.dart';
import 'package:moto_diag_app/presentation/cubit/connection_cubit.dart'
as cubit;
import 'package:moto_diag_app/presentation/cubit/connection_state.dart'
as app_state;
import 'package:moto_diag_app/presentation/cubit/obd_data_cubit.dart';
import 'package:moto_diag_app/presentation/pages/device_scan_screen.dart';
import 'package:moto_diag_app/presentation/pages/performance_test_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appName),
      ),
      body: BlocBuilder<cubit.ConnectionCubit, app_state.ConnectionState>(
        builder: (context, connectionState) {
          if (connectionState is! app_state.ConnectionConnected) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.bluetooth_searching,
                      size: 90,
                      color: connectionState is app_state.ConnectionConnecting
                          ? AppColors.warning
                          : AppColors.secondary,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      connectionState is app_state.ConnectionConnecting
                          ? l10n.connecting
                          : l10n.waitingForHardwareConnection,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 30),

                    // --- 1. PRATİK ÇÖZÜM: TEK TIKLA MOCK (SİMÜLASYON) BAĞLANTISI ---
                    ElevatedButton.icon(
                      icon: const Icon(Icons.play_circle_fill, color: AppColors.textPrimary),
                      label: const Text("Simülasyon Modu ile Başlat (Test)", style: TextStyle(color: AppColors.textPrimary)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.violet,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      onPressed: () async {
                        // 1. Sistemi anında Sahte (Mock) veriye geçir!
                        isMockModeNotifier.value = true;

                        // 2. Yeni Cubit'in ağaca yerleşmesi için çok kısa bir süre (100ms) bekliyoruz
                        await Future.delayed(const Duration(milliseconds: 100));

                        // 3. Sahte bir MAC adresiyle Cubit üzerinden direkt simülasyonu tetikle
                        if (context.mounted) {
                          context.read<cubit.ConnectionCubit>().connectToDevice("MOCK-DEVICE-MAC-007");
                        }
                      },
                    ),

                    const SizedBox(height: 15),
                    const Text("--- VEYA ---", style: TextStyle(color: AppColors.textSecondary)),
                    const SizedBox(height: 15),

                    // --- 2. GERÇEK BLUETOOTH BAĞLANTI BUTONU (İzinler ve Tarama) ---
                    ElevatedButton.icon(
                      icon: const Icon(Icons.bluetooth_searching),
                      label: Text(l10n.selectAndConnectDevice),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      onPressed: () async {
                        // 1. Sistemi anında Gerçek Bluetooth moduna geçir!
                        isMockModeNotifier.value = false;

                        // Bluetooth anteni açık mı kontrol et
                        bool? isEnabled = await FlutterBluetoothSerial.instance.isEnabled;

                        // Kapalıysa kullanıcıdan açmasını iste
                        if (isEnabled == false || isEnabled == null) {
                          bool? enableResult = await FlutterBluetoothSerial.instance.requestEnable();

                          if (enableResult != true) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Bağlantı için Bluetooth'un açık olması gereklidir!"),
                                  backgroundColor: AppColors.danger,
                                ),
                              );
                            }
                            return;
                          }
                        }

                        // Cihaz arama ekranına geç
                        if (context.mounted) {
                          final selectedMac = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const DeviceScanScreen(),
                            ),
                          );

                          // Eşleşilen MAC adresine bağlan
                          if (selectedMac is String && selectedMac.isNotEmpty) {
                            debugPrint('UI DEBUG: Seçilen cihaza bağlanılıyor... MAC: $selectedMac');
                            if (context.mounted) {
                              context.read<cubit.ConnectionCubit>().connectToDevice(selectedMac);
                            }
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          }

          return BlocBuilder<ObdDataCubit, ObdDataState>(
            builder: (context, obdState) {
              double currentRpm = 0.0;
              double currentSpeed = 0.0;
              double currentTemp = 0.0;
              double currentTps = 0.0;
              double currentVoltage = 0.0;

              if (obdState is ObdDataReceived) {
                currentRpm = obdState.entity.rpm;
                currentSpeed = obdState.entity.speed;
                currentTemp = obdState.entity.engineTemp;
                currentTps = obdState.entity.throttlePosition;
                currentVoltage = obdState.entity.voltage;
              }

              return Column(
                children: [
                  Expanded(
                    flex: 5,
                    child: Center(
                      child: SfRadialGauge(
                        axes: <RadialAxis>[
                          RadialAxis(
                            minimum: 0,
                            maximum: 8000,
                            ranges: <GaugeRange>[
                              GaugeRange(
                                startValue: 0,
                                endValue: 5000,
                                color: AppColors.success,
                              ),
                              GaugeRange(
                                startValue: 5000,
                                endValue: 7000,
                                color: AppColors.warning,
                              ),
                              GaugeRange(
                                startValue: 7000,
                                endValue: 8000,
                                color: AppColors.danger,
                              ),
                            ],
                            pointers: <GaugePointer>[
                              NeedlePointer(value: currentRpm),
                            ],
                            annotations: <GaugeAnnotation>[
                              GaugeAnnotation(
                                widget: Text(
                                  l10n.rpmValue(currentRpm.toInt()),
                                  style: theme.textTheme.headlineMedium,
                                ),
                                angle: 90,
                                positionFactor: 0.5,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                    ),
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                            const PerformanceTestScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.flag),
                      label: Text('🏁 ${l10n.performanceTest}'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 45),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 5,
                      ),
                      child: Card(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.speed,
                              size: 50,
                              color: AppColors.secondary,
                            ),
                            const SizedBox(width: 20),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.vehicleSpeed.toUpperCase(),
                                  style: theme.textTheme.labelSmall,
                                ),
                                Text(
                                  l10n.speedValue(currentSpeed.toInt()),
                                  style: theme.textTheme.displayMedium?.copyWith(
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildInfoCard(
                            context,
                            icon: Icons.thermostat,
                            color: AppColors.danger,
                            title: l10n.temperature.toUpperCase(),
                            value: l10n.temperatureValue(
                              currentTemp.toInt(),
                            ),
                          ),
                          _buildInfoCard(
                            context,
                            icon: Icons.gamepad_outlined,
                            color: AppColors.warning,
                            title: l10n.throttlePosition.toUpperCase(),
                            value: l10n.percentageValue(
                              currentTps.toInt(),
                            ),
                          ),
                          _buildInfoCard(
                            context,
                            icon: Icons.battery_charging_full,
                            color: AppColors.success,
                            title: l10n.batteryVoltage.toUpperCase(),
                            value: l10n.voltageValue(
                              double.parse(
                                currentVoltage.toStringAsFixed(2),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildInfoCard(
      BuildContext context, {
        required IconData icon,
        required Color color,
        required String title,
        required String value,
      }) {
    final theme = Theme.of(context);

    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 26,
                color: color,
              ),
              const SizedBox(height: 5),
              Text(
                title,
                style: theme.textTheme.labelSmall,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}