import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/fx.dart';
import '../../../core/luxe.dart';
import '../../../core/theme.dart';

const _slides = [
  (
    CupertinoIcons.sun_max_fill,
    Color(0xFFB8892E),
    'Tu día',
    'Cada día, tres cosas: una para tu cuerpo, una para tu cabeza y una por '
        'los demás. Si no sabes por dónde empezar, empieza ahí.',
  ),
  (
    CupertinoIcons.square_grid_2x2_fill,
    Color(0xFF0F8F6A),
    'Tres puertas',
    'Cuerpo: entrenos, comida, agua y sueño. Mente: calma, estudio y metas. '
        'Juego: tu racha, tu cuarto y los retos, que se abren al subir de nivel.',
  ),
  (
    CupertinoIcons.hand_raised_fill,
    Color(0xFF5B16E8),
    'Cuando cueste',
    'Pulsa «Me está costando» para parar y respirar. Y si lo estás pasando '
        'mal, en Mente hay ayuda y teléfonos gratuitos.',
  ),
];

/// Tres pantallas para no perderse la primera vez.
class TourPage extends StatefulWidget {
  const TourPage({super.key, required this.onDone});
  final VoidCallback onDone;
  @override
  State<TourPage> createState() => _TourPageState();
}

class _TourPageState extends State<TourPage> {
  final _pages = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next() {
    HapticFeedback.selectionClick();
    if (_page == _slides.length - 1) return widget.onDone();
    _pages.nextPage(
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) => AmbientBackground(
    child: Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: widget.onDone,
                  child: const Text('Saltar'),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pages,
                  onPageChanged: (i) => setState(() => _page = i),
                  children: [
                    for (final (icon, color, title, body) in _slides)
                      Center(
                        child: SingleChildScrollView(
                          child: Appear(
                            child: Column(
                              children: [
                                Container(
                                  width: 140,
                                  height: 140,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: RadialGradient(
                                      colors: [
                                        color,
                                        color.withValues(alpha: .15),
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: color.withValues(alpha: .5),
                                        blurRadius: 60,
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    icon,
                                    size: 62,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 34),
                                Text(
                                  title,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 34,
                                    fontWeight: FontWeight.w200,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  body,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: athoxMuted,
                                    fontSize: 16,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _slides.length; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Diamond(
                        size: 10,
                        color: i == _page ? champagne : Colors.white24,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _next,
                child: Text(
                  _page == _slides.length - 1 ? 'Empezar' : 'Siguiente',
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
