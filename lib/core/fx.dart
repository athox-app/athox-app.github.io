import 'dart:math' as math;
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'theme.dart';
import 'liquid.dart';

/// Animaciones en bucle. Los tests las apagan para que `pumpAndSettle` termine.
bool ambientMotion = true;

/// Repite una animación de 0 a 1 mientras el sistema permita movimiento.
class Loop extends StatefulWidget {
  const Loop({super.key, required this.duration, required this.builder});
  final Duration duration;
  final Widget Function(BuildContext context, double t) builder;
  @override
  State<Loop> createState() => _LoopState();
}

class _LoopState extends State<Loop> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ambientMotion && !MediaQuery.disableAnimationsOf(context)) {
      if (!_c.isAnimating) _c.repeat();
    } else {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, _) => widget.builder(context, _c.value),
  );
}

/// Fondo vivo: dos halos que derivan y rombos que suben.
class AmbientBackground extends StatelessWidget {
  const AmbientBackground({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Colors.black,
    child: Stack(
      children: [
        if (GlassScope.of(context))
          Positioned.fill(
            child: IgnorePointer(
              child: Loop(
                duration: const Duration(seconds: 24),
                builder: (_, t) => CustomPaint(painter: LiquidBlobs(t)),
              ),
            ),
          ),
        Positioned.fill(
          child: RepaintBoundary(
            child: Loop(
              duration: const Duration(seconds: 24),
              builder: (_, t) => CustomPaint(painter: _Ambient(t)),
            ),
          ),
        ),
        child,
      ],
    ),
  );
}

class _Ambient extends CustomPainter {
  const _Ambient(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    final a = t * 2 * math.pi;
    void glow(Offset c, double r, double alpha) => canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            athoxPurple.withValues(alpha: alpha),
            athoxPurple.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    glow(
      Offset(size.width * (.85 + .1 * math.sin(a)), size.height * .08),
      size.width * .85,
      .2,
    );
    glow(
      Offset(size.width * (.1 + .12 * math.cos(a)), size.height * .7),
      size.width * .75,
      .1,
    );
    final random = math.Random(7);
    for (var i = 0; i < 12; i++) {
      final x = random.nextDouble() * size.width;
      final turns = 1 + random.nextInt(3);
      final p = (random.nextDouble() + t * turns) % 1;
      final s = 2.0 + random.nextDouble() * 3.5;
      canvas.save();
      canvas.translate(x + math.sin(a * turns + i) * 14, size.height * (1 - p));
      canvas.rotate(math.pi / 4 + a * turns);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: s, height: s),
        Paint()
          ..color = const Color(
            0xFF9B6BFF,
          ).withValues(alpha: .55 * math.sin(p * math.pi)),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Ambient old) => old.t != t;
}

/// Entrada escalonada: aparece subiendo, más tarde cuanto mayor sea [order].
class Appear extends StatelessWidget {
  const Appear({super.key, this.order = 0, required this.child});
  final int order;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final delay = math.min(order, 8) * 70;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 480 + delay),
      curve: Interval(delay / (480 + delay), 1, curve: Curves.easeOutCubic),
      child: child,
      builder: (_, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, 26 * (1 - v)),
          child: child,
        ),
      ),
    );
  }
}

/// Se hunde al tocar.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child});
  final Widget child;
  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => setState(() => _down = true),
    onPointerUp: (_) => setState(() => _down = false),
    onPointerCancel: (_) => setState(() => _down = false),
    child: AnimatedScale(
      scale: _down ? .97 : 1,
      duration: const Duration(milliseconds: 120),
      child: widget.child,
    ),
  );
}

/// Panel de cristal sobrio: filo fino y, si destaca, un reflejo champán.
class GlowCard extends StatelessWidget {
  const GlowCard({
    super.key,
    required this.child,
    this.glow = false,
    this.padding = const EdgeInsets.all(22),
    this.accent = athoxPurple,
  });
  final Widget child;
  final bool glow;
  final EdgeInsets padding;
  final Color accent;
  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 400),
    padding: const EdgeInsets.all(.8),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          glow ? const Color(0x99E9D9B6) : const Color(0x2EFFFFFF),
          const Color(0x0AFFFFFF),
          accent.withValues(alpha: glow ? .7 : .14),
        ],
      ),
    ),
    child: Material(
      type: MaterialType.transparency,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(17),
          color: GlassScope.dark(context, const Color(0xE60B0B0E)),
        ),
        child: child,
      ),
    ),
  );
}

/// Barra con degradado que se llena y un destello que la recorre.
class GlowBar extends StatelessWidget {
  const GlowBar({
    super.key,
    required this.value,
    this.height = 10,
    this.colors = const [athoxPurple, Color(0xFFB79BFF)],
  });
  final double value;
  final double height;
  final List<Color> colors;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 900),
    curve: Curves.easeOutCubic,
    builder: (_, v, _) => Loop(
      duration: const Duration(milliseconds: 2600),
      builder: (_, t) => SizedBox(
        width: double.infinity,
        height: height,
        child: CustomPaint(painter: _Bar(v, t, colors)),
      ),
    ),
  );
}

class _Bar extends CustomPainter {
  const _Bar(this.value, this.t, this.colors);
  final double value, t;
  final List<Color> colors;
  @override
  void paint(Canvas canvas, Size size) {
    final r = Radius.circular(size.height / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, r),
      Paint()..color = const Color(0xFF26262C),
    );
    if (value <= 0) return;
    final rect = Rect.fromLTWH(
      0,
      0,
      math.max(size.height, size.width * value),
      size.height,
    );
    final fill = RRect.fromRectAndRadius(rect, r);
    canvas.drawRRect(
      fill,
      Paint()
        ..color = colors.first.withValues(alpha: .7)
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 7),
    );
    canvas.drawRRect(
      fill,
      Paint()..shader = LinearGradient(colors: colors).createShader(rect),
    );
    canvas.save();
    canvas.clipRRect(fill);
    final shine = Rect.fromLTWH(
      rect.width * (t * 1.8 - .4),
      0,
      46,
      size.height,
    );
    canvas.drawRect(
      shine,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x00FFFFFF), Color(0x88FFFFFF), Color(0x00FFFFFF)],
        ).createShader(shine),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Bar old) => old.value != value || old.t != t;
}

/// Número que cuenta hasta su valor.
class CountUp extends StatelessWidget {
  const CountUp(this.value, {super.key, this.style});
  final int value;
  final TextStyle? style;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: value.toDouble()),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 900),
    curve: Curves.easeOutCubic,
    builder: (_, v, _) => Text('${v.round()}', style: style),
  );
}

/// Cristal esmerilado para la barra inferior.
class Glass extends StatelessWidget {
  const Glass({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => GlassScope.of(context)
      ? Liquid(radius: 36, child: child)
      : ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xB3111114),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: const Color(0x22FFFFFF)),
              ),
              child: child,
            ),
          ),
        );
}

/// Explosión de rombos y «+XP» sobre un punto de la pantalla.
void showBurst(BuildContext context, Offset at, String text) {
  if (!ambientMotion || MediaQuery.disableAnimationsOf(context)) return;
  final overlay = Overlay.of(context, rootOverlay: true);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => Positioned.fill(
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1100),
          onEnd: () => entry.remove(),
          builder: (_, t, _) => CustomPaint(painter: _Burst(at, t, text)),
        ),
      ),
    ),
  );
  overlay.insert(entry);
}

class _Burst extends CustomPainter {
  const _Burst(this.at, this.t, this.text);
  final Offset at;
  final double t;
  final String text;
  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(3);
    final out = Curves.easeOutCubic.transform(t);
    canvas.drawCircle(
      at,
      90 * out,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * (1 - t)
        ..color = const Color(0xFFB79BFF).withValues(alpha: 1 - t),
    );
    for (var i = 0; i < 34; i++) {
      final a = random.nextDouble() * 2 * math.pi;
      final d = (50 + random.nextDouble() * 110) * out;
      final s = (4 + random.nextDouble() * 6) * (1 - t);
      canvas.save();
      canvas.translate(
        at.dx + math.cos(a) * d,
        at.dy + math.sin(a) * d + 90 * t * t,
      );
      canvas.rotate(t * 7 + i);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: s, height: s),
        Paint()..color = i % 3 == 0 ? Colors.white : athoxPurple,
      );
      canvas.restore();
    }
    final label = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w800,
          color: Colors.white.withValues(alpha: 1 - t * t),
          shadows: const [Shadow(color: athoxPurple, blurRadius: 16)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(
      canvas,
      Offset(
        (at.dx - label.width / 2).clamp(8, size.width - label.width - 8),
        at.dy - 40 - 70 * out,
      ),
    );
    label.dispose();
  }

  @override
  bool shouldRepaint(_Burst old) => old.t != t;
}
