import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../core/fx.dart';
import '../../core/liquid.dart';
import '../../core/page.dart';
import '../../core/theme.dart';

class Door {
  const Door(this.eyebrow, this.title, this.color, this.places);
  final String eyebrow, title;
  final Color color;
  final List<(String, String, String, IconData)> places;
}

const doors = {
  '/body': Door('Tu físico', 'Cuerpo', Color(0xFFD9542F), [
    (
      '/workouts',
      'Entrenos',
      'De 7 a 12 minutos, sin material',
      CupertinoIcons.bolt_fill,
    ),
    (
      '/food',
      'Comida',
      'Hábitos, sin contar calorías',
      CupertinoIcons.leaf_arrow_circlepath,
    ),
    ('/water', 'Agua', 'Un toque por vaso', CupertinoIcons.drop_fill),
    (
      '/sleep',
      'Sueño',
      'Tu hora y cómo descansas',
      CupertinoIcons.bed_double_fill,
    ),
  ]),
  '/mind': Door('Tu cabeza', 'Mente', Color(0xFF0F8F6A), [
    ('/breathe', 'Respirar', 'Calma en tres minutos', CupertinoIcons.wind),
    (
      '/study',
      'Estudiar',
      'Exámenes, plan y técnicas',
      CupertinoIcons.book_fill,
    ),
    ('/focus', 'Foco', 'Temporizador sin móvil', CupertinoIcons.timer),
    ('/mood', 'Ánimo', 'Cómo estás hoy', CupertinoIcons.smiley_fill),
    (
      '/journal',
      'Diario de noche',
      'Tres cosas buenas',
      CupertinoIcons.moon_fill,
    ),
    (
      '/letter',
      'Carta a tu yo futuro',
      'Se abre en 30 días',
      CupertinoIcons.envelope_fill,
    ),
    (
      '/support',
      'Lo estoy pasando mal',
      'Consejos y teléfonos gratis',
      CupertinoIcons.heart_fill,
    ),
  ]),
  '/game': Door('Tu partida', 'Juego', Color(0xFF5B16E8), [
    ('/streak', 'Racha', 'Llama y escudos', CupertinoIcons.flame_fill),
    ('/evolution', 'Evolución', 'Antes y ahora', CupertinoIcons.arrow_up_right),
    ('/room', 'Mi cuarto', 'Gasta tus monedas', CupertinoIcons.house_fill),
    ('/challenges', 'Retos', '30 días con insignia', CupertinoIcons.rosette),
    ('/league', 'Liga', 'Tus amigos esta semana', CupertinoIcons.person_2_fill),
    ('/duels', 'Duelos', 'Uno contra uno', CupertinoIcons.shield_fill),
    ('/wrapped', 'Tu mes', 'Resumen para compartir', CupertinoIcons.sparkles),
  ]),
};

class DoorPage extends StatelessWidget {
  const DoorPage(this.door, {super.key});
  final Door door;
  @override
  Widget build(BuildContext context) => AthoxPage(
    eyebrow: door.eyebrow,
    title: door.title,
    children: [
      for (final (i, (route, title, subtitle, icon)) in door.places.indexed)
        Appear(
          order: i,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Semantics(
              button: true,
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  context.push(route);
                },
                child: Liquid(
                  radius: 30,
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      gradient: LinearGradient(
                        colors: [
                          door.color.withValues(alpha: .34),
                          GlassScope.dark(context),
                        ],
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(icon, size: 30, color: Colors.white),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title, style: const TextStyle(fontSize: 18)),
                              Text(
                                subtitle,
                                style: const TextStyle(
                                  color: athoxMuted,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          CupertinoIcons.chevron_right,
                          color: athoxMuted,
                          size: 16,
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
