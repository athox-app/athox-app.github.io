import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/fx.dart';
import '../../../core/labels.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../missions/domain/mission.dart';
import '../../progress/domain/extras.dart';
import '../../progress/domain/game.dart';

class ClassCard extends StatelessWidget {
  const ClassCard({super.key, required this.game});
  final GameState game;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final lifeClass = classFor(game);
    final values = LifeStat.values.map(game.statXp).toList();
    final top = math.max(100, values.reduce(math.max));
    return GlowCard(
      glow: lifeClass != null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.yourClass, style: text.bodySmall),
          const SizedBox(height: 4),
          Text(l.className(lifeClass), style: text.headlineMedium),
          const SizedBox(height: 4),
          Text(l.classBody(lifeClass), style: text.bodySmall),
          const SizedBox(height: 16),
          SizedBox(
            height: 240,
            child: ExcludeSemantics(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 1300),
                curve: Curves.elasticOut,
                builder: (context, grow, _) => CustomPaint(
                  painter: _Radar(
                    [for (final v in values) v / top * grow],
                    [for (final s in LifeStat.values) l.stat(s)],
                    MediaQuery.textScalerOf(context),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Radar extends CustomPainter {
  const _Radar(this.values, this.labels, this.scaler);
  final List<double> values;
  final List<String> labels;
  final TextScaler scaler;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + 6);
    final radius = math.min(size.width / 2 - 56, size.height / 2 - 28);
    Offset point(int i, double v) {
      final a = -math.pi / 2 + i * 2 * math.pi / 5;
      return center + Offset(math.cos(a), math.sin(a)) * radius * v;
    }

    Path polygon(double Function(int) v) =>
        Path()..addPolygon([for (var i = 0; i < 5; i++) point(i, v(i))], true);

    final grid = Paint()
      ..color = const Color(0xFF2E2E33)
      ..style = PaintingStyle.stroke;
    for (var ring = 1; ring <= 4; ring++) {
      canvas.drawPath(polygon((_) => ring / 4), grid);
    }
    for (var i = 0; i < 5; i++) {
      canvas.drawLine(center, point(i, 1), grid);
    }
    final shape = polygon((i) => math.max(.04, values[i]));
    canvas.drawPath(shape, Paint()..color = athoxPurple.withValues(alpha: .45));
    canvas.drawPath(
      shape,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    for (var i = 0; i < 5; i++) {
      final label = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: const TextStyle(color: athoxMuted, fontSize: 12),
        ),
        textDirection: TextDirection.ltr,
        textScaler: scaler.clamp(maxScaleFactor: 1.3),
      )..layout();
      final p = point(i, 1.22);
      final x = (p.dx - label.width / 2).clamp(0.0, size.width - label.width);
      label.paint(canvas, Offset(x, p.dy - label.height / 2));
      label.dispose();
    }
  }

  @override
  bool shouldRepaint(_Radar old) => true;
}
