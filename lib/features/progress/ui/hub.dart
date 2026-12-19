import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../core/fx.dart';

const _doors = [
  ('/body', 'Cuerpo', CupertinoIcons.bolt_fill, Color(0xFFD9542F)),
  ('/mind', 'Mente', CupertinoIcons.moon_stars_fill, Color(0xFF0F8F6A)),
  ('/game', 'Juego', CupertinoIcons.sparkles, Color(0xFF5B16E8)),
];

/// Las tres puertas de la app.
class Hub extends StatelessWidget {
  const Hub({super.key});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (route, label, icon, color) in _doors)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Semantics(
              button: true,
              child: Pressable(
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    context.push(route);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [color, Color.lerp(color, Colors.black, .75)!],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: .4),
                          blurRadius: 22,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Icon(icon, color: Colors.white, size: 30),
                        const SizedBox(height: 10),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            label,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

class StuckButton extends StatelessWidget {
  const StuckButton({super.key});
  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: () {
      HapticFeedback.mediumImpact();
      context.push('/stuck');
    },
    icon: const Icon(CupertinoIcons.hand_raised_fill),
    label: const Text('Me está costando'),
  );
}
