import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Ridebase Moto-Diag'**
  String get appName;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get connecting;

  /// No description provided for @waitingForHardwareConnection.
  ///
  /// In en, this message translates to:
  /// **'Waiting for hardware connection...'**
  String get waitingForHardwareConnection;

  /// No description provided for @selectAndConnectDevice.
  ///
  /// In en, this message translates to:
  /// **'Select and Connect Device'**
  String get selectAndConnectDevice;

  /// No description provided for @selectAndConnectDeviceMock.
  ///
  /// In en, this message translates to:
  /// **'Select and Connect Device (Mock Mode)'**
  String get selectAndConnectDeviceMock;

  /// No description provided for @performanceTest.
  ///
  /// In en, this message translates to:
  /// **'Performance Test (0-100 km/h)'**
  String get performanceTest;

  /// No description provided for @selectDeviceMockMode.
  ///
  /// In en, this message translates to:
  /// **'Select Device (Home Mock Mode)'**
  String get selectDeviceMockMode;

  /// No description provided for @searchingSimulatedObdDevice.
  ///
  /// In en, this message translates to:
  /// **'Searching for a simulated OBD device...'**
  String get searchingSimulatedObdDevice;

  /// No description provided for @compatibleDevicesFound.
  ///
  /// In en, this message translates to:
  /// **'Compatible Devices Found'**
  String get compatibleDevicesFound;

  /// No description provided for @mockObdDeviceName.
  ///
  /// In en, this message translates to:
  /// **'OBDLink ELM327 (Simulation)'**
  String get mockObdDeviceName;

  /// No description provided for @singleTapSimulatedConnection.
  ///
  /// In en, this message translates to:
  /// **'Tap Once to Simulate Connection'**
  String get singleTapSimulatedConnection;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @diagnostics.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get diagnostics;

  /// No description provided for @liveData.
  ///
  /// In en, this message translates to:
  /// **'Live Data'**
  String get liveData;

  /// No description provided for @graph.
  ///
  /// In en, this message translates to:
  /// **'Graph'**
  String get graph;

  /// No description provided for @garage.
  ///
  /// In en, this message translates to:
  /// **'Garage'**
  String get garage;

  /// No description provided for @liveDataStream.
  ///
  /// In en, this message translates to:
  /// **'Live Data Stream'**
  String get liveDataStream;

  /// No description provided for @engineRpm.
  ///
  /// In en, this message translates to:
  /// **'Engine RPM'**
  String get engineRpm;

  /// No description provided for @vehicleSpeed.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Speed'**
  String get vehicleSpeed;

  /// No description provided for @temperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get temperature;

  /// No description provided for @throttlePosition.
  ///
  /// In en, this message translates to:
  /// **'Throttle Position (TPS)'**
  String get throttlePosition;

  /// No description provided for @batteryVoltage.
  ///
  /// In en, this message translates to:
  /// **'Battery Voltage'**
  String get batteryVoltage;

  /// No description provided for @engineLoad.
  ///
  /// In en, this message translates to:
  /// **'Engine Load'**
  String get engineLoad;

  /// No description provided for @intakeAirTemperature.
  ///
  /// In en, this message translates to:
  /// **'Intake Air Temperature'**
  String get intakeAirTemperature;

  /// No description provided for @manifoldPressure.
  ///
  /// In en, this message translates to:
  /// **'Manifold Pressure'**
  String get manifoldPressure;

  /// No description provided for @ignitionTiming.
  ///
  /// In en, this message translates to:
  /// **'Ignition Timing'**
  String get ignitionTiming;

  /// No description provided for @readChassis.
  ///
  /// In en, this message translates to:
  /// **'Read VIN'**
  String get readChassis;

  /// No description provided for @readFaultCodes.
  ///
  /// In en, this message translates to:
  /// **'Read Faults'**
  String get readFaultCodes;

  /// No description provided for @clearFaultCodes.
  ///
  /// In en, this message translates to:
  /// **'Clear Faults'**
  String get clearFaultCodes;

  /// No description provided for @exportDataAsJson.
  ///
  /// In en, this message translates to:
  /// **'Export Data as JSON'**
  String get exportDataAsJson;

  /// No description provided for @noDataToExport.
  ///
  /// In en, this message translates to:
  /// **'There is no data to export yet!'**
  String get noDataToExport;

  /// No description provided for @preparingJsonFile.
  ///
  /// In en, this message translates to:
  /// **'Preparing the JSON file...'**
  String get preparingJsonFile;

  /// Shown when JSON data is exported successfully
  ///
  /// In en, this message translates to:
  /// **'Export successful!\n{filePath}'**
  String jsonExportSuccessful(String filePath);

  /// No description provided for @readingVin.
  ///
  /// In en, this message translates to:
  /// **'Reading the VIN...'**
  String get readingVin;

  /// No description provided for @vinNumber.
  ///
  /// In en, this message translates to:
  /// **'VIN'**
  String get vinNumber;

  /// No description provided for @readingFaultCodes.
  ///
  /// In en, this message translates to:
  /// **'Reading fault codes...'**
  String get readingFaultCodes;

  /// No description provided for @noFaultCodesFound.
  ///
  /// In en, this message translates to:
  /// **'No fault codes were found in the vehicle.'**
  String get noFaultCodesFound;

  /// Displays fault codes returned by the vehicle
  ///
  /// In en, this message translates to:
  /// **'Found codes:\n{codes}'**
  String foundFaultCodes(String codes);

  /// No description provided for @faultScan.
  ///
  /// In en, this message translates to:
  /// **'Fault Scan'**
  String get faultScan;

  /// No description provided for @clearingFaultCodes.
  ///
  /// In en, this message translates to:
  /// **'Clearing fault codes...'**
  String get clearingFaultCodes;

  /// No description provided for @faultCodeClearing.
  ///
  /// In en, this message translates to:
  /// **'Clear Fault Codes'**
  String get faultCodeClearing;

  /// No description provided for @faultCodesCleared.
  ///
  /// In en, this message translates to:
  /// **'Fault codes were cleared successfully!'**
  String get faultCodesCleared;

  /// No description provided for @operationFailedOrUnsupported.
  ///
  /// In en, this message translates to:
  /// **'The operation failed or is not supported.'**
  String get operationFailedOrUnsupported;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @connectToViewLiveData.
  ///
  /// In en, this message translates to:
  /// **'Connect to the device to view live data.'**
  String get connectToViewLiveData;

  /// No description provided for @waitingForVehicleData.
  ///
  /// In en, this message translates to:
  /// **'Waiting for data from the vehicle...'**
  String get waitingForVehicleData;

  /// No description provided for @diagnosticTitle.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics (DTC)'**
  String get diagnosticTitle;

  /// No description provided for @noConnection.
  ///
  /// In en, this message translates to:
  /// **'No Connection'**
  String get noConnection;

  /// No description provided for @connectFromDashboardForDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Please connect to the device from the Dashboard before running a diagnostic scan.'**
  String get connectFromDashboardForDiagnostics;

  /// No description provided for @electronicControlUnit.
  ///
  /// In en, this message translates to:
  /// **'Electronic Control Unit (ECU)'**
  String get electronicControlUnit;

  /// No description provided for @scanningSystem.
  ///
  /// In en, this message translates to:
  /// **'Scanning the system, please wait...'**
  String get scanningSystem;

  /// No description provided for @scanCompleted.
  ///
  /// In en, this message translates to:
  /// **'Scan completed.'**
  String get scanCompleted;

  /// No description provided for @startScanToViewFaultRecords.
  ///
  /// In en, this message translates to:
  /// **'Start a scan to view fault records.'**
  String get startScanToViewFaultRecords;

  /// No description provided for @scanning.
  ///
  /// In en, this message translates to:
  /// **'Scanning...'**
  String get scanning;

  /// No description provided for @scanSystem.
  ///
  /// In en, this message translates to:
  /// **'Scan System'**
  String get scanSystem;

  /// No description provided for @noScanPerformedYet.
  ///
  /// In en, this message translates to:
  /// **'No scan has been performed yet.'**
  String get noScanPerformedYet;

  /// No description provided for @systemCleanNoFaults.
  ///
  /// In en, this message translates to:
  /// **'System Clean! No Faults Found.'**
  String get systemCleanNoFaults;

  /// No description provided for @multipleCylinderMisfire.
  ///
  /// In en, this message translates to:
  /// **'Multiple Cylinder Misfire'**
  String get multipleCylinderMisfire;

  /// No description provided for @multipleCylinderMisfireDescription.
  ///
  /// In en, this message translates to:
  /// **'Random misfires were detected in the engine. Check the spark plugs or ignition coils.'**
  String get multipleCylinderMisfireDescription;

  /// No description provided for @intakeAirTemperatureSensorFault.
  ///
  /// In en, this message translates to:
  /// **'Intake Air Temperature Sensor'**
  String get intakeAirTemperatureSensorFault;

  /// No description provided for @intakeAirTemperatureSensorFaultDescription.
  ///
  /// In en, this message translates to:
  /// **'A high input signal was detected in the IAT sensor circuit.'**
  String get intakeAirTemperatureSensorFaultDescription;

  /// No description provided for @injectorCircuitFault.
  ///
  /// In en, this message translates to:
  /// **'Injector Circuit Fault'**
  String get injectorCircuitFault;

  /// No description provided for @injectorCircuitFaultDescription.
  ///
  /// In en, this message translates to:
  /// **'An open or short circuit was detected in the cylinder injector circuit.'**
  String get injectorCircuitFaultDescription;

  /// No description provided for @unknownFaultCode.
  ///
  /// In en, this message translates to:
  /// **'Unknown Fault Code'**
  String get unknownFaultCode;

  /// No description provided for @unknownFaultCodeDescription.
  ///
  /// In en, this message translates to:
  /// **'Undefined fault code. Refer to the service manual.'**
  String get unknownFaultCodeDescription;

  /// No description provided for @scanFailed.
  ///
  /// In en, this message translates to:
  /// **'Scan failed. Check the ECU connection.'**
  String get scanFailed;

  /// No description provided for @faultCodesClearedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Fault codes were successfully cleared from the ECU memory!'**
  String get faultCodesClearedSuccessfully;

  /// No description provided for @faultCodesCouldNotBeCleared.
  ///
  /// In en, this message translates to:
  /// **'The codes could not be cleared. Try again with the engine off and the ignition switched on.'**
  String get faultCodesCouldNotBeCleared;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @clearErrorCodes.
  ///
  /// In en, this message translates to:
  /// **'Clear Fault Codes'**
  String get clearErrorCodes;

  /// No description provided for @connectedVehicle.
  ///
  /// In en, this message translates to:
  /// **'Connected Vehicle'**
  String get connectedVehicle;

  /// No description provided for @retrievedFromObdSystem.
  ///
  /// In en, this message translates to:
  /// **'Retrieved from the OBD System'**
  String get retrievedFromObdSystem;

  /// No description provided for @reportDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Report downloaded! You can open it from notifications.'**
  String get reportDownloaded;

  /// No description provided for @systemOnline.
  ///
  /// In en, this message translates to:
  /// **'System Online'**
  String get systemOnline;

  /// No description provided for @hardwareInformation.
  ///
  /// In en, this message translates to:
  /// **'Hardware Information'**
  String get hardwareInformation;

  /// No description provided for @vinLabel.
  ///
  /// In en, this message translates to:
  /// **'VIN'**
  String get vinLabel;

  /// No description provided for @ecuVersion.
  ///
  /// In en, this message translates to:
  /// **'ECU Version'**
  String get ecuVersion;

  /// No description provided for @connectionType.
  ///
  /// In en, this message translates to:
  /// **'Connection Type'**
  String get connectionType;

  /// No description provided for @obdTwoStandard.
  ///
  /// In en, this message translates to:
  /// **'OBD-II Standard'**
  String get obdTwoStandard;

  /// No description provided for @bluetoothSpp.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth SPP'**
  String get bluetoothSpp;

  /// No description provided for @applicationSettings.
  ///
  /// In en, this message translates to:
  /// **'Application Settings'**
  String get applicationSettings;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @darkModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Use the application with the dark theme.'**
  String get darkModeDescription;

  /// No description provided for @voiceAssistant.
  ///
  /// In en, this message translates to:
  /// **'Voice Assistant'**
  String get voiceAssistant;

  /// No description provided for @voiceAssistantDescription.
  ///
  /// In en, this message translates to:
  /// **'Enable audible vehicle warnings.'**
  String get voiceAssistantDescription;

  /// No description provided for @languageSetting.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSetting;

  /// No description provided for @querying.
  ///
  /// In en, this message translates to:
  /// **'Querying...'**
  String get querying;

  /// No description provided for @vinCouldNotBeRead.
  ///
  /// In en, this message translates to:
  /// **'Could not be read (No connection)'**
  String get vinCouldNotBeRead;

  /// No description provided for @performanceTestTitle.
  ///
  /// In en, this message translates to:
  /// **'0-100 km/h Performance Test'**
  String get performanceTestTitle;

  /// No description provided for @vehicleStoppedTestCancelled.
  ///
  /// In en, this message translates to:
  /// **'The vehicle stopped. The test was cancelled.'**
  String get vehicleStoppedTestCancelled;

  /// No description provided for @performanceTestReadyMessage.
  ///
  /// In en, this message translates to:
  /// **'READY WHILE THE VEHICLE IS STOPPED (SPEED: 0)\nThe timer will start when you begin moving.'**
  String get performanceTestReadyMessage;

  /// No description provided for @performanceTestRunningMessage.
  ///
  /// In en, this message translates to:
  /// **'TEST IN PROGRESS!\nKeep accelerating!'**
  String get performanceTestRunningMessage;

  /// No description provided for @performanceTestFinishedMessage.
  ///
  /// In en, this message translates to:
  /// **'TEST COMPLETED!\nThe result has been recorded.'**
  String get performanceTestFinishedMessage;

  /// No description provided for @currentSpeedTitle.
  ///
  /// In en, this message translates to:
  /// **'CURRENT SPEED'**
  String get currentSpeedTitle;

  /// No description provided for @kilometersPerHour.
  ///
  /// In en, this message translates to:
  /// **'km/h'**
  String get kilometersPerHour;

  /// No description provided for @zeroToHundredTime.
  ///
  /// In en, this message translates to:
  /// **'0-100 TIME'**
  String get zeroToHundredTime;

  /// No description provided for @topSpeedTitle.
  ///
  /// In en, this message translates to:
  /// **'TOP SPEED'**
  String get topSpeedTitle;

  /// No description provided for @resetTest.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetTest;

  /// Displays elapsed time in seconds
  ///
  /// In en, this message translates to:
  /// **'{value} sec'**
  String secondsValue(String value);

  /// No description provided for @telemetryCharts.
  ///
  /// In en, this message translates to:
  /// **'Telemetry Charts'**
  String get telemetryCharts;

  /// No description provided for @connectFromDashboardForTelemetry.
  ///
  /// In en, this message translates to:
  /// **'Please connect to the device from the Dashboard to view live telemetry charts.'**
  String get connectFromDashboardForTelemetry;

  /// No description provided for @collectingChartData.
  ///
  /// In en, this message translates to:
  /// **'Collecting chart data...'**
  String get collectingChartData;

  /// No description provided for @engineRpmChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Engine RPM'**
  String get engineRpmChartTitle;

  /// No description provided for @vehicleSpeedChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Speed (km/h)'**
  String get vehicleSpeedChartTitle;

  /// Engine RPM value
  ///
  /// In en, this message translates to:
  /// **'{value} RPM'**
  String rpmValue(int value);

  /// Vehicle speed value
  ///
  /// In en, this message translates to:
  /// **'{value} km/h'**
  String speedValue(int value);

  /// Temperature value
  ///
  /// In en, this message translates to:
  /// **'{value} °C'**
  String temperatureValue(num value);

  /// Voltage value
  ///
  /// In en, this message translates to:
  /// **'{value} V'**
  String voltageValue(num value);

  /// Percentage value
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String percentageValue(num value);

  /// Pressure value
  ///
  /// In en, this message translates to:
  /// **'{value} kPa'**
  String pressureValue(num value);

  /// Angle value in degrees
  ///
  /// In en, this message translates to:
  /// **'{value}°'**
  String degreeValue(num value);

  /// No description provided for @analyzeWithAiAssistant.
  ///
  /// In en, this message translates to:
  /// **'Analyze with AI Assistant'**
  String get analyzeWithAiAssistant;

  /// No description provided for @aiDiagnosisTitle.
  ///
  /// In en, this message translates to:
  /// **'Predictive Maintenance & AI Diagnosis'**
  String get aiDiagnosisTitle;

  /// No description provided for @aiDiagnosisDescription.
  ///
  /// In en, this message translates to:
  /// **'Raw OBD2 data is processed with thermodynamic models and converted to synthetic features for anomaly detection with TFLite.'**
  String get aiDiagnosisDescription;

  /// No description provided for @aiStartAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Start Predictive Analysis'**
  String get aiStartAnalysis;

  /// No description provided for @aiAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'AI Model Running...'**
  String get aiAnalyzing;

  /// No description provided for @aiDerivedMetrics.
  ///
  /// In en, this message translates to:
  /// **'Derived Synthetic Metrics'**
  String get aiDerivedMetrics;

  /// No description provided for @aiSyntheticMaf.
  ///
  /// In en, this message translates to:
  /// **'Synthetic MAF'**
  String get aiSyntheticMaf;

  /// No description provided for @aiInstantFuel.
  ///
  /// In en, this message translates to:
  /// **'Instant Fuel'**
  String get aiInstantFuel;

  /// No description provided for @aiCo2Emission.
  ///
  /// In en, this message translates to:
  /// **'CO2 Emission'**
  String get aiCo2Emission;

  /// No description provided for @aiEffortRatio.
  ///
  /// In en, this message translates to:
  /// **'Effort Ratio'**
  String get aiEffortRatio;

  /// No description provided for @aiFaultNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get aiFaultNormal;

  /// No description provided for @aiFaultAlternator.
  ///
  /// In en, this message translates to:
  /// **'Alternator Fault'**
  String get aiFaultAlternator;

  /// No description provided for @aiFaultVacuumLeak.
  ///
  /// In en, this message translates to:
  /// **'Vacuum Leak'**
  String get aiFaultVacuumLeak;

  /// No description provided for @aiFaultIdleMisfire.
  ///
  /// In en, this message translates to:
  /// **'Idle Misfire'**
  String get aiFaultIdleMisfire;

  /// No description provided for @aiFaultUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown Fault'**
  String get aiFaultUnknown;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
