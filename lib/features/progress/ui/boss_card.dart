import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/fx.dart';
import '../../../core/labels.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/extras.dart';

const bossColors = [
  Color(0xFF4FD1C5),
  Color(0xFFFF8A3D),
  Color(0xFFFF4D7D),
  Color(0xFFB8E04A),
];

class BossCard extends StatelessWidget {
  const BossCard({super.key, required this.boss});
  final WeeklyBoss boss;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final color = boss.beaten ? athoxPurple : bossColors[boss.index];
    // La clave cambia con cada golpe y relanza la sacudida.
    return TweenAnimationBuilder<double>(
      key: ValueKey(boss.damage),
      tween: Tween(begin: boss.damage > 0 ? 1 : 0, end: 0),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 650),
      builder: (_, hit, _) => Transform.translate(
        offset: Offset(math.sin(hit * 28) * 9 * hit, 0),
        child: GlowCard(
          accent: color,
          glow: boss.beaten,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SizedBox.square(
                    dimension: 82,
                    child: Loop(
                      duration: const Duration(seconds: 3),
                      builder: (_, t) => CustomPaint(
                        painter: MonsterPainter(t, color, boss.beaten, hit),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.weeklyBoss,
                          style: text.bodySmall?.copyWith(color: color),
                        ),
                        Text(
                          l.bossName(boss.index),
                          style: text.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${boss.remaining} / ${WeeklyBoss.hp} HP',
                          style: text.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              GlowBar(
                value: boss.remaining / WeeklyBoss.hp,
                colors: [color, Color.lerp(color, Colors.white, .5)!],
                height: 12,
              ),
              const SizedBox(height: 10),
              Text(
                boss.beaten
                    ? l.bossBeaten
                    : l.bossHp(boss.remaining, boss.daysLeft),
                style: text.bodySmall,
              ),
              if (boss.defeated > 0)
                Text(l.bossCount(boss.defeated), style: text.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bicho dibujado: flota, parpadea y se queda KO al derrotarlo.
class MonsterPainter extends CustomPainter {
  const MonsterPainter(this.t, this.color, this.beaten, this.hit);
  final double t, hit;
  final Color color;
  final bool beaten;
  @override
  void paint(Canvas canvas, Size size) {
    final a = t * 2 * math.pi;
    final c = size.center(Offset(0, 4 + math.sin(a) * 3));
    final r = size.width * .34;
    final body = Path();
    for (var i = 0; i <= 40; i++) {
      final angle = i / 40 * 2 * math.pi;
      final wobble = 1 + .09 * math.sin(angle * 6 + a * 2);
      final p = c + Offset(math.cos(angle), math.sin(angle)) * r * wobble;
      i == 0 ? body.moveTo(p.dx, p.dy) : body.lineTo(p.dx, p.dy);
    }
    for (final side in [-1.0, 1.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(c.dx + side * r * .8, c.dy - r * .5)
          ..lineTo(c.dx + side * r * 1.05, c.dy - r * 1.35)
          ..lineTo(c.dx + side * r * .3, c.dy - r * .9)
          ..close(),
        Paint()..color = color,
      );
    }
    canvas.drawPath(
      body,
      Paint()
        ..color = color.withValues(alpha: .6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 10),
    );
    canvas.drawPath(
      body,
      Paint()..color = Color.lerp(color, Colors.white, hit * .7)!,
    );
    final ink = Paint()
      ..color = Colors.black
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (final side in [-1.0, 1.0]) {
      final eye = c + Offset(side * r * .38, -r * .08);
      if (beaten) {
        const d = Offset(5, 5), e = Offset(5, -5);
        canvas.drawLine(eye - d, eye + d, ink);
        canvas.drawLine(eye - e, eye + e, ink);
      } else {
        final blink = t > .92 ? .15 : 1.0;
        canvas.drawOval(
          Rect.fromCenter(center: eye, width: 9, height: 12 * blink),
          ink,
        );
        canvas.drawLine(
          eye + Offset(side * 8, -12),
          eye + Offset(-side * 6, -7),
          ink,
        );
      }
    }
    canvas.drawArc(
      Rect.fromCenter(
        center: c + Offset(0, r * (beaten ? .55 : .42)),
        width: r * .8,
        height: r * .45,
      ),
      beaten ? math.pi : 0,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = Colors.black,
    );
  }

  @override
  bool shouldRepaint(MonsterPainter old) =>
      old.t != t || old.hit != hit || old.beaten != beaten;
}
