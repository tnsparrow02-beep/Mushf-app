import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart' show QuranPageView, QcfFontLoader;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'audio.dart';
import 'index_page.dart';
import 'main.dart';
import 'quran_data.dart';
import 'tafsir.dart';
import 'surah_text_page.dart';

class ReaderPage extends StatefulWidget {
  final int initialPage;
  const ReaderPage({super.key, this.initialPage = 1});
  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  PageController? _ctrl;
  int _page = 1;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _page = widget.initialPage.clamp(1, 604);
    WakelockPlus.enable();
    _init();
  }

  Future<void> _init() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await QuranData.instance.load();
      await QcfFontLoader.setupFontsAtStartup(onProgress: (_) {});
      _ctrl = PageController(initialPage: _page - 1);
      await _savePage(_page);
      if (mounted) setState(() => _loading = false);
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'تعذّر تحميل المصحف. تأكد من الاتصال بالإنترنت (مرة واحدة فقط) ثم أعد المحاولة.';
        });
      }
    }
  }

  @override
  void dispose() {
    _ctrl?.dispose();
    stopAudio();
    WakelockPlus.disable();
    super.dispose();
  }

  Future<void> _savePage(int page) async {
    final p = await SharedPreferences.getInstance();
    await p.setInt('last_page', page);
  }

  void _goTo(int page) {
    _ctrl?.jumpToPage(page - 1);
  }

  Future<void> _openIndex() async {
    final res = await Navigator.of(context).push<int>(
      MaterialPageRoute(builder: (_) => const IndexPage()),
    );
    if (res != null) _goTo(res);
  }

  Future<void> _askPage() async {
    var text = '';
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('الذهاب إلى صفحة'),
        content: TextField(
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: '1 - 604'),
          onChanged: (v) => text = v,
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(ctx, text), child: const Text('اذهب')),
        ],
      ),
    );
    if (res == null || !mounted) return;
    // Accept Arabic-Indic digits too.
    final latin = res.trim().replaceAllMapped(
        RegExp('[\u0660-\u0669]'), (m) => '${m[0]!.codeUnitAt(0) - 0x0660}');
    final n = int.tryParse(latin);
    if (n != null && n >= 1 && n <= 604) _goTo(n);
  }

  @override
  Widget build(BuildContext context) {
    final q = QuranData.instance;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          q.loaded ? q.surahNameOfPage(_page) : 'المصحف الشريف',
          style: GoogleFonts.amiri(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'قراءة السورة',
            icon: const Icon(Icons.article_rounded),
            onPressed: q.loaded
                ? () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => SurahTextPage(
                        surah: q.pages
                            .expand((p) => p)
                            .firstWhere((a) => a.page == _page)
                            .surah)))
                : null,
          ),
          IconButton(
            tooltip: 'الذهاب إلى صفحة',
            icon: const Icon(Icons.pin_rounded),
            onPressed: q.loaded ? _askPage : null,
          ),
          IconButton(
            tooltip: 'الفهرس',
            icon: const Icon(Icons.list_rounded),
            onPressed: q.loaded ? _openIndex : null,
          ),
        ],
      ),
      body: _body(),
      floatingActionButton: ValueListenableBuilder<bool>(
        valueListenable: isPlaying,
        builder: (_, playing, __) => playing
            ? const FloatingActionButton.small(
                onPressed: stopAudio, child: Icon(Icons.stop_rounded))
            : const SizedBox.shrink(),
      ),
    );
  }

  Widget _body() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_rounded, size: 48, color: Colors.grey),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 16),
              FilledButton(onPressed: _init, child: const Text('إعادة المحاولة')),
            ],
          ),
        ),
      );
    }
    return Column(
      children: [
        Expanded(
          // Madinah Mushaf layout with the QCF page fonts.
          child: QuranPageView(
            pageController: _ctrl!,
            highlights: const [],
            isDarkMode: isDark(context),
            isTajweed: false,
            enableTwoPageLayout: false,
            pageBackgroundColor: Theme.of(context).scaffoldBackgroundColor,
            onPageChanged: (page) {
              setState(() => _page = page);
              _savePage(page);
            },
            onLongPress: (surah, verse, _) => _ayahSheet(surah, verse),
            onWordTap: (surah, verse, _, __) => _ayahSheet(surah, verse),
          ),
        ),
        Container(
          color: kNavy,
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
          child: Row(
            children: [
              Text('الجزء ${arabicDigits(QuranData.instance.juzOfPage(_page))}',
                  style: const TextStyle(color: Colors.white70)),
              Expanded(
                child: Text('صفحة ${arabicDigits(_page)} / ${arabicDigits(604)}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _ayahSheet(int surah, int verse) {
    final a = QuranData.instance.pages
        .expand((p) => p)
        .firstWhere((x) => x.surah == surah && x.num == verse);
    final s = QuranData.instance.surahOf(a.surah);
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Text('${s.name} • آية ${arabicDigits(a.num)}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            ListTile(
              leading: const Icon(Icons.menu_book_rounded),
              title: const Text('التفسير'),
              onTap: () {
                Navigator.pop(ctx);
                showTafsir(context, a);
              },
            ),
            ListTile(
              leading: const Icon(Icons.play_arrow_rounded),
              title: const Text('استماع للآية'),
              onTap: () async {
                final messenger = ScaffoldMessenger.of(context);
                Navigator.pop(ctx);
                if (!await playAyah(a)) {
                  messenger.showSnackBar(const SnackBar(
                      content: Text('تعذّر تشغيل الصوت. تأكد من الإنترنت.')));
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy_rounded),
              title: const Text('نسخ الآية'),
              onTap: () async {
                await Clipboard.setData(ClipboardData(
                    text: '${a.text} ﴿${arabicDigits(a.num)}﴾ [${s.name}]'));
                if (ctx.mounted) Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: const Icon(Icons.bookmark_add_rounded),
              title: const Text('حفظ علامة'),
              onTap: () async {
                final p = await SharedPreferences.getInstance();
                final list = p.getStringList('bookmarks') ?? <String>[];
                final key = '${a.surah}:${a.num}:${a.page}';
                if (!list.contains(key)) list.add(key);
                await p.setStringList('bookmarks', list);
                if (ctx.mounted) Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }
}
