import '../missions/domain/mission.dart';
import '../progress/domain/game.dart';

/// Un gesto distinto cada día.
const kindness = [
  'Da las gracias a alguien por algo concreto.',
  'Llama o escribe a un abuelo o familiar.',
  'Ayuda en casa sin que te lo pidan.',
  'Di algo bueno de verdad a un compañero.',
  'Incluye a alguien que esté aparte.',
  'Pide perdón por algo que tengas pendiente.',
  'Escucha a alguien cinco minutos sin mirar el móvil.',
  'Recoge algo del suelo que no sea tuyo.',
  'Enseña a alguien algo que sepas hacer.',
  'Cede tu sitio, tu turno o la última porción.',
  'Pregunta a alguien cómo está y espera la respuesta.',
];

String kindnessFor(DateTime now) =>
    kindness[civilDay(now).difference(DateTime.utc(2024)).inDays %
        kindness.length];

class DayTask {
  const DayTask(this.kind, this.title, this.route, this.done);
  final String kind, title, route;
  final bool done;
}

/// Tres cosas para hoy, más suaves si has dormido mal o estás bajo de ánimo.
List<DayTask> dayPlan(GameState game, DateTime now) {
  final mood = game.moods[dayKey(now)];
  final soft =
      game.careOf(now, 'sleep') == 'mal' || (mood != null && mood <= 2);
  final odd = civilDay(now).day.isOdd;
  final body = soft
      ? ('Día suave: llega a tus 8 vasos de agua', '/water', 'water')
      : odd
      ? ('Un entreno corto', '/workouts', 'workout')
      : ('Come bien: tres hábitos', '/food', 'food');
  final mind = soft
      ? ('Respira tres minutos', '/breathe', 'breathe')
      : odd
      ? ('Aprende algo en 3 minutos', '/learn', 'lesson')
      : ('Tres cosas buenas de hoy', '/journal', 'journal');
  return [
    DayTask('Cuerpo', body.$1, body.$2, game.rewarded(body.$3, now)),
    DayTask('Mente', mind.$1, mind.$2, game.rewarded(mind.$3, now)),
    DayTask('Los demás', kindnessFor(now), '/day', game.rewarded('kind', now)),
  ];
}
