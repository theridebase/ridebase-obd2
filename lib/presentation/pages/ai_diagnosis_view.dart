import 'package:flutter/material.dart';
import 'package:moto_diag_app/core/theme/app_colors.dart';
import 'package:moto_diag_app/core/services/ai_diagnosis_service.dart';
import 'package:moto_diag_app/l10n/app_localizations.dart';

class AiDiagnosisView extends StatefulWidget {
  final double currentRpm;
  final double currentVoltage;
  final double currentEngineLoad;
  final double currentThrottle;
  final double currentMap;
  final double currentIat;

  const AiDiagnosisView({
    super.key,
    required this.currentRpm,
    required this.currentVoltage,
    required this.currentEngineLoad,
    required this.currentThrottle,
    required this.currentMap,
    required this.currentIat,
  });

  @override
  State<AiDiagnosisView> createState() => _AiDiagnosisViewState();
}

class _AiDiagnosisViewState extends State<AiDiagnosisView> {
  final AiDiagnosisService _aiService = AiDiagnosisService();

  bool _isAnalyzing = false;
  bool _hasResult = false;
  String _predictionResult = "";
  double _syntheticMaf = 0.0;
  double _effortRatio = 0.0;
  double _fuelRateLph = 0.0;
  double _co2KgPerHour = 0.0;

  @override
  void initState() {
    super.initState();
    _aiService.initialize();
  }

  @override
  void dispose() {
    _aiService.dispose();
    super.dispose();
  }

  // --- TERMODİNAMİK FORMÜLLER ---
  double _calculateMaf(double mapKpa, double rpm, double iatC) {
    if (rpm <= 0 || mapKpa <= 0) return 0.01;
    double tempK = iatC + 273.15;
    const double rGas = 287.05;
    const double engineVol = 1.6;
    const double volEfficiency = 0.85;

    double maf = (mapKpa * 1000 * (engineVol / 1000) * (rpm / 120) * volEfficiency) / (rGas * tempK);
    return maf * 1000;
  }

  double _calculateFuelRate(double mafGps) {
    if (mafGps <= 0) return 0.0;
    const double afr = 14.7;
    double mFuelGps = mafGps / afr;
    double fuelLps = mFuelGps / 745;
    return fuelLps * 3600;
  }

  double _calculateCO2(double mafGps) {
    if (mafGps <= 0) return 0.0;
    const double afr = 14.7;
    double mFuelGps = mafGps / afr;
    double co2Gps = mFuelGps * 3.16;
    return (co2Gps * 3600) / 1000;
  }

  double _calculateEffort(double load, double throttle) {
    if (throttle <= 0) return 0.0;
    return load / throttle;
  }

  Future<void> _startAiAnalysis() async {
    setState(() {
      _isAnalyzing = true;
      _hasResult = false;
    });

    _syntheticMaf = _calculateMaf(widget.currentMap, widget.currentRpm, widget.currentIat);
    _fuelRateLph = _calculateFuelRate(_syntheticMaf);
    _co2KgPerHour = _calculateCO2(_syntheticMaf);
    _effortRatio = _calculateEffort(widget.currentEngineLoad, widget.currentThrottle);

    await Future.delayed(const Duration(seconds: 2));

    final result = await _aiService.predictFault(
      rpm: widget.currentRpm,
      voltage: widget.currentVoltage,
      engineLoad: widget.currentEngineLoad,
      throttlePosition: widget.currentThrottle,
      manifoldPressure: widget.currentMap,
      syntheticMaf: _syntheticMaf,
      effortRatio: _effortRatio,
    );

    if (!mounted) return;

    setState(() {
      _predictionResult = result;
      _isAnalyzing = false;
      _hasResult = true;
    });
  }

  Color _getResultColor(String result) {
    if (result == "Normal") return AppColors.success;
    if (result == "Alternator_Arızası") return AppColors.violet;
    if (result == "Vakum_Kacagi") return AppColors.warning;
    if (result == "Rolanti_Tekleme") return AppColors.danger;
    return AppColors.neutral;
  }

  IconData _getResultIcon(String result) {
    if (result == "Normal") return Icons.check_circle_outline;
    if (result == "Alternator_Arızası") return Icons.electrical_services;
    if (result == "Vakum_Kacagi") return Icons.air;
    if (result == "Rolanti_Tekleme") return Icons.warning_amber_rounded;
    return Icons.help_outline;
  }

  String _getResultLabel(String result, AppLocalizations l10n) {
    if (result == "Normal") return l10n.aiFaultNormal;
    if (result == "Alternator_Arızası") return l10n.aiFaultAlternator;
    if (result == "Vakum_Kacagi") return l10n.aiFaultVacuumLeak;
    if (result == "Rolanti_Tekleme") return l10n.aiFaultIdleMisfire;
    return l10n.aiFaultUnknown;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.aiDiagnosisTitle),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- INFO CARD ---
            Card(
              elevation: 4,
              color: AppColors.content1,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Icon(Icons.psychology, size: 50, color: AppColors.violet),
                    const SizedBox(height: 10),
                    Text(
                      "Edge AI & Feature Engineering",
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      l10n.aiDiagnosisDescription,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // --- ANALYZE BUTTON ---
            ElevatedButton.icon(
              onPressed: _isAnalyzing ? null : _startAiAnalysis,
              icon: _isAnalyzing
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: AppColors.textPrimary, strokeWidth: 2))
                  : const Icon(Icons.analytics, color: AppColors.textPrimary),
              label: Text(
                _isAnalyzing ? l10n.aiAnalyzing : l10n.aiStartAnalysis,
                style: const TextStyle(fontSize: 16, color: AppColors.textPrimary, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.violet,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 16),

            // --- RESULT CARD ---
            if (_hasResult) ...[
              Card(
                color: AppColors.content1,
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: _getResultColor(_predictionResult).withValues(alpha: 0.5), width: 1.5),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: _getResultColor(_predictionResult).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: _getResultColor(_predictionResult).withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getResultIcon(_predictionResult),
                              size: 24,
                              color: _getResultColor(_predictionResult),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              _getResultLabel(_predictionResult, l10n),
                              style: TextStyle(
                                color: _getResultColor(_predictionResult),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // --- METRICS BOX ---
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.soft(AppColors.textPrimary, 0.03),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  l10n.aiDerivedMetrics,
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.soft(AppColors.warning, 0.2),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text("Speed-Density", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.warning)),
                                ),
                              ],
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Divider(height: 1, color: AppColors.border),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildMetricItem(l10n.aiSyntheticMaf, "${_syntheticMaf.toStringAsFixed(2)} g/s", Icons.air, AppColors.secondary),
                                _buildMetricItem(l10n.aiInstantFuel, "${_fuelRateLph.toStringAsFixed(2)} L/s", Icons.local_gas_station, AppColors.success),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildMetricItem(l10n.aiCo2Emission, "${_co2KgPerHour.toStringAsFixed(2)} kg/h", Icons.cloud, AppColors.warning),
                                _buildMetricItem(l10n.aiEffortRatio, _effortRatio.toStringAsFixed(2), Icons.speed, AppColors.violet),
                              ],
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildMetricItem(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08), // Karanlık zemine uygun hafif dolgu
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 6),
            Text(title, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          ],
        ),
      ),
    );
  }
}