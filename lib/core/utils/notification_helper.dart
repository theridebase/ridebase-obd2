import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:open_filex/open_filex.dart';

class NotificationHelper {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    // Android 13 ve üzeri için bildirim izni ister
    _notificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();

    // Android için varsayılan uygulama ikonunu kullanıyoruz
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    // iOS ayarları
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings();

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(
      settings: initSettings, // BURASI DÜZELTİLDİ: Sadece 'settings' olarak değiştirildi
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        // BİLDİRİME TIKLANDIĞINDA: Payload olarak gönderdiğimiz dosya yolunu okuyup PDF'i açıyoruz
        if (response.payload != null) {
          await OpenFilex.open(response.payload!);
        }
      },
    );
  }

  static Future<void> showDownloadNotification(String filePath) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'pdf_channel',
      'PDF İndirmeleri',
      channelDescription: 'Rapor indirildiğinde bildirim gösterir',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
    );

    await _notificationsPlugin.show(
      id: 0,
      title: 'Rapor İndirildi',
      body: 'PDF raporunu görüntülemek için buraya dokunun.',
      notificationDetails: platformDetails,
      payload: filePath,
    );
  }
}