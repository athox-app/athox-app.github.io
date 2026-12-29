import 'dart:convert';
import '../missions/domain/mission.dart';
import '../onboarding/domain/profile.dart';
import '../progress/domain/game.dart';

/// Un paso de una rutina. Con `seconds` > 0 lleva cuenta atrás.
class RStep {
  const RStep(this.title, {this.emoji = '◆', this.seconds = 0});
  final String title, emoji;
  final int seconds;

  Map<String, dynamic> toJson() => {
    'title': title,
    'emoji': emoji,
    'seconds': seconds,
  };
  factory RStep.fromJson(Map<String, dynamic> j) => RStep(
    j['title'] as String,
    emoji: (j['emoji'] ?? '◆') as String,
    seconds: (j['seconds'] ?? 0) as int,
  );
}

enum Slot {
  morning('Mañana', '🌅'),
  afternoon('Tarde', '☀️'),
  night('Noche', '🌙');

  const Slot(this.label, this.emoji);
  final String label, emoji;
}

/// Una secuencia de pasos a una hora, de 3 a 8.
class Routine {
  const Routine({
    required this.id,
    required this.name,
    required this.slot,
    required this.time,
    required this.steps,
    this.remind = true,
  });
  final String id, name, time;
  final Slot slot;
  final List<RStep> steps;
  final bool remind;

  static const minSteps = 3;
  static const maxSteps = 8;

  int get hour => int.parse(time.split(':')[0]);
  int get minute => int.parse(time.split(':')[1]);
  int get minutes =>
      (steps.fold<int>(0, (a, s) => a + (s.seconds > 0 ? s.seconds : 60)) / 60)
          .ceil();

  Routine copy({
    String? name,
    Slot? slot,
    String? time,
    List<RStep>? steps,
    bool? remind,
  }) => Routine(
    id: id,
    name: name ?? this.name,
    slot: slot ?? this.slot,
    time: time ?? this.time,
    steps: steps ?? this.steps,
    remind: remind ?? this.remind,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'slot': slot.name,
    'time': time,
    'remind': remind,
    'steps': [for (final s in steps) s.toJson()],
  };
  factory Routine.fromJson(Map<String, dynamic> j) => Routine(
    id: j['id'] as String,
    name: j['name'] as String,
    slot: Slot.values.firstWhere(
      (s) => s.name == j['slot'],
      orElse: () => Slot.morning,
    ),
    time: j['time'] as String,
    remind: (j['remind'] ?? true) as bool,
    steps: [
      for (final s in (j['steps'] as List))
        RStep.fromJson(Map<String, dynamic>.from(s as Map)),
    ],
  );
}

const _key = 'routines';

/// Las rutinas viven en las notas privadas: no suben a la nube.
List<Routine> routinesOf(GameState game) {
  final raw = game.note(_key);
  if (raw.isEmpty) return const [];
  try {
    return [
      for (final r in jsonDecode(raw) as List)
        Routine.fromJson(Map<String, dynamic>.from(r as Map)),
    ];
  } catch (_) {
    return const [];
  }
}

GameState withRoutines(GameState game, List<Routine> list) =>
    game.setNote(_key, jsonEncode([for (final r in list) r.toJson()]));

String routineRewardId(Routine r) => 'routine-${r.id}';

bool routineDone(GameState game, Routine r, DateTime now) =>
    game.rewarded(routineRewardId(r), now);

/// Días seguidos con alguna rutina hecha. Hoy no rompe la cuenta si aún no
/// la has hecho.
int routineStreak(GameState game, DateTime now) {
  final days = {
    for (final c in game.completions)
      if (c.missionId.startsWith('care:routine-')) c.day,
  };
  var day = civilDay(now);
  if (!days.contains(dayKey(day))) day = day.subtract(const Duration(days: 1));
  var n = 0;
  while (days.contains(dayKey(day))) {
    n++;
    day = day.subtract(const Duration(days: 1));
  }
  return n;
}

/// La rutina que toca ahora y aún no se ha hecho.
Routine? routineNow(GameState game, DateTime now) {
  final slot = now.hour < 12
      ? Slot.morning
      : now.hour < 19
      ? Slot.afternoon
      : Slot.night;
  return routinesOf(
    game,
  ).where((r) => r.slot == slot && !routineDone(game, r, now)).firstOrNull;
}

String _hhmm(int h, [int m = 0]) =>
    '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';

/// Rutinas que le pegan a la persona según su test.
List<Routine> suggestedRoutines(PlayerProfile? p) {
  final soft = p?.soft ?? false;
  final wake = switch (p?.chrono) {
    'early' => 7,
    'late' => 10,
    _ => 8,
  };
  final bed = (p?.bedtime ?? '').isEmpty ? '22:30' : p!.bedtime;
  final bh = int.parse(bed.split(':')[0]);
  final bm = int.parse(bed.split(':')[1]);
  // Una hora antes de acostarse.
  final wind = DateTime(2000, 1, 1, bh, bm).subtract(const Duration(hours: 1));
  final study =
      (p?.occupation == 'study' || p?.occupation == 'both') ||
      p?.goal == 'study';
  final calm = p?.stress == 'high' || p?.goal == 'calm';
  return [
    Routine(
      id: 'manana',
      name: 'Mañana tranquila',
      slot: Slot.morning,
      time: _hhmm(wake),
      steps: [
        const RStep('Un vaso de agua', emoji: '💧'),
        const RStep('Estira el cuerpo', emoji: '🤸', seconds: 180),
        RStep(
          calm ? 'Respira con calma' : 'Piensa en tu prioridad de hoy',
          emoji: calm ? '🌬️' : '🎯',
          seconds: calm ? 180 : 0,
        ),
        if (!soft) const RStep('Desayuna sin pantallas', emoji: '🥣'),
      ],
    ),
    if (study)
      Routine(
        id: 'estudio',
        name: 'Bloque de estudio',
        slot: Slot.afternoon,
        time: '17:00',
        steps: const [
          RStep('Deja el móvil lejos', emoji: '📵'),
          RStep('Prepara la mesa y el agua', emoji: '🪑'),
          RStep('Estudia sin parar', emoji: '📚', seconds: 1500),
          RStep('Descanso: muévete', emoji: '🚶', seconds: 300),
        ],
      )
    else
      Routine(
        id: 'tarde',
        name: 'Recarga de tarde',
        slot: Slot.afternoon,
        time: '17:30',
        steps: [
          const RStep('Sal a que te dé el aire', emoji: '🌳', seconds: 300),
          const RStep('Un vaso de agua', emoji: '💧'),
          RStep(
            p?.place == 'gym' ? 'Tu entreno' : 'Entreno corto en casa',
            emoji: '💪',
            seconds: 420,
          ),
        ],
      ),
    Routine(
      id: 'noche',
      name: 'Apagar el día',
      slot: Slot.night,
      time: _hhmm(wind.hour, wind.minute),
      steps: const [
        RStep('Deja el móvil cargando lejos', emoji: '🔌'),
        RStep('Prepara lo de mañana', emoji: '🎒'),
        RStep('Tres cosas buenas de hoy', emoji: '📓'),
        RStep('Respira para soltar el día', emoji: '🌬️', seconds: 180),
      ],
    ),
  ];
}
