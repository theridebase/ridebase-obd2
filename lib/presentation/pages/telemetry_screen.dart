import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import 'package:moto_diag_app/core/theme/app_colors.dart';
import 'package:moto_diag_app/l10n/app_localizations.dart';
import 'package:moto_diag_app/presentation/cubit/obd_data_cubit.dart';
import 'package:moto_diag_app/presentation/cubit/obd_data_state.dart';
import 'package:moto_diag_app/presentation/cubit/connection_cubit.dart'
    as cubit;
import 'package:moto_diag_app/presentation/cubit/connection_state.dart'
    as app_state;

class TelemetryScreen extends StatefulWidget {
  const TelemetryScreen({super.key});

  @override
  State<TelemetryScreen> createState() => _TelemetryScreenState();
}

class ChartData {
  ChartData(this.time, this.value);

  final DateTime time;
  final double value;
}

class _TelemetryScreenState extends State<TelemetryScreen> {
  final List<ChartData> _rpmData = [];
  final List<ChartData> _speedData = [];
  final int _maxDataPoints = 50;

  // BlocConsumer yerine doğrudan cubit stream'ine subscribe oluyoruz.
  // BlocConsumer'ın "mount anındaki mevcut state listener'a gelmiyor" sorununu bypass eder.
  StreamSubscription<ObdDataState>? _obdSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _startListening();
    });
  }

  void _startListening() {
    if (!mounted) return;
    final obdCubit = context.read<ObdDataCubit>();

    // Mevcut state varsa anında seed et
    final currentState = obdCubit.state;
    if (currentState is ObdDataReceived) {
      _addPoint(currentState);
    }

    // Sonraki tüm state değişikliklerini doğrudan dinle
    _obdSubscription?.cancel();
    _obdSubscription = obdCubit.stream.listen((state) {
      if (state is ObdDataReceived && mounted) {
        setState(() => _addPoint(state));
      }
    });
  }

  void _addPoint(ObdDataReceived state) {
    final now = DateTime.now();
    _rpmData.add(ChartData(now, state.entity.rpm));
    _speedData.add(ChartData(now, state.entity.speed));
    if (_rpmData.length > _maxDataPoints) {
      _rpmData.removeAt(0);
      _speedData.removeAt(0);
    }
  }

  @override
  void dispose() {
    _obdSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.telemetryCharts),
      ),
      body: BlocConsumer<cubit.ConnectionCubit, app_state.ConnectionState>(
        // Bağlantı kurulduğunda stream subscription'ı yeniden başlat
        listener: (context, connectionState) {
          if (connectionState is app_state.ConnectionConnected) {
            setState(() {
              _rpmData.clear();
              _speedData.clear();
            });
            _startListening();
          } else {
            _obdSubscription?.cancel();
            _obdSubscription = null;
          }
        },
        builder: (context, connectionState) {
          // --- Bağlantı yok ---
          if (connectionState is! app_state.ConnectionConnected) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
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
                    const SizedBox(height: 8),
                    Text(
                      l10n.connectFromDashboardForTelemetry,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // --- Bağlı ama veri henüz gelmedi ---
          if (_rpmData.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    l10n.collectingChartData,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }

          // --- Grafik ---
          return Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: SfCartesianChart(
                        title: ChartTitle(
                          text: l10n.engineRpmChartTitle,
                          textStyle: theme.textTheme.titleMedium,
                        ),
                        primaryXAxis: const DateTimeAxis(
                          isVisible: false,
                        ),
                        primaryYAxis: const NumericAxis(
                          minimum: 0,
                          maximum: 7000,
                        ),
                        series: <LineSeries<ChartData, DateTime>>[
                          LineSeries<ChartData, DateTime>(
                            dataSource: List.from(_rpmData),
                            xValueMapper: (ChartData data, _) => data.time,
                            yValueMapper: (ChartData data, _) => data.value,
                            color: AppColors.danger,
                            width: 3,
                            animationDuration: 0,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: SfCartesianChart(
                        title: ChartTitle(
                          text: l10n.vehicleSpeedChartTitle,
                          textStyle: theme.textTheme.titleMedium,
                        ),
                        primaryXAxis: const DateTimeAxis(
                          isVisible: false,
                        ),
                        primaryYAxis: const NumericAxis(
                          minimum: 0,
                          maximum: 140,
                        ),
                        series: <LineSeries<ChartData, DateTime>>[
                          LineSeries<ChartData, DateTime>(
                            dataSource: List.from(_speedData),
                            xValueMapper: (ChartData data, _) => data.time,
                            yValueMapper: (ChartData data, _) => data.value,
                            color: AppColors.secondary,
                            width: 3,
                            animationDuration: 0,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
