# Moto-Diag 🏍️
> Bluetooth OBD-II diagnostics, live telemetry and on-device AI fault analysis for motorcycles, built with Flutter.

Moto-Diag connects to a motorcycle through an ELM327 Bluetooth OBD-II adapter and turns raw engine data into something useful. Read and clear fault codes, follow live sensor values, measure your 0–100 km/h time, and get a quick second opinion from the built-in AI model, all before the bike goes to a workshop.

---

## 📸 Screenshots

<p align="center">
  <img src="screenshots/dashboard.png" alt="Dashboard" width="250" />
  <img src="screenshots/diagnostics.png" alt="DTC Diagnostics" width="250" />
  <img src="screenshots/live_data.png" alt="Live Data Stream" width="250" />
</p>

<p align="center">
  <img src="screenshots/telemetry.png" alt="Telemetry Charts" width="250" />
  <img src="screenshots/ai_analysis.png" alt="Predictive Maintenance & AI Analysis" width="250" />
  <img src="screenshots/garage.png" alt="Garage & Settings" width="250" />
</p>

---

## ✨ Key Features

* **Bluetooth OBD-II Connection**: Scan for nearby adapters and connect over Bluetooth SPP in a few seconds.
* **DTC Scanner**: Read trouble codes from the ECU with plain-language descriptions and possible causes, then clear them once the issue is fixed.
* **Live Engine Data**: RPM, speed, engine temperature, throttle position (TPS), battery voltage, engine load, intake air temperature, manifold pressure and ignition timing.
* **Telemetry Charts**: Rolling charts for RPM and speed, useful for spotting odd behavior on the move.
* **0–100 km/h Performance Test**: The timer starts by itself when the bike begins moving and stops at 100 km/h.
* **On-device AI Analysis**: A bundled TensorFlow Lite model reads seven live parameters and predicts one of four engine states offline.
* **Voice Alerts**: Spoken warnings for critical values such as engine temperature and speed.
* **PDF & JSON Export**: Turn a diagnostic session into a PDF report or share the data as JSON.
* **Garage**: Keep connected motorcycle info, VIN details, voice alerts and language preferences locally.
* **English & Turkish UI**: Language can be changed inside the app, styled with a high-contrast dark theme.

---

## 📱 Platform Support

| Platform | Status |
| :--- | :--- |
| **Android** | ✅ Supported |
| **iOS** | ❌ Not currently supported |

The current implementation relies on Bluetooth Classic (SPP) communication through the `flutter_bluetooth_serial` package, which is Android-only.

---

## 🧠 On-Device Machine Learning

Moto-Diag uses a bundled TensorFlow Lite classification model (`assets/models/obd_ai_model.tflite`) to analyze engine telemetry directly on the device via `AiDiagnosisService`.

### Input Features

1. Engine RPM
2. Battery Voltage
3. Engine Load
4. Throttle Position
5. Manifold Pressure
6. Synthetic MAF
7. Effort Ratio

### Predicted Classes

| Class | Label (`label_map.json`) | Description |
| :--- | :--- | :--- |
| `0` | `Normal` | Normal Operation |
| `1` | `Vakum_Kacagi` | Vacuum Leak |
| `2` | `Rolanti_Tekleme` | Idle Misfire |
| `3` | `Alternator_Arızası` | Alternator Fault |

All inference runs locally without requiring an internet connection.

> **Disclaimer:** Predictions are experimental and should not replace professional mechanical diagnostics.

---

## 🛠️ Technology Stack

| Category | Technology / Package |
| :--- | :--- |
| **Framework** | Flutter, Dart `^3.12.2` |
| **State Management** | `flutter_bloc` (Cubit) |
| **Bluetooth / OBD** | `flutter_bluetooth_serial`, custom PID and DTC parsers |
| **AI / ML** | `tflite_flutter`, bundled `.tflite` model |
| **Charts & Gauges** | `syncfusion_flutter_gauges`, `syncfusion_flutter_charts` |
| **Reporting & Sharing** | `pdf`, `printing`, `share_plus`, `open_filex` |
| **Local Storage** | `shared_preferences`, `path_provider` |
| **Other** | `flutter_local_notifications`, `flutter_tts`, `permission_handler`, `url_launcher` |

---

## 🚀 Getting Started

### Prerequisites

* Flutter SDK on the stable channel (Dart SDK `^3.12.2`)
* Android Studio and Android SDK for builds and testing
* A motorcycle with an OBD-II port and an ELM327 adapter that supports Bluetooth Classic (SPP)
* A physical Android device is recommended; Bluetooth serial does not work properly on emulators

### Installation

1. **Get the dependencies:**
   ```bash
   flutter pub get
   ```

2. **Generate localization files** (needed after editing the ARB files under `lib/l10n`):
   ```bash
   flutter gen-l10n
   ```

3. **Run the app:**
   ```bash
   flutter run
   ```

To rebuild the launcher icons from `assets/app_icon.png`:
```bash
dart run flutter_launcher_icons
```

### Mock Mode

You don't need an adapter to try the app. The connection screen includes a simulation mode switch that swaps `BluetoothObdRepository` for `MockObdRepository`, streaming simulated engine values so every screen works without hardware. Toggling `isMockModeNotifier` in `lib/main.dart` recreates the Cubits with the newly selected repository.

---

## 🏗️ Architecture

* **Repository Pattern**: `ObdRepository` defines the data contract; `BluetoothObdRepository` talks to real hardware and `MockObdRepository` provides simulated test data.
* **Data Flow**: Raw ELM327 responses go through the parser classes (DTC, VIN, live data), become entities, and are pushed over a `Stream` to `ObdDataCubit`, which the screens listen to.
* **State Management**: Separate Cubits handle connection state, live data and language selection.
* **AI Service**: `AiDiagnosisService` loads the TFLite model and label map from assets, runs inference on seven live values and returns the most likely condition.
* **Localization**: ARB files live in `lib/l10n` and generate the localizations via `flutter gen-l10n`.

```
lib/
├── core/
│   ├── services/       # TFLite-based AI diagnosis service
│   ├── theme/          # Colors and app theme
│   └── utils/          # PDF, notifications, voice assistant, export
├── data/
│   ├── datasources/    # Bluetooth connection handling
│   ├── parsers/        # DTC, VIN and live data parsers
│   ├── repositories/   # Real (Bluetooth) and mock repositories
│   └── services/       # DTC description service
├── domain/
│   ├── entities/       # Data models
│   └── repositories/   # Abstract OBD interface
├── l10n/               # Turkish and English translations
└── presentation/
    ├── cubit/          # Connection, data and language state
    └── pages/          # Dashboard, diagnostics, live data, charts, garage
```

---

## 📡 Permissions & Privacy

Moto-Diag only requests the Android permissions required for Bluetooth OBD-II communication (`android/app/src/main/AndroidManifest.xml`):

* **Bluetooth**: `BLUETOOTH`, `BLUETOOTH_ADMIN`, `BLUETOOTH_SCAN`, and `BLUETOOTH_CONNECT` (for Android 12+ device discovery and SPP connection).
* **Location**: `ACCESS_FINE_LOCATION` and `ACCESS_COARSE_LOCATION`, required by Android for Bluetooth device discovery on older OS versions.

Nothing is uploaded to a server. Engine telemetry, DTC scan results and saved vehicle details remain on the device.

---

## 🧪 Testing

```bash
flutter test
flutter analyze
```

Current test coverage includes:

* **DTC Parser (`test/data/parsers/dtc_parser_test.dart`)**: Mode 03 stored fault codes, multi-ECU & ISO-TP multi-frame assembly, DTC byte decoding (`P`/`C`/`B`/`U`), ELM327 echo handling, and Mode 04 clear verification.
* **VIN Parser (`test/data/parsers/vin_parser_test.dart`)**: Standard OBD-II Mode `0902`, UDS `22F190`, padding cleanup and 17-character validation.
* **Live Data Parser (`test/data/parsers/live_data_parser_test.dart`)**: RPM, speed, coolant temperature, throttle position, engine load, MAP, timing advance, intake air temperature, battery voltage, state persistence and reset behavior.
* **Widget Smoke Test (`test/widget_test.dart`)**: Verifies `RidebaseMotoDiagApp` initializes and renders cleanly.

---

## 📦 Building & Release

```bash
flutter build apk --release
flutter build appbundle --release
```

Store listing texts, screenshot guide and the release checklist are under `store-assets/`. Release signing uses `android/key.properties`; keep that file and the keystore out of version control.

---

## 👨‍💻 Developer

Developed by [Hasan Can Kula](https://github.com/hasancan2004) during his software development internship at [Ridebase](https://theridebase.com/en).

---

## 📄 License

Proprietary software. All rights reserved.
