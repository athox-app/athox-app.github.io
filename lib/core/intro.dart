import 'package:flutter/material.dart';
import 'brand.dart';

/// Entrada: los chevrones se dibujan, cae el rombo y el logo queda solo.
class AthoxIntro extends StatefulWidget {
  const AthoxIntro({super.key, required this.onDone});
  final VoidCallback onDone;
  @override
  State<AthoxIntro> createState() => _AthoxIntroState();
}

class _AthoxIntroState extends State<AthoxIntro>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4000),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onDone());
    } else {
      _c.forward().whenComplete(widget.onDone);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double _step(double from, double to, [Curve curve = Curves.easeInOutCubic]) =>
      curve.transform(((_c.value - from) / (to - from)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Colors.black,
    child: Semantics(
      label: 'athox',
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            return Opacity(
              opacity: 1 - _step(.9, 1),
              child: Center(
                child: CustomPaint(
                  size: const Size.square(200),
                  painter: AthoxSymbol(
                    outer: _step(0, .45),
                    inner: _step(.18, .6),
                    diamond: _step(.52, .76, Curves.easeOutBack),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}
