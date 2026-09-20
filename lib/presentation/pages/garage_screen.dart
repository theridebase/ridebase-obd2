import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:moto_diag_app/core/theme/app_colors.dart';
import 'package:moto_diag_app/core/utils/voice_assistant.dart';
import 'package:moto_diag_app/presentation/cubit/obd_data_cubit.dart';
import 'package:moto_diag_app/l10n/app_localizations.dart';
import 'package:moto_diag_app/presentation/cubit/localization_cubit.dart';

class GarageScreen extends StatefulWidget {
  const GarageScreen({super.key});

  @override
  State<GarageScreen> createState() => _GarageScreenState();
}

class _GarageScreenState extends State<GarageScreen> {
  late bool _isVoiceAssistantEnabled;

  String? _vinCode;
  bool _vinReadFailed = false;

  @override
  void initState() {
    super.initState();

    _isVoiceAssistantEnabled = !VoiceAssistant.isMuted;

    _fetchVehicleInfo();
  }

  // ==============================================================
  // VIN DOĞRULAMA
  //
  // Standart VIN:
  // - Tam 17 karakter olmalı
  // - A-Z / 0-9 karakterlerinden oluşmalı
  // - I, O ve Q karakterleri kullanılmaz
  // ==============================================================

  bool _isValidVin(String? vin) {
    if (vin == null) {
      return false;
    }

    final String normalizedVin =
    vin.trim().toUpperCase();

    final RegExp vinRegex =
    RegExp(
      r'^[A-HJ-NPR-Z0-9]{17}$',
    );

    return vinRegex.hasMatch(
      normalizedVin,
    );
  }

  // ==============================================================
  // ARAÇ / VIN BİLGİSİNİ GETİR
  // ==============================================================

  Future<void> _fetchVehicleInfo() async {
    try {
      final cubit =
      context.read<ObdDataCubit>();

      // 1. ÖNCE HAFIZAYA BAK
      //
      // Cache'te sadece gerçekten geçerli bir VIN varsa
      // tekrar ECU'ya sorgu göndermiyoruz.
      if (_isValidVin(
        cubit.cachedVin,
      )) {
        if (!mounted) return;

        setState(() {
          _vinCode =
              cubit.cachedVin!
                  .trim()
                  .toUpperCase();

          _vinReadFailed = false;
        });

        return;
      }

      // 2. Hafızada geçerli VIN yoksa
      // doğrudan donanımdan okumayı dene.
      final String vin =
      await cubit.readVin();

      if (!mounted) return;

      setState(() {
        if (_isValidVin(vin)) {
          _vinCode =
              vin
                  .trim()
                  .toUpperCase();

          _vinReadFailed = false;
        } else {
          // NO DATA / ERROR / geçersiz cevap kullanıcıya
          // doğrudan VIN olarak gösterilmez.
          _vinCode = null;
          _vinReadFailed = true;
        }
      });
    } catch (e) {
      debugPrint(
        "GARAGE VIN OKUMA HATASI: $e",
      );

      if (!mounted) return;

      setState(() {
        _vinCode = null;
        _vinReadFailed = true;
      });
    }
  }

  // ==============================================================
  // VIN'I ECU'DAN YENİDEN OKU
  // ==============================================================

  Future<void> _refreshVin() async {
    final cubit =
    context.read<ObdDataCubit>();

    // YENİ:
    // Yenile butonuna basıldığında eski cache temizleniyor.
    //
    // Böylece readVin() eski VIN'i döndürmek yerine
    // ECU'ya gerçekten yeniden sorgu gönderiyor.
    cubit.clearVinCache();

    if (!mounted) return;

    setState(() {
      _vinCode = null;
      _vinReadFailed = false;
    });

    await _fetchVehicleInfo();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n =
    AppLocalizations.of(context);

    final theme =
    Theme.of(context);

    final String currentLanguage =
        context.watch<LocalizationCubit>().state;

    final String vinDisplayValue;

    // VIN okuma başarısız olduysa kullanıcıya
    // "NO DATA" yerine anlamlı bir metin göster.
    if (_vinReadFailed) {
      vinDisplayValue =
          l10n.vinCouldNotBeRead;
    }

    // Henüz VIN sorgusu tamamlanmadıysa
    // sorgulanıyor metni göster.
    else if (_vinCode == null) {
      vinDisplayValue =
          l10n.querying;
    }

    // Geçerli VIN geldiyse doğrudan göster.
    else {
      vinDisplayValue =
      _vinCode!;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.garage,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(
          16,
        ),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding:
                const EdgeInsets.symmetric(
                  vertical: 24,
                  horizontal: 16,
                ),
                child: Column(
                  children: [
                    Container(
                      padding:
                      const EdgeInsets.all(
                        16,
                      ),
                      decoration:
                      BoxDecoration(
                        color:
                        AppColors.soft(
                          AppColors.primary,
                        ),
                        shape:
                        BoxShape.circle,
                      ),
                      child:
                      const Icon(
                        Icons.two_wheeler,
                        size: 80,
                        color:
                        AppColors.primary,
                      ),
                    ),
                    const SizedBox(
                      height: 16,
                    ),
                    Text(
                      l10n.connectedVehicle,
                      style:
                      theme
                          .textTheme
                          .headlineMedium,
                    ),
                    const SizedBox(
                      height: 12,
                    ),
                    Chip(
                      label: Text(
                        l10n.systemOnline,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            Text(
              l10n.hardwareInformation,
              style:
              theme
                  .textTheme
                  .titleLarge,
            ),

            const SizedBox(
              height: 10,
            ),

            Card(
              child: Column(
                children: [
                  // YENİLENEN KISIM:
                  // Şasi satırında VIN gösteriliyor
                  // ve sağ taraftaki buton ile ECU'dan
                  // yeniden okunabiliyor.
                  _buildInfoRow(
                    icon: Icons.pin,
                    title:
                    l10n.vinLabel,
                    value:
                    vinDisplayValue,
                    trailing:
                    IconButton(
                      icon:
                      const Icon(
                        Icons.refresh,
                        color:
                        AppColors.primary,
                      ),
                      tooltip:
                      'Yenile',
                      onPressed:
                      _refreshVin,
                    ),
                  ),

                  const Divider(
                    height: 1,
                  ),

                  _buildInfoRow(
                    icon:
                    Icons.memory,
                    title:
                    l10n.ecuVersion,
                    value:
                    l10n.obdTwoStandard,
                  ),

                  const Divider(
                    height: 1,
                  ),

                  _buildInfoRow(
                    icon:
                    Icons
                        .settings_input_component,
                    title:
                    l10n.connectionType,
                    value:
                    l10n.bluetoothSpp,
                  ),
                ],
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            Text(
              l10n.applicationSettings,
              style:
              theme
                  .textTheme
                  .titleLarge,
            ),

            const SizedBox(
              height: 10,
            ),

            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text(
                      l10n.voiceAssistant,
                      style:
                      theme
                          .textTheme
                          .titleMedium,
                    ),
                    subtitle: Text(
                      l10n
                          .voiceAssistantDescription,
                      style:
                      theme
                          .textTheme
                          .bodySmall,
                    ),
                    secondary:
                    Icon(
                      _isVoiceAssistantEnabled
                          ? Icons
                          .record_voice_over
                          : Icons
                          .voice_over_off,
                      color:
                      _isVoiceAssistantEnabled
                          ? AppColors
                          .success
                          : AppColors
                          .neutral,
                    ),
                    value:
                    _isVoiceAssistantEnabled,
                    onChanged:
                        (value) {
                      setState(() {
                        _isVoiceAssistantEnabled =
                            value;

                        VoiceAssistant
                            .isMuted =
                        !value;
                      });
                    },
                  ),

                  const Divider(
                    height: 1,
                  ),

                  Padding(
                    padding:
                    const EdgeInsets
                        .symmetric(
                      horizontal:
                      16,
                      vertical:
                      8,
                    ),
                    child: Row(
                      mainAxisAlignment:
                      MainAxisAlignment
                          .spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.language,
                              color:
                              AppColors
                                  .primary,
                              size: 24,
                            ),
                            const SizedBox(
                              width: 16,
                            ),
                            Text(
                              l10n
                                  .languageSetting,
                              style:
                              theme
                                  .textTheme
                                  .titleMedium,
                            ),
                          ],
                        ),

                        Row(
                          children: [
                            Text(
                              currentLanguage ==
                                  'en'
                                  ? 'EN'
                                  : 'TR',
                              style:
                              theme
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                color:
                                AppColors
                                    .primary,
                              ),
                            ),
                            Switch(
                              value:
                              currentLanguage ==
                                  'en',
                              onChanged:
                                  (isEnglish) {
                                final String
                                newLanguage =
                                isEnglish
                                    ? 'en'
                                    : 'tr';

                                context
                                    .read<
                                    LocalizationCubit>()
                                    .changeLanguage(
                                  newLanguage,
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // YENİLENEN KISIM:
  // _buildInfoRow artık sağ taraf (trailing) butonu alabiliyor.
  Widget _buildInfoRow({
    required IconData icon,
    required String title,
    required String value,
    Widget? trailing,
  }) {
    return Padding(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color:
            AppColors
                .textSecondary,
            size: 24,
          ),

          const SizedBox(
            width: 16,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment
                  .start,
              children: [
                Text(
                  title,
                  style:
                  Theme.of(
                    context,
                  )
                      .textTheme
                      .labelSmall,
                ),

                const SizedBox(
                  height: 2,
                ),

                Text(
                  value,
                  style:
                  Theme.of(
                    context,
                  )
                      .textTheme
                      .bodyMedium
                      ?.copyWith(
                    fontWeight:
                    FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          if (trailing != null)
            trailing,
        ],
      ),
    );
  }
}