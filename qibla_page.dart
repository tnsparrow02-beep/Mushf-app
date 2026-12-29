import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'cities.dart';
import 'main.dart';
import 'quran_data.dart';

double qiblaBearing(City c) {
  const kLat = 21.4225, kLng = 39.8262;
  final p1 = c.lat * math.pi / 180;
  final p2 = kLat * math.pi / 180;
  final dl = (kLng - c.lng) * math.pi / 180;
  final y = math.sin(dl) * math.cos(p2);
  final x = math.cos(p1) * math.sin(p2) - math.sin(p1) * math.cos(p2) * math.cos(dl);
  return (math.atan2(y, x) * 180 / math.pi + 360) % 360;
}

class QiblaPage extends StatelessWidget {
  final City city;
  const QiblaPage({super.key, required this.city});

  @override
  Widget build(BuildContext context) {
    final bearing = qiblaBearing(city);
    return Scaffold(
      appBar: AppBar(title: const Text('اتجاه القبلة')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(city.name, style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 6),
              Text('${arabicDigits(bearing.round())}° من الشمال',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: kAccent(context))),
              const SizedBox(height: 28),
              StreamBuilder<CompassEvent>(
                stream: FlutterCompass.events,
                builder: (context, snap) {
                  final heading = snap.data?.heading;
                  if (heading == null) {
                    return const Text(
                      'لا يوجد حساس بوصلة متاح.\nوجّه هاتفك نحو الزاوية المذكورة أعلاه (من الشمال).',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16),
                    );
                  }
                  final angle = (bearing - heading) * math.pi / 180;
                  final aligned = ((bearing - heading + 540) % 360 - 180).abs() < 4;
                  return Column(
                    children: [
                      Container(
                        width: 250,
                        height: 250,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: kCard(context),
                          border: Border.all(color: aligned ? Colors.green : kGold, width: 4),
                        ),
                        child: Transform.rotate(
                          angle: angle,
                          child: Icon(Icons.navigation_rounded,
                              size: 170, color: aligned ? Colors.green : kAccent(context)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(aligned ? 'أنت باتجاه القبلة ✓' : 'أدر هاتفك حتى يشير السهم للأعلى',
                          style: const TextStyle(fontSize: 16)),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              const Text('ضع الهاتف أفقياً وبعيداً عن المعادن لدقة أفضل.',
                  style: TextStyle(fontSize: 13, color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}
