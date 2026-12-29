import 'package:flutter/material.dart';
import 'hifz_page.dart';
import 'home_page.dart';
import 'main.dart';
import 'parts_page.dart';

/// Bottom navigation bar.
class ShellPage extends StatefulWidget {
  const ShellPage({super.key});
  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    const pages = <Widget>[
      HomePage(),
      PartsPage(key: ValueKey('hizb'), hizb: true),
      PartsPage(key: ValueKey('juz'), hizb: false),
      HifzPage(),
    ];
    return Scaffold(
      body: pages[_i],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i,
        onDestinationSelected: (i) => setState(() => _i = i),
        indicatorColor: kGold.withOpacity(0.45),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.auto_stories_rounded), label: 'الأحزاب'),
          NavigationDestination(icon: Icon(Icons.layers_rounded), label: 'الأجزاء'),
          NavigationDestination(icon: Icon(Icons.school_rounded), label: 'الحفظ'),
        ],
      ),
    );
  }
}
