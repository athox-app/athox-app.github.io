import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/fx.dart';
import '../../../core/luxe.dart';
import '../../../core/theme.dart';
import '../domain/cosmetics.dart';
import '../domain/game.dart';
import 'game_controller.dart';

const _rarity = {
  Rarity.common: ('COMÚN', Color(0xFFB9BDC9)),
  Rarity.rare: ('RARO', Color(0xFF4FA8FF)),
  Rarity.epic: ('ÉPICO', Color(0xFFB266FF)),
  Rarity.legendary: ('LEGENDARIO', Color(0xFFFFC94D)),
};

/// El cofre del día, con la racha que lo mejora y el camino al cofre dorado.
class ChestBanner extends StatelessWidget {
  const ChestBanner({super.key, required this.game, required this.now});
  final GameState game;
  final DateTime now;
  @override
  Widget build(BuildContext context) {
    final ready = game.canOpenChest(now);
    final opened = game.openedChest(now);
    final daily = game.missions.where(game.countsForChest);
    final left = daily.where((m) => !game.isDone(m, now)).length;
    final golden = game.chestsToGolden == 1 && !opened;
    final filled = GameState.goldenEvery - game.chestsToGolden;
    final bonus = game.chestBonus(now);
    final accent = golden ? _rarity[Rarity.legendary]!.$2 : champagne;
    return Semantics(
      button: ready,
      child: GestureDetector(
        onTap: ready
            ? () => showGeneralDialog<void>(
                context: context,
                barrierColor: Colors.black.withValues(alpha: .95),
                transitionDuration: const Duration(milliseconds: 300),
                pageBuilder: (_, _, _) => const ChestOpening(),
              )
            : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          padding: const EdgeInsets.fromLTRB(16, 14, 22, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(44),
            gradient: LinearGradient(
              colors: [
                accent.withValues(alpha: ready ? .34 : .09),
                const Color(0xE60C0C11),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: ready ? .3 : 0),
                blurRadius: 30,
              ),
            ],
          ),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 72,
                child: Loop(
                  duration: const Duration(seconds: 2),
                  builder: (_, t) => CustomPaint(
                    painter: ChestPainter(
                      color: accent,
                      open: opened ? 1 : 0,
                      shake: ready ? math.sin(t * math.pi * 10) * (1 - t) : 0,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      opened
                          ? 'Cofre abierto'
                          : golden
                          ? 'Cofre dorado'
                          : 'Cofre del día',
                      style: const TextStyle(fontSize: 18),
                    ),
                    Text(
                      opened
                          ? 'Vuelve mañana: tu racha lo hará mejor.'
                          : ready
                          ? '¡Listo! Tócalo para abrirlo.'
                          : left == 1
                          ? 'Te falta 1 misión diaria'
                          : 'Te faltan $left misiones diarias',
                      style: const TextStyle(color: athoxMuted, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 5,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        for (var i = 0; i < GameState.goldenEvery; i++)
                          Diamond(
                            color: i < filled ? champagne : Colors.white24,
                          ),
                        if (bonus > 0 && !opened)
                          Text(
                            '  +$bonus % racha',
                            style: const TextStyle(
                              color: champagne,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tres toques para romper el cierre; el tercero lo abre.
class ChestOpening extends ConsumerStatefulWidget {
  const ChestOpening({super.key});
  @override
  ConsumerState<ChestOpening> createState() => _ChestOpeningState();
}

class _ChestOpeningState extends ConsumerState<ChestOpening>
    with TickerProviderStateMixin {
  late final AnimationController _hit = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );
  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  int _taps = 0;
  bool _busy = false;
  ChestPrize? _prize;

  Future<void> _tap() async {
    if (_busy || _prize != null) return;
    HapticFeedback.mediumImpact();
    setState(() => _taps++);
    _hit.forward(from: 0);
    if (_taps < 3) return;
    _busy = true;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final prize = await ref
          .read(gameProvider.notifier)
          .openChest(DateTime.now());
      if (!mounted) return;
      if (prize == null) return navigator.pop();
      setState(() => _prize = prize);
      HapticFeedback.heavyImpact();
      _open.forward();
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('No se ha podido abrir el cofre.')),
      );
      if (mounted) navigator.pop();
    }
  }

  @override
  void dispose() {
    _hit.dispose();
    _open.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prize = _prize;
    final (label, color) = prize == null
        ? ('', champagne)
        : _rarity[prize.rarity]!;
    return Material(
      color: const Color(0xFA050408),
      child: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _tap,
          child: AnimatedBuilder(
            animation: Listenable.merge([_hit, _open]),
            builder: (_, _) {
              final t = _open.value;
              final jolt =
                  math.sin(_hit.value * math.pi * 8) *
                  (1 - _hit.value) *
                  (.6 + _taps * .5);
              return Stack(
                children: [
                  if (prize != null)
                    Positioned.fill(
                      child: CustomPaint(painter: _Rays(t, color)),
                    ),
                  Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox.square(
                            dimension: 240,
                            child: CustomPaint(
                              painter: ChestPainter(
                                color: color,
                                open: Curves.elasticOut.transform(
                                  (t * 1.6).clamp(0, 1),
                                ),
                                shake: jolt,
                                cracks: _taps,
                              ),
                            ),
                          ),
                          if (prize == null) ...[
                            const SizedBox(height: 24),
                            Text(
                              _taps == 0
                                  ? 'Te lo has ganado.\nTócalo 3 veces.'
                                  : _taps == 1
                                  ? 'Otra vez…'
                                  : '¡Una más!',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w200,
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Luego'),
                            ),
                          ] else
                            _reveal(prize, label, color, t),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _reveal(ChestPrize prize, String label, Color color, double t) {
    final shown = Curves.easeOutCubic.transform(((t - .2) * 1.6).clamp(0, 1));
    return Opacity(
      opacity: shown,
      child: Transform.translate(
        offset: Offset(0, 30 * (1 - shown)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              Eyebrow(label, color: color),
              Text(
                '+${(prize.coins * shown).round()}',
                style: TextStyle(
                  fontSize: 84,
                  fontWeight: FontWeight.w100,
                  color: color,
                ),
              ),
              const Eyebrow('monedas'),
              if (prize.bonus > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('Incluye +${prize.bonus} % por tu racha'),
                ),
              if (prize.item != null)
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Text(
                    'Nuevo en tu armario: ${prize.item!.label}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              const SizedBox(height: 18),
              const Text(
                'Hoy has cumplido contigo. Así se construye tu mejor versión.',
                textAlign: TextAlign.center,
                style: TextStyle(color: athoxMuted),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Seguir'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Explosión de luz y monedas detrás del cofre.
class _Rays extends CustomPainter {
  const _Rays(this.t, this.color);
  final double t;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * .32);
    final grow = Curves.easeOutCubic.transform((t * 2).clamp(0, 1));
    canvas.drawCircle(
      c,
      size.width * grow,
      Paint()
        ..shader =
            RadialGradient(
              colors: [color.withValues(alpha: .4), color.withValues(alpha: 0)],
            ).createShader(
              Rect.fromCircle(
                center: c,
                radius: math.max(1, size.width * grow),
              ),
            ),
    );
    for (var i = 0; i < 14; i++) {
      final a = i * math.pi / 7 + t * .5;
      canvas.drawPath(
        Path()
          ..moveTo(c.dx, c.dy)
          ..lineTo(
            c.dx + math.cos(a - .05) * size.height * grow,
            c.dy + math.sin(a - .05) * size.height * grow,
          )
          ..lineTo(
            c.dx + math.cos(a + .05) * size.height * grow,
            c.dy + math.sin(a + .05) * size.height * grow,
          )
          ..close(),
        Paint()..color = color.withValues(alpha: .09),
      );
    }
    for (var i = 0; i < 40; i++) {
      final a = i * 2.39996;
      final speed = 130 + (i % 7) * 34.0;
      final at =
          c +
          Offset(math.cos(a), math.sin(a)) * speed * t +
          Offset(0, 320 * t * t);
      canvas.drawOval(
        Rect.fromCenter(
          center: at,
          width: 10 * math.cos(t * 12 + i).abs() + 2,
          height: 10,
        ),
        Paint()
          ..color = (i.isEven ? color : champagne).withValues(alpha: 1 - t),
      );
    }
  }

  @override
  bool shouldRepaint(_Rays old) => old.t != t || old.color != color;
}

class ChestPainter extends CustomPainter {
  const ChestPainter({
    required this.color,
    required this.open,
    required this.shake,
    this.cracks = 0,
  });
  final Color color;
  final double open, shake;
  final int cracks;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    canvas.translate(50, 60);
    canvas.drawOval(
      const Rect.fromLTRB(-34, 24, 34, 33),
      Paint()..color = Colors.black54,
    );
    canvas.rotate(shake * .1);
    final wood = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF8A4DFF), Color(0xFF240862)],
      ).createShader(const Rect.fromLTWH(-32, -30, 64, 58));
    Paint line(double width, [Color? c]) => Paint()
      ..color = c ?? color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width;
    final base = RRect.fromLTRBAndCorners(
      -30,
      0,
      30,
      26,
      bottomLeft: const Radius.circular(9),
      bottomRight: const Radius.circular(9),
    );
    if (open > 0) {
      canvas.drawOval(
        const Rect.fromLTRB(-30, -14, 30, 10),
        Paint()
          ..color = color.withValues(alpha: .9)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
    }
    canvas.drawRRect(base, wood);
    canvas.drawRRect(base, line(2.4));
    for (final x in const [-17.0, 17.0]) {
      canvas.drawLine(Offset(x, 1), Offset(x, 25), line(2));
    }
    canvas.save();
    canvas.translate(-30, 0);
    canvas.rotate(-open * .8);
    final lid = RRect.fromLTRBAndCorners(
      0,
      -22,
      60,
      0,
      topLeft: const Radius.circular(22),
      topRight: const Radius.circular(22),
    );
    canvas.drawRRect(lid, wood);
    canvas.drawRRect(lid, line(2.4));
    for (final x in const [13.0, 47.0]) {
      canvas.drawLine(Offset(x, -20), Offset(x, -1), line(2));
    }
    canvas.restore();
    // Grietas de luz que aparecen con cada toque.
    if (open == 0) {
      const paths = [
        [Offset(-6, 2), Offset(-12, 9), Offset(-8, 15), Offset(-13, 22)],
        [Offset(7, 1), Offset(13, 8), Offset(9, 13), Offset(15, 20)],
        [Offset(-2, -3), Offset(5, -10), Offset(1, -15), Offset(8, -20)],
      ];
      for (var i = 0; i < math.min(cracks, 3); i++) {
        final p = Path()..addPolygon(paths[i], false);
        canvas.drawPath(
          p,
          line(3, Colors.white)
            ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 3),
        );
      }
    }
    canvas.save();
    canvas.translate(0, 5 + open * 6);
    canvas.drawPath(
      Path()
        ..moveTo(0, -7)
        ..lineTo(6, 0)
        ..lineTo(0, 7)
        ..lineTo(-6, 0)
        ..close(),
      Paint()..color = color,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(ChestPainter old) =>
      old.open != open ||
      old.shake != shake ||
      old.cracks != cracks ||
      old.color != color;
}
