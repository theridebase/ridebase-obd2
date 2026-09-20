import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moto_diag_app/core/theme/app_colors.dart';
import 'package:moto_diag_app/l10n/app_localizations.dart';
import 'package:moto_diag_app/presentation/cubit/obd_data_cubit.dart';
import 'package:moto_diag_app/presentation/cubit/obd_data_state.dart';

enum TestState {
  ready,
  running,
  finished,
}

class PerformanceTestScreen extends StatefulWidget {
  const PerformanceTestScreen({super.key});

  @override
  State<PerformanceTestScreen> createState() => _PerformanceTestScreenState();
}

class _PerformanceTestScreenState extends State<PerformanceTestScreen> {
  TestState _testState = TestState.ready;

  final Stopwatch _stopwatch = Stopwatch();
  late Timer _timer;

  double _topSpeed = 0.0;

  String _displayTime = '00.00';
  String _finalResult = '00.00';

  @override
  void initState() {
    super.initState();

    _timer = Timer.periodic(
      const Duration(milliseconds: 30),
      (timer) {
        if (_stopwatch.isRunning && mounted) {
          setState(() {
            _displayTime =
                (_stopwatch.elapsedMilliseconds / 1000).toStringAsFixed(2);
          });
        }
      },
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  void _resetTest() {
    setState(() {
      _stopwatch.stop();
      _stopwatch.reset();
      _testState = TestState.ready;
      _displayTime = '00.00';
      _finalResult = '00.00';
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.performanceTestTitle),
      ),
      body: BlocConsumer<ObdDataCubit, ObdDataState>(
        listener: (context, state) {
          if (state is! ObdDataReceived) {
            return;
          }

          final double currentSpeed = state.entity.speed;

          if (currentSpeed > _topSpeed) {
            setState(() {
              _topSpeed = currentSpeed;
            });
          }

          if (_testState == TestState.ready) {
            if (currentSpeed > 0 && currentSpeed < 100) {
              _stopwatch.start();
              setState(() {
                _testState = TestState.running;
              });
            }
          } else if (_testState == TestState.running) {
            if (currentSpeed >= 100) {
              _stopwatch.stop();
              setState(() {
                _finalResult =
                    (_stopwatch.elapsedMilliseconds / 1000).toStringAsFixed(2);
                _testState = TestState.finished;
              });
            } else if (currentSpeed == 0) {
              _resetTest();

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.vehicleStoppedTestCancelled),
                  backgroundColor: AppColors.warning,
                ),
              );
            }
          }
        },
        builder: (context, state) {
          double speed = 0.0;

          if (state is ObdDataReceived) {
            speed = state.entity.speed;
          }

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.soft(_statusColor),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _statusColor,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        _statusIcon,
                        size: 40,
                        color: _statusColor,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _getStatusMessage(l10n),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Text(
                      l10n.currentSpeedTitle,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      speed.toInt().toString(),
                      style: theme.textTheme.displayLarge?.copyWith(
                        fontSize: 100,
                        height: 1,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      l10n.kilometersPerHour,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                Card(
                  color: AppColors.background,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 30),
                    child: Column(
                      children: [
                        Text(
                          l10n.zeroToHundredTime,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: AppColors.textSecondary,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          l10n.secondsValue(
                            _testState == TestState.finished
                                ? _finalResult
                                : _displayTime,
                          ),
                          style: theme.textTheme.displayMedium?.copyWith(
                            color: _testState == TestState.finished
                                ? AppColors.success
                                : AppColors.primary,
                            fontFamily: 'monospace',
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.soft(AppColors.neutral),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            Text(
                              l10n.topSpeedTitle,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              l10n.speedValue(_topSpeed.toInt()),
                              style: theme.textTheme.titleLarge,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed:
                            _testState == TestState.ready ? null : _resetTest,
                        icon: const Icon(Icons.refresh),
                        label: Text(l10n.resetTest),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 22),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Color get _statusColor {
    return switch (_testState) {
      TestState.ready => AppColors.secondary,
      TestState.running => AppColors.warning,
      TestState.finished => AppColors.success,
    };
  }

  IconData get _statusIcon {
    return switch (_testState) {
      TestState.ready => Icons.check_circle_outline,
      TestState.running => Icons.timer,
      TestState.finished => Icons.emoji_events,
    };
  }

  String _getStatusMessage(AppLocalizations l10n) {
    return switch (_testState) {
      TestState.ready => l10n.performanceTestReadyMessage,
      TestState.running => l10n.performanceTestRunningMessage,
      TestState.finished => l10n.performanceTestFinishedMessage,
    };
  }
}
