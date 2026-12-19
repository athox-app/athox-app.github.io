import 'package:flutter/material.dart';
import 'theme.dart';

class AthoxLogo extends StatelessWidget {
  const AthoxLogo({super.key, this.wordmark = true, this.size = 32});
  final bool wordmark;
  final double size;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'athox',
    image: true,
    child: ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomPaint(size: Size.square(size), painter: const AthoxSymbol()),
          if (wordmark) ...[
            const SizedBox(width: 10),
            // La marca empieza en supernegrita y baja letra a letra hasta normal.
            Text.rich(
              TextSpan(
                children: [
                  for (final (i, weight) in const [
                    FontWeight.w900,
                    FontWeight.w800,
                    FontWeight.w600,
                    FontWeight.w500,
                    FontWeight.w400,
                  ].indexed)
                    TextSpan(
                      text: 'athox'[i],
                      style: TextStyle(fontWeight: weight),
                    ),
                ],
              ),
              style: TextStyle(fontSize: size * .85, letterSpacing: -1),
            ),
          ],
        ],
      ),
    ),
  );
}

/// Símbolo oficial (brand/symbol.svg). Los valores de 0 a 1 permiten animarlo.
class AthoxSymbol extends CustomPainter {
  const AthoxSymbol({this.outer = 1, this.inner = 1, this.diamond = 1});
  final double outer, inner, diamond;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 1400;
    Offset p(double x, double y) => Offset((x - 266) * k, (y - 265) * k);
    void chevron(
      double left,
      double top,
      double right,
      double width,
      double t,
    ) {
      if (t <= 0) return;
      final a = p(left, 1476), b = p(966, top), c = p(right, 1476);
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy)
        ..lineTo(c.dx, c.dy);
      final metric = path.computeMetrics().first;
      canvas.drawPath(
        metric.extractPath(0, metric.length * t.clamp(0.0, 1.0)),
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = width,
      );
    }

    final w = size.width;
    chevron(309, 455, 1622, (w * .012).clamp(1.8, 4.0), outer);
    chevron(564, 772, 1368, (w * .008).clamp(1.3, 2.8), inner);
    if (diamond <= 0) return;
    final drop = Offset(0, -w * .18 * (1 - diamond));
    final top = p(968, 1095) + drop,
        right = p(1143, 1270) + drop,
        bottom = p(968, 1445) + drop,
        left = p(793, 1270) + drop;
    canvas.drawPath(
      Path()
        ..moveTo(top.dx, top.dy)
        ..lineTo(right.dx, right.dy)
        ..lineTo(bottom.dx, bottom.dy)
        ..lineTo(left.dx, left.dy)
        ..close(),
      Paint()..color = athoxPurple.withValues(alpha: diamond.clamp(0.0, 1.0)),
    );
  }

  @override
  bool shouldRepaint(AthoxSymbol old) =>
      old.outer != outer || old.inner != inner || old.diamond != diamond;
}
