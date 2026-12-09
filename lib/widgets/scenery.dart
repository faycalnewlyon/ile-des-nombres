import 'package:flutter/material.dart';

import '../theme.dart';

/// Les dessins sont faits sur une grille de 390 × 752 (taille de la maquette)
/// puis étirés à la taille réelle de l'écran.
const double kFrameW = 390;
const double kFrameH = 752;

/// Centre de chaque niveau sur la carte, en coordonnées de maquette.
const List<Offset> kLevelNodes = [
  Offset(297, 379),
  Offset(200, 470),
  Offset(97, 552),
  Offset(190, 650),
];

/// Collines, chemin et arbres de la carte d'accueil.
class MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / kFrameW, size.height / kFrameH);

    final hill1 = Path()
      ..moveTo(0, 330)
      ..quadraticBezierTo(100, 270, 200, 320)
      ..quadraticBezierTo(300, 370, 390, 300)
      ..lineTo(390, 900)
      ..lineTo(0, 900)
      ..close();
    canvas.drawPath(hill1, Paint()..color = AppColors.hillLight);

    final hill2 = Path()
      ..moveTo(0, 440)
      ..quadraticBezierTo(120, 380, 240, 430)
      ..quadraticBezierTo(360, 480, 390, 410)
      ..lineTo(390, 900)
      ..lineTo(0, 900)
      ..close();
    canvas.drawPath(hill2, Paint()..color = AppColors.hillDark);

    final road = Path()
      ..moveTo(195, 280)
      ..cubicTo(330, 340, 330, 420, 200, 470)
      ..cubicTo(70, 520, 60, 580, 190, 650)
      ..cubicTo(320, 720, 330, 730, 200, 810);
    canvas.drawPath(
      road,
      Paint()
        ..color = AppColors.road
        ..style = PaintingStyle.stroke
        ..strokeWidth = 34
        ..strokeCap = StrokeCap.round,
    );

    _tree(canvas, const Offset(40, 500), 16);
    _tree(canvas, const Offset(350, 570), 20);
    canvas.restore();
  }

  void _tree(Canvas canvas, Offset top, double r) {
    canvas.drawRect(
      Rect.fromLTWH(top.dx - r * 0.2, top.dy + r * 0.7, r * 0.4, r),
      Paint()..color = const Color(0xFF8A5A3B),
    );
    canvas.drawCircle(top, r, Paint()..color = const Color(0xFF5DAF4E));
  }

  @override
  bool shouldRepaint(MapPainter oldDelegate) => false;
}

/// Collines simples en bas de l'écran d'activité.
class HillsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final top = size.height - 300;
    final hill1 = Path()
      ..moveTo(0, top + 60)
      ..quadraticBezierTo(w * 0.28, top + 10, w * 0.56, top + 50)
      ..quadraticBezierTo(w * 0.8, top + 80, w, top + 40)
      ..lineTo(w, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(hill1, Paint()..color = AppColors.hillLight);
    final hill2 = Path()
      ..moveTo(0, top + 130)
      ..quadraticBezierTo(w * 0.33, top + 90, w * 0.66, top + 120)
      ..quadraticBezierTo(w * 0.85, top + 135, w, top + 110)
      ..lineTo(w, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(hill2, Paint()..color = AppColors.hillDark);
  }

  @override
  bool shouldRepaint(HillsPainter oldDelegate) => false;
}

/// Un arbre avec [count] pommes. Avec [showNumbers], chaque pomme porte son numéro.
class TreePainter extends CustomPainter {
  TreePainter({required this.count, this.showNumbers = false});

  final int count;
  final bool showNumbers;

  static const List<Offset> _apples = [
    Offset(100, 70),
    Offset(170, 55),
    Offset(225, 105),
    Offset(135, 125),
    Offset(70, 150),
    Offset(200, 170),
    Offset(120, 190),
    Offset(60, 95),
    Offset(240, 150),
    Offset(165, 105),
    Offset(95, 215),
    Offset(205, 215),
  ];

  static int get maxApples => _apples.length;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 300;
    canvas.save();
    canvas.scale(s);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(132, 200, 36, 120),
        const Radius.circular(10),
      ),
      Paint()..color = const Color(0xFF9A6A45),
    );
    canvas.drawCircle(
        const Offset(150, 120), 110, Paint()..color = const Color(0xFF5DAF4E));
    final darkLeaf = Paint()..color = const Color(0xFF4E9F41);
    canvas.drawCircle(const Offset(80, 150), 60, darkLeaf);
    canvas.drawCircle(const Offset(220, 150), 60, darkLeaf);

    final apple = Paint()..color = const Color(0xFFE8483C);
    final rim = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final leaf = Paint()..color = const Color(0xFF2E7D32);

    for (var i = 0; i < count && i < _apples.length; i++) {
      final c = _apples[i];
      canvas.drawCircle(c, 17, apple);
      canvas.drawCircle(c, 17, rim);
      canvas.drawOval(
        Rect.fromCenter(center: c + const Offset(5, -18), width: 10, height: 6),
        leaf,
      );
      if (showNumbers) {
        final tp = TextPainter(
          text: TextSpan(
            text: '${i + 1}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(TreePainter oldDelegate) =>
      oldDelegate.count != count || oldDelegate.showNumbers != showNumbers;
}
