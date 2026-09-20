import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../domain/repositories/obd_repository.dart';
import 'connection_state.dart';

class ConnectionCubit extends Cubit<ConnectionState> {
  // EKSİK OLAN BUYDU: Repository'i içeri alıyoruz ki komut gönderebilelim
  final ObdRepository repository;

  ConnectionCubit(this.repository) : super(ConnectionInitial());

  void connectToDevice(String deviceId) async {
    emit(ConnectionConnecting()); // UI'a "bağlanıyoruz" bilgisini gönderdik

    // 1. İzinleri Kontrol Et ve İste
    Map<Permission, PermissionStatus> statuses = await [
      Permission.bluetooth,
      Permission.bluetoothConnect,
      Permission.bluetoothScan,
      Permission.location,
    ].request();

    if (statuses[Permission.bluetoothScan]!.isGranted) {
      try {
        print("İzinler alındı, donanım tetikleniyor!");

        // 2. Yorum satırından kurtardık: Arka planda donanımla el sıkış
        await repository.connect(deviceId);

        // 3. İŞTE BU KADAR! Bağlantı başarılıysa arayüze "Kadranı Aç" de!
        emit(ConnectionConnected());
      } catch (e) {
        emit(ConnectionError("Bağlantı hatası: ${e.toString()}"));
      }
    } else {
      emit(ConnectionError("Bluetooth izinleri verilmedi!"));
    }
  }

  // İşimiz bitince bağlantıyı koparmak için
  Future<void> disconnect() async {
    await repository.disconnect();
    emit(ConnectionDisconnected());
  }
}