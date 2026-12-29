import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'cities.dart';
import 'prayer_service.dart';

/// Set by the build workflow when adhan.mp3 is in the repository.
const bool _hasSound = bool.fromEnvironment('HAS_ADHAN');

final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

/// Schedules the adhan for the next 7 days (or cancels it when disabled).
/// Called at startup and whenever the city or the switch changes.
Future<void> scheduleAdhan({bool askPermission = false}) async {
  try {
    await _plugin.initialize(const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher')));
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await _plugin.cancelAll();
    final p = await SharedPreferences.getInstance();
    if (!(p.getBool('adhan') ?? false)) return;
    if (askPermission) await android?.requestNotificationsPermission();
    final exact = await android?.canScheduleExactNotifications() ?? false;
    final city = kCities[(p.getInt('city') ?? 0).clamp(0, kCities.length - 1)];

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _hasSound ? 'adhan_sound' : 'adhan_default',
        'الأذان',
        importance: Importance.max,
        priority: Priority.high,
        category: AndroidNotificationCategory.alarm,
        audioAttributesUsage: AudioAttributesUsage.alarm,
        sound: _hasSound ? RawResourceAndroidNotificationSound('adhan') : null,
      ),
    );

    final now = PrayerService.nowTn();
    var id = 0;
    for (var day = 0; day < 7; day++) {
      for (final e in PrayerService.forDay(city, now.add(Duration(days: day)))) {
        if (e.name == 'الشروق' || !e.time.isAfter(now)) continue;
        await _plugin.zonedSchedule(
          id++,
          'حان وقت صلاة ${e.name}',
          city.name,
          tz.TZDateTime.from(e.time.subtract(PrayerService.offset), tz.UTC),
          details,
          androidScheduleMode: exact
              ? AndroidScheduleMode.exactAllowWhileIdle
              : AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    }
  } catch (_) {
    // Notifications must never stop the app from working.
  }
}
