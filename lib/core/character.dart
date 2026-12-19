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
    final trousers = _c(0xFF44444A, 0xFF23233A);
    for (final (foot, side) in [(leftFoot, -1.0), (rightFoot, 1.0)]) {
      final from = hip + Offset(side * _l(8, 13), 0);
      // Rodillas juntas y dobladas al principio, rectas al final.
      final knee =
          Offset.lerp(from, foot, .5)! + Offset(_l(-side * 20, side * 2), 0);
      canvas.drawPath(bend(from, knee, foot), stroke(trousers, _l(15, 19)));
      canvas.drawLine(
        foot,
        foot + Offset(side * 13, 1),
        stroke(_c(0xFF5A5148, 0xFFE9D9B6), 12),
      );
    }

    // Torso: la espalda curvada se endereza
    final shirt = Color.lerp(
      const Color(0xFF67645C),
      Color(look.of(Slot.outfit).color),
      form,
    )!;
    final spine = Offset.lerp(hip, neck, .5)! + Offset(_l(26, 0), _l(-12, 0));
    final waist = _l(15, 17);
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
    canvas.drawPath(torso, stroke(shirt, 8));

    // Manchas y remiendo que desaparecen
    if (form < .4) {
      final dirt = Paint()
        ..color = const Color(0xFF3B3327).withValues(alpha: 1 - form / .4);
      canvas.drawCircle(spine + const Offset(-4, 8), 6, dirt);
      canvas.drawCircle(spine + const Offset(10, -6), 3.5, dirt);
    }
    // Emblema de athox
    if (form > .35) {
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
    final skin = Color.lerp(
      const Color(0xFFA9A595),
      Color(look.of(Slot.skin).color),
      .25 + .75 * form,
    )!;
    for (final (shoulder, hand, side) in [
      (leftShoulder, leftHand, -1.0),
      (rightShoulder, rightHand, 1.0),
    ]) {
      final elbow =
          Offset.lerp(shoulder, hand, .5)! + Offset(side * _l(2, 24), 0);
      canvas.drawPath(bend(shoulder, elbow, hand), stroke(shirt, _l(10, 15)));
      canvas.drawCircle(hand, _l(6.5, 8), Paint()..color = skin);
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
    // Lo que va por detrás de la cara.
    if (style == 'long') {
      canvas.drawRRect(
        RRect.fromLTRBR(-36, -20, 36, 44, const Radius.circular(26)),
        fill,
      );
    }
    if (style == 'bun') canvas.drawCircle(const Offset(0, -38), 13, fill);
    canvas.drawCircle(Offset.zero, 30, Paint()..color = skin);

    canvas.drawPath(
      Path()
        ..moveTo(-30, -4)
        ..cubicTo(-32, -44, 32, -44, 30, -4)
        ..quadraticBezierTo(12, _l(-12, -28), -30, -4),
      fill,
    );
    if (style == 'spiky') {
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
    }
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
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 2), width: 7, height: _l(3, 9)),
        Paint()..color = ink,
      );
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

  void _accessory(
    Canvas canvas,
    String id,
    Paint Function(Color, double) stroke,
  ) {
    const dark = Color(0xFF111118);
    switch (id) {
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
