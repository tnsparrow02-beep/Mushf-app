import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class Ayah {
  final int surah;
  final int num;
  final String text;
  final int page;
  final int juz;
  final int hizbQuarter; // 1..240
  Ayah(this.surah, this.num, this.text, this.page, this.juz, this.hizbQuarter);
}

class Surah {
  final int number;
  final String name;
  final int count;
  final String type;
  int startPage = 1;
  Surah(this.number, this.name, this.count, this.type);
}

class QuranData {
  QuranData._();
  static final QuranData instance = QuranData._();

  static const String url =
      'https://api.alquran.cloud/v1/quran/quran-uthmani';

  final List<Surah> surahs = [];
  final List<List<Ayah>> pages = List.generate(604, (_) => <Ayah>[]);
  bool loaded = false;

  Future<File> _file() async {
    final d = await getApplicationDocumentsDirectory();
    return File('${d.path}/quran_uthmani.json');
  }

  Future<bool> hasLocal() async {
    final f = await _file();
    return await f.exists() && (await f.length()) > 100000;
  }

  /// Loads from the local cache; downloads once if missing.
  Future<void> load() async {
    if (loaded) return;
    final f = await _file();
    String body;
    if (await hasLocal()) {
      body = await f.readAsString();
    } else {
      body = await _download();
      // Validate before saving.
      _parse(body);
      await f.writeAsString(body);
      loaded = true;
      return;
    }
    try {
      _parse(body);
    } catch (_) {
      await f.delete();
      rethrow;
    }
    loaded = true;
  }

  Future<String> _download() async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
    try {
      final req = await client.getUrl(Uri.parse(url));
      final res = await req.close();
      if (res.statusCode != 200) {
        throw Exception('HTTP ${res.statusCode}');
      }
      return await res.transform(utf8.decoder).join();
    } finally {
      client.close();
    }
  }

  void _parse(String body) {
    final j = jsonDecode(body) as Map<String, dynamic>;
    final list = (j['data']['surahs'] as List);
    final newSurahs = <Surah>[];
    final newPages = List.generate(604, (_) => <Ayah>[]);
    for (final s in list) {
      final number = s['number'] as int;
      final su = Surah(number, s['name'] as String,
          (s['ayahs'] as List).length, (s['revelationType'] ?? '') as String);
      bool first = true;
      for (final a in (s['ayahs'] as List)) {
        final n = a['numberInSurah'] as int;
        var text = (a['text'] as String).trim();
        // The basmala is shown in the surah header, not inside ayah 1
        // (except Al-Fatiha where it is itself ayah 1).
        if (n == 1 && number != 1 && number != 9) {
          final parts = text.split(RegExp(r'\s+'));
          if (parts.length > 4) text = parts.sublist(4).join(' ');
        }
        final page = (a['page'] as int).clamp(1, 604);
        final ay = Ayah(number, n, text, page, a['juz'] as int,
            a['hizbQuarter'] as int);
        newPages[page - 1].add(ay);
        if (first) {
          su.startPage = page;
          first = false;
        }
      }
      newSurahs.add(su);
    }
    if (newSurahs.length != 114) {
      throw Exception('Données incomplètes');
    }
    surahs
      ..clear()
      ..addAll(newSurahs);
    for (int i = 0; i < 604; i++) {
      pages[i] = newPages[i];
    }
  }

  Surah surahOf(int n) => surahs[n - 1];

  /// Juz number for a page (from its first ayah).
  int juzOfPage(int page) {
    final p = pages[page - 1];
    return p.isEmpty ? 1 : p.first.juz;
  }

  /// Surah name shown for a page (the surah of the first ayah).
  String surahNameOfPage(int page) {
    final p = pages[page - 1];
    return p.isEmpty ? '' : surahOf(p.first.surah).name;
  }
}

/// Numbers are shown as 1, 2, 3.
String arabicDigits(int n) => n.toString();
