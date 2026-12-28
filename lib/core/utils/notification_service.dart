import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Thông báo cục bộ trên máy, không cần mạng hay máy chủ.
class NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  Future<void> _init() => _ready ??= _initialize().catchError((Object e) {
        _ready = null; // cho phép thử lại ở lần gọi sau
        throw e;
      });

  Future<void> _initialize() async {
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        // Chỉ xin quyền khi người dùng bật nhắc học.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
  IOSFlutterLocalNotificationsPlugin? get _ios =>
      _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();

  Future<bool> requestPermission() async {
    await _init();
    if (defaultTargetPlatform == TargetPlatform.android) {
      return await _android?.requestNotificationsPermission() ?? false;
    }
    return await _ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  Future<bool> hasPermission() async {
    await _init();
    if (defaultTargetPlatform == TargetPlatform.android) {
      return await _android?.areNotificationsEnabled() ?? false;
    }
    return (await _ios?.checkPermissions())?.isEnabled ?? false;
  }

  /// [time] là giờ địa phương. Lên lịch trùng [id] sẽ thay thông báo cũ.
  Future<void> schedule({
    required int id,
    required DateTime time,
    required String title,
    required String body,
    required String channelName,
  }) async {
    await _init();
    // Đọc lại múi giờ mỗi lần vì người dùng có thể vừa di chuyển.
    final zone = tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier);
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime(
          zone, time.year, time.month, time.day, time.hour, time.minute),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails('daily_reminder', channelName),
        iOS: const DarwinNotificationDetails(),
      ),
      // Lệch vài phút không sao, đổi lại không cần xin quyền báo thức chính xác.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> cancel(int id) async {
    await _init();
    await _plugin.cancel(id: id);
  }
}
