import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
// ObdDataEntity modelinin yolunu kendi projene göre import et
import '../../domain/entities/obd_data_entity.dart'; // Yolunu kontrol et knk

class JsonExportHelper {
  /// Sürüş boyunca toplanan OBD verilerini alır ve cihaz hafızasına JSON olarak kaydeder.
  static Future<String?> exportDataToJson(List<ObdDataEntity> sessionData) async {
    try {
      // 1. Manuel Map'e çevirme işlemi (toJson hatasını engellemek için)
      List<Map<String, dynamic>> jsonList = sessionData.map((data) => {
        'rpm': data.rpm,
        'speed': data.speed,
        'engineTemp': data.engineTemp,
        'throttlePosition': data.throttlePosition,
        'voltage': data.voltage,
        'engineLoad': data.engineLoad,
        'intakeAirTemp': data.intakeAirTemp,
        'manifoldPressure': data.manifoldPressure,
        'timingAdvance': data.timingAdvance,
        // Eğer timestamp gibi bir alanın varsa onu da buraya ekleyebilirsin
      }).toList();

      // Veriyi formatlı (okunabilir) bir JSON string'ine dönüştür
      String jsonString = JsonEncoder.withIndent('  ').convert(jsonList);

      // 2. Dosyanın kaydedileceği dizini bul
      Directory? directory;
      if (Platform.isAndroid) {
        directory = await getExternalStorageDirectory();
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      if (directory == null) throw Exception("Dizin bulunamadı");

      // 3. Dosya adının benzersiz olması için anlık tarih/saati ekliyoruz
      String timestamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first;
      final file = File('${directory.path}/telemetry_log_$timestamp.json');

      // 4. String'i dosyaya yaz
      await file.writeAsString(jsonString);

      return file.path;

    } catch (e) {
      print("JSON Dışa Aktarma Hatası: $e");
      return null;
    }
  }
}