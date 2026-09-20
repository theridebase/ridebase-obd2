import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

class AiDiagnosisService {
  Interpreter? _interpreter;
  Map<String, dynamic>? _labelMap;
  Map<int, String>? _indexToLabel;

  /// Modeli ve Etiket Haritasını ilk açılışta hafızaya yükler
  Future<void> initialize() async {
    try {
      // 1. TFLite Sinir Ağı Modelini Yükle
      _interpreter = await Interpreter.fromAsset('assets/models/obd_ai_model.tflite');
      debugPrint('TFLite Modeli başarıyla yüklendi.');

      // 2. Etiket Haritasını (0: Normal, 1: Vakum Kaçağı vb.) Yükle
      final labelData = await rootBundle.loadString('assets/models/label_map.json');
      _labelMap = json.decode(labelData);

      // JSON bize {"Normal": 0} olarak geliyor, biz bunu {0: "Normal"} şekline çeviriyoruz.
      _indexToLabel = _labelMap!.map((key, value) => MapEntry(value as int, key));
      debugPrint('Etiket haritası yüklendi: $_indexToLabel');

    } catch (e) {
      debugPrint('Yapay zeka modeli yüklenirken hata oluştu: $e');
    }
  }

  /// Canlı motor verilerini alıp TFLite modelinden geçirir ve arızayı tahmin eder
  Future<String> predictFault({
    required double rpm,
    required double voltage,
    required double engineLoad,
    required double throttlePosition,
    required double manifoldPressure,
    required double syntheticMaf,
    required double effortRatio,
  }) async {
    if (_interpreter == null || _indexToLabel == null) {
      return "Model Hazır Değil";
    }

    try {
      // Python'daki özellik sırasına (Feature Order) BİREBİR uymak zorundayız!
      // Sıra: ['rpm', 'voltage', 'engineLoad', 'throttlePosition', 'manifoldPressure', 'Synthetic_MAF', 'Effort_Ratio']
      var input = [
        [
          rpm,
          voltage,
          engineLoad,
          throttlePosition,
          manifoldPressure,
          syntheticMaf,
          effortRatio
        ]
      ];

      // Çıktı formatı: 1 satır, 4 sınıf olasılığı (Softmax)
      // Örn: [[0.05, 0.90, 0.02, 0.03]] -> %90 ihtimalle 1. indexteki arıza
      var output = List.generate(1, (index) => List.filled(4, 0.0));

      // Yapay Zekayı Çalıştır!
      _interpreter!.run(input, output);

      // Çıkan olasılıklar arasından en yüksek olanı bul (ArgMax)
      List<double> probabilities = output[0];
      double maxProb = probabilities[0];
      int maxIndex = 0;

      for (int i = 1; i < probabilities.length; i++) {
        if (probabilities[i] > maxProb) {
          maxProb = probabilities[i];
          maxIndex = i;
        }
      }

      // Bulunan sayıyı (Örn: 2) sözlükten kelimeye (Örn: "Rolanti_Tekleme") çevir
      return _indexToLabel![maxIndex] ?? "Bilinmeyen Durum";

    } catch (e) {
      debugPrint('Yapay Zeka tahmin hatası: $e');
      return "Tahmin Hatası";
    }
  }

  /// Servis kapatıldığında hafızayı temizler
  void dispose() {
    _interpreter?.close();
  }
}