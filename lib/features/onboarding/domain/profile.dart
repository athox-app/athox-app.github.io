import '../../missions/domain/mission.dart';

/// Lo que la persona cuenta en el test de bienvenida.
class PlayerProfile {
  const PlayerProfile({
    this.name = '',
    this.areas = const [],
    this.interests = const [],
    this.obstacle = '',
    this.minutes = 20,
  });
  final String name;
  final List<LifeStat> areas;
  final List<String> interests;
  final String obstacle;
  final int minutes;

  Map<String, dynamic> toJson() => {
    'name': name,
    'areas': areas.map((a) => a.name).toList(),
    'interests': interests,
    'obstacle': obstacle,
    'minutes': minutes,
  };
  factory PlayerProfile.fromJson(Map<String, dynamic> json) => PlayerProfile(
    name: json['name'] as String,
    areas: (json['areas'] as List)
        .map((a) => LifeStat.values.byName(a as String))
        .toList(),
    interests: (json['interests'] as List).cast<String>(),
    obstacle: json['obstacle'] as String,
    minutes: json['minutes'] as int,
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

/// Misiones hechas a medida: primero lo que le gusta dentro de lo que quiere
/// mejorar; cada área elegida recibe al menos una. Poco tiempo, pocas misiones.
List<Interest> planFor(PlayerProfile profile) {
  final limit = profile.minutes <= 15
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
      final liked = profile.interests.contains(queue[round].id);
      if (round == 0 || liked) plan.add(queue[round]);
    }
  }
  return plan;
}
