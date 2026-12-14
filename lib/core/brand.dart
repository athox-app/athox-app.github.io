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
            Text(
              'athox',
              style: TextStyle(
                fontSize: size * .85,
                fontWeight: FontWeight.w300,
                letterSpacing: -1,
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

class AthoxSymbol extends CustomPainter {
  const AthoxSymbol();
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * .045
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final y in [.34, .61]) {
      canvas.drawPath(
        Path()
          ..moveTo(w * .14, w * (y + .18))
          ..lineTo(w * .5, w * y)
          ..lineTo(w * .86, w * (y + .18)),
        paint,
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(w * .5, 0)
        ..lineTo(w * .59, w * .1)
        ..lineTo(w * .5, w * .2)
        ..lineTo(w * .41, w * .1)
        ..close(),
      Paint()..color = athoxPurple,
    );
  }

  @override
  bool shouldRepaint(AthoxSymbol oldDelegate) => false;
}
