import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Локальные уведомления (flutter_local_notifications).
/// Работает и в приложении, и в фоновом изоляте WorkManager.
class NotificationService {
  NotificationService([FlutterLocalNotificationsPlugin? plugin])
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const _channelId = 'feed_sync';
  static const _channelName = 'Синхронизация ленты';

  Future<void> init() async {
    if (_initialized) return;
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(settings);
    _initialized = true;
  }

  /// Android 13+ (API 33) требует разрешение POST_NOTIFICATIONS во время работы.
  /// На старых версиях Android метод просто возвращает true.
  Future<bool> requestPermission() async {
    await init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission() ?? true;
    debugPrint('[notifications] permission granted: $granted');
    return granted;
  }

  Future<void> showFeedSynced(int count) async {
    await init();
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: 'Сообщает, что лента обновилась в фоне',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
    );
    await _plugin.show(
      1,
      'Instaclone',
      'Лента обновлена в фоне: $count постов',
      details,
    );
  }
}
