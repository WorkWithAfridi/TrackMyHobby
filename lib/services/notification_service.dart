import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/hobby.dart';
import '../utils/app_date.dart';
import '../utils/app_assets.dart';

class NotificationService {
  static const _channelId = 'hobby_reminders';
  static const _channelName = 'Hobby reminders';
  static const _channelDescription =
      'Daily reminders for the hobbies you choose to track.';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Uint8List? _androidLargeIconBytes;
  bool _available = false;

  Future<void> init() async {
    try {
      tz.initializeTimeZones();
      await _configureTimezone();
      await _loadAssets();

      const initializationSettings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
        macOS: DarwinInitializationSettings(),
      );

      await _plugin.initialize(initializationSettings);
      _available = true;
    } catch (error, stackTrace) {
      _available = false;
      debugPrint('Notification service unavailable: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<bool> ensurePermissionsGranted() async {
    if (!_available) return false;

    var granted = true;

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      final notificationsGranted =
          await android.requestNotificationsPermission() ?? true;
      final exactAlarmsGranted =
          await android.requestExactAlarmsPermission() ?? true;
      granted = notificationsGranted && exactAlarmsGranted;
    }

    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      final iosGranted = await ios.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      granted = granted && (iosGranted ?? false);
    }

    final macos = _plugin
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >();
    if (macos != null) {
      final macosGranted = await macos.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      granted = granted && (macosGranted ?? false);
    }

    return granted;
  }

  Future<void> syncReminder(Hobby hobby, Set<String> completionKeys) async {
    if (!_available) return;

    if (hobby.archived ||
        !hobby.reminderEnabled ||
        hobby.reminderHour == null ||
        hobby.reminderMinute == null) {
      await cancelReminder(hobby.id);
      return;
    }

    await _plugin.zonedSchedule(
      hobby.id,
      hobby.name,
      _buildBody(hobby),
      _nextEligibleReminderTime(
        hobby.reminderHour!,
        hobby.reminderMinute!,
        completionKeys,
      ),
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.reminder,
          largeIcon: _androidLargeIconBytes == null
              ? null
              : ByteArrayAndroidBitmap(_androidLargeIconBytes!),
        ),
        iOS: const DarwinNotificationDetails(
          interruptionLevel: InterruptionLevel.active,
        ),
        macOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> syncAllReminders(
    List<(Hobby hobby, Set<String> completionKeys)> items,
  ) async {
    if (!_available) return;

    await _plugin.cancelAll();
    for (final item in items) {
      await syncReminder(item.$1, item.$2);
    }
  }

  Future<void> cancelReminder(int hobbyId) async {
    if (!_available) return;

    await _plugin.cancel(hobbyId);
  }

  Future<void> cancelAllReminders() async {
    if (!_available) return;

    await _plugin.cancelAll();
  }

  Future<void> _configureTimezone() async {
    if (kIsWeb) return;

    final timezoneName = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezoneName));
  }

  Future<void> _loadAssets() async {
    final asset = await rootBundle.load(AppAssets.brandIcon);
    _androidLargeIconBytes = asset.buffer.asUint8List();
  }

  String _buildBody(Hobby hobby) {
    final detail = hobby.description.trim();
    if (detail.isEmpty) {
      return 'Reminder for ${hobby.name}. Open Track My Hobby and log today\'s progress.';
    }
    return '${hobby.name}: $detail';
  }

  tz.TZDateTime _nextEligibleReminderTime(
    int hour,
    int minute,
    Set<String> completionKeys,
  ) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    final todayKey = AppDate.storageKey(now);
    final todayCompleted = completionKeys.contains(todayKey);

    if (todayCompleted || !scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
