import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'quran_data.dart';

/// Streams one ayah (Mishary Alafasy). Needs an internet connection.
final AudioPlayer quranPlayer = AudioPlayer()
  ..onPlayerComplete.listen((_) => isPlaying.value = false);
final ValueNotifier<bool> isPlaying = ValueNotifier<bool>(false);

Future<bool> playAyah(Ayah a) async {
  var n = a.num;
  for (var s = 1; s < a.surah; s++) {
    n += QuranData.instance.surahOf(s).count;
  }
  try {
    await quranPlayer.stop();
    await quranPlayer.play(UrlSource(
        'https://cdn.islamic.network/quran/audio/128/ar.alafasy/$n.mp3'));
    isPlaying.value = true;
    return true;
  } catch (_) {
    isPlaying.value = false;
    return false;
  }
}

Future<void> stopAudio() async {
  isPlaying.value = false;
  await quranPlayer.stop();
}
