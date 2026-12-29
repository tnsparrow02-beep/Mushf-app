import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'main.dart';
import 'quran_data.dart';

/// A whole surah as one continuous text with a large, light Uthmani font.
class SurahTextPage extends StatefulWidget {
  final int surah;
  const SurahTextPage({super.key, required this.surah});
  @override
  State<SurahTextPage> createState() => _SurahTextPageState();
}

class _SurahTextPageState extends State<SurahTextPage> {
  late int _surah = widget.surah;
  double _size = 26;

  @override
  Widget build(BuildContext context) {
    final info = QuranData.instance.surahOf(_surah);
    final ayahs = [
      for (final page in QuranData.instance.pages)
        for (final a in page)
          if (a.surah == _surah) a
    ];
    final style = GoogleFonts.amiriQuran(fontSize: _size, height: 2.2, color: kText(context));
    return Scaffold(
      appBar: AppBar(title: Text(info.name), actions: [
        IconButton(
            icon: const Icon(Icons.text_decrease_rounded),
            onPressed: () => setState(() => _size = (_size - 2).clamp(18, 44))),
        IconButton(
            icon: const Icon(Icons.text_increase_rounded),
            onPressed: () => setState(() => _size = (_size + 2).clamp(18, 44))),
      ]),
      body: ListView(
        key: ValueKey(_surah), // start each surah at the top
        padding: const EdgeInsets.all(18),
        children: [
          if (_surah != 1 && _surah != 9)
            Text('بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ', textAlign: TextAlign.center, style: style),
          Text.rich(
            TextSpan(children: [
              for (final a in ayahs) ...[
                TextSpan(text: '${a.text} '),
                TextSpan(text: '(${a.num}) ', style: TextStyle(color: kAccent(context), fontSize: _size * 0.65)),
              ]
            ]),
            textAlign: TextAlign.justify,
            style: style,
          ),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            TextButton(
                onPressed: _surah > 1 ? () => setState(() => _surah--) : null,
                child: const Text('السورة السابقة')),
            TextButton(
                onPressed: _surah < 114 ? () => setState(() => _surah++) : null,
                child: const Text('السورة التالية')),
          ]),
        ],
      ),
    );
  }
}
