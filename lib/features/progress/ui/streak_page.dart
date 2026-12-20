import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/fx.dart';
import '../../../core/luxe.dart';
import '../../../core/page.dart';
import '../../../core/theme.dart';
import '../../missions/domain/mission.dart';
import '../domain/game.dart';
import 'game_controller.dart';

/// La racha como una llama que crece, y los escudos que la protegen.
class StreakPage extends ConsumerWidget {
  const StreakPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final now = DateTime.now();
    final streak = game.streak(now);
    final today = dayKey(now);
    final alive = game.completions.any((c) => c.day == today);
    final left = GameState.shieldEvery - streak.current % GameState.shieldEvery;
    final done = {for (final c in game.completions) c.day};
    return AthoxPage(
      eyebrow: 'No la dejes apagar',
      title: 'Tu racha',
      children: [
        SizedBox(
          height: 250,
          child: Loop(
            duration: const Duration(seconds: 3),
            builder: (_, t) => CustomPaint(
              painter: _Flame(
                t,
                streak.current == 0
                    ? 0
                    : .45 + math.min(streak.current, 30) / 55,
                alive,
              ),
            ),
          ),
        ),
        Center(
          child: Text(
            '${streak.current}',
            style: const TextStyle(
              fontSize: 72,
              fontWeight: FontWeight.w100,
              height: 1,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          streak.current == 0
              ? 'Cumple una misión hoy y enciéndela.'
              : alive
              ? 'Hoy ya está a salvo. Récord: ${streak.best} ${streak.best == 1 ? 'día' : 'días'}.'
              : 'Cumple algo antes de medianoche o se apaga.',
          textAlign: TextAlign.center,
          style: TextStyle(color: alive ? athoxMuted : champagne),
        ),
        const SizedBox(height: 28),
        const Eyebrow('Escudos'),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < GameState.maxShields; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Icon(
                  i < game.shields
                      ? CupertinoIcons.shield_fill
                      : CupertinoIcons.shield,
                  size: 46,
                  color: i < game.shields ? champagne : Colors.white24,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          game.shields == GameState.maxShields
              ? 'Tienes el máximo. Saltan solos si fallas un día.'
              : 'Ganas uno en $left ${left == 1 ? 'día' : 'días'} seguidos. '
                    'Saltan solos si fallas un día.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: athoxMuted),
        ),
        const SizedBox(height: 28),
        const Eyebrow('Últimos 28 días'),
        const SizedBox(height: 14),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          alignment: WrapAlignment.center,
          children: [
            for (var i = 27; i >= 0; i--)
              Builder(
                builder: (_) {
                  final day = dayKey(civilDay(now).subtract(Duration(days: i)));
                  return Diamond(
                    size: 18,
                    color: done.contains(day)
                        ? const Color(0xFFFF7A1A)
                        : game.frozen.contains(day)
                        ? champagne
                        : Colors.white12,
                  );
                },
              ),
          ],
        ),
      ],
    );
  }
}

class _Flame extends CustomPainter {
  const _Flame(this.t, this.power, this.alive);
  final double t, power;
  final bool alive;

  @override
  void paint(Canvas canvas, Size size) {
    final base = Offset(size.width / 2, size.height - 12);
    if (power == 0) {
      canvas.drawOval(
        Rect.fromCenter(center: base, width: 90, height: 16),
        Paint()..color = Colors.white12,
      );
      return;
    }
    final h = size.height * .92 * math.min(power, 1);
    final glow = alive ? 1.0 : .55;
    canvas.drawCircle(
      base.translate(0, -h * .4),
      h * .6,
      Paint()
        ..color = const Color(0xFFFF5A1F).withValues(alpha: .28 * glow)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 50),
    );
    void tongue(double scale, Color color, double phase) {
      final sway = math.sin((t + phase) * math.pi * 2) * h * .06;
      final height =
          h * scale * (1 + .05 * math.sin((t * 3 + phase) * math.pi * 2));
      final w = height * .34;
      final path = Path()
        ..moveTo(base.dx, base.dy)
        ..cubicTo(
          base.dx - w * 1.5,
          base.dy,
          base.dx - w,
          base.dy - height * .55,
          base.dx + sway,
          base.dy - height,
        )
        ..cubicTo(
          base.dx + w * .4,
          base.dy - height * .6,
          base.dx + w * 1.6,
          base.dy - height * .3,
          base.dx,
          base.dy,
        );
      canvas.drawPath(path, Paint()..color = color.withValues(alpha: glow));
    }

    tongue(1, const Color(0xFFE8420C), 0);
    tongue(.72, const Color(0xFFFF8A1A), .33);
    tongue(.45, const Color(0xFFFFD36B), .66);
    for (var i = 0; i < 10; i++) {
      final p = (t + i / 10) % 1;
      canvas.drawCircle(
        base.translate(math.sin(i * 2.4 + p * 6) * h * .3, -h * (.3 + p * .75)),
        2.4 * (1 - p),
        Paint()..color = const Color(0xFFFFC15A).withValues(alpha: 1 - p),
      );
    }
  }

  @override
  bool shouldRepaint(_Flame old) =>
      old.t != t || old.power != power || old.alive != alive;
}
