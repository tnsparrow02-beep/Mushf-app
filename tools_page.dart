import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'main.dart';
import 'ornament.dart';

/// Counter for tasbih; the count is saved.
class TasbihPage extends StatefulWidget {
  const TasbihPage({super.key});
  @override
  State<TasbihPage> createState() => _TasbihPageState();
}

class _TasbihPageState extends State<TasbihPage> {
  static const _items = ['سُبْحَانَ اللَّهِ', 'الْحَمْدُ لِلَّهِ', 'اللَّهُ أَكْبَرُ', 'لَا إِلَهَ إِلَّا اللَّهُ', 'أَسْتَغْفِرُ اللَّهَ'];
  int _item = 0;
  int _count = 0;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => _count = p.getInt('tasbih') ?? 0);
    });
  }

  Future<void> _set(int v) async {
    setState(() => _count = v);
    final p = await SharedPreferences.getInstance();
    await p.setInt('tasbih', v);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المسبحة'), actions: [
        IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: () => _set(0)),
      ]),
      body: SafeArea(
        child: Column(children: [
          const SizedBox(height: 16),
          Wrap(spacing: 8, alignment: WrapAlignment.center, children: [
            for (var i = 0; i < _items.length; i++)
              ChoiceChip(
                label: Text(_items[i]),
                selected: _item == i,
                onSelected: (_) {
                  setState(() => _item = i);
                  _set(0);
                },
              ),
          ]),
          Expanded(
            child: Center(
              child: GestureDetector(
                onTap: () {
                  // Stronger buzz at every 33rd count.
                  (_count + 1) % 33 == 0 ? HapticFeedback.heavyImpact() : HapticFeedback.lightImpact();
                  _set(_count + 1);
                },
                child: SizedBox(
                  width: 260,
                  height: 260,
                  child: OrnamentCard(
                    child: Center(
                      child: Text('$_count',
                          style: const TextStyle(color: kGold, fontSize: 64, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const Padding(padding: EdgeInsets.all(16), child: Text('اضغط على المربع للعدّ')),
        ]),
      ),
    );
  }
}

/// Daily reading portion needed to finish the Quran in a chosen number of days.
class KhatmaPage extends StatefulWidget {
  const KhatmaPage({super.key});
  @override
  State<KhatmaPage> createState() => _KhatmaPageState();
}

class _KhatmaPageState extends State<KhatmaPage> {
  int _days = 30;
  int _page = 1;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (!mounted) return;
      setState(() {
        _days = p.getInt('khatma_days') ?? 30;
        _page = p.getInt('last_page') ?? 1;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final daily = (604 / _days).ceil();
    return Scaffold(
      appBar: AppBar(title: const Text('ورد الختمة')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('في كم يوم تريد أن تختم؟', textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Wrap(spacing: 8, alignment: WrapAlignment.center, children: [
          for (final d in [7, 15, 30, 60])
            ChoiceChip(
              label: Text('$d يوم'),
              selected: _days == d,
              onSelected: (_) async {
                setState(() => _days = d);
                final p = await SharedPreferences.getInstance();
                await p.setInt('khatma_days', d);
              },
            ),
        ]),
        const SizedBox(height: 20),
        OrnamentCard(
          child: Column(children: [
            Text('$daily صفحة كل يوم',
                style: const TextStyle(color: kGold, fontSize: 30, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('أنت في الصفحة $_page من 604', style: const TextStyle(color: Colors.white)),
            const SizedBox(height: 10),
            LinearProgressIndicator(value: _page / 604, color: kGold),
          ]),
        ),
      ]),
    );
  }
}
