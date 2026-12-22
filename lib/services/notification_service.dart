import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const settings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(settings: settings);

    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    _initialized = true;
  }

  Future<void> showLowStockAlert({
    required String medicineName,
    required int currentStock,
    required int minStock,
  }) async {
    if (!_initialized) await init();

    const androidDetails = AndroidNotificationDetails(
      'low_stock_channel',
      'Peringatan Stok Menipis',
      channelDescription: 'Notifikasi saat stok obat mencapai batas minimum',
      importance: Importance.high,
      priority: Priority.high,
    );

    const details = NotificationDetails(android: androidDetails);

    await _plugin.show(
      id: medicineName.hashCode,
      title: 'Stok Menipis: $medicineName',
      body:
          'Stok tersisa $currentStock (batas minimum: $minStock). Segera restock.',
      notificationDetails: details,
    );
  }
}
