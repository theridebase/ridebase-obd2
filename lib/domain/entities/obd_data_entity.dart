class ObdDataEntity {
  final double rpm;
  final double speed;

  // Temel Parametreler
  final double engineTemp; // Hararet (Coolant Temp) °C
  final double throttlePosition; // Gaz Kelebeği Açısı (TPS) %
  final double voltage; // Akü / Şarj Voltajı V

  // YENİ EKLENEN "PRO" PARAMETRELER
  final double engineLoad; // Motor Yükü (Engine Load) %
  final double intakeAirTemp; // Emme Havası Sıcaklığı (IAT) °C
  final double manifoldPressure; // Manifold Basıncı (MAP) kPa
  final double timingAdvance; // Ateşleme Avansı (Timing Advance) °

  final String rawHex; // Debug için süper olur
  final int hz; // YENİ: Saniyedeki veri okuma frekansı

  ObdDataEntity({
    required this.rpm,
    required this.speed,
    this.engineTemp = 0.0,
    this.throttlePosition = 0.0,
    this.voltage = 0.0,
    this.engineLoad = 0.0,
    this.intakeAirTemp = 0.0,
    this.manifoldPressure = 0.0,
    this.timingAdvance = 0.0,
    required this.rawHex,
    this.hz = 0, // Varsayılan değer eklendi
  });

  // JSON dışa aktarma (Export) işlemi için standart toJson metodu
  Map<String, dynamic> toJson() {
    return {
      'rpm': rpm,
      'speed': speed,
      'engineTemp': engineTemp,
      'throttlePosition': throttlePosition,
      'voltage': voltage,
      'engineLoad': engineLoad,
      'intakeAirTemp': intakeAirTemp,
      'manifoldPressure': manifoldPressure,
      'timingAdvance': timingAdvance,
      'rawHex': rawHex,
      'hz': hz,
    };
  }
}