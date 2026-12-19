import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

const _places = [
  ('/streak', 'Racha', CupertinoIcons.bolt_fill, Color(0xFFE8590C)),
  ('/evolution', 'Evolución', CupertinoIcons.arrow_up_right, Color(0xFF8A2BD9)),
  ('/duels', 'Duelos', CupertinoIcons.shield_fill, Color(0xFF9B1C3C)),
  ('/wrapped', 'Tu mes', CupertinoIcons.sparkles, Color(0xFFB8892E)),
  ('/letter', 'Carta', CupertinoIcons.envelope_fill, Color(0xFF1F7A8C)),
  ('/focus', 'Foco', CupertinoIcons.timer, Color(0xFF5B16E8)),
  ('/room', 'Mi cuarto', CupertinoIcons.house_fill, Color(0xFFD9772F)),
  ('/mood', 'Ánimo', CupertinoIcons.smiley_fill, Color(0xFF0F8F6A)),
  ('/challenges', 'Retos', CupertinoIcons.flame_fill, Color(0xFFC02247)),
  ('/league', 'Liga', CupertinoIcons.person_2_fill, Color(0xFF3B5BFF)),
];

/// Las puertas al resto del juego, en orbes.
class Hub extends StatelessWidget {
  const Hub({super.key});
  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    spacing: 4,
    runSpacing: 14,
    children: [
      for (final (route, label, icon, color) in _places)
        Semantics(
          button: true,
          child: GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              context.push(route);
            },
            child: SizedBox(
              width: 64,
              child: Column(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        center: const Alignment(-.4, -.5),
                        colors: [Color.lerp(color, Colors.white, .45)!, color],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: .5),
                          blurRadius: 18,
                        ),
                      ],
                    ),
                    child: Icon(icon, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}
