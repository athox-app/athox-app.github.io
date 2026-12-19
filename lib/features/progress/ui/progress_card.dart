import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/brand.dart';
import '../../../core/fx.dart';
import '../../../core/labels.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/extras.dart';
import '../domain/game.dart';

class ProgressCard extends StatelessWidget {
  const ProgressCard({super.key, required this.game});
  final GameState game;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final level = game.level;
    return GlowCard(
      glow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.level(level.level),
                      style: const TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -1.5,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: athoxPurple.withValues(alpha: .3),
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: athoxPurple),
                      ),
                      child: Text(
                        l.levelTitle(titleIndex(level.level)),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              SizedBox.square(
                dimension: 100,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: level.fraction),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 1100),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, _) => Loop(
                    duration: const Duration(seconds: 6),
                    builder: (_, t) => CustomPaint(
                      painter: _Ring(v, t),
                      child: Center(
                        child: Transform.translate(
                          offset: Offset(0, math.sin(t * 4 * math.pi) * 2.5),
                          child: const AthoxLogo(wordmark: false, size: 56),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Semantics(
            label: l.xpProgress(level.earned, level.required),
            child: GlowBar(value: level.fraction, height: 12),
          ),
          const SizedBox(height: 12),
          Text(
            l.xpProgress(level.earned, level.required),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Text(
            l.xpRemaining(level.required - level.earned),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _Ring extends CustomPainter {
  const _Ring(this.value, this.t);
  final double value, t;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(5);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..color = const Color(0xFF2A2A31);
    canvas.drawArc(rect, 0, 2 * math.pi, false, track);
    if (value > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * value,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF9B6BFF),
      );
    }
    final a = t * 2 * math.pi;
    canvas.drawCircle(
      rect.center + Offset(math.cos(a), math.sin(a)) * rect.width / 2,
      4,
      Paint()
        ..color = Colors.white
        ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 6),
    );
  }

  @override
  bool shouldRepaint(_Ring old) => old.value != value || old.t != t;
}
