import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/brand.dart';
import '../../../core/fx.dart';
import '../../../core/labels.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/extras.dart';

Future<void> showLevelUp(BuildContext context, int level) => showDialog<void>(
  context: context,
  barrierColor: const Color(0xEE000000),
  builder: (_) => LevelCelebration(level: level),
);

class LevelCelebration extends StatefulWidget {
  const LevelCelebration({super.key, required this.level});
  final int level;
  @override
  State<LevelCelebration> createState() => _LevelCelebrationState();
}

class _LevelCelebrationState extends State<LevelCelebration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  );
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
    } else if (!_c.isAnimating && _c.value == 0) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double _step(double a, double b, [Curve curve = Curves.easeOutCubic]) =>
      curve.transform(((_c.value - a) / (b - a)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Dialog.fullscreen(
      backgroundColor: Colors.transparent,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => CustomPaint(
          painter: _Party(_c.value),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomPaint(
                      size: const Size.square(150),
                      painter: AthoxSymbol(
                        outer: _step(0, .2),
                        inner: _step(.06, .26),
                        diamond: _step(.2, .36, Curves.easeOutBack),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      l.levelUp,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Transform.scale(
                      scale: _step(.1, .4, Curves.elasticOut),
                      child: Text(
                        l.level(widget.level),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 54,
                          fontWeight: FontWeight.w800,
                          shadows: [Shadow(color: athoxPurple, blurRadius: 30)],
                        ),
                      ),
                    ),
                    Text(
                      l.levelTitle(titleIndex(widget.level)),
                      style: const TextStyle(
                        fontSize: 20,
                        letterSpacing: 3,
                        color: Color(0xFFB79BFF),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(l.levelUpBody, textAlign: TextAlign.center),
                    const SizedBox(height: 32),
                    Pressable(
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(l.continueAction),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Party extends CustomPainter {
  const _Party(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * .38);
    final fade = math.min(1.0, t * 4);
    final rays = Paint()
      ..shader = RadialGradient(
        colors: [
          athoxPurple.withValues(alpha: .55 * fade),
          athoxPurple.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: size.height * .5));
    for (var i = 0; i < 14; i++) {
      final a = i / 14 * 2 * math.pi + t * 1.2;
      Offset ray(double angle) =>
          center + Offset(math.cos(angle), math.sin(angle)) * size.height;
      canvas.drawPath(
        Path()..addPolygon([center, ray(a), ray(a + .18)], true),
        rays,
      );
    }
    final random = math.Random(19);
    const colors = [
      athoxPurple,
      Color(0xFFB79BFF),
      Colors.white,
      Color(0xFFFFD166),
    ];
    for (var i = 0; i < 130; i++) {
      final angle = -math.pi / 2 + (random.nextDouble() - .5) * 2.4;
      final speed = size.height * (.5 + random.nextDouble() * .9);
      final time = t * 2.4;
      final p =
          center +
          Offset(
            math.cos(angle) * speed * time * .5,
            math.sin(angle) * speed * time + size.height * .55 * time * time,
          );
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(t * 20 + i);
      canvas.drawPath(
        Path()..addPolygon(const [
          Offset(0, -6),
          Offset(4, 0),
          Offset(0, 6),
          Offset(-4, 0),
        ], true),
        Paint()..color = colors[i % 4].withValues(alpha: 1 - t),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Party old) => old.t != t;
}
