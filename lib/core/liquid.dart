import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';

/// Dice a toda la app si el estilo «Cristal» está puesto.
class GlassScope extends InheritedWidget {
  const GlassScope({super.key, required this.on, required super.child});
  final bool on;
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GlassScope>()?.on ?? false;

  /// El fondo oscuro de cápsulas y tarjetas: macizo o translúcido.
  static Color dark(
    BuildContext context, [
    Color solid = const Color(0xE60C0C11),
  ]) => of(context) ? const Color(0x3D1A1A26) : solid;

  @override
  bool updateShouldNotify(GlassScope old) => old.on != on;
}

/// Cristal líquido: desenfoca lo de detrás y le pone un canto que refleja.
class Liquid extends StatelessWidget {
  const Liquid({super.key, required this.child, this.radius = 34, this.margin});
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? margin;
  @override
  Widget build(BuildContext context) {
    Widget body = child;
    if (GlassScope.of(context)) {
      body = ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: CustomPaint(foregroundPainter: _Rim(radius), child: child),
        ),
      );
    }
    return margin == null ? body : Padding(padding: margin!, child: body);
  }
}

class _Rim extends CustomPainter {
  const _Rim(this.radius);
  final double radius;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shape = RRect.fromRectAndRadius(
      rect.deflate(.7),
      Radius.circular(math.min(radius, size.height / 2)),
    );
    // Brillo arriba, como luz sobre vidrio curvo.
    canvas.drawRRect(
      shape,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x26FFFFFF), Color(0x00FFFFFF), Color(0x0DFFFFFF)],
          stops: [0, .45, 1],
        ).createShader(rect),
    );
    canvas.drawRRect(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xCCFFFFFF),
            Color(0x1AFFFFFF),
            Color(0x0DFFFFFF),
            Color(0x80BFA8FF),
          ],
          stops: [0, .3, .7, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_Rim old) => old.radius != radius;
}

/// Manchas de color que flotan detrás: sin ellas el cristal no se aprecia.
class LiquidBlobs extends CustomPainter {
  const LiquidBlobs(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    const colors = [
      Color(0xFF6D28FF),
      Color(0xFF0FA3B1),
      Color(0xFFD6336C),
      Color(0xFF3B5BFF),
    ];
    for (var i = 0; i < colors.length; i++) {
      final a = t * math.pi * 2 + i * 1.7;
      final at = Offset(
        size.width * (.5 + .42 * math.cos(a * (i.isEven ? 1 : -1))),
        size.height * (.14 + .25 * i + .07 * math.sin(a)),
      );
      final r = size.width * .5;
      canvas.drawCircle(
        at,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              colors[i].withValues(alpha: .5),
              colors[i].withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: at, radius: r)),
      );
    }
  }

  @override
  bool shouldRepaint(LiquidBlobs old) => old.t != t;
}
