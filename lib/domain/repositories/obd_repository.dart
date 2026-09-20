import '../entities/obd_data_entity.dart';

abstract class ObdRepository {
  // Canlı veriler (RPM, Hız, Hararet vb.) için sürekli akan veri yolu
  Stream<ObdDataEntity> get obdDataStream;

  Future<void> connect(String deviceId);
  Future<void> disconnect();

  // YENİ EKLENEN TEK SEFERLİK (ONE-OFF) METOTLAR
  Future<String> getVehicleVin();          // Şasi Numarasını okur
  Future<List<String>> getDtcCodes();      // Arıza kodlarını okur
  Future<bool> clearDtcCodes();            // Arıza kodlarını siler
}