import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/character.dart';
import '../../../core/coin.dart';
import '../../../core/fx.dart';
import '../../../core/liquid.dart';
import '../../../core/luxe.dart';
import '../../../core/theme.dart';
import '../../../core/toast.dart';
import '../domain/extras.dart';
import '../domain/world.dart';
import 'game_controller.dart';

/// La habitación empieza hecha un desastre y se amuebla con monedas.
class RoomPage extends ConsumerWidget {
  const RoomPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final have = furniture.where((f) => game.owned.contains(f.id)).length;
    final form = decayedForm(game.xp, idleDays(game, DateTime.now()));
    return AmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          actions: [
            const Coin(size: 24, spin: true),
            Padding(
              padding: const EdgeInsets.only(left: 6, right: 20),
              child: Text(
                '${game.coins}',
                style: const TextStyle(color: champagne, fontSize: 18),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(36),
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: Loop(
                      duration: const Duration(seconds: 4),
                      builder: (_, t) => CustomPaint(
                        painter: _Room(game.owned.toSet(), t),
                        child: Align(
                          alignment: const Alignment(.05, .85),
                          child: FractionallySizedBox(
                            heightFactor: .62,
                            child: AspectRatio(
                              aspectRatio: 200 / 260,
                              child: CustomPaint(
                                painter: CharacterPainter(
                                  form,
                                  t,
                                  0,
                                  game.style,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                have == furniture.length
                    ? 'Tu habitación está impecable.'
                    : 'Habitación: $have de ${furniture.length}',
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: GlowBar(value: have / furniture.length, height: 4),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    for (final f in furniture)
                      _Row(
                        item: f,
                        owned: game.owned.contains(f.id),
                        affordable: game.coins >= f.price,
                        onBuy: () async {
                          final overlay = Overlay.of(
                            context,
                            rootOverlay: true,
                          );
                          if (game.coins < f.price) {
                            return showToast(
                              overlay,
                              'Te faltan ${f.price - game.coins} monedas',
                              body: 'Cumple misiones y abre tu cofre.',
                            );
                          }
                          HapticFeedback.mediumImpact();
                          await ref.read(gameProvider.notifier).buy(f.id);
                          showToast(
                            overlay,
                            '${f.label} en tu habitación',
                            tone: Tone.badge,
                          );
                        },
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

class _Row extends StatelessWidget {
  const _Row({
    required this.item,
    required this.owned,
    required this.affordable,
    required this.onBuy,
  });
  final Furniture item;
  final bool owned, affordable;
  final VoidCallback onBuy;
  @override
  Widget build(BuildContext context) => Semantics(
    button: !owned,
    child: GestureDetector(
      onTap: owned ? null : onBuy,
      child: Liquid(
        radius: 99,
        margin: const EdgeInsets.only(bottom: 10),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 16, 20, 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            gradient: LinearGradient(
              colors: [
                (owned ? athoxPurple : champagne).withValues(
                  alpha: owned || affordable ? .26 : .06,
                ),
                GlassScope.dark(context),
              ],
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(item.label, style: const TextStyle(fontSize: 16)),
              ),
              if (owned)
                const Text('En casa', style: TextStyle(color: athoxMuted))
              else ...[
                const Coin(size: 18),
                const SizedBox(width: 6),
                Text('${item.price}', style: const TextStyle(color: champagne)),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

/// Lienzo de 400×300.
class _Room extends CustomPainter {
  const _Room(this.owned, this.t);
  final Set<String> owned;
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 400, size.height / 300);
    final tidy =
        furniture.where((f) => owned.contains(f.id)).length / furniture.length;
    bool has(String id) => owned.contains('room_$id');
    Paint fill(int c) => Paint()..color = Color(c);
    Color mix(int bad, int good) => Color.lerp(Color(bad), Color(good), tidy)!;
    void box(double x, double y, double w, double h, int c, [double r = 6]) =>
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, w, h),
            Radius.circular(r),
          ),
          fill(c),
        );
    void line(Offset a, Offset b, Color c, double w) => canvas.drawLine(
      a,
      b,
      Paint()
        ..color = c
        ..strokeWidth = w
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 400, 220),
      Paint()..color = mix(0xFF35342F, 0xFF241B4A),
    );
    canvas.drawRect(
      const Rect.fromLTWH(0, 220, 400, 80),
      Paint()..color = mix(0xFF2A241E, 0xFF5A3E2B),
    );

    if (has('window')) {
      box(150, 22, 110, 100, 0xFFE9D9B6, 50);
      box(156, 28, 98, 88, 0xFF12204A, 46);
      canvas.drawCircle(const Offset(228, 55), 13, fill(0xFFFFF1B8));
      for (final (x, y) in const [
        (175.0, 50.0),
        (195.0, 75.0),
        (240.0, 92.0),
      ]) {
        canvas.drawCircle(
          Offset(x, y),
          1.5 + math.sin(t * math.pi * 2 + x).abs(),
          fill(0xFFFFFFFF),
        );
      }
    }
    if (has('poster')) {
      box(34, 36, 62, 82, 0xFF0B0A12);
      canvas.drawPath(
        Path()..addPolygon(const [
          Offset(65, 52),
          Offset(84, 78),
          Offset(65, 104),
          Offset(46, 78),
        ], true),
        fill(0xFF5B16E8),
      );
    }
    if (has('shelf')) {
      box(292, 62, 92, 7, 0xFFB7813F, 3);
      for (final x in const [304.0, 334.0, 364.0]) {
        canvas.drawCircle(Offset(x, 42), 10, fill(0xFFF2B93B));
        box(x - 3, 50, 6, 12, 0xFFF2B93B, 1);
      }
    }
    if (has('lights')) {
      for (var i = 0; i <= 16; i++) {
        final x = i * 25.0;
        final y = 6 + math.sin(i / 4 * math.pi).abs() * 10;
        canvas.drawCircle(
          Offset(x, y),
          3.5,
          fill(i.isEven ? 0xFFFFE08A : 0xFFFF8AC0)
            ..color = (i.isEven ? champagne : const Color(0xFFFF8AC0))
                .withValues(alpha: .5 + .5 * math.sin(t * 6.28 + i).abs()),
        );
      }
    }
    if (has('rug')) {
      canvas.drawOval(const Rect.fromLTWH(110, 252, 190, 40), fill(0xFF7A2342));
      canvas.drawOval(const Rect.fromLTWH(130, 259, 150, 26), fill(0xFFE9D9B6));
    }
    // La cama: deshecha hasta que se compra.
    box(8, 205, 112, 40, 0xFF4A3527);
    if (has('bed')) {
      box(12, 190, 104, 28, 0xFF5B16E8, 12);
      box(16, 180, 34, 18, 0xFFF4F2EC, 9);
    } else {
      canvas.drawPath(
        Path()
          ..moveTo(10, 210)
          ..quadraticBezierTo(30, 172, 56, 204)
          ..quadraticBezierTo(80, 180, 96, 208)
          ..quadraticBezierTo(126, 200, 128, 250)
          ..lineTo(70, 218)
          ..close(),
        fill(0xFF5D5A52),
      );
    }
    if (has('desk')) {
      box(286, 176, 108, 10, 0xFFB7813F, 3);
      box(294, 186, 8, 52, 0xFF7A5228, 2);
      box(378, 186, 8, 52, 0xFF7A5228, 2);
      box(316, 140, 52, 34, 0xFF111118);
      box(321, 144, 42, 26, 0xFF4FA8FF, 3);
    }
    if (has('console')) {
      box(292, 214, 60, 18, 0xFF15141C, 8);
      canvas.drawCircle(const Offset(306, 223), 4, fill(0xFF5B16E8));
      canvas.drawCircle(const Offset(338, 223), 4, fill(0xFFFF4D7D));
    }
    if (has('lamp')) {
      canvas.drawCircle(
        const Offset(134, 122),
        44,
        Paint()
          ..color = const Color(0x55FFE08A)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22),
      );
      line(const Offset(134, 130), const Offset(134, 236), champagne, 4);
      canvas.drawPath(
        Path()..addPolygon(const [
          Offset(120, 134),
          Offset(126, 108),
          Offset(142, 108),
          Offset(148, 134),
        ], true),
        fill(0xFFFFE08A),
      );
    }
    if (has('plant')) {
      for (var i = -2; i <= 2; i++) {
        line(
          const Offset(262, 222),
          Offset(262 + i * 14 + math.sin(t * 6.28 + i) * 2, 170 + i.abs() * 12),
          const Color(0xFF2FA36B),
          9,
        );
      }
      box(248, 218, 28, 28, 0xFFC0603A);
    }
    if (has('guitar')) {
      line(
        const Offset(384, 96),
        const Offset(372, 150),
        const Color(0xFF7A5228),
        6,
      );
      canvas.drawCircle(const Offset(368, 130), 14, fill(0xFFD9772F));
      canvas.drawCircle(const Offset(372, 150), 19, fill(0xFFD9772F));
      canvas.drawCircle(const Offset(371, 146), 6, fill(0xFF2A1D12));
    }
    if (has('aquarium')) {
      box(200, 160, 66, 46, 0x8844C8FF);
      box(196, 206, 74, 8, 0xFF15141C, 3);
      for (var i = 0; i < 3; i++) {
        final x = 210 + ((t + i / 3) % 1) * 44;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x, 172 + i * 12),
            width: 12,
            height: 6,
          ),
          fill(0xFFFFA040),
        );
      }
    }
    // El desorden desaparece según amueblas.
    final mess = ((1 - tidy) * 9).round();
    const spots = [
      Offset(150, 262),
      Offset(300, 268),
      Offset(60, 272),
      Offset(245, 280),
      Offset(345, 250),
      Offset(110, 285),
      Offset(215, 255),
      Offset(375, 285),
      Offset(30, 290),
    ];
    for (var i = 0; i < mess; i++) {
      final at = spots[i];
      if (i.isEven) {
        canvas.drawCircle(at, 9, fill(0xFF77736A));
        line(
          at + const Offset(-5, -2),
          at + const Offset(4, 4),
          Colors.black38,
          2,
        );
      } else {
        box(at.dx - 14, at.dy - 6, 30, 13, 0xFF6B4A55, 7);
      }
    }
    if (tidy < .4) {
      final crack = Colors.black.withValues(alpha: .5 * (1 - tidy / .4));
      line(const Offset(330, 8), const Offset(318, 40), crack, 2);
      line(const Offset(318, 40), const Offset(334, 66), crack, 2);
      line(const Offset(318, 40), const Offset(298, 50), crack, 2);
    }
  }

  @override
  bool shouldRepaint(_Room old) =>
      old.t != t || old.owned.length != owned.length;
}
