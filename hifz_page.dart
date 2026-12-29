import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'audio.dart';
import 'main.dart';
import 'quran_data.dart';

/// List of surahs with a "memorized" check for each.
class HifzPage extends StatefulWidget {
  const HifzPage({super.key});
  @override
  State<HifzPage> createState() => _HifzPageState();
}

class _HifzPageState extends State<HifzPage> {
  Set<String> _done = {};
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final p = await SharedPreferences.getInstance();
      _done = (p.getStringList('hifz') ?? []).toSet();
      await QuranData.instance.load();
    } catch (_) {
      _failed = true;
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _toggle(String n, bool v) async {
    setState(() => v ? _done.add(n) : _done.remove(n));
    final p = await SharedPreferences.getInstance();
    await p.setStringList('hifz', _done.toList());
  }

  Widget _body() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_failed) {
      return Center(
        child: FilledButton(onPressed: _init, child: const Text('تأكد من الإنترنت وأعد المحاولة')),
      );
    }
    final surahs = QuranData.instance.surahs;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(14),
        child: Text('حفظت ${arabicDigits(_done.length)} من ${arabicDigits(114)} سورة',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
      LinearProgressIndicator(value: _done.length / 114),
      Expanded(
        child: ListView.builder(
          itemCount: surahs.length,
          itemBuilder: (_, i) {
            final s = surahs[i];
            return ListTile(
              leading: Checkbox(
                value: _done.contains('${s.number}'),
                onChanged: (v) => _toggle('${s.number}', v ?? false),
              ),
              title: Text(s.name),
              subtitle: Text('${arabicDigits(s.count)} آية'),
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => _Practice(s))),
            );
          },
        ),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: const Text('الحفظ')), body: _body());
}

/// Memorization player: range, repetition, big current ayah.
class _Practice extends StatefulWidget {
  final Surah surah;
  const _Practice(this.surah);
  @override
  State<_Practice> createState() => _PracticeState();
}

class _PracticeState extends State<_Practice> {
  late final List<Ayah> _ayahs = [
    for (final page in QuranData.instance.pages)
      for (final a in page)
        if (a.surah == widget.surah.number) a
  ];
  late RangeValues _range = RangeValues(1, _ayahs.length.toDouble());
  int _i = 0; // current ayah
  int _times = 3; // repetitions of each ayah
  int _done = 0;
  bool _hidden = false;
  bool _playing = false;
  bool _paused = false;
  late final StreamSubscription<void> _sub;

  int get _first => _range.start.round() - 1;
  int get _last => _range.end.round() - 1;

  @override
  void initState() {
    super.initState();
    _sub = quranPlayer.onPlayerComplete.listen((_) => _next());
  }

  @override
  void dispose() {
    _sub.cancel();
    stopAudio();
    super.dispose();
  }

  Future<void> _play() async {
    setState(() {
      _playing = true;
      _paused = false;
    });
    if (!await playAyah(_ayahs[_i]) && mounted) {
      setState(() => _playing = false);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذّر تشغيل الصوت. تأكد من الإنترنت.')));
    }
  }

  void _next() {
    if (!mounted || !_playing) return;
    _done++;
    if (_done >= _times) {
      _done = 0;
      // After the last ayah of the range, start the range again.
      _i = _i >= _last ? _first : _i + 1;
    }
    _play();
  }

  void _jump(int i) {
    setState(() {
      _i = i.clamp(_first, _last);
      _done = 0;
      _paused = false;
    });
    if (_playing) _play();
  }

  Future<void> _toggle() async {
    if (_playing) {
      setState(() {
        _playing = false;
        _paused = true;
      });
      await quranPlayer.pause();
    } else if (_paused) {
      setState(() {
        _playing = true;
        _paused = false;
      });
      await quranPlayer.resume();
    } else {
      await _play();
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = _ayahs[_i];
    return Scaffold(
      appBar: AppBar(title: Text(widget.surah.name), actions: [
        IconButton(
          tooltip: 'إخفاء النص',
          icon: Icon(_hidden ? Icons.visibility_off_rounded : Icons.visibility_rounded),
          onPressed: () => setState(() => _hidden = !_hidden),
        ),
      ]),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: kCard(context),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: kGold, width: 2),
                ),
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      _hidden ? '• • •' : '${a.text} ﴿${arabicDigits(a.num)}﴾',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.amiri(fontSize: 32, height: 2, color: kText(context)),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text('آية ${arabicDigits(a.num)} • التكرار ${arabicDigits(_done + 1)} من ${arabicDigits(_times)}'),
            if (_ayahs.length > 1)
              RangeSlider(
                values: _range,
                min: 1,
                max: _ayahs.length.toDouble(),
                divisions: _ayahs.length - 1,
                onChanged: (v) => setState(() => _range = v),
                onChangeEnd: (_) => _jump(_i),
              ),
            Text('من الآية ${arabicDigits(_first + 1)} إلى الآية ${arabicDigits(_last + 1)}'),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              for (final n in [1, 3, 5, 10])
                ChoiceChip(
                  label: Text('${arabicDigits(n)}×'),
                  selected: _times == n,
                  onSelected: (_) => setState(() {
                    _times = n;
                    _done = 0;
                  }),
                ),
            ]),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                IconButton(
                  iconSize: 36,
                  icon: const Icon(Icons.skip_previous_rounded),
                  onPressed: () => _jump(_i - 1),
                ),
                IconButton.filled(
                  iconSize: 44,
                  icon: Icon(_playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
                  onPressed: _toggle,
                ),
                IconButton(
                  iconSize: 36,
                  icon: const Icon(Icons.skip_next_rounded),
                  onPressed: () => _jump(_i + 1),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
