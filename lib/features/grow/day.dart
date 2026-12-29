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
  const DayTask(this.kind, this.title, this.route, this.done, [this.why = '']);
  final String kind, title, route;

  /// De qué respuesta del test sale.
  final String why;
  final bool done;
}

/// Algo que se puede proponer: dónde está y cómo se sabe que está hecho.
typedef _Idea = ({String title, String route, String id, String why});

const _workout = (
  title: 'Un entreno corto',
  route: '/workouts',
  id: 'workout',
  why: '',
);
const _food = (
  title: 'Come bien: tres hábitos',
  route: '/food',
  id: 'food',
  why: '',
);
const _water = (
  title: 'Bebe tus 8 vasos de agua',
  route: '/water',
  id: 'water',
  why: '',
);
const _sleep = (
  title: 'Apunta cómo has dormido',
  route: '/sleep',
  id: 'sleep',
  why: '',
);
const _breathe = (
  title: 'Respira tres minutos',
  route: '/breathe',
  id: 'breathe',
  why: '',
);
const _lesson = (
  title: 'Aprende algo en 3 minutos',
  route: '/learn',
  id: 'lesson',
  why: '',
);
const _journal = (
  title: 'Tres cosas buenas de hoy',
  route: '/journal',
  id: 'journal',
  why: '',
);
const _study = (
  title: 'Un bloque de estudio sin móvil',
  route: '/study',
  id: 'focus',
  why: '',
);
const _focus = (
  title: '15 minutos sin móvil',
  route: '/focus',
  id: 'focus',
  why: '',
);

_Idea _because(_Idea idea, String why) =>
    (title: idea.title, route: idea.route, id: idea.id, why: why);

/// Lo que sale de tus respuestas; si no hay bastante, se rellena.
List<_Idea> _ideas(List<_Idea?> wanted, List<_Idea> filler) {
  final list = [...wanted.nonNulls];
  for (final idea in filler) {
    if (list.length >= 3) break;
    if (!list.any((i) => i.id == idea.id)) list.add(idea);
  }
  return list;
}

/// Tres cosas para hoy según tu test, más suaves si has dormido mal o estás
/// bajo de ánimo.
List<DayTask> dayPlan(GameState game, DateTime now) {
  final mood = game.moods[dayKey(now)];
  final soft =
      game.careOf(now, 'sleep') == 'mal' ||
      (mood != null && mood <= 2) ||
      (game.profile?.soft ?? false);
  final day = civilDay(now).difference(DateTime.utc(2024)).inDays;
  final profile = game.profile;
  final likes = {...?profile?.interests};
  final obstacle = profile?.obstacle;
  final short = (profile?.minutes ?? 20) <= 15;

  final body = _ideas(
    [
      profile?.goal == 'fit'
          ? _because(_workout, 'Quieres estar en forma')
          : null,
      profile?.goal == 'sleep'
          ? _because(_sleep, 'Quieres descansar mejor')
          : null,
      profile?.sleep == 'lt6' ? _because(_sleep, 'Duermes poco') : null,
      profile?.food == 'messy' || profile?.food == 'fast'
          ? _because(_food, 'Para ordenar tus comidas')
          : null,
      likes.contains('gym') ? _because(_workout, 'Te gusta el gym') : null,
      likes.contains('run') ? _because(_workout, 'Quieres moverte') : null,
      likes.contains('food') ? _because(_food, 'Quieres comer bien') : null,
      likes.contains('sleep') ? _because(_sleep, 'Quieres dormir mejor') : null,
    ],
    [_workout, _food, _water],
  );
  final mind = _ideas(
    [
      profile?.goal == 'study'
          ? _because(_study, 'Tu meta es rendir más')
          : null,
      profile?.goal == 'calm' || profile?.stress == 'high'
          ? _because(_breathe, 'Llevas tensión')
          : null,
      profile?.goal == 'learn' ? _because(_lesson, 'Quieres aprender') : null,
      profile?.phone == 'h4' || profile?.phone == 'h6'
          ? _because(_focus, 'Usas mucho el móvil')
          : null,
      likes.contains('study') ? _because(_study, 'Quieres estudiar más') : null,
      obstacle == 'phone' ? _because(_focus, 'El móvil te frena') : null,
      likes.contains('calm') ? _because(_breathe, 'Buscas calma') : null,
      likes.contains('read') ? _because(_lesson, 'Te gusta aprender') : null,
      obstacle == 'time' ? _because(_journal, 'Para parar un momento') : null,
    ],
    [_lesson, _journal, _breathe],
  );
  final b = soft
      ? _because((
          title: 'Día suave: llega a tus 8 vasos de agua',
          route: '/water',
          id: 'water',
          why: '',
        ), 'Hoy vas con menos fuerzas')
      : body[day % body.length];
  final m = soft
      ? _because(_breathe, 'Primero, calma')
      : mind[day % mind.length];

  bool done(String id) => id == 'focus'
      ? game.completions.any(
          (c) => c.day == dayKey(now) && c.missionId.startsWith('focus:'),
        )
      : game.rewarded(id, now);
  // Con poco tiempo, se dice claro cuál es el entreno corto.
  String title(_Idea i) => i.id == 'workout' && (short || soft)
      ? 'El entreno de 7 minutos'
      : i.title;
  return [
    DayTask('Cuerpo', title(b), b.route, done(b.id), b.why),
    DayTask('Mente', title(m), m.route, done(m.id), m.why),
    DayTask('Los demás', kindnessFor(now), '/day', done('kind')),
  ];
}
