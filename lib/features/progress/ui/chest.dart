import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/fx.dart';
import '../../../core/luxe.dart';
import '../domain/cosmetics.dart';
import '../domain/game.dart';
import 'game_controller.dart';

/// El cofre del día: cerrado mientras queden misiones diarias.
class ChestBanner extends ConsumerWidget {
  const ChestBanner({super.key, required this.game, required this.now});
  final GameState game;
  final DateTime now;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ready = game.canOpenChest(now);
    final opened = game.openedChest(now);
    final left = game.missions
        .where((m) => game.countsForChest(m) && !game.isDone(m, now))
        .length;
    return Semantics(
      button: ready,
      child: GestureDetector(
        onTap: ready
            ? () => showDialog<void>(
                context: context,
                barrierColor: Colors.black.withValues(alpha: .93),
                builder: (_) => const _ChestOpening(),
              )
            : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          padding: const EdgeInsets.fromLTRB(14, 10, 22, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            gradient: LinearGradient(
              colors: [
                champagne.withValues(alpha: ready ? .32 : .08),
                const Color(0xE60C0C11),
              ],
            ),
          ),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 62,
                child: Loop(
                  duration: const Duration(seconds: 2),
                  builder: (_, t) => CustomPaint(
                    painter: _Chest(
                      open: opened ? 1 : 0,
                      shake: ready ? math.sin(t * math.pi * 8) * (1 - t) : 0,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  opened
                      ? 'Cofre abierto. Mañana hay otro.'
                      : ready
                      ? '¡Tu cofre está listo! Tócalo.'
                      : 'Cofre del día: te faltan $left',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChestOpening extends ConsumerStatefulWidget {
  const _ChestOpening();
  @override
  ConsumerState<_ChestOpening> createState() => _ChestOpeningState();
}

class _ChestOpeningState extends ConsumerState<_ChestOpening>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );
  ChestPrize? _prize;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    try {
      final prize = await ref
          .read(gameProvider.notifier)
          .openChest(DateTime.now());
      if (!mounted) return;
      setState(() => _prize = prize);
      await _c.forward();
      HapticFeedback.heavyImpact();
    } catch (_) {
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: AnimatedBuilder(
      animation: _c,
      builder: (_, _) {
        final t = _c.value;
        final open = Curves.elasticOut.transform(((t - .5) * 2).clamp(0, 1));
        final prize = _prize;
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox.square(
              dimension: 260,
              child: CustomPaint(
                painter: _Chest(
                  open: open,
                  shake: t < .5 ? math.sin(t * 90) * t * 2 : 0,
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (prize != null && t > .6) ...[
              Appear(
                child: Text(
                  '+${prize.coins}',
                  style: const TextStyle(
                    fontSize: 80,
                    fontWeight: FontWeight.w100,
                    color: champagne,
                  ),
                ),
              ),
              const Appear(order: 1, child: Eyebrow('monedas')),
              if (prize.item != null)
                Appear(
                  order: 3,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 18),
                    child: Text(
                      '¡Premio raro: ${prize.item!.label}!',
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                ),
              const SizedBox(height: 32),
              Appear(
                order: 4,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Genial'),
                ),
              ),
            ],
          ],
        );
      },
    ),
  );
}

class _Chest extends CustomPainter {
  const _Chest({required this.open, required this.shake});
  final double open, shake;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    canvas.translate(50, 60);
    canvas.rotate(shake * .12);
    if (open > 0) {
      for (var i = 0; i < 9; i++) {
        final a = -math.pi + (i + .5) * math.pi / 9;
        canvas.drawLine(
          Offset.zero,
          Offset(math.cos(a), math.sin(a)) * 55 * open.clamp(0, 1),
          Paint()
            ..color = champagne.withValues(alpha: .35)
            ..strokeWidth = 5
            ..strokeCap = StrokeCap.round,
        );
      }
    }
    final wood = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF7B3DFF), Color(0xFF2B0B72)],
      ).createShader(const Rect.fromLTWH(-32, -30, 64, 56));
    final trim = Paint()
      ..color = champagne
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    final base = RRect.fromLTRBAndCorners(
      -30,
      0,
      30,
      26,
      bottomLeft: const Radius.circular(9),
      bottomRight: const Radius.circular(9),
    );
    canvas.drawRRect(base, wood);
    canvas.drawRRect(base, trim);
    canvas.save();
    canvas.translate(-30, 0);
    canvas.rotate(-open * .75);
    final lid = RRect.fromLTRBAndCorners(
      0,
      -22,
      60,
      0,
      topLeft: const Radius.circular(22),
      topRight: const Radius.circular(22),
    );
    canvas.drawRRect(lid, wood);
    canvas.drawRRect(lid, trim);
    canvas.restore();
    canvas.drawCircle(const Offset(0, 6), 5.5, Paint()..color = champagne);
  }

  @override
  bool shouldRepaint(_Chest old) => old.open != open || old.shake != shake;
}
