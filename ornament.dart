import 'dart:math';
import 'package:flutter/material.dart';
import 'main.dart';

/// Emerald card with a faint eight-pointed star pattern and a double gold frame.
class OrnamentCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const OrnamentCard({super.key, required this.child, this.padding = const EdgeInsets.all(18)});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF07271D), kNavy, Color(0xFF1B6B50)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: kGold, width: 1.6),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 5)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: CustomPaint(
          painter: const _StarPainter(),
          child: Container(
            margin: const EdgeInsets.all(5),
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: kGold.withOpacity(0.45)),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = kGold.withOpacity(0.13);
    const step = 46.0, r = 20.0;
    for (var x = 0.0; x < size.width + step; x += step) {
      for (var y = 0.0; y < size.height + step; y += step) {
        final path = Path();
        for (var i = 0; i < 16; i++) {
          final radius = i.isEven ? r : r * 0.62;
          final p = Offset(x + radius * cos(i * pi / 8), y + radius * sin(i * pi / 8));
          i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(path..close(), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_StarPainter old) => false;
}
