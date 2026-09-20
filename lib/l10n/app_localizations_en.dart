// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Ridebase Moto-Diag';

  @override
  String get connecting => 'Connecting...';

  @override
  String get waitingForHardwareConnection =>
      'Waiting for hardware connection...';

  @override
  String get selectAndConnectDevice => 'Select and Connect Device';

  @override
  String get selectAndConnectDeviceMock =>
      'Select and Connect Device (Mock Mode)';

  @override
  String get performanceTest => 'Performance Test (0-100 km/h)';

  @override
  String get selectDeviceMockMode => 'Select Device (Home Mock Mode)';

  @override
  String get searchingSimulatedObdDevice =>
      'Searching for a simulated OBD device...';

  @override
  String get compatibleDevicesFound => 'Compatible Devices Found';

  @override
  String get mockObdDeviceName => 'OBDLink ELM327 (Simulation)';

  @override
  String get singleTapSimulatedConnection => 'Tap Once to Simulate Connection';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get diagnostics => 'Diagnostics';

  @override
  String get liveData => 'Live Data';

  @override
  String get graph => 'Graph';

  @override
  String get garage => 'Garage';

  @override
  String get liveDataStream => 'Live Data Stream';

  @override
  String get engineRpm => 'Engine RPM';

  @override
  String get vehicleSpeed => 'Vehicle Speed';

  @override
  String get temperature => 'Temperature';

  @override
  String get throttlePosition => 'Throttle Position (TPS)';

  @override
  String get batteryVoltage => 'Battery Voltage';

  @override
  String get engineLoad => 'Engine Load';

  @override
  String get intakeAirTemperature => 'Intake Air Temperature';

  @override
  String get manifoldPressure => 'Manifold Pressure';

  @override
  String get ignitionTiming => 'Ignition Timing';

  @override
  String get readChassis => 'Read VIN';

  @override
  String get readFaultCodes => 'Read Faults';

  @override
  String get clearFaultCodes => 'Clear Faults';

  @override
  String get exportDataAsJson => 'Export Data as JSON';

  @override
  String get noDataToExport => 'There is no data to export yet!';

  @override
  String get preparingJsonFile => 'Preparing the JSON file...';

  @override
  String jsonExportSuccessful(String filePath) {
    return 'Export successful!\n$filePath';
  }

  @override
  String get readingVin => 'Reading the VIN...';

  @override
  String get vinNumber => 'VIN';

  @override
  String get readingFaultCodes => 'Reading fault codes...';

  @override
  String get noFaultCodesFound => 'No fault codes were found in the vehicle.';

  @override
  String foundFaultCodes(String codes) {
    return 'Found codes:\n$codes';
  }

  @override
  String get faultScan => 'Fault Scan';

  @override
  String get clearingFaultCodes => 'Clearing fault codes...';

  @override
  String get faultCodeClearing => 'Clear Fault Codes';

  @override
  String get faultCodesCleared => 'Fault codes were cleared successfully!';

  @override
  String get operationFailedOrUnsupported =>
      'The operation failed or is not supported.';

  @override
  String get ok => 'OK';

  @override
  String get connectToViewLiveData =>
      'Connect to the device to view live data.';

  @override
  String get waitingForVehicleData => 'Waiting for data from the vehicle...';

  @override
  String get diagnosticTitle => 'Diagnostics (DTC)';

  @override
  String get noConnection => 'No Connection';

  @override
  String get connectFromDashboardForDiagnostics =>
      'Please connect to the device from the Dashboard before running a diagnostic scan.';

  @override
  String get electronicControlUnit => 'Electronic Control Unit (ECU)';

  @override
  String get scanningSystem => 'Scanning the system, please wait...';

  @override
  String get scanCompleted => 'Scan completed.';

  @override
  String get startScanToViewFaultRecords =>
      'Start a scan to view fault records.';

  @override
  String get scanning => 'Scanning...';

  @override
  String get scanSystem => 'Scan System';

  @override
  String get noScanPerformedYet => 'No scan has been performed yet.';

  @override
  String get systemCleanNoFaults => 'System Clean! No Faults Found.';

  @override
  String get multipleCylinderMisfire => 'Multiple Cylinder Misfire';

  @override
  String get multipleCylinderMisfireDescription =>
      'Random misfires were detected in the engine. Check the spark plugs or ignition coils.';

  @override
  String get intakeAirTemperatureSensorFault => 'Intake Air Temperature Sensor';

  @override
  String get intakeAirTemperatureSensorFaultDescription =>
      'A high input signal was detected in the IAT sensor circuit.';

  @override
  String get injectorCircuitFault => 'Injector Circuit Fault';

  @override
  String get injectorCircuitFaultDescription =>
      'An open or short circuit was detected in the cylinder injector circuit.';

  @override
  String get unknownFaultCode => 'Unknown Fault Code';

  @override
  String get unknownFaultCodeDescription =>
      'Undefined fault code. Refer to the service manual.';

  @override
  String get scanFailed => 'Scan failed. Check the ECU connection.';

  @override
  String get faultCodesClearedSuccessfully =>
      'Fault codes were successfully cleared from the ECU memory!';

  @override
  String get faultCodesCouldNotBeCleared =>
      'The codes could not be cleared. Try again with the engine off and the ignition switched on.';

  @override
  String get download => 'Download';

  @override
  String get share => 'Share';

  @override
  String get clearErrorCodes => 'Clear Fault Codes';

  @override
  String get connectedVehicle => 'Connected Vehicle';

  @override
  String get retrievedFromObdSystem => 'Retrieved from the OBD System';

  @override
  String get reportDownloaded =>
      'Report downloaded! You can open it from notifications.';

  @override
  String get systemOnline => 'System Online';

  @override
  String get hardwareInformation => 'Hardware Information';

  @override
  String get vinLabel => 'VIN';

  @override
  String get ecuVersion => 'ECU Version';

  @override
  String get connectionType => 'Connection Type';

  @override
  String get obdTwoStandard => 'OBD-II Standard';

  @override
  String get bluetoothSpp => 'Bluetooth SPP';

  @override
  String get applicationSettings => 'Application Settings';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get darkModeDescription => 'Use the application with the dark theme.';

  @override
  String get voiceAssistant => 'Voice Assistant';

  @override
  String get voiceAssistantDescription => 'Enable audible vehicle warnings.';

  @override
  String get languageSetting => 'Language';

  @override
  String get querying => 'Querying...';

  @override
  String get vinCouldNotBeRead => 'Could not be read (No connection)';

  @override
  String get performanceTestTitle => '0-100 km/h Performance Test';

  @override
  String get vehicleStoppedTestCancelled =>
      'The vehicle stopped. The test was cancelled.';

  @override
  String get performanceTestReadyMessage =>
      'READY WHILE THE VEHICLE IS STOPPED (SPEED: 0)\nThe timer will start when you begin moving.';

  @override
  String get performanceTestRunningMessage =>
      'TEST IN PROGRESS!\nKeep accelerating!';

  @override
  String get performanceTestFinishedMessage =>
      'TEST COMPLETED!\nThe result has been recorded.';

  @override
  String get currentSpeedTitle => 'CURRENT SPEED';

  @override
  String get kilometersPerHour => 'km/h';

  @override
  String get zeroToHundredTime => '0-100 TIME';

  @override
  String get topSpeedTitle => 'TOP SPEED';

  @override
  String get resetTest => 'Reset';

  @override
  String secondsValue(String value) {
    return '$value sec';
  }

  @override
  String get telemetryCharts => 'Telemetry Charts';

  @override
  String get connectFromDashboardForTelemetry =>
      'Please connect to the device from the Dashboard to view live telemetry charts.';

  @override
  String get collectingChartData => 'Collecting chart data...';

  @override
  String get engineRpmChartTitle => 'Engine RPM';

  @override
  String get vehicleSpeedChartTitle => 'Vehicle Speed (km/h)';

  @override
  String rpmValue(int value) {
    return '$value RPM';
  }

  @override
  String speedValue(int value) {
    return '$value km/h';
  }

  @override
  String temperatureValue(num value) {
    return '$value °C';
  }

  @override
  String voltageValue(num value) {
    return '$value V';
  }

  @override
  String percentageValue(num value) {
    return '$value%';
  }

  @override
  String pressureValue(num value) {
    return '$value kPa';
  }

  @override
  String degreeValue(num value) {
    return '$value°';
  }

  @override
  String get analyzeWithAiAssistant => 'Analyze with AI Assistant';

  @override
  String get aiDiagnosisTitle => 'Predictive Maintenance & AI Diagnosis';

  @override
  String get aiDiagnosisDescription =>
      'Raw OBD2 data is processed with thermodynamic models and converted to synthetic features for anomaly detection with TFLite.';

  @override
  String get aiStartAnalysis => 'Start Predictive Analysis';

  @override
  String get aiAnalyzing => 'AI Model Running...';

  @override
  String get aiDerivedMetrics => 'Derived Synthetic Metrics';

  @override
  String get aiSyntheticMaf => 'Synthetic MAF';

  @override
  String get aiInstantFuel => 'Instant Fuel';

  @override
  String get aiCo2Emission => 'CO2 Emission';

  @override
  String get aiEffortRatio => 'Effort Ratio';

  @override
  String get aiFaultNormal => 'Normal';

  @override
  String get aiFaultAlternator => 'Alternator Fault';

  @override
  String get aiFaultVacuumLeak => 'Vacuum Leak';

  @override
  String get aiFaultIdleMisfire => 'Idle Misfire';

  @override
  String get aiFaultUnknown => 'Unknown Fault';
}
