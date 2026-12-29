import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'main.dart';
import 'quran_data.dart';

String normalizeAr(String s, {bool daggerAsAlef = false}) {
  var t = daggerAsAlef ? s.replaceAll('\u0670', '\u0627') : s;
  t = t.replaceAll(RegExp('[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u08D3-\u08FF\u0640]'), '')
      .replaceAll('\u06CC', '\u064A');
  t = t
      .replaceAll('\u0671', '\u0627')
      .replaceAll(RegExp('[\u0623\u0625\u0622]'), '\u0627')
      .replaceAll('\u0649', '\u064A')
      .replaceAll('\u0629', '\u0647');
  return t.trim();
}

class IndexPage extends StatelessWidget {
  const IndexPage({super.key});

  List<int> _juzStartPages() {
    final q = QuranData.instance;
    final res = List<int>.filled(30, 1);
    final seen = <int>{};
    for (int p = 1; p <= 604; p++) {
      for (final a in q.pages[p - 1]) {
        if (seen.add(a.juz)) {
          if (a.juz >= 1 && a.juz <= 30) res[a.juz - 1] = p;
        }
      }
    }
    return res;
  }

  @override
  Widget build(BuildContext context) {
    final q = QuranData.instance;
    final juzPages = _juzStartPages();
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الفهرس'),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            indicatorColor: kGold,
            tabs: [
              Tab(text: 'السور'),
              Tab(text: 'الأجزاء'),
              Tab(text: 'العلامات'),
              Tab(text: 'بحث'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView.builder(
              itemCount: q.surahs.length,
              itemBuilder: (_, i) {
                final s = q.surahs[i];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: kNavy,
                    foregroundColor: Colors.white,
                    child: Text(arabicDigits(s.number), style: const TextStyle(fontSize: 13)),
                  ),
                  title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      '${s.type == 'Meccan' ? 'مكية' : 'مدنية'} • ${arabicDigits(s.count)} آية'),
                  trailing: Text('ص ${arabicDigits(s.startPage)}'),
                  onTap: () => Navigator.of(context).pop(s.startPage),
                );
              },
            ),
            ListView.builder(
              itemCount: 30,
              itemBuilder: (_, i) => ListTile(
                leading: CircleAvatar(
                  backgroundColor: kGold,
                  foregroundColor: kNavy,
                  child: Text(arabicDigits(i + 1), style: const TextStyle(fontSize: 13)),
                ),
                title: Text('الجزء ${arabicDigits(i + 1)}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                trailing: Text('ص ${arabicDigits(juzPages[i])}'),
                onTap: () => Navigator.of(context).pop(juzPages[i]),
              ),
            ),
            const _BookmarksTab(),
            const _SearchTab(),
          ],
        ),
      ),
    );
  }
}

class _BookmarksTab extends StatefulWidget {
  const _BookmarksTab();
  @override
  State<_BookmarksTab> createState() => _BookmarksTabState();
}

class _BookmarksTabState extends State<_BookmarksTab> {
  List<String> _list = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (mounted) setState(() => _list = p.getStringList('bookmarks') ?? []);
  }

  Future<void> _remove(String key) async {
    final p = await SharedPreferences.getInstance();
    final l = p.getStringList('bookmarks') ?? [];
    l.remove(key);
    await p.setStringList('bookmarks', l);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_list.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('لا توجد علامات بعد.\nاضغط على أي آية أثناء القراءة ثم "حفظ علامة".',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
        ),
      );
    }
    final q = QuranData.instance;
    return ListView.builder(
      itemCount: _list.length,
      itemBuilder: (_, i) {
        final parts = _list[i].split(':');
        final su = int.parse(parts[0]);
        final ay = int.parse(parts[1]);
        final pg = int.parse(parts[2]);
        return ListTile(
          leading: const Icon(Icons.bookmark_rounded, color: kGold),
          title: Text('${q.surahOf(su).name} • آية ${arabicDigits(ay)}'),
          subtitle: Text('صفحة ${arabicDigits(pg)}'),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _remove(_list[i]),
          ),
          onTap: () => Navigator.of(context).pop(pg),
        );
      },
    );
  }
}

class _SearchTab extends StatefulWidget {
  const _SearchTab();
  @override
  State<_SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<_SearchTab> {
  final _ctrl = TextEditingController();
  List<Ayah> _results = [];
  bool _tooMany = false;
  String _q = '';

  void _search(String text) {
    final needle = normalizeAr(text);
    _q = text;
    if (needle.length < 2) {
      setState(() {
        _results = [];
        _tooMany = false;
      });
      return;
    }
    final out = <Ayah>[];
    var many = false;
    final qd = QuranData.instance;
    outer:
    for (final page in qd.pages) {
      for (final a in page) {
        if (normalizeAr(a.text).contains(needle) ||
            normalizeAr(a.text, daggerAsAlef: true).contains(needle)) {
          out.add(a);
          if (out.length >= 80) {
            many = true;
            break outer;
          }
        }
      }
    }
    setState(() {
      _results = out;
      _tooMany = many;
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final qd = QuranData.instance;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _ctrl,
            onChanged: _search,
            decoration: InputDecoration(
              hintText: 'ابحث في القرآن (كلمة أو أكثر)',
              prefixIcon: const Icon(Icons.search_rounded),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        if (_tooMany)
          const Padding(
            padding: EdgeInsets.only(bottom: 6),
            child: Text('تم عرض أول 80 نتيجة فقط', style: TextStyle(color: Colors.grey)),
          ),
        Expanded(
          child: _results.isEmpty
              ? Center(
                  child: Text(_q.trim().length >= 2 ? 'لا توجد نتائج' : '',
                      style: const TextStyle(fontSize: 16)))
              : ListView.separated(
                  itemCount: _results.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final a = _results[i];
                    return ListTile(
                      title: Text(a.text,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 17, height: 1.8)),
                      subtitle: Text(
                          '${qd.surahOf(a.surah).name} • آية ${arabicDigits(a.num)} • صفحة ${arabicDigits(a.page)}'),
                      onTap: () => Navigator.of(context).pop(a.page),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
