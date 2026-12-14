import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/brand.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';

Future<void> showLevelUp(BuildContext context, int level) => showDialog<void>(
  context: context,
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
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.disableAnimationsOf(context)) _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      backgroundColor: athoxSurface,
      content: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (_, _) =>
                    CustomPaint(painter: _Confetti(_controller.value)),
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 20),
              const AthoxLogo(wordmark: false, size: 72),
              const SizedBox(height: 24),
              Text(
                l.levelUp,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Text(
                l.level(widget.level),
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 12),
              Text(l.levelUpBody, textAlign: TextAlign.center),
            ],
          ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.continueAction),
        ),
      ],
    );
  }
}

class _Confetti extends CustomPainter {
  _Confetti(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final random = math.Random(19);
    for (var i = 0; i < 32; i++) {
      final startX = random.nextDouble() * size.width;
      final speed = .5 + random.nextDouble();
      final x = startX + math.sin(t * 5 + i) * 22;
      final y = -20 + t * (size.height + 40) * speed;
      final paint = Paint()
        ..color = (i.isEven ? athoxPurple : Colors.white).withValues(
          alpha: 1 - t,
        );
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * 8 + i);
      canvas.drawRect(const Rect.fromLTWH(-2, -4, 4, 8), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Confetti oldDelegate) => oldDelegate.t != t;
}
