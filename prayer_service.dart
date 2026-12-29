import 'package:adhan/adhan.dart';
import 'cities.dart';

class PrayerEntry {
  final String name;
  final DateTime time; // UTC-flagged, already shifted to Tunisia time
  PrayerEntry(this.name, this.time);
}

class PrayerService {
  /// Tunisia has no daylight saving time: UTC+1 all year.
  static const Duration offset = Duration(hours: 1);

  static DateTime nowTn() => DateTime.now().toUtc().add(offset);

  static CalculationParameters _params() {
    // Fajr and Isha at 18 degrees (method commonly used for Tunisia).
    return CalculationParameters(fajrAngle: 18.0, ishaAngle: 18.0);
  }

  static List<PrayerEntry> forDay(City city, DateTime day) {
    final pt = PrayerTimes(
      Coordinates(city.lat, city.lng),
      DateComponents(day.year, day.month, day.day),
      _params(),
      utcOffset: offset,
    );
    return [
      PrayerEntry('الفجر', pt.fajr),
      PrayerEntry('الشروق', pt.sunrise),
      PrayerEntry('الظهر', pt.dhuhr),
      PrayerEntry('العصر', pt.asr),
      PrayerEntry('المغرب', pt.maghrib),
      PrayerEntry('العشاء', pt.isha),
    ];
  }
}

String hm(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
