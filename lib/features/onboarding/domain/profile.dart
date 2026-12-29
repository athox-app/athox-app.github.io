import '../../missions/domain/mission.dart';

/// Lo que la persona cuenta en el test de bienvenida.
class PlayerProfile {
  const PlayerProfile({
    this.name = '',
    this.areas = const [],
    this.interests = const [],
    this.obstacle = '',
    this.minutes = 20,
    this.age = '',
    this.occupation = '',
    this.chrono = '',
    this.goal = '',
    this.motivation = '',
    this.activity = '',
    this.place = '',
    this.sleep = '',
    this.bedtime = '',
    this.food = '',
    this.diet = const [],
    this.mood = 0,
    this.stress = '',
    this.phone = '',
    this.tone = '',
  });
  final String name;
  final List<LifeStat> areas;
  final List<String> interests;
  final String obstacle;
  final int minutes;

  /// El resto del test. Vacío o 0 si no quiso contestar.
  final String age,
      occupation,
      chrono,
      goal,
      motivation,
      activity,
      place,
      sleep,
      bedtime,
      food,
      stress,
      phone,
      tone;
  final List<String> diet;

  /// Cómo se siente, del 1 al 5; 0 si no lo dijo.
  final int mood;

  /// Una época difícil: se empieza con menos presión.
  bool get soft => (mood > 0 && mood <= 2) || stress == 'high';

  /// Menor de 16: textos más sencillos y nada de competir de entrada.
  bool get young => age == 'under16';

  Map<String, dynamic> toJson() => {
    'name': name,
    'areas': areas.map((a) => a.name).toList(),
    'interests': interests,
    'obstacle': obstacle,
    'minutes': minutes,
    'age': age,
    'occupation': occupation,
    'chrono': chrono,
    'goal': goal,
    'motivation': motivation,
    'activity': activity,
    'place': place,
    'sleep': sleep,
    'bedtime': bedtime,
    'food': food,
    'diet': diet,
    'mood': mood,
    'stress': stress,
    'phone': phone,
    'tone': tone,
  };
  factory PlayerProfile.fromJson(Map<String, dynamic> json) => PlayerProfile(
    name: json['name'] as String,
    areas: (json['areas'] as List)
        .map((a) => LifeStat.values.byName(a as String))
        .toList(),
    interests: (json['interests'] as List).cast<String>(),
    obstacle: json['obstacle'] as String,
    minutes: json['minutes'] as int,
    // Claves nuevas: los perfiles guardados antes no las tienen.
    age: (json['age'] ?? '') as String,
    occupation: (json['occupation'] ?? '') as String,
    chrono: (json['chrono'] ?? '') as String,
    goal: (json['goal'] ?? '') as String,
    motivation: (json['motivation'] ?? '') as String,
    activity: (json['activity'] ?? '') as String,
    place: (json['place'] ?? '') as String,
    sleep: (json['sleep'] ?? '') as String,
    bedtime: (json['bedtime'] ?? '') as String,
    food: (json['food'] ?? '') as String,
    diet: ((json['diet'] ?? const []) as List).cast<String>(),
    mood: (json['mood'] ?? 0) as int,
    stress: (json['stress'] ?? '') as String,
    phone: (json['phone'] ?? '') as String,
    tone: (json['tone'] ?? '') as String,
  );
}

class Interest {
  const Interest(
    this.id,
    this.emoji,
    this.label,
    this.stat,
    this.mission, [
    this.cadence = Cadence.daily,
    this.difficulty = Difficulty.light,
  ]);
  final String id, emoji, label, mission;
  final LifeStat stat;
  final Cadence cadence;
  final Difficulty difficulty;
}

const interests = [
  Interest(
    'gym',
    '🏋️',
    'Gym',
    LifeStat.health,
    'Ir a entrenar',
    Cadence.weekly,
    Difficulty.ambitious,
  ),
  Interest(
    'run',
    '🏃',
    'Correr o andar',
    LifeStat.health,
    'Caminar o correr 20 minutos',
  ),
  Interest(
    'sleep',
    '😴',
    'Dormir mejor',
    LifeStat.health,
    'Acostarme antes de las 12',
  ),
  Interest('food', '🍳', 'Comer bien', LifeStat.health, 'Cocinar algo sano'),
  Interest('read', '📚', 'Leer', LifeStat.mind, 'Leer 10 páginas'),
  Interest(
    'study',
    '🎓',
    'Estudiar',
    LifeStat.mind,
    'Estudiar sin móvil',
    Cadence.daily,
    Difficulty.medium,
  ),
  Interest('calm', '🧘', 'Calma', LifeStat.mind, 'Meditar 5 minutos'),
  Interest('friends', '🫂', 'Amigos', LifeStat.social, 'Escribir a un amigo'),
  Interest(
    'family',
    '🏡',
    'Familia',
    LifeStat.social,
    'Un rato con la familia sin móvil',
  ),
  Interest('save', '💰', 'Ahorrar', LifeStat.money, 'Anotar mis gastos'),
  Interest(
    'business',
    '📈',
    'Emprender',
    LifeStat.money,
    'Avanzar en mi proyecto',
    Cadence.daily,
    Difficulty.medium,
  ),
  Interest(
    'music',
    '🎸',
    'Música',
    LifeStat.creativity,
    'Practicar un instrumento',
    Cadence.daily,
    Difficulty.medium,
  ),
  Interest('art', '🎨', 'Arte', LifeStat.creativity, 'Dibujar 15 minutos'),
  Interest(
    'video',
    '🎬',
    'Crear contenido',
    LifeStat.creativity,
    'Crear una pieza de contenido',
    Cadence.weekly,
    Difficulty.ambitious,
  ),
];

const _weekly = {
  LifeStat.health: ('🥾', 'Una sesión larga de ejercicio'),
  LifeStat.mind: ('🧠', 'Terminar un capítulo o una lección'),
  LifeStat.social: ('☕', 'Quedar con alguien'),
  LifeStat.money: ('🏦', 'Apartar un ahorro'),
  LifeStat.creativity: ('✨', 'Terminar algo y enseñarlo'),
};
const _challenges = {
  'start': 'Reto: 5 minutos de lo que más pospones',
  'keep': 'Reto: deja hoy preparado lo de mañana',
  'phone': 'Reto: una hora con el móvil en otra habitación',
  'time': 'Reto: apunta en qué se te va un día entero',
};

/// Versiones más duras, desde el nivel 3 y desde el nivel 6.
const _harder = {
  'gym': ['Entrenar dos veces', 'Entrenar tres veces'],
  'run': ['Caminar o correr 30 minutos', 'Caminar o correr 45 minutos'],
  'sleep': ['Acostarme antes de las 11:30', 'Acostarme antes de las 11'],
  'food': ['Cocinar sano y sin picar', 'Un día entero comiendo bien'],
  'read': ['Leer 20 páginas', 'Leer 30 páginas'],
  'study': ['Estudiar 45 minutos sin móvil', 'Estudiar 90 minutos sin móvil'],
  'calm': ['Meditar 10 minutos', 'Meditar 20 minutos'],
  'save': ['Anotar gastos y evitar un capricho', 'Un día sin gastar nada'],
  'business': ['Una hora para mi proyecto', 'Dos horas para mi proyecto'],
  'music': ['Practicar 30 minutos', 'Practicar 45 minutos'],
  'art': ['Dibujar 30 minutos', 'Dibujar 45 minutos'],
};

int tierFor(int level) => level >= 6 ? 2 : (level >= 3 ? 1 : 0);

/// La misma misión conserva su clave aunque cambie de dificultad.
String missionKey(String title) {
  for (final entry in _harder.entries) {
    if (entry.value.contains(title)) {
      return interests.firstWhere((i) => i.id == entry.key).mission;
    }
  }
  return title;
}

Interest _levelled(Interest i, int tier) {
  final titles = _harder[i.id];
  if (tier == 0 || titles == null) return i;
  return Interest(
    i.id,
    i.emoji,
    i.label,
    i.stat,
    titles[tier - 1],
    i.cadence,
    i.difficulty,
  );
}

/// El plan completo: misiones del día, un objetivo semanal por área y un reto
/// contra lo que más te frena.
List<Interest> planFor(PlayerProfile profile, [int level = 1]) {
  final areas = profile.areas.isEmpty ? [LifeStat.health] : profile.areas;
  return [
    for (final idea in _routine(profile)) _levelled(idea, tierFor(level)),
    if (level >= 3)
      Interest(
        'unlock-3',
        '🔓',
        '',
        areas.first,
        'Reto de nivel: un día sin redes sociales',
        Cadence.once,
        Difficulty.ambitious,
      ),
    if (level >= 6)
      Interest(
        'unlock-6',
        '👑',
        '',
        areas.last,
        'Reto maestro: termina lo que llevas un mes aplazando',
        Cadence.once,
        Difficulty.ambitious,
      ),
    for (final area in areas)
      Interest(
        'week-${area.name}',
        _weekly[area]!.$1,
        '',
        area,
        _weekly[area]!.$2,
        Cadence.weekly,
        Difficulty.medium,
      ),
    if (_challenges[profile.obstacle] case final challenge?)
      Interest(
        'challenge',
        '🎯',
        '',
        areas.first,
        challenge,
        Cadence.once,
        Difficulty.ambitious,
      ),
  ];
}

/// El plan como misiones. El id sale del título para que no se dupliquen.
List<Mission> missionsFor(PlayerProfile profile, [int level = 1]) => [
  for (final idea in planFor(profile, level))
    Mission(
      id: 'plan:${idea.mission}',
      title: idea.mission,
      stat: idea.stat,
      cadence: idea.cadence,
      difficulty: idea.difficulty,
    ),
];

/// Primero lo que le gusta dentro de lo que quiere mejorar; cada área elegida
/// recibe al menos una. Poco tiempo, pocas misiones.
List<Interest> _routine(PlayerProfile profile) {
  final limit = profile.soft || profile.minutes <= 15
      ? 3
      : profile.minutes <= 40
      ? 4
      : 6;
  final areas = profile.areas.isEmpty ? [LifeStat.health] : profile.areas;
  final queues = [
    for (final area in areas)
      [
        ...interests.where(
          (i) => i.stat == area && profile.interests.contains(i.id),
        ),
        ...interests.where(
          (i) => i.stat == area && !profile.interests.contains(i.id),
        ),
      ],
  ];
  final plan = <Interest>[];
  for (var round = 0; round < 3 && plan.length < limit; round++) {
    for (final queue in queues) {
      if (plan.length >= limit || round >= queue.length) continue;
      plan.add(queue[round]);
    }
  }
  return plan;
}
