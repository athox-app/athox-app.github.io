import '../../missions/domain/mission.dart';

class LevelProgress {
  const LevelProgress(this.level, this.earned, this.required);
  final int level;
  final int earned;
  final int required;
  double get fraction => earned / required;

  /// Level 1 needs 100 XP; every subsequent level costs 50 XP more.
  factory LevelProgress.fromXp(int xp) {
    if (xp < 0) throw ArgumentError.value(xp, 'xp');
    var level = 1;
    var required = 100;
    while (xp >= required) {
      xp -= required;
      level++;
      required += 50;
    }
    return LevelProgress(level, xp, required);
  }
}

class Streak {
  const Streak(this.current, this.best);
  final int current;
  final int best;
  factory Streak.fromDays(Iterable<String> keys, DateTime now, {int step = 1}) {
    final today = civilDay(now);
    final dates =
        keys
            .toSet()
            .map((key) => DateTime.parse('${key}T00:00:00Z'))
            .where((d) => !d.isAfter(today))
            .toList()
          ..sort();
    var best = 0;
    var run = 0;
    DateTime? previous;
    for (final date in dates) {
      run = previous != null && date.difference(previous).inDays == step
          ? run + 1
          : 1;
      if (run > best) best = run;
      previous = date;
    }
    if (dates.isEmpty || today.difference(dates.last).inDays > step) {
      return Streak(0, best);
    }
    return Streak(run, best);
  }
}

enum BadgeId { first, ten, consistent, explorer, levelFive }

class GameState {
  GameState({
    List<Mission> missions = const [],
    List<Completion> completions = const [],
  }) : missions = List.unmodifiable(missions),
       completions = List.unmodifiable(completions);
  final List<Mission> missions;
  final List<Completion> completions;
  int get xp => completions.fold(0, (total, c) => total + c.xp);
  LevelProgress get level => LevelProgress.fromXp(xp);
  int statXp(LifeStat stat) => completions
      .where((c) => c.stat == stat)
      .fold(0, (total, c) => total + c.xp);
  Streak streak(DateTime now) =>
      Streak.fromDays(completions.map((c) => c.day), now);
  bool isDone(Mission mission, DateTime now) => completions.any(
    (c) => c.missionId == mission.id && c.period == periodKey(mission, now),
  );
  Streak missionStreak(Mission mission, DateTime now) => Streak.fromDays(
    completions
        .where((c) => c.missionId == mission.id)
        .map((c) => mission.cadence == Cadence.weekly ? c.period : c.day),
    mission.cadence == Cadence.weekly ? weekStart(now) : now,
    step: mission.cadence == Cadence.weekly ? 7 : 1,
  );
  Set<BadgeId> get badges => {
    if (completions.isNotEmpty) BadgeId.first,
    if (completions.length >= 10) BadgeId.ten,
    if (Streak.fromDays(
          completions.map((c) => c.day),
          DateTime.utc(9999),
        ).best >=
        7)
      BadgeId.consistent,
    if (LifeStat.values.every((s) => statXp(s) > 0)) BadgeId.explorer,
    if (level.level >= 5) BadgeId.levelFive,
  };
  GameState add(Mission mission) {
    if (mission.title.trim().isEmpty ||
        mission.title.length > 80 ||
        missions.any((m) => m.id == mission.id)) {
      throw ArgumentError('Invalid mission');
    }
    return GameState(
      missions: [...missions, mission],
      completions: completions,
    );
  }

  GameState archive(String id) => GameState(
    missions: missions.map((m) => m.id == id ? m.archive() : m).toList(),
    completions: completions,
  );

  /// Solo se puede deshacer lo completado hoy, para no reescribir el pasado.
  bool canUndo(Mission mission, DateTime now) =>
      completions.any((c) => _undoable(c, mission, now)) &&
      !completions.any((c) => c.day.compareTo(dayKey(now)) > 0);
  bool _undoable(Completion c, Mission mission, DateTime now) =>
      c.missionId == mission.id &&
      c.period == periodKey(mission, now) &&
      c.day == dayKey(now);
  GameState undo(String id, DateTime now) {
    final mission = missions.where((m) => m.id == id).firstOrNull;
    if (mission == null || !canUndo(mission, now)) return this;
    return GameState(
      missions: missions,
      completions: completions
          .where((c) => !_undoable(c, mission, now))
          .toList(),
    );
  }

  GameState complete(String id, DateTime now) {
    final mission = missions.where((m) => m.id == id).firstOrNull;
    if (mission == null || mission.archived || isDone(mission, now)) {
      return this;
    }
    if (completions.any((c) => c.day.compareTo(dayKey(now)) > 0)) return this;
    return GameState(
      missions: missions,
      completions: [
        ...completions,
        Completion(
          missionId: id,
          period: periodKey(mission, now),
          day: dayKey(now),
          xp: mission.difficulty.xp,
          stat: mission.stat,
        ),
      ],
    );
  }

  Map<String, dynamic> toJson() => {
    'version': 1,
    'missions': missions.map((m) => m.toJson()).toList(),
    'completions': completions.map((c) => c.toJson()).toList(),
  };
  factory GameState.fromJson(Map<String, dynamic> json) {
    if (json['version'] != 1) throw const FormatException('Unknown schema');
    return GameState(
      missions: (json['missions'] as List)
          .map((m) => Mission.fromJson(Map<String, dynamic>.from(m as Map)))
          .toList(),
      completions: (json['completions'] as List)
          .map((c) => Completion.fromJson(Map<String, dynamic>.from(c as Map)))
          .toList(),
    );
  }
}
