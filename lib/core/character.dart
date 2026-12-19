import 'dart:math' as math;
import 'dart:ui' show lerpDouble;
import 'package:flutter/material.dart';
import 'fx.dart';
import 'luxe.dart';
import 'theme.dart';
import '../features/progress/domain/cosmetics.dart';

/// XP con la que el personaje llega a su mejor forma (nivel 10).
const _fullXp = 2700;

/// Forma del personaje, de 0 (hecho polvo) a 1 (leyenda).
/// La raíz hace que las primeras misiones ya se noten.
double formFor(int xp) => math.sqrt((xp / _fullXp).clamp(0, 1));

double decayedForm(int xp, int idle) => (formFor(xp) - .12 * idle).clamp(0, 1);

const _stages = [
  (0.0, 'Hecho polvo', 'Todos empezamos así. Una misión y empieza a cambiar.'),
  (.15, 'Despertando', 'Ya levanta la cabeza. Sigue.'),
  (.35, 'En marcha', 'La espalda se endereza y vuelve el color.'),
  (.55, 'En forma', 'Se nota en la cara: esto va en serio.'),
  (.75, 'Imparable', 'Capa puesta. Casi no lo reconoces.'),
  (.95, 'Leyenda', 'Tu mejor versión. Ahora, mantenla.'),
];
(double, String, String) stageFor(double form) =>
    _stages.lastWhere((s) => form >= s.$1);

/// El personaje con su estado y lo que falta para la siguiente forma.
class CharacterCard extends StatelessWidget {
  const CharacterCard({
    super.key,
    required this.xp,
    this.idle = 0,
    this.look = const Look(),
    this.footer,
  });
  final Look look;
  final Widget? footer;
  final int xp, idle;
  @override
  Widget build(BuildContext context) {
    final form = decayedForm(xp, idle);
    final stage = stageFor(form);
    final next = _stages.where((s) => s.$1 > form).firstOrNull;
    final fraction = next == null
        ? 1.0
        : (form - stage.$1) / (next.$1 - stage.$1);
    return GlowCard(
      child: Column(
        children: [
          Character(form: form, look: look),
          const SizedBox(height: 8),
          Text(
            stage.$2,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w200),
          ),
          const SizedBox(height: 4),
          Text(
            '${(form * 100).round()} % DE TU MEJOR VERSIÓN',
            style: const TextStyle(
              color: champagne,
              fontSize: 11,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            idle > 0 && xp > 0
                ? 'Te ha echado de menos: $idle ${idle == 1 ? 'día' : 'días'} sin '
                      'misiones. Cumple una y se levanta.'
                : stage.$3,
            textAlign: TextAlign.center,
            style: const TextStyle(color: athoxMuted),
          ),
          const SizedBox(height: 14),
          GlowBar(value: fraction, height: 4),
          if (next != null) ...[
            const SizedBox(height: 8),
            Text(
              'SIGUIENTE: ${next.$2.toUpperCase()}',
              style: const TextStyle(
                color: champagne,
                fontSize: 11,
                letterSpacing: 2,
              ),
            ),
          ],
          if (footer != null) ...[const SizedBox(height: 14), footer!],
        ],
      ),
    );
  }
}

/// El personaje respirando. Al cambiar [form] se transforma a la vista.
class Character extends StatefulWidget {
  const Character({
    super.key,
    required this.form,
    this.height = 220,
    this.look = const Look(),
  });
  final Look look;
  final double form, height;
  @override
  State<Character> createState() => _CharacterState();
}

class _CharacterState extends State<Character>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ambientMotion && !MediaQuery.disableAnimationsOf(context)) {
      if (!_breath.isAnimating) _breath.repeat();
    } else {
      _breath.stop();
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Tu personaje: ${stageFor(widget.form).$2}',
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: widget.form),
      duration: const Duration(milliseconds: 1600),
      curve: Curves.easeInOutCubic,
      builder: (_, form, _) => AnimatedBuilder(
        animation: _breath,
        builder: (_, _) => CustomPaint(
          size: Size(widget.height * 200 / 260, widget.height),
          painter: CharacterPainter(form, _breath.value, 0, widget.look),
        ),
      ),
    ),
  );
}

/// Dibujado en un lienzo de 200×260. Todo se interpola con [form]: postura,
/// color, cara, ropa y aura.
class CharacterPainter extends CustomPainter {
  const CharacterPainter(
    this.form, [
    this.time = 0,
    this.joy = 0,
    this.look = const Look(),
  ]);
  final Look look;
  final double form, time;

  /// 0 quieto, 1 brazos arriba y sonrisa de celebración.
  final double joy;

  double _l(double bad, double good) => lerpDouble(bad, good, form)!;
  Color _c(int bad, int good) => Color.lerp(Color(bad), Color(good), form)!;
  double _from(double start) => ((form - start) / (1 - start)).clamp(0, 1);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 200, size.height / 260);
    final breath = math.sin(time * math.pi * 2) * _l(1, 3);

    final hip = Offset(_l(108, 100), _l(172, 156));
    final neck = Offset(_l(76, 100), _l(124, 86) - breath);
    final head = Offset(_l(62, 100), _l(116, 54) - breath);
    final leftShoulder = neck + Offset(_l(-14, -30), _l(20, 8));
    final rightShoulder = neck + Offset(_l(20, 30), _l(6, 8));
    final leftHand = Offset.lerp(
      Offset(_l(62, 52), _l(208, 150)),
      leftShoulder + const Offset(-34, -52),
      joy,
    )!;
    final rightHand = Offset.lerp(
      Offset(_l(116, 148), _l(212, 150)),
      rightShoulder + const Offset(34, -52),
      joy,
    )!;
    final leftFoot = Offset(_l(96, 74), 238);
    final rightFoot = Offset(_l(114, 126), 238);

    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width;
    Path bend(Offset a, Offset joint, Offset b) => Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(joint.dx, joint.dy, b.dx, b.dy);

    // Aura
    if (form > .5) {
      final glow = _from(.5);
      canvas.drawCircle(
        const Offset(100, 130),
        120,
        Paint()
          ..shader = RadialGradient(
            colors: [
              athoxPurple.withValues(alpha: .55 * glow),
              athoxPurple.withValues(alpha: 0),
            ],
          ).createShader(const Rect.fromLTWH(-20, 10, 240, 240)),
      );
      for (var i = 0; i < 6; i++) {
        final rise = (time + i / 6) % 1;
        canvas.drawCircle(
          Offset(30 + (i * 53) % 140, 220 - rise * 190),
          2.2,
          Paint()
            ..color = champagne.withValues(
              alpha: glow * math.sin(rise * math.pi),
            ),
        );
      }
    }

    // Sombra en el suelo
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(102, 244), width: 110, height: 13),
      Paint()..color = Colors.black.withValues(alpha: .6),
    );

    // Capa
    if (form > .7) {
      final k = _from(.7);
      final sway = math.sin(time * math.pi * 2) * 7;
      canvas.drawPath(
        Path()
          ..moveTo(leftShoulder.dx, leftShoulder.dy)
          ..lineTo(rightShoulder.dx, rightShoulder.dy)
          ..quadraticBezierTo(150, 160, 150 + sway, 90 + 135 * k)
          ..quadraticBezierTo(100, 110 + 100 * k, 50 + sway, 90 + 135 * k)
          ..quadraticBezierTo(50, 160, leftShoulder.dx, leftShoulder.dy),
        Paint()..color = const Color(0xFF8A1F4E).withValues(alpha: k),
      );
    }

    // Piernas y zapatillas
    final skin = Color.lerp(
      const Color(0xFFA9A595),
      Color(look.of(Slot.skin).color),
      .25 + .75 * form,
    )!;
    final bottom = look.of(Slot.bottom).id;
    final trousers = switch (bottom) {
      'jeans' => _c(0xFF4A4D55, 0xFF5B84B8),
      'cargo' => _c(0xFF4B4A42, 0xFF6F7048),
      'shorts' => _c(0xFF4A4A4A, 0xFFC9B79A),
      _ => _c(0xFF44444A, 0xFF23233A),
    };
    final legWidth = _l(15, 19) + (bottom == 'jeans' ? 7 : 0);
    for (final (foot, side) in [(leftFoot, -1.0), (rightFoot, 1.0)]) {
      final from = hip + Offset(side * _l(8, 13), 0);
      // Rodillas juntas y dobladas al principio, rectas al final.
      final knee =
          Offset.lerp(from, foot, .5)! + Offset(_l(-side * 20, side * 2), 0);
      if (bottom == 'shorts') {
        canvas.drawPath(bend(from, knee, foot), stroke(skin, 13));
        canvas.drawLine(
          from,
          Offset.lerp(from, knee, .9)!,
          stroke(trousers, legWidth + 2),
        );
      } else {
        canvas.drawPath(bend(from, knee, foot), stroke(trousers, legWidth));
      }
      if (bottom == 'cargo') {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: knee + Offset(side * 8, -4),
              width: 13,
              height: 17,
            ),
            const Radius.circular(4),
          ),
          Paint()..color = Color.lerp(trousers, Colors.black, .25)!,
        );
      }
      _shoe(canvas, look.of(Slot.shoes).id, foot, side, stroke);
    }

    // Torso: la espalda curvada se endereza
    final shirt = Color.lerp(
      const Color(0xFF67645C),
      Color(
        look.of(Slot.top).id == 'denim'
            ? 0xFF4E79A8
            : look.of(Slot.outfit).color,
      ),
      form,
    )!;
    final spine = Offset.lerp(hip, neck, .5)! + Offset(_l(26, 0), _l(-12, 0));
    final top = look.of(Slot.top).id;
    final waist = _l(15, 17) + (top == 'hoodie' || top == 'puffer' ? 7 : 0);
    final torso = Path()
      ..moveTo(leftShoulder.dx, leftShoulder.dy)
      ..quadraticBezierTo(
        neck.dx,
        neck.dy - _l(12, 4),
        rightShoulder.dx,
        rightShoulder.dy,
      )
      ..quadraticBezierTo(
        spine.dx + _l(24, 16),
        spine.dy,
        hip.dx + waist,
        hip.dy + 4,
      )
      ..quadraticBezierTo(hip.dx, hip.dy + 12, hip.dx - waist, hip.dy + 4)
      ..quadraticBezierTo(
        spine.dx - _l(22, 16),
        spine.dy,
        leftShoulder.dx,
        leftShoulder.dy,
      )
      ..close();
    canvas.drawPath(torso, Paint()..color = shirt);
    canvas.drawPath(torso, stroke(shirt, top == 'puffer' ? 15 : 8));
    _garment(canvas, top, neck, hip, spine, waist, shirt, stroke);

    // Manchas y remiendo que desaparecen
    if (form < .4) {
      final dirt = Paint()
        ..color = const Color(0xFF3B3327).withValues(alpha: 1 - form / .4);
      canvas.drawCircle(spine + const Offset(-4, 8), 6, dirt);
      canvas.drawCircle(spine + const Offset(10, -6), 3.5, dirt);
    }
    // Emblema de athox
    if (form > .35 && (top == 'tee' || top == 'hoodie')) {
      final e = Offset.lerp(neck, hip, .42)!;
      final r = 6 + 4 * _from(.35);
      canvas.drawPath(
        Path()
          ..moveTo(e.dx, e.dy - r)
          ..lineTo(e.dx + r, e.dy)
          ..lineTo(e.dx, e.dy + r)
          ..lineTo(e.dx - r, e.dy)
          ..close(),
        Paint()..color = champagne.withValues(alpha: _from(.35)),
      );
    }

    // Brazos: colgando al principio, en jarras al final
    final sleeve =
        _l(10, 15) +
        switch (top) {
          'puffer' => 8,
          'hoodie' => 4,
          _ => 0,
        };
    for (final (shoulder, hand, side) in [
      (leftShoulder, leftHand, -1.0),
      (rightShoulder, rightHand, 1.0),
    ]) {
      final elbow =
          Offset.lerp(shoulder, hand, .5)! + Offset(side * _l(2, 24), 0);
      final arm = bend(shoulder, elbow, hand);
      if (top == 'tee' || top == 'jersey') {
        canvas.drawPath(arm, stroke(skin, _l(8, 11)));
        final metric = arm.computeMetrics().first;
        canvas.drawPath(
          metric.extractPath(0, metric.length * .45),
          stroke(shirt, sleeve),
        );
      } else {
        canvas.drawPath(arm, stroke(shirt, sleeve));
      }
      if (top == 'tracksuit') {
        canvas.drawPath(arm, stroke(Colors.white.withValues(alpha: form), 3));
      }
      canvas.drawCircle(hand, _l(6.5, 8), Paint()..color = skin);
    }
    if (top == 'hoodie') {
      canvas.drawOval(
        Rect.fromCenter(
          center: neck + const Offset(0, 2),
          width: 56,
          height: 26,
        ),
        Paint()..color = Color.lerp(shirt, Colors.black, .3)!,
      );
    }

    // Cabeza, ladeada al principio
    canvas.save();
    canvas.translate(head.dx, head.dy);
    canvas.rotate(_l(-.42, 0));
    final hair = Color.lerp(
      const Color(0xFF4A4238),
      Color(look.of(Slot.hairColor).color),
      .3 + .7 * form,
    )!;
    final style = look.of(Slot.hair).id;
    final fill = Paint()..color = hair;
    _hairBehind(canvas, style, fill, stroke);
    canvas.drawCircle(Offset.zero, 30, Paint()..color = skin);
    _hairFront(canvas, style, fill, stroke);
    // Pelos revueltos
    if (form < .5) {
      final mess = stroke(hair.withValues(alpha: 1 - form * 2), 3);
      for (final (a, b) in const [
        (Offset(-18, -26), Offset(-34, -38)),
        (Offset(-4, -31), Offset(-8, -48)),
        (Offset(12, -29), Offset(27, -43)),
        (Offset(24, -20), Offset(40, -22)),
      ]) {
        canvas.drawLine(a, b, mess);
      }
    }

    const ink = Color(0xFF1C1410);
    for (final x in const [-11.0, 11.0]) {
      // Ojeras
      if (form < .55) {
        canvas.drawArc(
          Rect.fromCircle(center: Offset(x, 3), radius: 8),
          .4,
          2.3,
          false,
          stroke(
            const Color(0xFF6B5A72).withValues(alpha: 1 - form / .55),
            2.5,
          ),
        );
      }
      final iris = Color(look.of(Slot.eyes).color);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 2), width: 7, height: _l(3, 9)),
        Paint()..color = iris,
      );
      if (iris != ink) {
        canvas.drawCircle(Offset(x, 2), _l(1.2, 2), Paint()..color = ink);
      }
      if (form > .5) {
        canvas.drawCircle(
          Offset(x + 1.3, 0),
          1.3,
          Paint()..color = Colors.white,
        );
      }
      // Cejas: caídas de pena a firmes
      final inner = x.sign * 4;
      final outer = x.sign * 17;
      canvas.drawLine(
        Offset(inner, _l(-12, -8)),
        Offset(outer, _l(-5, -10)),
        stroke(hair, 2.6),
      );
    }
    _face(canvas, look.of(Slot.detail).id, look.of(Slot.beard).id, hair);
    // Boca: de mueca torcida a sonrisa
    canvas.drawPath(
      Path()
        ..moveTo(-10, _l(19, 12))
        ..quadraticBezierTo(0, lerpDouble(_l(9, 26), 30, joy)!, 10, _l(16, 12)),
      stroke(ink, 2.8),
    );
    _accessory(canvas, look.of(Slot.accessory).id, stroke);
    // Corona de leyenda
    if (form > .93) {
      canvas.drawPath(
        Path()
          ..moveTo(-17, -32)
          ..lineTo(-20, -48)
          ..lineTo(-9, -40)
          ..lineTo(0, -51)
          ..lineTo(9, -40)
          ..lineTo(20, -48)
          ..lineTo(17, -32)
          ..close(),
        Paint()..color = const Color(0xFFF2CF73).withValues(alpha: _from(.93)),
      );
    }
    canvas.restore();

    _pet(canvas, look.of(Slot.pet).id);

    // Nubecita gris encima mientras está mal
    if (form < .2 && joy == 0) {
      final alpha = 1 - form / .2;
      final at = Offset(128 + math.sin(time * math.pi * 2) * 5, 56);
      final cloud = Paint()
        ..color = const Color(0xFF6E7080).withValues(alpha: alpha);
      for (final (o, r) in const [
        (Offset(-18, 4), 13.0),
        (Offset(0, -5), 18.0),
        (Offset(19, 4), 13.0),
        (Offset(0, 7), 13.0),
      ]) {
        canvas.drawCircle(at + o, r, cloud);
      }
      for (var i = 0; i < 3; i++) {
        final y = 24 + ((time * 3 + i / 3) % 1) * 24;
        final drop = at + Offset(-14 + i * 14, y);
        canvas.drawLine(
          drop,
          drop + const Offset(-2, 7),
          stroke(const Color(0xFF7FA6E8).withValues(alpha: alpha), 2.5),
        );
      }
    }
  }

  void _shoe(
    Canvas canvas,
    String id,
    Offset foot,
    double side,
    Paint Function(Color, double) stroke,
  ) {
    final end = foot + Offset(side * 13, 1);
    switch (id) {
      case 'chunky':
        canvas.drawLine(
          foot + const Offset(0, 4),
          end + const Offset(0, 4),
          stroke(_c(0xFF55524C, 0xFFB9B4A6), 14),
        );
        canvas.drawLine(
          foot + const Offset(0, -2),
          end + const Offset(0, -1),
          stroke(_c(0xFF6A665E, 0xFFF4F2EC), 14),
        );
      case 'retro':
        canvas.drawLine(foot, end, stroke(_c(0xFF66625A, 0xFFF4F2EC), 12));
        canvas.drawLine(
          foot + Offset(side * 2, -1),
          foot + Offset(side * 10, 2),
          stroke(_c(0xFF3A3A3A, 0xFF15151A), 3),
        );
        canvas.drawLine(
          foot + const Offset(0, 6),
          end + const Offset(0, 6),
          stroke(const Color(0xFFB07B45), 3),
        );
      case 'boots':
        final leather = _c(0xFF4A443C, 0xFFB7813F);
        canvas.drawLine(foot + const Offset(0, -12), foot, stroke(leather, 17));
        canvas.drawLine(foot, end, stroke(leather, 14));
        canvas.drawLine(
          foot + const Offset(0, 7),
          end + const Offset(0, 6),
          stroke(const Color(0xFF2A1D12), 4),
        );
      default:
        canvas.drawLine(foot, end, stroke(_c(0xFF5A5148, 0xFFE9D9B6), 12));
    }
  }

  /// Lo que distingue a cada prenda, sobre el torso ya pintado.
  void _garment(
    Canvas canvas,
    String id,
    Offset neck,
    Offset hip,
    Offset spine,
    double waist,
    Color base,
    Paint Function(Color, double) stroke,
  ) {
    final dark = Color.lerp(base, Colors.black, .35)!;
    final chest = Offset.lerp(neck, hip, .35)!;
    final hem = hip + const Offset(0, 2);
    final white = _c(0xFF8A877F, 0xFFF4F2EC);
    switch (id) {
      case 'hoodie':
        canvas.drawPath(
          Path()
            ..moveTo(hem.dx - 14, hem.dy)
            ..lineTo(hem.dx - 9, hem.dy - 16)
            ..lineTo(hem.dx + 9, hem.dy - 16)
            ..lineTo(hem.dx + 14, hem.dy),
          stroke(dark, 2.5),
        );
        for (final x in const [-6.0, 6.0]) {
          canvas.drawLine(
            neck + Offset(x, 6),
            neck + Offset(x * 1.3, 26),
            stroke(white, 2),
          );
        }
      case 'bomber' || 'tracksuit':
        canvas.drawLine(neck + const Offset(0, 4), hem, stroke(dark, 2.5));
        canvas.drawLine(
          hem + Offset(-waist, 0),
          hem + Offset(waist, 0),
          stroke(dark, 7),
        );
        for (final s in const [-1.0, 1.0]) {
          canvas.drawLine(
            neck + Offset(s * 13, 2),
            neck + Offset(0, 9),
            stroke(id == 'bomber' ? dark : white, 5),
          );
        }
      case 'puffer':
        for (final t in const [.25, .5, .75]) {
          final y = Offset.lerp(neck, hem, t)!;
          canvas.drawPath(
            Path()
              ..moveTo(y.dx - waist - 6, y.dy - 2)
              ..quadraticBezierTo(y.dx, y.dy + 6, y.dx + waist + 6, y.dy - 2),
            stroke(dark, 2.5),
          );
        }
        canvas.drawLine(neck + const Offset(0, 4), hem, stroke(dark, 2.5));
      case 'jersey':
        for (final x in const [-11.0, 0.0, 11.0]) {
          canvas.drawLine(
            neck + Offset(x, 14),
            hem + Offset(x * .9, -3),
            stroke(white.withValues(alpha: .85), 5),
          );
        }
        canvas.drawPath(
          Path()
            ..moveTo(neck.dx - 9, neck.dy + 1)
            ..lineTo(neck.dx, neck.dy + 13)
            ..lineTo(neck.dx + 9, neck.dy + 1),
          stroke(dark, 3),
        );
        canvas.drawCircle(chest + const Offset(0, 8), 9, Paint()..color = dark);
        canvas.drawLine(
          chest + const Offset(0, 3),
          chest + const Offset(0, 13),
          stroke(white, 3),
        );
      case 'denim':
        canvas.drawPath(
          Path()
            ..moveTo(neck.dx - 11, neck.dy + 2)
            ..lineTo(hem.dx - 5, hem.dy)
            ..lineTo(hem.dx + 5, hem.dy)
            ..lineTo(neck.dx + 11, neck.dy + 2)
            ..close(),
          Paint()..color = white,
        );
        for (final s in const [-1.0, 1.0]) {
          canvas.drawLine(
            neck + Offset(s * 17, 3),
            neck + Offset(s * 6, 16),
            stroke(dark, 5),
          );
          canvas.drawLine(
            chest + Offset(s * 11, 6),
            chest + Offset(s * 21, 6),
            stroke(dark, 3),
          );
        }
    }
  }

  void _hairBehind(
    Canvas canvas,
    String style,
    Paint fill,
    Paint Function(Color, double) stroke,
  ) {
    switch (style) {
      case 'long':
        // Dos caídas a los lados: bajo la barbilla no, que parece barba.
        for (final side in const [-1.0, 1.0]) {
          canvas.drawPath(
            Path()
              ..moveTo(0, -34)
              ..cubicTo(side * 44, -36, side * 34, 14, side * 44, 46)
              ..quadraticBezierTo(side * 30, 52, side * 19, 44)
              ..quadraticBezierTo(side * 27, 14, side * 20, -8)
              ..close(),
            fill,
          );
        }
      case 'bun':
        canvas.drawCircle(const Offset(0, -38), 13, fill);
      case 'mullet':
        canvas.drawPath(
          Path()
            ..moveTo(-31, -6)
            ..quadraticBezierTo(-36, 26, -42, 40)
            ..quadraticBezierTo(-22, 36, -14, 24)
            ..lineTo(14, 24)
            ..quadraticBezierTo(22, 36, 42, 40)
            ..quadraticBezierTo(36, 26, 31, -6)
            ..close(),
          fill,
        );
      case 'ponytail':
        canvas.drawPath(
          Path()
            ..moveTo(18, -24)
            ..cubicTo(56, -34, 52, 14, 38, 38)
            ..cubicTo(40, 10, 34, -6, 18, -10)
            ..close(),
          fill,
        );
    }
  }

  void _hairFront(
    Canvas canvas,
    String style,
    Paint fill,
    Paint Function(Color, double) stroke,
  ) {
    void cap(double fringe) => canvas.drawPath(
      Path()
        ..moveTo(-30, -4)
        ..cubicTo(-32, -44, 32, -44, 30, -4)
        ..quadraticBezierTo(12, fringe, -30, -4),
      fill,
    );
    const skull = Rect.fromLTRB(-30, -31, 30, 29);
    switch (style) {
      case 'buzz':
        canvas.drawArc(
          skull,
          math.pi * 1.05,
          math.pi * .9,
          false,
          stroke(fill.color.withValues(alpha: .75), 7),
        );
      case 'fade':
        canvas.drawArc(
          skull,
          math.pi * .98,
          math.pi * 1.04,
          false,
          stroke(fill.color.withValues(alpha: .35), 6),
        );
        canvas.drawPath(
          Path()
            ..moveTo(-22, -20)
            ..cubicTo(-28, -48, 22, -52, 30, -30)
            ..quadraticBezierTo(26, -18, 22, -20)
            ..quadraticBezierTo(2, -28, -22, -20),
          fill,
        );
      case 'curtain':
        for (final s in const [-1.0, 1.0]) {
          canvas.drawPath(
            Path()
              ..moveTo(0, -30)
              ..cubicTo(s * 24, -46, s * 42, -14, s * 31, 8)
              ..quadraticBezierTo(s * 27, -14, s * 13, -15)
              ..quadraticBezierTo(s * 3, -18, 0, -30),
            fill,
          );
        }
      case 'curly':
        cap(-24);
        for (var i = 0; i <= 8; i++) {
          final a = math.pi + i * math.pi / 8;
          canvas.drawCircle(
            Offset(math.cos(a) * 29, math.sin(a) * 29 - 3),
            10,
            fill,
          );
        }
        for (final x in const [-14.0, 0.0, 14.0]) {
          canvas.drawCircle(Offset(x, -23), 8, fill);
        }
      case 'braids':
        cap(-22);
        for (final s in const [-1.0, 1.0]) {
          for (var i = 0; i < 5; i++) {
            canvas.drawCircle(Offset(s * (31 + i * 1.5), i * 10.0), 7, fill);
          }
          canvas.drawCircle(
            Offset(s * 37.5, 48),
            4,
            Paint()..color = champagne,
          );
        }
        canvas.drawLine(
          const Offset(0, -34),
          const Offset(0, -20),
          stroke(Colors.black26, 2),
        );
      case 'spiky':
        cap(_l(-12, -28));
        for (var i = -2; i <= 2; i++) {
          final x = i * 11.0;
          canvas.drawPath(
            Path()
              ..moveTo(x - 9, -26)
              ..lineTo(x + i * 3, -46 + i.abs() * 3)
              ..lineTo(x + 9, -26),
            fill,
          );
        }
      default:
        cap(_l(-12, -28));
    }
  }

  void _face(Canvas canvas, String detail, String beard, Color hair) {
    Paint dot(Color c) => Paint()..color = c;
    for (final s in const [-1.0, 1.0]) {
      if (detail == 'freckles') {
        for (final o in const [Offset(15, 9), Offset(19, 12), Offset(13, 13)]) {
          canvas.drawCircle(
            Offset(o.dx * s, o.dy),
            1.2,
            dot(const Color(0xFFA86440)),
          );
        }
      }
      if (detail == 'blush') {
        canvas.drawCircle(Offset(18 * s, 11), 5, dot(const Color(0x66FF5C7A)));
      }
    }
    if (detail == 'mole') {
      canvas.drawCircle(
        const Offset(14, 14),
        1.8,
        dot(const Color(0xFF4A2A1A)),
      );
    }
    final jaw = Path()
      ..moveTo(-28, 8)
      ..quadraticBezierTo(-22, 40, 0, 36)
      ..quadraticBezierTo(22, 40, 28, 8)
      ..quadraticBezierTo(16, 22, 9, 10)
      ..quadraticBezierTo(0, 6, -9, 10)
      ..quadraticBezierTo(-16, 22, -28, 8)
      ..close();
    switch (beard) {
      case 'fullbeard':
        canvas.drawPath(jaw, dot(hair));
        canvas.drawOval(
          const Rect.fromLTRB(-11, 9, 11, 24),
          dot(Color(look.of(Slot.skin).color)),
        );
      case 'stubble':
        canvas.drawPath(jaw, dot(hair.withValues(alpha: .35)));
      case 'mustache':
        canvas.drawPath(
          Path()
            ..moveTo(-13, 13)
            ..quadraticBezierTo(-4, 2, 0, 9)
            ..quadraticBezierTo(4, 2, 13, 13)
            ..quadraticBezierTo(0, 9, -13, 13),
          dot(hair),
        );
      case 'goatee':
        canvas.drawOval(const Rect.fromLTRB(-7, 21, 7, 32), dot(hair));
    }
  }

  void _accessory(
    Canvas canvas,
    String id,
    Paint Function(Color, double) stroke,
  ) {
    const dark = Color(0xFF111118);
    switch (id) {
      case 'beanie':
        final wool = Paint()..color = const Color(0xFF2F6F62);
        canvas.drawArc(
          const Rect.fromLTRB(-32, -46, 32, 14),
          math.pi,
          math.pi,
          true,
          wool,
        );
        canvas.drawLine(
          const Offset(-30, -17),
          const Offset(30, -17),
          stroke(Color.lerp(wool.color, Colors.black, .25)!, 10),
        );
      case 'bucket':
        final cloth = Paint()..color = const Color(0xFFD8CDB4);
        canvas.drawPath(
          Path()
            ..moveTo(-24, -18)
            ..lineTo(-19, -40)
            ..lineTo(19, -40)
            ..lineTo(24, -18)
            ..close(),
          cloth,
        );
        canvas.drawLine(
          const Offset(-36, -14),
          const Offset(36, -14),
          stroke(cloth.color, 9),
        );
      case 'chain':
        canvas.drawArc(
          const Rect.fromLTRB(-17, 16, 17, 50),
          0,
          math.pi,
          false,
          stroke(const Color(0xFFF2CF73), 3.5),
        );
        canvas.drawCircle(
          const Offset(0, 52),
          5,
          Paint()..color = const Color(0xFFF2CF73),
        );
      case 'glasses' || 'shades':
        for (final x in const [-11.0, 11.0]) {
          if (id == 'shades') {
            canvas.drawCircle(Offset(x, 2), 9, Paint()..color = dark);
          }
          canvas.drawCircle(Offset(x, 2), 9, stroke(champagne, 2));
        }
        canvas.drawLine(
          const Offset(-2, 0),
          const Offset(2, 0),
          stroke(champagne, 2),
        );
      case 'cap':
        final cap = Paint()..color = const Color(0xFFC02247);
        canvas.drawArc(
          const Rect.fromLTRB(-31, -36, 31, 6),
          math.pi,
          math.pi,
          true,
          cap,
        );
        canvas.drawLine(
          const Offset(4, -16),
          const Offset(44, -13),
          stroke(cap.color, 7),
        );
      case 'phones':
        canvas.drawArc(
          const Rect.fromLTRB(-33, -36, 33, 30),
          math.pi,
          math.pi,
          false,
          stroke(champagne, 5),
        );
        for (final x in const [-31.0, 31.0]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset(x, 2), width: 13, height: 24),
              const Radius.circular(7),
            ),
            Paint()..color = dark,
          );
        }
    }
  }

  /// La mascota acompaña: gris si su dueño está mal, con color si mejora.
  void _pet(Canvas canvas, String id) {
    if (id == 'nopet') return;
    final hop = math.sin(time * math.pi * 4).abs() * _l(1, 7);
    if (id == 'spirit') {
      final at = Offset(170, 100 + math.sin(time * math.pi * 2) * 10);
      canvas.drawCircle(
        at,
        20,
        Paint()
          ..color = athoxPurple.withValues(alpha: .7)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
      canvas.drawPath(
        Path()
          ..moveTo(at.dx, at.dy - 13)
          ..lineTo(at.dx + 10, at.dy)
          ..lineTo(at.dx, at.dy + 13)
          ..lineTo(at.dx - 10, at.dy)
          ..close(),
        Paint()..color = champagne,
      );
      return;
    }
    final cat = id == 'cat';
    final fur = Paint()..color = _c(0xFF6A6863, cat ? 0xFFF2A14A : 0xFFB98256);
    final at = Offset(170, 226 - hop);
    canvas.drawOval(
      Rect.fromCenter(center: at + const Offset(0, 6), width: 30, height: 26),
      fur,
    );
    final head = at + const Offset(-4, -12);
    canvas.drawCircle(head, 13, fur);
    for (final side in const [-1.0, 1.0]) {
      if (cat) {
        canvas.drawPath(
          Path()
            ..moveTo(head.dx + side * 12, head.dy - 5)
            ..lineTo(head.dx + side * 11, head.dy - 21)
            ..lineTo(head.dx + side * 2, head.dy - 12)
            ..close(),
          fur,
        );
      } else {
        canvas.drawOval(
          Rect.fromCenter(
            center: head + Offset(side * 13, 1),
            width: 9,
            height: 19,
          ),
          Paint()..color = Color.lerp(fur.color, Colors.black, .35)!,
        );
      }
      canvas.drawCircle(
        head + Offset(side * 4.5, -1),
        2,
        Paint()..color = const Color(0xFF1C1410),
      );
    }
    canvas.drawCircle(
      head + const Offset(0, 5),
      2.4,
      Paint()..color = const Color(0xFF1C1410),
    );
  }

  @override
  bool shouldRepaint(CharacterPainter old) =>
      old.form != form ||
      old.time != time ||
      old.joy != joy ||
      old.look.worn != look.worn;
}

/// El personaje asoma, salta con los brazos arriba y se va.
void showCheer(BuildContext context, double form, [Look look = const Look()]) {
  if (MediaQuery.disableAnimationsOf(context)) return;
  final overlay = Overlay.of(context, rootOverlay: true);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => IgnorePointer(
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 2200),
          onEnd: () => entry.remove(),
          builder: (_, t, _) {
            final enter = Curves.easeOutBack.transform((t * 4).clamp(0, 1));
            final leave = Curves.easeInCubic.transform(
              ((t - .8) * 5).clamp(0, 1),
            );
            final jump = math.sin(((t - .2) / .6).clamp(0, 1) * math.pi * 2);
            return Align(
              alignment: Alignment.bottomRight,
              child: Transform.translate(
                offset: Offset(0, 260 * (1 - enter + leave) - 40 * jump.abs()),
                child: Padding(
                  padding: const EdgeInsets.only(right: 12, bottom: 90),
                  child: CustomPaint(
                    size: const Size(150, 195),
                    painter: CharacterPainter(
                      form,
                      t,
                      math.sin((t * 1.4).clamp(0, 1) * math.pi).clamp(0, 1),
                      look,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
  overlay.insert(entry);
}
