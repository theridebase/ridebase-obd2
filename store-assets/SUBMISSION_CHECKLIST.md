# ✅ Yayın Kontrol Listesi — Moto-Diag: OBD Scanner

> Bu liste her iki platform için ayrı ayrı doldurulacak. Mücahit abi tarafından yürütülecek adımlar ⚙️ ile işaretlenmiştir.

---

## 🍎 App Store (iOS) — Apple App Store Connect

### Ön Hazırlık
- [ ] Apple Developer hesabına giriş: [appstoreconnect.apple.com](https://appstoreconnect.apple.com)
- [ ] ⚙️ Xcode'da Bundle Identifier ayarla: `com.ridebase.motodiag` (veya tercih edilen ID)
- [ ] ⚙️ Xcode'da Signing & Capabilities → Team seç
- [ ] ⚙️ `flutter build ipa --release` komutuyla IPA oluştur
- [ ] ⚙️ Xcode veya Transporter ile App Store Connect'e yükle

### App Store Connect'te Uygulama Oluşturma
- [ ] ⚙️ "My Apps" → "+" → "New App"
  - Platform: iOS
  - Name: `Moto-Diag: OBD Scanner`
  - Primary Language: English (U.S.)
  - Bundle ID: (Xcode'da ayarlanan ID)
  - SKU: `com.ridebase.motodiag` (benzersiz olması yeterli)

### Metadata Girişi (store-assets/app-store/ klasöründen kopyala)
- [ ] **Name:** `store-assets/app-store/en-US/name.txt` → 22 karakter ✓
- [ ] **Subtitle:** `store-assets/app-store/en-US/subtitle.txt` → 28 karakter ✓
- [ ] **Description:** `store-assets/app-store/en-US/description.txt`
- [ ] **Promotional Text:** `store-assets/app-store/en-US/promotional_text.txt`
- [ ] **Keywords:** `store-assets/app-store/en-US/keywords.txt` → 71 karakter ✓
- [ ] **Support URL:** `https://theridebase.com/en/legal/privacy-policy`
- [ ] **Marketing URL:** `https://theridebase.com` (isteğe bağlı)

### Türkçe Lokalizasyon (App Store Connect → App Information → Localizations → "+" → Turkish)
- [ ] **Name:** `store-assets/app-store/tr/name.txt`
- [ ] **Subtitle:** `store-assets/app-store/tr/subtitle.txt`
- [ ] **Description:** `store-assets/app-store/tr/description.txt`
- [ ] **Promotional Text:** `store-assets/app-store/tr/promotional_text.txt`
- [ ] **Keywords:** `store-assets/app-store/tr/keywords.txt`

### Görseller (SCREENSHOT_GUIDE.md'ye bak)
- [ ] **App Icon:** 1024×1024 PNG (alpha yok) — `assets/app_icon.png` mevcut, boyutu kontrol et
- [ ] **iPhone 6.9" Screenshots:** En az 1, en fazla 10 adet
- [ ] **iPhone 6.5" Screenshots:** En az 1 adet

### Uygulama Bilgileri
- [ ] **Category:** Utilities (Primary), Productivity (Secondary)
- [ ] **Age Rating:** 4+ (otomatik hesaplanır, form doldur)
- [ ] **Copyright:** `© 2026 Ridebase`
- [x] **Privacy Policy URL:** `https://theridebase.com/en/legal/privacy-policy` ✅

### İçerik Hakları
- [ ] ⚙️ Does your app use third-party content? → No
- [ ] ⚙️ Does your app contain ads? → No

### Build & Submit
- [ ] Build'in App Store Connect'te göründüğünü doğrula (yükleme sonrası ~30 dk beklenir)
- [ ] Build seç → "Submit to App Review"
- [ ] Review notları ekle (opsiyonel ama tavsiye edilir): *"App requires an ELM327 Bluetooth OBD-II adapter to connect to a motorcycle ECU. For testing, a Mock Mode is available from the home screen."*

---

## 🤖 Google Play Store — Play Console

### Ön Hazırlık
- [ ] Play Console'a giriş: [play.google.com/console](https://play.google.com/console)
- [ ] `flutter build appbundle --release` komutuyla AAB oluştur
  ```
  cd c:\Users\pc\Desktop\InternProject\moto_diag_app
  flutter build appbundle --release
  ```
  Çıktı: `build/app/outputs/bundle/release/app-release.aab`

### Release Signing (Zorunlu!)
> [!WARNING]
> Release APK/AAB debug key ile imzalı. Play Store için özel bir keystore gereklidir.

- [ ] ⚙️ Keystore oluştur (bir kez yapılır, sakla!):
  ```bash
  keytool -genkey -v -keystore moto-diag-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias motodiag
  ```
- [ ] ⚙️ `android/key.properties` dosyası oluştur (repo'ya commit etme!):
  ```properties
  storePassword=<keystore_sifresi>
  keyPassword=<key_sifresi>
  keyAlias=motodiag
  storeFile=<keystore_dosyasinin_tam_yolu>
  ```
- [ ] ⚙️ `android/app/build.gradle.kts`'i signing config ile güncelle (aşağıya bak)

### Play Console'da Uygulama Oluşturma
- [ ] ⚙️ "Create app"
  - App name: `Moto-Diag: OBD Scanner`
  - Default language: English (United States)
  - App or game: App
  - Free or paid: Free
- [ ] ⚙️ Tüm "Setup" görevlerini tamamla (soldaki menüde görünür)

### Metadata Girişi (store-assets/play-store/ klasöründen kopyala)
- [ ] **App name:** `store-assets/play-store/en-US/title.txt`
- [ ] **Short description:** `store-assets/play-store/en-US/short_description.txt`
- [ ] **Full description:** `store-assets/play-store/en-US/full_description.txt`

### Türkçe Lokalizasyon (Store Listing → Manage Translations → Turkish)
- [ ] **App name:** `store-assets/play-store/tr/title.txt`
- [ ] **Short description:** `store-assets/play-store/tr/short_description.txt`
- [ ] **Full description:** `store-assets/play-store/tr/full_description.txt`

### Görseller (SCREENSHOT_GUIDE.md'ye bak)
- [ ] **App Icon:** 512×512 PNG — `assets/app_icon.png` mevcut, boyutu kontrol et
- [ ] **Feature Graphic:** 1024×500 PNG/JPG
- [ ] **Phone Screenshots:** En az 2 adet (1080×1920 px önerilir)

### Uygulama Kategorisi & Etiketler
- [ ] **Category:** Tools
- [ ] **Tags:** Auto & Vehicles, Utilities

### İçerik Derecelendirmesi
- [ ] ⚙️ Policy → App content → Content rating → Questionnaire doldur
  - Violence: No
  - Sexual content: No
  - User-generated content: No
  → Sonuç: **Everyone (E)**

### Gizlilik
- [ ] ⚙️ Data Safety Form doldur:
  - Bluetooth verisi toplanır mı? → Hayır (cihaz verisi sunucuya gönderilmez)
  - Konum toplanır mı? → Hayır
  - Veri paylaşılır mı? → Hayır
- [x] **Privacy Policy URL** ekle: `https://theridebase.com/en/legal/privacy-policy` ✅

### AAB Yükleme & Yayın
- [ ] Production → Create new release → AAB yükle
- [ ] Release notes (en-US):
  ```
  Initial release of Moto-Diag: OBD Scanner.
  - Bluetooth OBD-II connection
  - Live engine data monitoring
  - DTC fault code scanning & clearing
  - 0-100 km/h performance test
  - AI fault analysis
  - PDF diagnostic reports
  ```
- [ ] Release notes (tr-TR):
  ```
  Moto-Diag: OBD Scanner'ın ilk sürümü.
  - Bluetooth OBD-II bağlantısı
  - Canlı motor verisi izleme
  - DTC hata kodu tarama ve temizleme
  - 0-100 km/h performans testi
  - AI arıza analizi
  - PDF tanılama raporları
  ```
- [ ] ⚙️ Review ve yayına al

---

## 📋 Her İki Platform İçin Ortak

- [x] **Gizlilik Politikası URL'si** → `https://theridebase.com/en/legal/privacy-policy` ✅
- [ ] App icon 1024×1024 (iOS) ve 512×512 (Android) boyutlarında hazır
- [ ] En az 2 screenshot her platform için hazır
- [ ] Version: `1.0.0` / Build: `1`

