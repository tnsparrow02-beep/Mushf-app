import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'quran_data.dart';

/// Al-Muyassar tafsir: downloaded once per surah, then read offline.
Future<String> _tafsir(Ayah a) async {
  final dir = await getApplicationDocumentsDirectory();
  final file = File('${dir.path}/muyassar_${a.surah}.json');
  if (await file.exists()) {
    final list = jsonDecode(await file.readAsString()) as List;
    return list[a.num - 1] as String;
  }
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
  try {
    final req = await client.getUrl(
        Uri.parse('https://api.alquran.cloud/v1/surah/${a.surah}/ar.muyassar'));
    final res = await req.close();
    if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
    final j = jsonDecode(await res.transform(utf8.decoder).join());
    final list = [for (final x in j['data']['ayahs'] as List) x['text'] as String];
    await file.writeAsString(jsonEncode(list));
    return list[a.num - 1];
  } finally {
    client.close();
  }
}

void showTafsir(BuildContext context, Ayah a) {
  final future = _tafsir(a);
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('التفسير الميسر • ${QuranData.instance.surahOf(a.surah).name} • آية ${a.num}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            FutureBuilder<String>(
              future: future,
              builder: (_, s) => s.connectionState != ConnectionState.done
                  ? const Center(child: CircularProgressIndicator())
                  : Text(s.data ?? 'تعذّر تحميل التفسير. تأكد من الإنترنت.',
                      style: const TextStyle(fontSize: 19, height: 2)),
            ),
          ]),
        ),
      ),
    ),
  );
}
