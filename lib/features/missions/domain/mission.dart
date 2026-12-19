enum LifeStat { health, mind, social, money, creativity }

enum Cadence { daily, weekly, once }

enum Difficulty {
  light(25),
  medium(50),
  ambitious(100);

  const Difficulty(this.xp);
  final int xp;
}

class Mission {
  const Mission({
    required this.id,
    required this.title,
    required this.stat,
    required this.cadence,
    required this.difficulty,
    this.archived = false,
  });
  final String id;
  final String title;
  final LifeStat stat;
  final Cadence cadence;
  final Difficulty difficulty;
  final bool archived;
  Mission archive() => Mission(
    id: id,
    title: title,
    stat: stat,
    cadence: cadence,
    difficulty: difficulty,
    archived: true,
  );
  Mission restore() => Mission(
    id: id,
    title: title,
    stat: stat,
    cadence: cadence,
    difficulty: difficulty,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'stat': stat.name,
    'cadence': cadence.name,
    'difficulty': difficulty.name,
    'archived': archived,
  };
  factory Mission.fromJson(Map<String, dynamic> json) => Mission(
    id: json['id'] as String,
    title: json['title'] as String,
    stat: LifeStat.values.byName(json['stat'] as String),
    cadence: Cadence.values.byName(json['cadence'] as String),
    difficulty: Difficulty.values.byName(json['difficulty'] as String),
    archived: json['archived'] as bool,
  );
}

/// Civil dates use UTC for arithmetic only, avoiding 23/25-hour DST days.
DateTime civilDay(DateTime local) =>
    DateTime.utc(local.year, local.month, local.day);
String dayKey(DateTime local) =>
    civilDay(local).toIso8601String().substring(0, 10);
DateTime weekStart(DateTime local) {
  final day = civilDay(local);
  return day.subtract(Duration(days: day.weekday - DateTime.monday));
}

String periodKey(Mission mission, DateTime local) => switch (mission.cadence) {
  Cadence.daily => dayKey(local),
  Cadence.weekly => dayKey(weekStart(local)),
  Cadence.once => 'once',
};

class Completion {
  const Completion({
    required this.missionId,
    required this.period,
    required this.day,
    required this.xp,
    required this.stat,
  });
  final String missionId;
  final String period;
  final String day;
  final int xp;
  final LifeStat stat;
  Map<String, dynamic> toJson() => {
    'missionId': missionId,
    'period': period,
    'day': day,
    'xp': xp,
    'stat': stat.name,
  };
  factory Completion.fromJson(Map<String, dynamic> json) => Completion(
    missionId: json['missionId'] as String,
    period: json['period'] as String,
    day: json['day'] as String,
    xp: json['xp'] as int,
    stat: LifeStat.values.byName(json['stat'] as String),
  );
}
