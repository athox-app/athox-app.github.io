import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'fx.dart';

/// La moneda de athox: oro con canto, rombo grabado y un brillo que la cruza.
class Coin extends StatelessWidget {
  const Coin({super.key, this.size = 18, this.spin = false});
  final double size;
  final bool spin;
  @override
  Widget build(BuildContext context) {
    Widget paint(double t) =>
        CustomPaint(size: Size.square(size), painter: _Still(t));
    return ExcludeSemantics(
      child: spin
          ? Loop(
              duration: const Duration(milliseconds: 3200),
              builder: (_, t) => paint(t),
            )
          : paint(0),
    );
  }
}

class _Still extends CustomPainter {
  const _Still(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size size) =>
      paintCoin(canvas, size.center(Offset.zero), size.width / 2, t);
  @override
  bool shouldRepaint(_Still old) => old.t != t;
}

/// [t] de 0 a 1 es una vuelta completa sobre su eje.
void paintCoin(
  Canvas canvas,
  Offset center,
  double radius,
  double t, [
  double opacity = 1,
]) {
  final turn = math.cos(t * math.pi * 2);
  final width = math.max(.14, turn.abs());
  Color fade(int c) => Color(c).withValues(alpha: opacity);
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.scale(radius);
  // El canto asoma cuando la moneda está de lado.
  final edge = (1 - width) * .22;
  canvas.drawOval(
    Rect.fromCenter(center: Offset(edge, .04), width: width * 2, height: 2),
    Paint()..color = fade(0xFF8A5A0B),
  );
  canvas.scale(width, 1);
  const face = Rect.fromLTRB(-1, -1, 1, 1);
  canvas.drawCircle(
    Offset.zero,
    1,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [fade(0xFFFFF1B8), fade(0xFFF2B93B), fade(0xFFA86E0E)],
      ).createShader(face),
  );
  canvas.drawCircle(
    Offset.zero,
    .72,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomRight,
        end: Alignment.topLeft,
        colors: [fade(0xFFFFE08A), fade(0xFFD1921C)],
      ).createShader(face),
  );
  final diamond = Path()
    ..addPolygon(const [
      Offset(0, -.5),
      Offset(.36, 0),
      Offset(0, .5),
      Offset(-.36, 0),
    ], true);
  canvas.drawPath(
    diamond.shift(const Offset(.05, .06)),
    Paint()..color = fade(0xFF8A5A0B),
  );
  canvas.drawPath(diamond, Paint()..color = fade(0xFFFFF6D0));
  // Destello en diagonal.
  canvas.clipPath(Path()..addOval(face));
  final x = -2.4 + ((t * 2) % 1) * 4.8;
  canvas.drawLine(
    Offset(x + .6, -1.2),
    Offset(x - .6, 1.2),
    Paint()
      ..color = Colors.white.withValues(alpha: .45 * opacity)
      ..strokeWidth = .32,
  );
  canvas.restore();
}
