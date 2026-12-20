import 'dart:math' as math;
import '../../missions/domain/mission.dart';
import '../../onboarding/domain/profile.dart';
import 'cosmetics.dart';
import 'world.dart';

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

/// Carta al yo futuro: se abre a los 30 días.
class Letter {
  const Letter(this.text, this.day);
  final String text, day;
  static const days = 30;

  /// Días que faltan para poder abrirla; cero si ya se puede.
  int daysLeft(DateTime now) => math.max(
    0,
    days - civilDay(now).difference(DateTime.parse('${day}T00:00:00Z')).inDays,
  );
}

class GameState {
  GameState({
    List<Mission> missions = const [],
    List<Completion> completions = const [],
    List<String> frozen = const [],
    this.spent = 0,
    this.profile,
    this.bonus = 0,
    List<String> chests = const [],
    List<String> owned = const [],
    Map<String, String> look = const {},
    this.glass = false,
    Map<String, int> moods = const {},
    Map<String, List<String>> challenges = const {},
    this.shieldsUsed = 0,
    this.letter,
    Map<String, Map<String, String>> care = const {},
    this.bedtime,
    Map<String, String> exams = const {},
    Map<String, String> notes = const {},
  }) : notes = Map.unmodifiable(notes),
       care = Map.unmodifiable(care),
       exams = Map.unmodifiable(exams),
       moods = Map.unmodifiable(moods),
       challenges = Map.unmodifiable(challenges),
       chests = List.unmodifiable(chests),
       owned = List.unmodifiable(owned),
       look = Map.unmodifiable(look),
       missions = List.unmodifiable(missions),
       completions = List.unmodifiable(completions),
       frozen = List.unmodifiable(frozen);

  /// Días salvados con un comodín: cuentan para la racha, no dan XP.
  final List<String> frozen;
  final int spent;
  final PlayerProfile? profile;

  /// Monedas ganadas en cofres.
  final int bonus;
  final List<String> chests, owned;
  final Map<String, String> look;

  /// Estilo «Cristal».
  final bool glass;

  /// Día → ánimo del 1 al 5.
  final Map<String, int> moods;

  /// Reto → días cumplidos.
  final Map<String, List<String>> challenges;
  static const freezeCost = 50;

  final int shieldsUsed;
  final Letter? letter;

  /// Día → cuidado personal (agua, sueño, comida, diario). Privado.
  final Map<String, Map<String, String>> care;

  /// Hora de acostarse, «23:00».
  final String? bedtime;

  /// Asignatura → día del examen.
  final Map<String, String> exams;

  /// Ajustes y apuntes privados: alergias, menú, metas, revisiones.
  final Map<String, String> notes;
  String note(String key) => notes[key] ?? '';
  GameState setNote(String key, String value) =>
      _with(notes: {...notes, key: value});

  String careOf(DateTime now, String key) => care[dayKey(now)]?[key] ?? '';
  GameState setCare(String key, String value, DateTime now) => _with(
    care: {
      ...care,
      dayKey(now): {...?care[dayKey(now)], key: value},
    },
  );
  GameState withBedtime(String time) => _with(bedtime: time);
  GameState addExam(String subject, DateTime date) => subject.trim().isEmpty
      ? this
      : _with(exams: {...exams, subject.trim(): dayKey(date)});
  GameState removeExam(String subject) =>
      _with(exams: {...exams}..remove(subject));

  bool rewarded(String id, DateTime now) =>
      completions.any((c) => c.missionId == 'care:$id' && c.day == dayKey(now));

  /// XP por cuidarse: cada cosa puntúa una vez al día.
  GameState reward(String id, int xp, LifeStat stat, DateTime now) {
    final today = dayKey(now);
    if (rewarded(id, now) ||
        completions.any((c) => c.day.compareTo(today) > 0)) {
      return this;
    }
    return _with(
      completions: [
        ...completions,
        Completion(
          missionId: 'care:$id',
          period: today,
          day: today,
          xp: xp,
          stat: stat,
        ),
      ],
    );
  }

  static const shieldEvery = 7;
  static const maxShields = 3;

  /// Se gana un escudo por cada 7 días seguidos.
  int get shields {
    final days = {
      ...completions.map((c) => c.day),
      ...frozen,
    }.map((d) => DateTime.parse('${d}T00:00:00Z')).toList()..sort();
    var earned = 0;
    var run = 0;
    DateTime? previous;
    for (final d in days) {
      run = previous != null && d.difference(previous).inDays == 1
          ? run + 1
          : 1;
      if (run % shieldEvery == 0) earned++;
      previous = d;
    }
    return (earned - shieldsUsed).clamp(0, maxShields);
  }

  /// Si ayer quedó vacío y había racha, un escudo lo salva solo.
  GameState protect(DateTime now) {
    if (shields == 0 || !_missedYesterday(now)) return this;
    return _with(
      frozen: [...frozen, _ago(now, 1)],
      shieldsUsed: shieldsUsed + 1,
    );
  }

  String _ago(DateTime now, int n) =>
      dayKey(civilDay(now).subtract(Duration(days: n)));
  bool _missedYesterday(DateTime now) {
    final days = {...completions.map((c) => c.day), ...frozen};
    return !days.contains(_ago(now, 1)) && days.contains(_ago(now, 2));
  }

  /// Escribe la carta; no se puede cambiar mientras siga sellada.
  GameState writeLetter(String text, DateTime now) {
    final clean = text.trim();
    if (clean.isEmpty || (letter != null && letter!.daysLeft(now) > 0)) {
      return this;
    }
    return _with(letter: Letter(clean, dayKey(now)));
  }

  /// 1 moneda por cada 5 XP.
  int get coins => math.max(0, xp ~/ 5 + bonus - spent);

  GameState _with({
    List<Mission>? missions,
    List<Completion>? completions,
    List<String>? frozen,
    int? spent,
    PlayerProfile? profile,
    int? bonus,
    List<String>? chests,
    List<String>? owned,
    Map<String, String>? look,
    bool? glass,
    Map<String, int>? moods,
    Map<String, List<String>>? challenges,
    int? shieldsUsed,
    Letter? letter,
    Map<String, Map<String, String>>? care,
    String? bedtime,
    Map<String, String>? exams,
    Map<String, String>? notes,
  }) => GameState(
    missions: missions ?? this.missions,
    completions: completions ?? this.completions,
    frozen: frozen ?? this.frozen,
    spent: spent ?? this.spent,
    profile: profile ?? this.profile,
    bonus: bonus ?? this.bonus,
    chests: chests ?? this.chests,
    owned: owned ?? this.owned,
    look: look ?? this.look,
    glass: glass ?? this.glass,
    moods: moods ?? this.moods,
    challenges: challenges ?? this.challenges,
    shieldsUsed: shieldsUsed ?? this.shieldsUsed,
    letter: letter ?? this.letter,
    care: care ?? this.care,
    bedtime: bedtime ?? this.bedtime,
    exams: exams ?? this.exams,
    notes: notes ?? this.notes,
  );

  GameState withGlass(bool on) => _with(glass: on);
  GameState withMood(int mood, DateTime now) =>
      _with(moods: {...moods, dayKey(now): mood.clamp(1, 5)});

  /// Restaura una copia sin perder lo privado, que solo vive en este móvil.
  GameState restoredFrom(GameState copy) => copy._with(
    moods: moods,
    letter: letter,
    care: care,
    bedtime: bedtime,
    exams: exams,
    notes: notes,
  );

  /// Acepta el reto si hacía falta y marca hoy.
  GameState checkChallenge(String id, DateTime now) {
    final days = challenges[id];
    final today = dayKey(now);
    if (days == null) return _with(challenges: {...challenges, id: const []});
    if (days.contains(today) || days.length >= Challenge.days) return this;
    return _with(
      challenges: {
        ...challenges,
        id: [...days, today],
      },
    );
  }

  /// Máximo de XP al día por concentración, para que no se pueda inflar.
  static const focusCap = 120;
  GameState focus(int minutes, LifeStat stat, DateTime now) {
    final today = dayKey(now);
    final earned = completions
        .where((c) => c.day == today && c.missionId.startsWith('focus:'))
        .fold(0, (a, c) => a + c.xp);
    final xp = math.min(minutes, focusCap - earned);
    if (xp <= 0 || completions.any((c) => c.day.compareTo(today) > 0)) {
      return this;
    }
    return _with(
      completions: [
        ...completions,
        Completion(
          missionId: 'focus:${now.microsecondsSinceEpoch}',
          period: today,
          day: today,
          xp: xp,
          stat: stat,
        ),
      ],
    );
  }

  GameState buy(String id) {
    final item = furniture.where((f) => f.id == id).firstOrNull;
    if (item == null || owned.contains(id) || coins < item.price) return this;
    return _with(owned: [...owned, id], spent: spent + item.price);
  }

  /// Guarda el test y deja activas exactamente las misiones del plan. Las que
  /// ya existían conservan su id y su historial, aunque cambien de dificultad.
  GameState onboard(PlayerProfile profile, List<Mission> plan) {
    final wanted = {for (final m in plan) missionKey(m.title): m};
    final kept = <String>{};
    final synced = <Mission>[];
    for (final m in [
      ...missions.where((m) => !m.archived),
      ...missions.where((m) => m.archived),
    ]) {
      final key = missionKey(m.title);
      final next = wanted[key];
      synced.add(
        next != null && kept.add(key)
            ? Mission(
                id: m.id,
                title: next.title,
                stat: next.stat,
                cadence: next.cadence,
                difficulty: next.difficulty,
              )
            : m.archive(),
      );
    }
    return plan
        .where((m) => !kept.contains(missionKey(m.title)))
        .fold(
          _with(profile: profile, missions: synced),
          (game, m) => game.add(m),
        );
  }

  /// Ajusta las misiones al nivel actual.
  GameState synced() => profile == null
      ? this
      : onboard(profile!, missionsFor(profile!, level.level));

  bool countsForChest(Mission m) => !m.archived && m.cadence == Cadence.daily;
  bool openedChest(DateTime now) => chests.contains(dayKey(now));
  bool canOpenChest(DateTime now) {
    final daily = missions.where(countsForChest);
    return !openedChest(now) &&
        daily.isNotEmpty &&
        daily.every((m) => isDone(m, now));
  }

  /// Cada séptimo cofre es dorado: como mínimo épico.
  static const goldenEvery = 7;
  int get chestsToGolden => goldenEvery - chests.length % goldenEvery;

  /// +10 % por día de racha a partir del segundo, hasta doblar.
  int chestBonus(DateTime now) =>
      ((streak(now).current - 1) * 10).clamp(0, 100);

  (GameState, ChestPrize?) openChest(DateTime now, math.Random random) {
    if (!canOpenChest(now)) return (this, null);
    final roll = random.nextInt(100);
    var rarity = roll < 4
        ? Rarity.legendary
        : roll < 14
        ? Rarity.epic
        : roll < 40
        ? Rarity.rare
        : Rarity.common;
    if (chestsToGolden == 1 && rarity.index < Rarity.epic.index) {
      rarity = Rarity.epic;
    }
    final base = switch (rarity) {
      Rarity.common => 10 + random.nextInt(16),
      Rarity.rare => 30 + random.nextInt(21),
      Rarity.epic => 70 + random.nextInt(31),
      Rarity.legendary => 200,
    };
    final bonus = chestBonus(now);
    final amount = base + base * bonus ~/ 100;
    // Los cofres buenos pueden regalar algo del armario que aún no tengas.
    final locked = cosmetics
        .where((c) => c.price > 0 && c.price <= 150 && !owns(c))
        .toList();
    final item = rarity.index >= Rarity.epic.index && locked.isNotEmpty
        ? locked[random.nextInt(locked.length)]
        : null;
    return (
      _with(
        chests: [...chests, dayKey(now)],
        bonus: this.bonus + amount,
        owned: [...owned, if (item != null) item.id],
      ),
      ChestPrize(amount, rarity, item: item, bonus: bonus),
    );
  }

  Look get style => Look(look);
  bool owns(Cosmetic c) => c.price == 0 || owned.contains(c.id);

  /// Se pone algo; si aún no es suyo y le llega, lo compra.
  GameState wear(String id) {
    final c = cosmeticById(id);
    if (c == null || (!owns(c) && coins < c.price)) return this;
    final buy = !owns(c);
    return _with(
      look: style.wear(c).worn,
      owned: buy ? [...owned, id] : owned,
      spent: buy ? spent + c.price : spent,
    );
  }

  GameState redeem(String id) {
    final reward = rewardCatalog.where((r) => r.id == id).firstOrNull;
    if (reward == null || coins < reward.cost) return this;
    return _with(spent: spent + reward.cost);
  }

  /// Se puede salvar ayer si quedó vacío y anteayer había racha.
  bool canFreeze(DateTime now) => coins >= freezeCost && _missedYesterday(now);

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

  /// Solo misiones de verdad, sin foco ni cuidados. Las del test llevan el
  /// prefijo «plan:», así que no vale con buscar los dos puntos.
  static bool isMission(Completion c) =>
      !c.missionId.startsWith('care:') && !c.missionId.startsWith('focus:');
  Iterable<Completion> get missionDone => completions.where(isMission);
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
    if (missionDone.length >= 10) BadgeId.ten,
    if (Streak.fromDays(
          completions.map((c) => c.day),
          DateTime.utc(9999),
        ).best >=
        7)
      BadgeId.consistent,
    if (LifeStat.values.every((s) => statXp(s) > 0)) BadgeId.explorer,
    if (level.level >= 5) BadgeId.levelFive,
    if (missionDone.length >= 50) BadgeId.fifty,
    if (missionDone.length >= 100) BadgeId.hundred,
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
    'bonus': bonus,
    'chests': chests,
    'owned': owned,
    'look': look,
    'glass': glass,
    'moods': moods,
    'challenges': challenges,
    'shieldsUsed': shieldsUsed,
    'care': care,
    if (bedtime != null) 'bedtime': bedtime,
    'exams': exams,
    'notes': notes,
    if (letter != null) 'letter': {'text': letter!.text, 'day': letter!.day},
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
      bonus: (json['bonus'] ?? 0) as int,
      chests: ((json['chests'] ?? const []) as List).cast<String>(),
      owned: ((json['owned'] ?? const []) as List).cast<String>(),
      look: Map<String, String>.from((json['look'] ?? const {}) as Map),
      glass: (json['glass'] ?? false) as bool,
      moods: Map<String, int>.from((json['moods'] ?? const {}) as Map),
      challenges: {
        for (final e in ((json['challenges'] ?? const {}) as Map).entries)
          e.key as String: (e.value as List).cast<String>(),
      },
      shieldsUsed: (json['shieldsUsed'] ?? 0) as int,
      care: {
        for (final e in ((json['care'] ?? const {}) as Map).entries)
          e.key as String: Map<String, String>.from(e.value as Map),
      },
      bedtime: json['bedtime'] as String?,
      exams: Map<String, String>.from((json['exams'] ?? const {}) as Map),
      notes: Map<String, String>.from((json['notes'] ?? const {}) as Map),
      letter: json['letter'] == null
          ? null
          : Letter(
              (json['letter'] as Map)['text'] as String,
              (json['letter'] as Map)['day'] as String,
            ),
      profile: json['profile'] == null
          ? null
          : PlayerProfile.fromJson(
              Map<String, dynamic>.from(json['profile'] as Map),
            ),
    );
  }
}
