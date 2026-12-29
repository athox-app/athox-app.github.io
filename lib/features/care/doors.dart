import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/toast.dart';
import '../progress/ui/game_controller.dart';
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
      'De 7 a 9 minutos, sin material',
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
    ('/goals', 'Mis metas', 'Grandes, paso a paso', CupertinoIcons.flag_fill),
    (
      '/learn',
      'Aprender',
      'Algo útil en 3 minutos',
      CupertinoIcons.lightbulb_fill,
    ),
    (
      '/review',
      'Revisión semanal',
      'Qué salió y qué cambiar',
      CupertinoIcons.doc_text_fill,
    ),
    ('/breathe', 'Respirar', 'Calma en tres minutos', CupertinoIcons.wind),
    (
      '/study',
      'Estudiar',
      'Exámenes, plan y técnicas',
      CupertinoIcons.book_fill,
    ),
    (
      '/routines',
      'Rutinas',
      'Mañana, tarde y noche',
      CupertinoIcons.list_bullet_below_rectangle,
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

// Lo del juego se va abriendo al subir de nivel. La ayuda nunca se bloquea.
const unlockLevel = {
  '/evolution': 2,
  '/room': 2,
  '/challenges': 2,
  '/league': 3,
  '/duels': 3,
  '/wrapped': 3,
};

class DoorPage extends ConsumerWidget {
  const DoorPage(this.door, {super.key});
  final Door door;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final level = ref.watch(gameProvider.select((g) => g.level.level));
    return AthoxPage(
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
                    final needed = unlockLevel[route] ?? 1;
                    if (level < needed) {
                      showToast(
                        Overlay.of(context, rootOverlay: true),
                        'Se abre en el nivel $needed',
                        body: 'Cumple misiones para llegar.',
                      );
                      return;
                    }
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
                                Text(
                                  title,
                                  style: const TextStyle(fontSize: 18),
                                ),
                                Text(
                                  level < (unlockLevel[route] ?? 1)
                                      ? 'Se abre en el nivel ${unlockLevel[route]}'
                                      : subtitle,
                                  style: const TextStyle(
                                    color: athoxMuted,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            level < (unlockLevel[route] ?? 1)
                                ? CupertinoIcons.lock_fill
                                : CupertinoIcons.chevron_right,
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
}
