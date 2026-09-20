import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Localization
import 'package:moto_diag_app/l10n/app_localizations.dart';

// Repositories
import 'package:moto_diag_app/domain/repositories/obd_repository.dart';
import 'package:moto_diag_app/data/repositories/mock_obd_repository.dart';
import 'package:moto_diag_app/data/repositories/bluetooth_obd_repository.dart';

// Helpers
import 'package:moto_diag_app/core/utils/notification_helper.dart';
import 'package:moto_diag_app/core/utils/voice_assistant.dart';
import 'package:moto_diag_app/core/theme/app_colors.dart';
import 'package:moto_diag_app/core/theme/app_theme.dart';

// Cubits
import 'package:moto_diag_app/presentation/cubit/connection_cubit.dart';
import 'package:moto_diag_app/presentation/cubit/obd_data_cubit.dart';
import 'package:moto_diag_app/presentation/cubit/obd_data_state.dart';
import 'package:moto_diag_app/presentation/cubit/localization_cubit.dart';

// Pages
import 'package:moto_diag_app/presentation/pages/dashboard_screen.dart';
import 'package:moto_diag_app/presentation/pages/diagnostic_screen.dart';
import 'package:moto_diag_app/presentation/pages/live_data_screen.dart';
import 'package:moto_diag_app/presentation/pages/telemetry_screen.dart';
import 'package:moto_diag_app/presentation/pages/garage_screen.dart';


// 1. GLOBAL TETİKLEYİCİ: Uygulamanın beyni (Default olarak false = Gerçek Bluetooth)
final ValueNotifier<bool> isMockModeNotifier = ValueNotifier<bool>(false);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await NotificationHelper.init();
  await VoiceAssistant.init();

  // Önceden burada Repository tanımlıyorduk, artık dinamik olduğu için sildik.
  runApp(const RidebaseMotoDiagApp());
}

class RidebaseMotoDiagApp extends StatelessWidget {
  const RidebaseMotoDiagApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 2. TETİKLEYİCİYİ DİNLEYEN SARMALAYICI
    return ValueListenableBuilder<bool>(
      valueListenable: isMockModeNotifier,
      builder: (context, isMock, child) {

        // 3. BUTONA GÖRE AKTİF REPOSITORY'İ OLUŞTUR
        // isMock true ise sahte veri, false ise gerçek bluetooth bağlantısı çalışır
        final ObdRepository activeRepository =
        isMock ? MockObdRepository() : BluetoothObdRepository();

        return RepositoryProvider<ObdRepository>.value(
          value: activeRepository,
          child: MultiBlocProvider(
            // SİHİRLİ KOD: isMock değiştiğinde (örneğin butona basıldığında),
            // Flutter eski Cubit'leri yok eder ve yeni seçilen Repository ile baştan oluşturur.
            key: ValueKey(isMock),
            providers: [
              BlocProvider<ConnectionCubit>(
                create: (_) => ConnectionCubit(activeRepository),
              ),
              BlocProvider<ObdDataCubit>(
                create: (_) => ObdDataCubit(activeRepository),
              ),
              BlocProvider<LocalizationCubit>(
                create: (_) => LocalizationCubit(),
              ),
            ],
            child: BlocBuilder<LocalizationCubit, String>(
              builder: (context, languageCode) {
                return MaterialApp(
                  debugShowCheckedModeBanner: false,
                  title: 'Moto Diag',
                  locale: Locale(languageCode),
                  supportedLocales: AppLocalizations.supportedLocales,
                  localizationsDelegates:
                  AppLocalizations.localizationsDelegates,
                  theme: AppTheme.theme,
                  home: const MainScreen(),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    DashboardScreen(),
    const DiagnosticScreen(),
    const LiveDataScreen(),
    const TelemetryScreen(),
    const GarageScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return BlocListener<ObdDataCubit, ObdDataState>(
      listener: (context, state) {
        if (state is ObdDataReceived) {
          VoiceAssistant.analyzeAndWarn(
            state.entity.engineTemp,
            state.entity.speed,
          );
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _pages,
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: AppColors.border),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black54,
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            items: [
              BottomNavigationBarItem(
                icon: const Icon(
                  Icons.speed,
                  size: 24,
                ),
                label: l10n.dashboard,
              ),
              BottomNavigationBarItem(
                icon: const Icon(
                  Icons.build_circle_outlined,
                  size: 24,
                ),
                label: l10n.diagnostics,
              ),
              BottomNavigationBarItem(
                icon: const Icon(
                  Icons.list_alt,
                  size: 24,
                ),
                label: l10n.liveData,
              ),
              BottomNavigationBarItem(
                icon: const Icon(
                  Icons.show_chart,
                  size: 24,
                ),
                label: l10n.graph,
              ),
              BottomNavigationBarItem(
                icon: const Icon(
                  Icons.two_wheeler,
                  size: 24,
                ),
                label: l10n.garage,
              ),
            ],
          ),
        ),
      ),
    );
  }
}