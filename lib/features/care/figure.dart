import 'package:flutter/material.dart';
import '../progress/domain/cosmetics.dart';

/// Orden: cabeza, cuello, cadera, codo, mano, codo, mano, rodilla, pie,
/// rodilla, pie. En un lienzo de 200 × 200, como pares x,y.
const _stand =
    '100,38 100,62 100,112 80,88 74,112 120,88 126,112 '
    '88,148 86,184 112,148 114,184';

/// Cada ejercicio se mueve entre dos posturas.
const poses = <String, (String, String)>{
  'jacks': (
    _stand,
    '100,40 100,64 100,112 68,46 84,18 132,46 116,18 72,146 52,182 128,146 148,182',
  ),
  'squat': (
    _stand,
    '100,70 100,94 100,144 80,112 94,116 120,112 106,116 62,148 76,184 138,148 124,184',
  ),
  'knees': (
    '100,36 100,60 100,110 78,84 84,60 122,90 128,112 78,108 84,144 112,146 114,184',
    '100,36 100,60 100,110 78,90 72,112 122,84 116,60 88,146 86,184 122,108 116,144',
  ),
  'pushup': (
    '40,108 62,116 112,136 60,144 60,178 66,146 68,178 146,152 178,176 146,152 178,176',
    '38,146 62,152 112,158 86,150 60,178 92,154 68,178 146,166 178,178 146,166 178,178',
  ),
  'plank': (
    '40,124 62,132 112,146 60,176 32,178 66,176 38,178 146,160 178,178 146,160 178,178',
    '40,120 62,129 112,142 60,176 32,178 66,176 38,178 146,158 178,178 146,158 178,178',
  ),
  'lunge': (
    _stand,
    '100,64 100,88 100,136 82,112 96,132 118,112 104,132 60,142 60,184 130,174 164,184',
  ),
  'crunch': (
    '36,168 58,170 108,174 44,150 30,160 50,150 36,158 136,134 156,178 140,138 162,178',
    '62,120 74,136 108,174 62,108 52,120 68,110 58,120 136,134 156,178 140,138 162,178',
  ),
  'stretch': (
    '78,44 86,66 102,112 72,40 50,24 96,38 70,16 88,148 84,184 114,148 118,184',
    '122,44 114,66 98,112 104,38 130,16 128,40 150,24 86,148 82,184 112,148 116,184',
  ),
};

List<Offset> _points(String pose) => [
  for (final p in pose.split(' '))
    Offset(double.parse(p.split(',')[0]), double.parse(p.split(',')[1])),
];

/// Tu muñeco, con tu piel, tu pelo y el color de tu ropa.
class ExerciseFigure extends CustomPainter {
  const ExerciseFigure(this.exercise, this.t, this.look);
  final String exercise;

  /// De 0 (primera postura) a 1 (segunda).
  final double t;
  final Look look;

  @override
  void paint(Canvas canvas, Size size) {
    final (first, second) = poses[exercise]!;
    final from = _points(first), to = _points(second);
    final k = size.shortestSide / 200;
    canvas.translate((size.width - 200 * k) / 2, (size.height - 200 * k) / 2);
    canvas.scale(k);
    final p = [
      for (var i = 0; i < from.length; i++) Offset.lerp(from[i], to[i], t)!,
    ];
    final skin = Color(look.of(Slot.skin).color);
    final shirt = Color(look.of(Slot.outfit).color);
    canvas.drawOval(
      const Rect.fromLTWH(30, 180, 140, 14),
      Paint()..color = Colors.white10,
    );
    void limb(List<int> joints, Color color, double width) {
      final path = Path()..moveTo(p[joints.first].dx, p[joints.first].dy);
      for (final j in joints.skip(1)) {
        path.lineTo(p[j].dx, p[j].dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    const trousers = Color(0xFF3A3650);
    limb([2, 7, 8], trousers, 17);
    limb([1, 3, 4], skin, 11);
    limb([1, 2], shirt, 30);
    limb([2, 9, 10], trousers, 17);
    limb([1, 5, 6], skin, 11);
    canvas.drawCircle(p[0], 19, Paint()..color = skin);
    canvas.drawArc(
      Rect.fromCircle(center: p[0], radius: 19),
      3.4,
      2.6,
      false,
      Paint()
        ..color = Color(look.of(Slot.hairColor).color)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 11
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(ExerciseFigure old) =>
      old.t != t || old.exercise != exercise || old.look.worn != look.worn;
}
