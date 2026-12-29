import 'package:flutter/material.dart';
import 'main.dart';
import 'quran_data.dart';

class Dhikr {
  final String text;
  final int times;
  const Dhikr(this.text, [this.times = 1]);
}

const _sayyid = Dhikr('اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي، فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ.');
const _bismillah = Dhikr('بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ.', 3);
const _radit = Dhikr('رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا.', 3);
const _tasbih = Dhikr('سُبْحَانَ اللَّهِ وَبِحَمْدِهِ.', 100);

const _morning = [
  Dhikr('اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ النُّشُورُ.'),
  _sayyid, _bismillah, _radit, _tasbih,
];
const _evening = [
  Dhikr('اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ.'),
  _sayyid, _bismillah, _radit,
  Dhikr('أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ.', 3),
  _tasbih,
];

class AdhkarPage extends StatelessWidget {
  const AdhkarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الأذكار'),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            indicatorColor: kGold,
            tabs: [Tab(text: 'الصباح'), Tab(text: 'المساء')],
          ),
        ),
        body: const TabBarView(children: [_List(_morning), _List(_evening)]),
      ),
    );
  }
}

class _List extends StatefulWidget {
  final List<Dhikr> items;
  const _List(this.items);
  @override
  State<_List> createState() => _ListState();
}

class _ListState extends State<_List> with AutomaticKeepAliveClientMixin {
  late final List<int> _left = [for (final d in widget.items) d.times];

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: widget.items.length,
      itemBuilder: (_, i) => Card(
        color: kCard(context),
        child: InkWell(
          onTap: () {
            if (_left[i] > 0) setState(() => _left[i]--);
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              Text(widget.items[i].text,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, height: 2, color: kText(context))),
              const SizedBox(height: 8),
              Text(_left[i] == 0 ? '✓' : 'باقي ${arabicDigits(_left[i])}',
                  style: TextStyle(fontWeight: FontWeight.bold, color: kAccent(context))),
            ]),
          ),
        ),
      ),
    );
  }
}
