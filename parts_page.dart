import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'main.dart';
import 'ornament.dart';
import 'quran_data.dart';
import 'reader_page.dart';

/// Grid of the 60 ahzab or the 30 ajza.
class PartsPage extends StatefulWidget {
  final bool hizb;
  const PartsPage({super.key, required this.hizb});
  @override
  State<PartsPage> createState() => _PartsPageState();
}

class _PartsPageState extends State<PartsPage> {
  late Future<void> _load = QuranData.instance.load();

  /// First ayah of every part, keyed by part number.
  Map<int, Ayah> _starts() {
    final res = <int, Ayah>{};
    for (final page in QuranData.instance.pages) {
      for (final a in page) {
        res.putIfAbsent(widget.hizb ? (a.hizbQuarter - 1) ~/ 4 + 1 : a.juz, () => a);
      }
    }
    return res;
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.hizb ? 'الحزب' : 'الجزء';
    return Scaffold(
      appBar: AppBar(title: Text(widget.hizb ? 'الأحزاب' : 'الأجزاء')),
      body: FutureBuilder<void>(
        future: _load,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(
              child: FilledButton(
                onPressed: () => setState(() => _load = QuranData.instance.load()),
                child: const Text('تأكد من الإنترنت وأعد المحاولة'),
              ),
            );
          }
          final starts = _starts();
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, mainAxisExtent: 150),
            itemCount: widget.hizb ? 60 : 30,
            itemBuilder: (_, i) {
              final a = starts[i + 1];
              return InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: a == null
                    ? null
                    : () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => ReaderPage(initialPage: a.page))),
                child: OrnamentCard(
                  padding: const EdgeInsets.all(6),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text('$label ${arabicDigits(i + 1)}',
                        style: GoogleFonts.amiri(
                            color: kGold, fontSize: 24, fontWeight: FontWeight.bold)),
                    if (a != null) ...[
                      Text(a.text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.amiri(color: Colors.white, fontSize: 17)),
                      const SizedBox(height: 4),
                      Text('${QuranData.instance.surahOf(a.surah).name} • ص ${arabicDigits(a.page)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ]),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
