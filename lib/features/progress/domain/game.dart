import 'dart:math' as math;
import '../../missions/domain/mission.dart';
import '../../onboarding/domain/profile.dart';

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

enum BadgeId {
  first,
  ten,
  consistent,
  explorer,
  levelFive,
  fifty,
  hundred,
  month,
  levelTen,
  boss,
}

/// Premio del catálogo de Athox; se paga con monedas.
class Reward {
  const Reward(this.id, this.title, this.cost);
  final String id;
  final String title;
  final int cost;
}

/// Catálogo fijo: lo decide la app, no cada persona.
const rewardCatalog = [
  Reward('social15', '15 min de redes sin culpa', 20),
  Reward('episode', 'Un capítulo de tu serie', 40),
  Reward('game30', '30 min de videojuegos', 50),
  Reward('social60', '1 hora de redes libre', 80),
  Reward('treat', 'Un capricho para comer', 100),
  Reward('movie', 'Noche de película', 150),
  Reward('dayoff', 'Una tarde libre entera', 300),
];

class GameState {
  GameState({
    List<Mission> missions = const [],
    List<Completion> completions = const [],
    List<String> frozen = const [],
    this.spent = 0,
    this.profile,
  }) : missions = List.unmodifiable(missions),
       completions = List.unmodifiable(completions),
       frozen = List.unmodifiable(frozen);

  /// Días salvados con un comodín: cuentan para la racha, no dan XP.
  final List<String> frozen;
  final int spent;
  final PlayerProfile? profile;
  static const freezeCost = 50;

  /// 1 moneda por cada 5 XP.
  int get coins => math.max(0, xp ~/ 5 - spent);

  GameState _with({
    List<Mission>? missions,
    List<Completion>? completions,
    List<String>? frozen,
    int? spent,
    PlayerProfile? profile,
  }) => GameState(
    missions: missions ?? this.missions,
    completions: completions ?? this.completions,
    frozen: frozen ?? this.frozen,
    spent: spent ?? this.spent,
    profile: profile ?? this.profile,
  );

  /// Guarda el test y deja activas exactamente las misiones del plan. Las que
  /// ya existían (por título) conservan su historial.
  GameState onboard(PlayerProfile profile, List<Mission> plan) {
    final wanted = plan.map((m) => m.title).toSet();
    final kept = <String>{};
    final synced = [
      for (final m in missions)
        wanted.contains(m.title) && kept.add(m.title)
            ? m.restore()
            : m.archive(),
    ];
    return plan
        .where((m) => !kept.contains(m.title))
        .fold(
          _with(profile: profile, missions: synced),
          (game, m) => game.add(m),
        );
  }

  GameState redeem(String id) {
    final reward = rewardCatalog.where((r) => r.id == id).firstOrNull;
    if (reward == null || coins < reward.cost) return this;
    return _with(spent: spent + reward.cost);
  }

  /// Se puede salvar ayer si quedó vacío y anteayer había racha.
  bool canFreeze(DateTime now) {
    final days = {...completions.map((c) => c.day), ...frozen};
    String ago(int n) => dayKey(civilDay(now).subtract(Duration(days: n)));
    return coins >= freezeCost &&
        !days.contains(ago(1)) &&
        days.contains(ago(2));
  }

  GameState freeze(DateTime now) => canFreeze(now)
      ? _with(
          frozen: [
            ...frozen,
            dayKey(civilDay(now).subtract(const Duration(days: 1))),
          ],
          spent: spent + freezeCost,
        )
      : this;
  final List<Mission> missions;
  final List<Completion> completions;
  int get xp => completions.fold(0, (total, c) => total + c.xp);
  LevelProgress get level => LevelProgress.fromXp(xp);
  int statXp(LifeStat stat) => completions
      .where((c) => c.stat == stat)
      .fold(0, (total, c) => total + c.xp);
  Streak streak(DateTime now) =>
      Streak.fromDays([...completions.map((c) => c.day), ...frozen], now);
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
    if (completions.length >= 50) BadgeId.fifty,
    if (completions.length >= 100) BadgeId.hundred,
    if (Streak.fromDays([
          ...completions.map((c) => c.day),
          ...frozen,
        ], DateTime.utc(9999)).best >=
        30)
      BadgeId.month,
    if (level.level >= 10) BadgeId.levelTen,
    if (_beatABoss) BadgeId.boss,
  };
  bool get _beatABoss {
    final weeks = <DateTime, int>{};
    for (final c in completions) {
      final week = weekStart(DateTime.parse('${c.day}T00:00:00Z'));
      weeks[week] = (weeks[week] ?? 0) + c.xp;
    }
    return weeks.values.any((xp) => xp >= 300);
  }

  GameState add(Mission mission) {
    if (mission.title.trim().isEmpty ||
        mission.title.length > 80 ||
        missions.any((m) => m.id == mission.id)) {
      throw ArgumentError('Invalid mission');
    }
    return _with(missions: [...missions, mission]);
  }

  GameState archive(String id) => _with(
    missions: missions.map((m) => m.id == id ? m.archive() : m).toList(),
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
    return _with(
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
    return _with(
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
    'frozen': frozen,
    'spent': spent,
    if (profile != null) 'profile': profile!.toJson(),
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
      // Claves nuevas: los datos guardados antes no las tienen.
      frozen: ((json['frozen'] ?? const []) as List).cast<String>(),
      spent: (json['spent'] ?? 0) as int,
      profile: json['profile'] == null
          ? null
          : PlayerProfile.fromJson(
              Map<String, dynamic>.from(json['profile'] as Map),
            ),
    );
  }
}
