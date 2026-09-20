import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:moto_diag_app/core/theme/app_colors.dart';
import 'package:moto_diag_app/core/utils/notification_helper.dart';
import 'package:moto_diag_app/core/utils/pdf_report_helper.dart';
import 'package:moto_diag_app/data/services/dtc_description_service.dart';
import 'package:moto_diag_app/domain/entities/dtc_clear_result.dart';
import 'package:moto_diag_app/domain/entities/dtc_scan_exception.dart';
import 'package:moto_diag_app/l10n/app_localizations.dart';
import 'package:moto_diag_app/presentation/cubit/connection_cubit.dart'
as cubit;
import 'package:moto_diag_app/presentation/cubit/connection_state.dart'
as app_state;
import 'package:moto_diag_app/presentation/cubit/obd_data_cubit.dart';
import 'package:moto_diag_app/presentation/cubit/obd_data_state.dart';

import 'ai_diagnosis_view.dart';

class DiagnosticScreen extends StatefulWidget {
  const DiagnosticScreen({super.key});

  @override
  State<DiagnosticScreen> createState() => _DiagnosticScreenState();
}

class _DiagnosticScreenState extends State<DiagnosticScreen> {
  final DtcDescriptionService _dtcDescriptionService =
  DtcDescriptionService();

  bool _isScanning = false;
  bool _hasScanned = false;
  bool _scanFailed = false;
  bool _isClearing = false;

  DtcScanFailureType? _scanFailureType;
  String? _scanFailureMessage;

  List<Map<String, String>> _dtcCodes = [];

  // ==============================================================
  // DTC TARAMA
  // ==============================================================

  Future<void> _startScan() async {
    final l10n = AppLocalizations.of(context);

    setState(() {
      _isScanning = true;
      _hasScanned = false;
      _scanFailed = false;
      _scanFailureType = null;
      _scanFailureMessage = null;
      _dtcCodes = [];
    });

    try {
      final List<String> rawCodes =
      await context.read<ObdDataCubit>().readDtcCodes();

      final List<Map<String, String>> mappedCodes =
      await _dtcDescriptionService.mapCodes(
        rawCodes,
        l10n,
      );

      if (!mounted) return;

      setState(() {
        _isScanning = false;
        _hasScanned = true;
        _scanFailed = false;
        _scanFailureType = null;
        _scanFailureMessage = null;
        _dtcCodes = mappedCodes;
      });
    } on DtcScanException catch (e) {
      debugPrint(
        'DTC TARAMA TANIMLI HATA: ${e.type} - ${e.message}',
      );

      if (!mounted) return;

      setState(() {
        _isScanning = false;
        _hasScanned = true;
        _scanFailed = true;
        _scanFailureType = e.type;
        _scanFailureMessage = e.message;
        _dtcCodes = [];
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor:
          e.type == DtcScanFailureType.mode03Unsupported
              ? AppColors.warning
              : AppColors.danger,
        ),
      );
    } catch (e) {
      debugPrint(
        'DTC TARAMA HATASI: $e',
      );

      if (!mounted) return;

      setState(() {
        _isScanning = false;
        _hasScanned = true;
        _scanFailed = true;
        _scanFailureType = DtcScanFailureType.unknown;
        _scanFailureMessage = l10n.scanFailed;
        _dtcCodes = [];
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.scanFailed),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  // ==============================================================
  // DTC TEMİZLEME + OTOMATİK DOĞRULAMA
  // ==============================================================

  Future<void> _clearCodes() async {
    if (_isClearing) return;

    final l10n = AppLocalizations.of(context);

    final bool? confirmClear = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: AppColors.warning,
                size: 28,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Kritik Uyarı',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: const Text(
            'Arıza kodlarını silebilmek için MOTORUN ÇALIŞMIYOR '
                'olması gerekir.\n\n'
                'Lütfen motoru durdurun ancak kontağı AÇIK (ON) '
                'konumda bırakın.\n\n'
                'Temizleme işleminden sonra sistem otomatik olarak '
                'yeniden taranacaktır.\n\n'
                'Devam etmek istiyor musunuz?',
            style: TextStyle(
              fontSize: 16,
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text(
                'İptal Et',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 16,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text(
                'Anladım, Sil',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmClear != true || !mounted) return;

    setState(() {
      _isClearing = true;
    });

    BuildContext? loadingDialogContext;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        loadingDialogContext = dialogContext;

        return const PopScope(
          canPop: false,
          child: Center(
            child: CircularProgressIndicator(),
          ),
        );
      },
    );

    try {
      final DtcClearResult result =
      await context.read<ObdDataCubit>().clearAndVerifyDtcCodes();

      if (!mounted) return;

      if (loadingDialogContext != null &&
          Navigator.of(loadingDialogContext!).canPop()) {
        Navigator.of(loadingDialogContext!).pop();
      }

      switch (result.status) {
        case DtcClearStatus.verifiedCleared:
          setState(() {
            _dtcCodes = [];
            _hasScanned = true;
            _scanFailed = false;
            _scanFailureType = null;
            _scanFailureMessage = null;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                l10n.faultCodesClearedSuccessfully,
              ),
              backgroundColor: AppColors.success,
            ),
          );
          break;

        case DtcClearStatus.codesRemain:
          final List<Map<String, String>> mappedCodes =
          await _dtcDescriptionService.mapCodes(
            result.remainingCodes,
            l10n,
          );

          if (!mounted) return;

          setState(() {
            _dtcCodes = mappedCodes;
            _hasScanned = true;
            _scanFailed = false;
            _scanFailureType = null;
            _scanFailureMessage = null;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Temizleme komutu ECU tarafından kabul edildi ancak '
                    'bazı arıza kodları yeniden taramada hâlâ mevcut.',
              ),
              backgroundColor: AppColors.warning,
            ),
          );
          break;

        case DtcClearStatus.clearFailed:
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                l10n.operationFailedOrUnsupported,
              ),
              backgroundColor: AppColors.danger,
            ),
          );
          break;

        case DtcClearStatus.verifyFailed:
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Temizleme komutu kabul edildi ancak son durum '
                    'ECU üzerinden doğrulanamadı. Lütfen tekrar tarayın.',
              ),
              backgroundColor: AppColors.warning,
            ),
          );
          break;
      }
    } catch (e) {
      debugPrint(
        'DTC TEMİZLEME HATASI: $e',
      );

      if (!mounted) return;

      if (loadingDialogContext != null &&
          Navigator.of(loadingDialogContext!).canPop()) {
        Navigator.of(loadingDialogContext!).pop();
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.operationFailedOrUnsupported,
          ),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isClearing = false;
        });
      }
    }
  }

  Color _severityColor(String? colorKey) {
    return colorKey == 'red'
        ? AppColors.danger
        : AppColors.warning;
  }

  String _getScanStatusText(AppLocalizations l10n) {
    if (_isScanning) {
      return l10n.scanningSystem;
    }

    if (_scanFailed) {
      if (_scanFailureType ==
          DtcScanFailureType.mode03Unsupported) {
        return 'Standart OBD-II DTC servisi desteklenmiyor.';
      }

      return _scanFailureMessage ?? l10n.scanFailed;
    }

    if (_hasScanned) {
      return l10n.scanCompleted;
    }

    return l10n.startScanToViewFaultRecords;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.diagnosticTitle,
        ),
      ),
      body: BlocBuilder<cubit.ConnectionCubit, app_state.ConnectionState>(
        builder: (context, connectionState) {
          if (connectionState is! app_state.ConnectionConnected) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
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
                      l10n.connectFromDashboardForDiagnostics,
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

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.troubleshoot,
                          size: 60,
                          color: AppColors.secondary,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          l10n.electronicControlUnit,
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          _getScanStatusText(l10n),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: _scanFailed
                                ? (_scanFailureType ==
                                DtcScanFailureType
                                    .mode03Unsupported
                                ? AppColors.warning
                                : AppColors.danger)
                                : AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: (_isScanning || _isClearing)
                              ? null
                              : _startScan,
                          icon: _isScanning
                              ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: AppColors.textPrimary,
                              strokeWidth: 2,
                            ),
                          )
                              : const Icon(Icons.search),
                          label: Text(
                            _isScanning
                                ? l10n.scanning
                                : l10n.scanSystem,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Expanded(
                  child: _buildScanResult(
                    context,
                    l10n,
                    theme,
                  ),
                ),

                if (_hasScanned && !_scanFailed)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                  final path =
                                  await PdfReportHelper.saveReportLocally(
                                    vehicleModel: l10n.connectedVehicle,
                                    vin: l10n.retrievedFromObdSystem,
                                    dtcCodes: _dtcCodes,
                                  );

                                  await NotificationHelper
                                      .showDownloadNotification(path);

                                  if (!context.mounted) return;

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        l10n.reportDownloaded,
                                      ),
                                      backgroundColor: AppColors.success,
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.download),
                                label: Text(l10n.download),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.secondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  PdfReportHelper.shareReport(
                                    vehicleModel: l10n.connectedVehicle,
                                    vin: l10n.retrievedFromObdSystem,
                                    dtcCodes: _dtcCodes,
                                  );
                                },
                                icon: const Icon(Icons.share),
                                label: Text(l10n.share),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.neutral,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        BlocBuilder<ObdDataCubit, ObdDataState>(
                          builder: (context, obdState) {
                            if (obdState is! ObdDataReceived) {
                              return ElevatedButton.icon(
                                onPressed: null,
                                icon: const Icon(Icons.smart_toy),
                                label: const Text(
                                  'Canlı Veri Bekleniyor...',
                                ),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                ),
                              );
                            }

                            final data = obdState.entity;

                            return ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AiDiagnosisView(
                                      currentRpm: data.rpm,
                                      currentVoltage: data.voltage,
                                      currentEngineLoad: data.engineLoad,
                                      currentThrottle:
                                      data.throttlePosition,
                                      currentMap:
                                      data.manifoldPressure,
                                      currentIat:
                                      data.intakeAirTemp,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.smart_toy,
                                color: AppColors.textPrimary,
                              ),
                              label: Text(
                                l10n.analyzeWithAiAssistant,
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.violet,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                            );
                          },
                        ),

                        if (_dtcCodes.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          ElevatedButton.icon(
                            onPressed:
                            _isClearing ? null : _clearCodes,
                            icon: _isClearing
                                ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.textPrimary,
                              ),
                            )
                                : const Icon(Icons.delete_forever),
                            label: Text(
                              l10n.clearErrorCodes,
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.danger,
                              padding: const EdgeInsets.symmetric(
                                vertical: 15,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ==============================================================
  // TARAMA SONUCU
  // ==============================================================

  Widget _buildScanResult(
      BuildContext context,
      AppLocalizations l10n,
      ThemeData theme,
      ) {
    if (!_hasScanned) {
      return Center(
        child: Text(
          l10n.noScanPerformedYet,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    if (_scanFailed) {
      final bool unsupported =
          _scanFailureType ==
              DtcScanFailureType.mode03Unsupported;

      final String title = unsupported
          ? 'Standart DTC Taraması Desteklenmiyor'
          : 'DTC Taraması Başarısız';

      final String description = unsupported
          ? 'ECU bağlantısı mevcut ancak bu motosiklet standart '
          'OBD-II Mode 03 arıza kodu sorgusunu desteklemiyor. '
          'Üreticiye özel diagnostik erişim gerekebilir.'
          : (_scanFailureMessage ??
          l10n.operationFailedOrUnsupported);

      final Color statusColor =
      unsupported ? AppColors.warning : AppColors.danger;

      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              unsupported
                  ? Icons.info_outline
                  : Icons.error_outline,
              color: statusColor,
              size: 60,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                color: statusColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              description,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ),
      );
    }

    if (_dtcCodes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: AppColors.success,
              size: 60,
            ),
            const SizedBox(height: 10),
            Text(
              l10n.systemCleanNoFaults,
              style: theme.textTheme.titleLarge?.copyWith(
                color: AppColors.success,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _dtcCodes.length,
      itemBuilder: (context, index) {
        final Map<String, String> error = _dtcCodes[index];

        final Color severityColor =
        _severityColor(error['color']);

        final String errorCode =
            error['code'] ?? 'P0300';

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            side: BorderSide(
              color: severityColor,
              width: 1,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: ListTile(
            onTap: () async {
              final Uri url = Uri.parse(
                'https://www.troublecodes.net/pcodes/'
                    '${errorCode.toLowerCase()}/?from=Torque',
              );

              if (await canLaunchUrl(url)) {
                await launchUrl(
                  url,
                  mode: LaunchMode.externalApplication,
                );
              }
            },
            leading: Icon(
              Icons.warning_amber_rounded,
              color: severityColor,
              size: 36,
            ),
            title: Row(
              mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '$errorCode - ${error['title']}',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const Icon(
                  Icons.open_in_new,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                error['description'] ?? '',
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ),
        );
      },
    );
  }
}