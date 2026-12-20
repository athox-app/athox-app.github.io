import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/fx.dart';
import '../../../core/luxe.dart';
import '../../../core/theme.dart';
import '../../missions/domain/mission.dart';
import 'game_controller.dart';

const _moods = [
  ('Fatal', Color(0xFF6E7080)),
  ('Flojo', Color(0xFF5B84B8)),
  ('Normal', Color(0xFFB79BFF)),
  ('Bien', Color(0xFF3FBF8A)),
  ('Genial', Color(0xFFFFC94D)),
];

/// Un toque al día y, a fin de mes, se ve cómo has ido. No sale del móvil.
class MoodPage extends ConsumerWidget {
  const MoodPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final now = DateTime.now();
    final today = game.moods[dayKey(now)];
    final days = DateTime(now.year, now.month + 1, 0).day;
    final offset = DateTime(now.year, now.month).weekday - 1;
    final month = [
      for (var d = 1; d <= days; d++)
        game.moods[dayKey(DateTime(now.year, now.month, d))],
    ];
    final marked = month.whereType<int>().toList();
    final average = marked.isEmpty
        ? null
        : (marked.reduce((a, b) => a + b) / marked.length).round();
    return AmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(backgroundColor: Colors.transparent),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: [
              const Eyebrow('Diario de ánimo', color: champagne),
              const SizedBox(height: 8),
              const Text(
                '¿Cómo estás hoy?',
                style: TextStyle(fontSize: 34, fontWeight: FontWeight.w200),
              ),
              const SizedBox(height: 24),
              if (today != null && today <= 2) ...[
                OutlinedButton.icon(
                  onPressed: () => context.push('/support'),
                  icon: const Icon(CupertinoIcons.heart_fill),
                  label: const Text('No tienes que pasarlo solo'),
                ),
                const SizedBox(height: 20),
              ],
              Row(
                children: [
                  for (var i = 0; i < 5; i++)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: today == i + 1,
                        label: _moods[i].$1,
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            ref
                                .read(gameProvider.notifier)
                                .setMood(i + 1, DateTime.now());
                          },
                          child: Column(
                            children: [
                              AnimatedScale(
                                scale: today == i + 1 ? 1.2 : 1,
                                duration: const Duration(milliseconds: 350),
                                curve: Curves.easeOutBack,
                                child: CustomPaint(
                                  size: const Size.square(50),
                                  painter: _Face(i, today == i + 1),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _moods[i].$1,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 36),
              Eyebrow(DateFormat.yMMMM('es').format(now)),
              const SizedBox(height: 14),
              GridView.count(
                crossAxisCount: 7,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: [
                  for (var i = 0; i < offset; i++) const SizedBox(),
                  for (var d = 0; d < days; d++)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: month[d] == null
                            ? const Color(0x22FFFFFF)
                            : _moods[month[d]! - 1].$2,
                        border: d + 1 == now.day
                            ? Border.all(color: champagne, width: 2)
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          '${d + 1}',
                          style: TextStyle(
                            fontSize: 11,
                            color: month[d] == null ? athoxMuted : Colors.black,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                average == null
                    ? 'Marca cómo estás y aquí verás tu mes.'
                    : 'Tu mes va ${_moods[average - 1].$1.toLowerCase()}: '
                          '${marked.length} ${marked.length == 1 ? 'día anotado' : 'días anotados'}.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: athoxMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Face extends CustomPainter {
  const _Face(this.mood, this.on);
  final int mood;
  final bool on;
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final color = _moods[mood].$2;
    if (on) {
      canvas.drawCircle(
        c,
        r + 3,
        Paint()
          ..color = color.withValues(alpha: .7)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );
    }
    canvas.drawCircle(
      c,
      r,
      Paint()..color = on ? color : color.withValues(alpha: .35),
    );
    final ink = Paint()
      ..color = on ? const Color(0xFF15120C) : Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.6;
    for (final s in const [-1.0, 1.0]) {
      canvas.drawCircle(
        c + Offset(s * r * .32, -r * .18),
        2.4,
        Paint()..color = ink.color,
      );
    }
    // La boca va de triste (0) a enorme sonrisa (4).
    final curve = (mood - 2) * r * .24;
    final y = c.dy + r * .36 - curve / 3;
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - r * .36, y)
        ..quadraticBezierTo(c.dx, y + math.max(-r, curve), c.dx + r * .36, y),
      ink,
    );
  }

  @override
  bool shouldRepaint(_Face old) => old.on != on || old.mood != mood;
}
