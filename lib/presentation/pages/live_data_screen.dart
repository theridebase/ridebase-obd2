import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart'; // EKLENEN PAYLAŞIM KÜTÜPHANESİ

import 'package:moto_diag_app/core/theme/app_colors.dart';
import 'package:moto_diag_app/l10n/app_localizations.dart';
import 'package:moto_diag_app/presentation/cubit/obd_data_cubit.dart';
import 'package:moto_diag_app/presentation/cubit/obd_data_state.dart';
import 'package:moto_diag_app/presentation/cubit/connection_cubit.dart'
as cubit;
import 'package:moto_diag_app/presentation/cubit/connection_state.dart'
as app_state;

import '../../core/utils/json_export_helper.dart';

class LiveDataScreen extends StatelessWidget {
  const LiveDataScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text(l10n.liveDataStream),
            const SizedBox(width: 12),
            BlocBuilder<ObdDataCubit, ObdDataState>(
              builder: (context, state) {
                int currentHz = 0;

                if (state is ObdDataReceived) {
                  currentHz = state.entity.hz;
                }

                if (currentHz > 0) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.soft(AppColors.success),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.soft(AppColors.success, 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.bolt,
                          color: AppColors.success,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$currentHz Hz',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return const SizedBox();
              },
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.download_rounded,
              color: AppColors.secondary,
            ),
            tooltip: l10n.exportDataAsJson,
            onPressed: () async {
              final logs = context.read<ObdDataCubit>().sessionLogs;

              if (logs.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(l10n.noDataToExport),
                  ),
                );
                return;
              }

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.preparingJsonFile),
                ),
              );

              // JSON Export İşlemi
              final filePath = await JsonExportHelper.exportDataToJson(logs);

              if (filePath != null && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      l10n.jsonExportSuccessful(filePath),
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );

                // EKLENEN KISIM: JSON dosyasını anında WhatsApp/Mail/Drive ile paylaşma
                try {
                  await Share.shareXFiles(
                    [XFile(filePath)],
                    text: 'Ridebase Telemetri JSON Verisi',
                  );
                } catch (e) {
                  debugPrint('Paylaşım hatası: $e');
                }
              }
            },
          ),
        ],
      ),
      body: BlocBuilder<cubit.ConnectionCubit, app_state.ConnectionState>(
        builder: (context, connectionState) {
          if (connectionState is! app_state.ConnectionConnected) {
            return _buildDisconnectedState(context, l10n);
          }

          return BlocBuilder<ObdDataCubit, ObdDataState>(
            builder: (context, state) {
              if (state is ObdDataInitial) {
                return _buildLoadingState(context, l10n);
              }

              if (state is ObdDataReceived) {
                final data = state.entity;

                return Column(
                  children: [
                    Expanded(
                      child: GridView.count(
                        padding: const EdgeInsets.all(16),
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.3,
                        children: [
                          _buildDataCard(
                            context,
                            l10n.engineRpm,
                            l10n.rpmValue(data.rpm.toInt()),
                            Icons.speed,
                            AppColors.secondary,
                          ),
                          _buildDataCard(
                            context,
                            l10n.vehicleSpeed,
                            l10n.speedValue(data.speed.toInt()),
                            Icons.directions_car,
                            AppColors.success,
                          ),
                          _buildDataCard(
                            context,
                            l10n.temperature,
                            l10n.temperatureValue(data.engineTemp.toInt()),
                            Icons.thermostat,
                            AppColors.danger,
                          ),
                          _buildDataCard(
                            context,
                            l10n.throttlePosition,
                            l10n.percentageValue(
                              data.throttlePosition.toInt(),
                            ),
                            Icons.gamepad_outlined,
                            AppColors.warning,
                          ),
                          _buildDataCard(
                            context,
                            l10n.batteryVoltage,
                            l10n.voltageValue(
                              double.parse(data.voltage.toStringAsFixed(2)),
                            ),
                            Icons.battery_charging_full,
                            AppColors.secondary,
                          ),
                          _buildDataCard(
                            context,
                            l10n.engineLoad,
                            l10n.percentageValue(data.engineLoad.toInt()),
                            Icons.fitness_center,
                            AppColors.violet,
                          ),
                          _buildDataCard(
                            context,
                            l10n.intakeAirTemperature,
                            l10n.temperatureValue(data.intakeAirTemp.toInt()),
                            Icons.air,
                            AppColors.secondary,
                          ),
                          _buildDataCard(
                            context,
                            l10n.manifoldPressure,
                            l10n.pressureValue(
                              data.manifoldPressure.toInt(),
                            ),
                            Icons.compress,
                            AppColors.neutral,
                          ),
                          _buildDataCard(
                            context,
                            l10n.ignitionTiming,
                            l10n.degreeValue(data.timingAdvance.toInt()),
                            Icons.flash_on,
                            AppColors.warning,
                          ),
                        ],
                      ),
                    ),
                    _buildActionPanel(context, l10n),
                  ],
                );
              }

              return const SizedBox();
            },
          );
        },
      ),
    );
  }

  Widget _buildActionPanel(
      BuildContext context,
      AppLocalizations l10n,
      ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        color: AppColors.content1,
        border: Border(
          top: BorderSide(color: AppColors.border),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildActionButton(
            context: context,
            icon: Icons.qr_code,
            label: l10n.readChassis,
            color: AppColors.secondary,
            onTap: () => _handleVinRequest(context, l10n),
          ),
          _buildActionButton(
            context: context,
            icon: Icons.warning_amber_rounded,
            label: l10n.readFaultCodes,
            color: AppColors.warning,
            onTap: () => _handleDtcRequest(context, l10n),
          ),
          _buildActionButton(
            context: context,
            icon: Icons.delete_sweep,
            label: l10n.clearFaultCodes,
            color: AppColors.danger,
            onTap: () => _handleDtcClear(context, l10n),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            backgroundColor: AppColors.soft(color),
            radius: 24,
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleVinRequest(
      BuildContext context,
      AppLocalizations l10n,
      ) async {
    _showLoadingDialog(
      context,
      l10n.readingVin,
    );

    try {
      final String vin =
      await context
          .read<ObdDataCubit>()
          .readVin();

      if (!context.mounted) return;

      // Loading dialog'u kapat.
      Navigator.pop(context);

      final String normalizedVin =
      vin.trim().toUpperCase();

      final bool isValidVin =
      RegExp(
        r'^[A-HJ-NPR-Z0-9]{17}$',
      ).hasMatch(
        normalizedVin,
      );

      final String resultText =
      isValidVin
          ? normalizedVin
          : l10n.vinCouldNotBeRead;

      _showResultDialog(
        context,
        l10n.vinNumber,
        resultText,
        l10n,
      );
    } catch (e) {
      debugPrint(
        'VIN okuma hatası: $e',
      );

      if (!context.mounted) return;

      // Hata olsa bile loading dialog ekranda kalmasın.
      Navigator.pop(context);

      _showResultDialog(
        context,
        l10n.vinNumber,
        l10n.vinCouldNotBeRead,
        l10n,
      );
    }
  }

  Future<void> _handleDtcRequest(
      BuildContext context,
      AppLocalizations l10n,
      ) async {
    _showLoadingDialog(context, l10n.readingFaultCodes);

    final codes = await context.read<ObdDataCubit>().readDtcCodes();

    if (!context.mounted) return;

    Navigator.pop(context);

    final String resultText = codes.isEmpty
        ? l10n.noFaultCodesFound
        : l10n.foundFaultCodes(codes.join(', '));

    _showResultDialog(context, l10n.faultScan, resultText, l10n);
  }

  Future<void> _handleDtcClear(
      BuildContext context,
      AppLocalizations l10n,
      ) async {
    _showLoadingDialog(context, l10n.clearingFaultCodes);

    final success = await context.read<ObdDataCubit>().clearDtcCodes();

    if (!context.mounted) return;

    Navigator.pop(context);

    _showResultDialog(
      context,
      l10n.faultCodeClearing,
      success
          ? l10n.faultCodesCleared
          : l10n.operationFailedOrUnsupported,
      l10n,
    );
  }

  void _showLoadingDialog(BuildContext context, String message) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 20),
              Expanded(child: Text(message)),
            ],
          ),
        );
      },
    );
  }

  void _showResultDialog(
      BuildContext context,
      String title,
      String content,
      AppLocalizations l10n,
      ) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.ok),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDisconnectedState(
      BuildContext context,
      AppLocalizations l10n,
      ) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bluetooth_disabled,
            size: 80,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 16),
          Text(
            l10n.noConnection,
            style: theme.textTheme.headlineMedium,
          ),
          Text(
            l10n.connectToViewLiveData,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState(
      BuildContext context,
      AppLocalizations l10n,
      ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            l10n.waitingForVehicleData,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataCard(
      BuildContext context,
      String title,
      String value,
      IconData icon,
      Color color,
      ) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: theme.textTheme.labelSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}