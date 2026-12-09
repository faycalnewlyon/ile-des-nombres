import 'package:flutter/material.dart';

import '../theme.dart';

enum MascotMood { neutral, happy, surprised }

/// La mascotte de l'île, dessinée en code (aucune image à fournir).
class Mascot extends StatelessWidget {
  const Mascot({super.key, this.size = 96, this.mood = MascotMood.happy});

  final double size;
  final MascotMood mood;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 104 / 96,
      child: CustomPaint(painter: _MascotPainter(mood)),
    );
  }
}

class _MascotPainter extends CustomPainter {
  _MascotPainter(this.mood);

  final MascotMood mood;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 96;
    canvas.save();
    canvas.scale(s);

    final body = Paint()..color = AppColors.orange;
    final white = Paint()..color = Colors.white;
    final ink = Paint()..color = AppColors.ink;

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(48, 98), width: 60, height: 10),
      Paint()..color = const Color(0x14000000),
    );
    canvas.drawCircle(const Offset(24, 22), 11, body);
    canvas.drawCircle(const Offset(72, 22), 11, body);
    canvas.drawCircle(const Offset(48, 56), 40, body);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(48, 70), width: 44, height: 36),
      Paint()..color = AppColors.cream,
    );
    canvas.drawCircle(const Offset(35, 48), 9, white);
    canvas.drawCircle(const Offset(61, 48), 9, white);
    canvas.drawCircle(const Offset(37, 49), 4.5, ink);
    canvas.drawCircle(const Offset(63, 49), 4.5, ink);

    if (mood == MascotMood.surprised) {
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(48, 68), width: 12, height: 10),
        ink,
      );
    } else {
      final smile = Path()
        ..moveTo(40, 66)
        ..quadraticBezierTo(48, mood == MascotMood.happy ? 76 : 70, 56, 66);
      canvas.drawPath(
        smile,
        Paint()
          ..color = AppColors.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MascotPainter oldDelegate) => oldDelegate.mood != mood;
}
