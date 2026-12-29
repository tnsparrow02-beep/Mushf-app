import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'adhkar_page.dart';
import 'cities.dart';
import 'dua_page.dart';
import 'main.dart';
import 'ornament.dart';
import 'prayer_service.dart';
import 'hijri.dart';
import 'qibla_page.dart';
import 'quran_data.dart';
import 'reader_page.dart';
import 'settings_page.dart';
import 'tools_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _cityIdx = 0;
  int _lastPage = 1;
  bool _hasRead = false;
  Timer? _timer;
  DateTime _now = PrayerService.nowTn();

  @override
  void initState() {
    super.initState();
    _loadPrefs();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = PrayerService.nowTn());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadPrefs() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _cityIdx = (p.getInt('city') ?? 0).clamp(0, kCities.length - 1);
      _lastPage = (p.getInt('last_page') ?? 1).clamp(1, 604);
      _hasRead = p.containsKey('last_page');
    });
    try {
      final q = QuranData.instance;
      if (!q.loaded && await q.hasLocal()) {
        await q.load();
        if (mounted) setState(() {});
      }
    } catch (_) {}
  }

  Future<void> _openReader({int? page}) async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ReaderPage(initialPage: page ?? _lastPage),
    ));
    _loadPrefs();
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SettingsPage()),
    );
    _loadPrefs();
  }

  void _push(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

  Widget _tile(String label, IconData icon, VoidCallback onTap) => Expanded(
        child: Material(
          color: kCard(context),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: kGold.withOpacity(0.7)),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
              child: Column(children: [
                CircleAvatar(
                  radius: 23,
                  backgroundColor: kNavy,
                  child: Icon(icon, color: kGold),
                ),
                const SizedBox(height: 8),
                FittedBox(
                  child: Text(label,
                      style: TextStyle(fontWeight: FontWeight.bold, color: kText(context))),
                ),
              ]),
            ),
          ),
        ),
      );

  String _countdown(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    final s = d.inSeconds % 60;
    String two(int x) => x.toString().padLeft(2, '0');
    return '${two(h)}:${two(m)}:${two(s)}';
  }

  @override
  Widget build(BuildContext context) {
    final city = kCities[_cityIdx];
    final today = PrayerService.forDay(city, _now);
    int nextIdx = today.indexWhere((e) => e.time.isAfter(_now));
    DateTime nextTime;
    String nextName;
    if (nextIdx == -1) {
      final tomorrow = PrayerService.forDay(city, _now.add(const Duration(days: 1)));
      nextTime = tomorrow.first.time;
      nextName = tomorrow.first.name;
    } else {
      nextTime = today[nextIdx].time;
      nextName = today[nextIdx].name;
    }
    final remaining = nextTime.difference(_now);

    return Scaffold(
      appBar: AppBar(
        centerTitle: false, // RTL: icon and title sit on the right
        title: Row(mainAxisSize: MainAxisSize.min, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset('icon.png', width: 32, height: 32),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text('المصحف الشريف',
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.amiri(fontSize: 22, fontWeight: FontWeight.bold)),
          ),
        ]),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Next prayer card
          OrnamentCard(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.location_on_rounded, color: kGold, size: 18),
                    const SizedBox(width: 4),
                    Text(city.name,
                        style: const TextStyle(color: Colors.white70, fontSize: 15)),
                  ],
                ),
                const SizedBox(height: 2),
                Text(hijriString(_now),
                    style: const TextStyle(color: Colors.white60, fontSize: 13)),
                const SizedBox(height: 8),
                Text('الصلاة القادمة: $nextName',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(hm(nextTime),
                    style: const TextStyle(color: kGold, fontSize: 38, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('بعد ${_countdown(remaining)}',
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                    textDirection: TextDirection.ltr),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Reading position card
          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => _openReader(),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: kCard(context),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: kGold, width: 1.4),
              ),
              child: Row(
                children: [
                  Icon(Icons.menu_book_rounded, color: kAccent(context), size: 38),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _ReadingInfo(page: _lastPage, hasRead: _hasRead),
                  ),
                  Icon(Icons.chevron_left_rounded, size: 30, color: kAccent(context)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(children: [
            _tile('الأذكار', Icons.wb_sunny_rounded, () => _push(const AdhkarPage())),
            const SizedBox(width: 10),
            _tile('أدعيتي', Icons.favorite_rounded, () => _push(const DuaPage())),
            const SizedBox(width: 10),
            _tile('القبلة', Icons.explore_rounded,
                () => _push(QiblaPage(city: kCities[_cityIdx]))),
            const SizedBox(width: 10),
            _tile('الإعدادات', Icons.settings_rounded, _openSettings),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            _tile('المسبحة', Icons.touch_app_rounded, () => _push(const TasbihPage())),
            const SizedBox(width: 10),
            _tile('ورد الختمة', Icons.event_available_rounded, () => _push(const KhatmaPage())),
          ]),
          const SizedBox(height: 16),
          const _DuaCard(),
        ],
      ),
    );
  }
}

/// Quranic supplications; a new one each day, tap for the next.
class _DuaCard extends StatefulWidget {
  const _DuaCard();
  @override
  State<_DuaCard> createState() => _DuaCardState();
}

class _DuaCardState extends State<_DuaCard> {
  static const _duas = [
    'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
    'رَبِّ اشْرَحْ لِي صَدْرِي وَيَسِّرْ لِي أَمْرِي',
    'رَبِّ زِدْنِي عِلْمًا',
    'رَبَّنَا لَا تُزِغْ قُلُوبَنَا بَعْدَ إِذْ هَدَيْتَنَا وَهَبْ لَنَا مِن لَّدُنكَ رَحْمَةً إِنَّكَ أَنتَ الْوَهَّابُ',
    'رَبِّ اجْعَلْنِي مُقِيمَ الصَّلَاةِ وَمِن ذُرِّيَّتِي رَبَّنَا وَتَقَبَّلْ دُعَاءِ',
  ];
  int _i = DateTime.now().day % _duas.length;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () => setState(() => _i = (_i + 1) % _duas.length),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: kCard(context),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: kGold, width: 1.4),
        ),
        child: Column(children: [
          const Icon(Icons.auto_awesome_rounded, color: kGold),
          const SizedBox(height: 8),
          Text(_duas[_i],
              textAlign: TextAlign.center,
              style: GoogleFonts.amiri(fontSize: 23, height: 2, color: kText(context))),
          Text('اضغط لدعاء آخر',
              style: TextStyle(fontSize: 12, color: kText(context).withOpacity(0.5))),
        ]),
      ),
    );
  }
}

class _ReadingInfo extends StatelessWidget {
  final int page;
  final bool hasRead;
  const _ReadingInfo({required this.page, required this.hasRead});

  @override
  Widget build(BuildContext context) {
    final q = QuranData.instance;
    String sub;
    if (!hasRead) {
      sub = 'ابدأ القراءة من الفاتحة';
    } else if (q.loaded) {
      sub = '${q.surahNameOfPage(page)} • صفحة ${arabicDigits(page)} • الختمة ${arabicDigits((page * 100 / 604).floor())}٪';
    } else {
      sub = 'صفحة ${arabicDigits(page)}';
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(hasRead ? 'أكمل القراءة' : 'القرآن الكريم',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: kAccent(context))),
        const SizedBox(height: 4),
        Text(sub, style: TextStyle(fontSize: 15, color: kText(context).withOpacity(0.65))),
      ],
    );
  }
}
