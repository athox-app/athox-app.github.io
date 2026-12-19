import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'brand.dart';
import 'fx.dart';
import 'theme.dart';
import 'liquid.dart';

const champagne = Color(0xFFE9D9B6);
const hairline = Color(0x1FFFFFFF);

/// Rótulo pequeño, en mayúsculas y muy espaciado.
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color = athoxMuted});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: TextStyle(
      fontSize: 11,
      letterSpacing: 3.2,
      fontWeight: FontWeight.w500,
      color: color,
    ),
  );
}

/// Tarjeta de socio metálica: el reflejo la recorre y se inclina al arrastrar.
class MemberCard extends StatefulWidget {
  const MemberCard({
    super.key,
    required this.level,
    required this.title,
    required this.xpText,
    required this.remainingText,
    required this.fraction,
  });
  final String level, title, xpText, remainingText;
  final double fraction;
  @override
  State<MemberCard> createState() => _MemberCardState();
}

class _MemberCardState extends State<MemberCard> {
  double _drag = 0;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onHorizontalDragUpdate: (d) =>
        setState(() => _drag = (_drag + d.delta.dx / 140).clamp(-1.0, 1.0)),
    onHorizontalDragEnd: (_) => setState(() => _drag = 0),
    onHorizontalDragCancel: () => setState(() => _drag = 0),
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: _drag),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (_, drag, _) => Loop(
        duration: const Duration(seconds: 7),
        builder: (_, t) {
          final sway = math.sin(t * 2 * math.pi) * .12;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, .0011)
              ..rotateY((drag + sway) * .28)
              ..rotateX(math.cos(t * 2 * math.pi) * .025),
            child: _face(t, drag),
          );
        },
      ),
    ),
  );

  Widget _face(double t, double drag) => Container(
    constraints: const BoxConstraints(minHeight: 214),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      boxShadow: const [
        BoxShadow(
          color: Color(0x885B16E8),
          blurRadius: 50,
          spreadRadius: -12,
          offset: Offset(0, 26),
        ),
      ],
    ),
    child: CustomPaint(
      painter: _Metal(t, drag),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const AthoxLogo(size: 26),
                const SizedBox(width: 12),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Eyebrow(widget.title, color: champagne),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
            Text(
              widget.level,
              style: const TextStyle(
                fontSize: 46,
                height: 1,
                fontWeight: FontWeight.w200,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 22),
            GlowBar(
              value: widget.fraction,
              height: 3,
              colors: const [Color(0xFF8A52FF), champagne],
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 16,
              runSpacing: 4,
              children: [
                Text(
                  widget.xpText,
                  style: const TextStyle(fontSize: 12, letterSpacing: 1.5),
                ),
                Text(
                  widget.remainingText,
                  style: const TextStyle(fontSize: 12, color: athoxMuted),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _Metal extends CustomPainter {
  const _Metal(this.t, this.drag);
  final double t, drag;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final card = RRect.fromRectAndRadius(rect, const Radius.circular(18));
    canvas.drawRRect(
      card,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF26232E), Color(0xFF0B0A0E), Color(0xFF1B1030)],
        ).createShader(rect),
    );
    canvas.save();
    canvas.clipRRect(card);
    // Guilloché: ondas finísimas como en un billete o un reloj.
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .6
      ..color = const Color(0x14FFFFFF);
    for (var i = 0; i < 26; i++) {
      final path = Path();
      for (var x = 0.0; x <= size.width; x += 6) {
        final y =
            size.height * .1 +
            i * 7 +
            math.sin(x / 34 + i * .42) * (10 + i * .5);
        x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      canvas.drawPath(path, line);
    }
    final x = size.width * ((t * 2.2) % 2.2 - .6 + drag * .4);
    final sheen = Rect.fromLTWH(x, 0, size.width * .45, size.height);
    canvas.drawRect(
      sheen,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x00FFFFFF), Color(0x24FFF1D0), Color(0x00FFFFFF)],
        ).createShader(sheen),
    );
    canvas.restore();
    canvas.drawRRect(
      card,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xAAE9D9B6), Color(0x18FFFFFF), Color(0x995B16E8)],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_Metal old) => old.t != t || old.drag != drag;
}

/// Mantener pulsado para completar: la píldora se llena y confirma con un golpe.
class HoldButton extends StatefulWidget {
  const HoldButton({super.key, required this.label, required this.onDone});
  final String label;
  final VoidCallback? onDone;
  @override
  State<HoldButton> createState() => _HoldButtonState();
}

class _HoldButtonState extends State<HoldButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 650),
        reverseDuration: const Duration(milliseconds: 220),
      )..addStatusListener((status) {
        if (status != AnimationStatus.completed) return;
        HapticFeedback.heavyImpact();
        widget.onDone?.call();
        _c.reset();
      });

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _release() {
    if (_c.isAnimating || _c.value > 0) _c.reverse();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: widget.label,
    onTap: widget.onDone,
    excludeSemantics: true,
    child: GestureDetector(
      onTapDown: (_) {
        if (widget.onDone == null) return;
        HapticFeedback.selectionClick();
        _c.forward();
      },
      onTapUp: (_) => _release(),
      onTapCancel: _release,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) => Transform.scale(
          scale: 1 + .06 * _c.value,
          child: CustomPaint(
            painter: _Hold(_c.value),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
              child: Text(
                widget.label,
                style: const TextStyle(
                  fontSize: 13,
                  letterSpacing: 1.6,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Hold extends CustomPainter {
  const _Hold(this.v);
  final double v;
  @override
  void paint(Canvas canvas, Size size) {
    final pill = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height / 2),
    );
    canvas.save();
    canvas.clipRRect(pill);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width * v, size.height),
      Paint()..color = athoxPurple,
    );
    canvas.restore();
    canvas.drawRRect(
      pill,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = Color.lerp(const Color(0x66E9D9B6), champagne, v)!,
    );
  }

  @override
  bool shouldRepaint(_Hold old) => old.v != v;
}

/// Anillo del día: cuántas misiones llevas de las que tocan.
class DayRing extends StatelessWidget {
  const DayRing({
    super.key,
    required this.done,
    required this.total,
    required this.label,
  });
  final int done, total;
  final String label;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 220,
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: total == 0 ? 0 : done / total),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 1300),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => CustomPaint(painter: _Day(v), child: child),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(34),
          child: FittedBox(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$done/$total',
                  style: const TextStyle(
                    fontSize: 62,
                    height: 1.1,
                    fontWeight: FontWeight.w100,
                    letterSpacing: -2,
                  ),
                ),
                Eyebrow(label),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Day extends CustomPainter {
  const _Day(this.v);
  final double v;
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 10;
    // Esfera de reloj: 60 marcas que se iluminan.
    for (var i = 0; i < 60; i++) {
      final a = -math.pi / 2 + i / 60 * 2 * math.pi;
      final dir = Offset(math.cos(a), math.sin(a));
      final on = i < v * 60;
      canvas.drawLine(
        c + dir * (r - (on ? 14 : 8)),
        c + dir * r,
        Paint()
          ..strokeWidth = on ? 2.2 : 1
          ..strokeCap = StrokeCap.round
          ..color = on
              ? Color.lerp(const Color(0xFF8A52FF), champagne, i / 60)!
              : hairline,
      );
    }
  }

  @override
  bool shouldRepaint(_Day old) => old.v != v;
}

/// Selector en cápsula: una sola pista y una píldora que se desliza.
class Segmented<T> extends StatelessWidget {
  const Segmented({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });
  final List<(T, String)> options;
  final T value;
  final ValueChanged<T>? onChanged;
  @override
  Widget build(BuildContext context) {
    final index = options.indexWhere((o) => o.$1 == value);
    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        color: GlassScope.dark(context, const Color(0xCC121217)),
      ),
      child: Stack(
        children: [
          if (index >= 0)
            AnimatedAlign(
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeOutBack,
              alignment: Alignment(-1 + 2 * index / (options.length - 1), 0),
              child: FractionallySizedBox(
                widthFactor: 1 / options.length,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFF6EBCF), Color(0xFFCDB98A)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: champagne.withValues(alpha: .3),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Row(
            children: [
              for (final (option, label) in options)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: option == value,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onChanged == null
                          ? null
                          : () {
                              HapticFeedback.selectionClick();
                              onChanged!(option);
                            },
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 250),
                            style: DefaultTextStyle.of(context).style.copyWith(
                              fontSize: 14,
                              fontWeight: option == value
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: option == value
                                  ? const Color(0xFF17130A)
                                  : Colors.white70,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              child: Text(label),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Círculo de área: se enciende con su color al elegirlo.
class AreaOrb extends StatelessWidget {
  const AreaOrb({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: GestureDetector(
      onTap: onTap == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              onTap!();
            },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? color : color.withValues(alpha: .12),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: selected ? .7 : 0),
                  blurRadius: 22,
                ),
              ],
            ),
            child: Icon(icon, color: selected ? Colors.white : color),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 11)),
        ],
      ),
    ),
  );
}

/// El rombo de athox dibujado, sin depender de que la fuente lo tenga.
class Diamond extends StatelessWidget {
  const Diamond({super.key, this.size = 9, this.color = champagne});
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.all(size * .2),
    child: Transform.rotate(
      angle: .785398,
      child: SizedBox.square(
        dimension: size * .72,
        child: ColoredBox(color: color),
      ),
    ),
  );
}
