import 'quran_data.dart';

const _months = [
  'محرم', 'صفر', 'ربيع الأول', 'ربيع الثاني', 'جمادى الأولى', 'جمادى الآخرة',
  'رجب', 'شعبان', 'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة'
];

/// Approximate Hijri date (tabular calendar, may differ by one day).
String hijriString(DateTime g) {
  final a = (14 - g.month) ~/ 12;
  final y2 = g.year + 4800 - a;
  final m2 = g.month + 12 * a - 3;
  final jd = g.day + (153 * m2 + 2) ~/ 5 + 365 * y2 + y2 ~/ 4 - y2 ~/ 100 + y2 ~/ 400 - 32045;
  var l = jd - 1948440 + 10632;
  final n = (l - 1) ~/ 10631;
  l = l - 10631 * n + 354;
  final j = ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) + (l ~/ 5670) * ((43 * l) ~/ 15238);
  l = l - ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) - (j ~/ 16) * ((15238 * j) ~/ 43) + 29;
  final m = (24 * l) ~/ 709;
  final d = l - (709 * m) ~/ 24;
  final y = 30 * n + j - 30;
  if (m < 1 || m > 12) return '';
  return '${arabicDigits(d)} ${_months[m - 1]} ${arabicDigits(y)} هـ';
}
