import 'dart:async';

class BluetoothDatasource {
  // flutter_blue_plus ile cihazı tarama, karakteristiği bulma
  // ve veriyi dinleme (listen) kodları buraya gelecek.

  int _readCount = 0; // Gelen başarılı veri sayısı
  int currentHz = 0;  // Ekrana basılacak anlık HZ değeri
  Timer? _hzTimer;

  void startHzCounter() {
    _hzTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      currentHz = _readCount; // Son 1 saniyedeki okuma sayısını kaydet
      print("Canlı Veri Hızı: $currentHz Hz"); // Bunu state'e gönderip UI'da göstereceğiz
      _readCount = 0; // Sayacı diğer saniye için sıfırla
    });
  }

  // Bu fonksiyonu her başarılı RPM, Hız vs. okumasında çağır
  void onDataReceivedFromBluetooth() {
    _readCount++;
  }
}