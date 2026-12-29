import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'adhan_service.dart';
import 'cities.dart';
import 'main.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  int _city = 0;
  bool _adhan = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (!mounted) return;
      setState(() {
        _city = (p.getInt('city') ?? 0).clamp(0, kCities.length - 1);
        _adhan = p.getBool('adhan') ?? false;
      });
    });
  }

  Future<void> _set(int i) async {
    final p = await SharedPreferences.getInstance();
    await p.setInt('city', i);
    if (mounted) setState(() => _city = i);
    await scheduleAdhan();
  }

  Future<void> _pickCity() async {
    final i = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => ListView.builder(
        itemCount: kCities.length,
        itemBuilder: (_, i) => ListTile(
          title: Text(kCities[i].name),
          trailing: i == _city ? const Icon(Icons.check_circle_rounded) : null,
          onTap: () => Navigator.pop(ctx, i),
        ),
      ),
    );
    if (i != null) await _set(i);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('فاتح')),
                ButtonSegment(value: 1, label: Text('ورقي')),
                ButtonSegment(value: 2, label: Text('ليلي')),
              ],
              selected: {darkMode.value ? 2 : (sepiaMode.value ? 1 : 0)},
              onSelectionChanged: (v) async {
                setState(() {
                  darkMode.value = v.first == 2;
                  sepiaMode.value = v.first == 1;
                });
                final p = await SharedPreferences.getInstance();
                await p.setBool('dark', darkMode.value);
                await p.setBool('sepia', sepiaMode.value);
              },
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_active_rounded),
            title: const Text('الأذان في وقت الصلاة'),
            value: _adhan,
            onChanged: (v) async {
              setState(() => _adhan = v);
              final p = await SharedPreferences.getInstance();
              await p.setBool('adhan', v);
              await scheduleAdhan(askPermission: true);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.location_city_rounded),
            title: const Text('الولاية'),
            subtitle: Text(kCities[_city].name),
            trailing: const Icon(Icons.expand_more_rounded),
            onTap: _pickCity,
          ),
        ],
      ),
    );
  }
}
