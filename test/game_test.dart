import 'package:athox/features/missions/domain/mission.dart';
import 'package:athox/features/progress/domain/game.dart';
import 'package:flutter_test/flutter_test.dart';

Mission mission({
  String id = 'a',
  Cadence cadence = Cadence.daily,
  LifeStat stat = LifeStat.health,
  Difficulty difficulty = Difficulty.light,
}) => Mission(
  id: id,
  title: 'Caminar',
  stat: stat,
  cadence: cadence,
  difficulty: difficulty,
);

void main() {
  group('XP y niveles', () {
    test('límites exactos y exceso de XP', () {
      final expected = {
        0: (1, 0, 100),
        99: (1, 99, 100),
        100: (2, 0, 150),
        249: (2, 149, 150),
        250: (3, 0, 200),
        701: (5, 1, 300),
      };
      for (final entry in expected.entries) {
        final level = LevelProgress.fromXp(entry.key);
        expect((level.level, level.earned, level.required), entry.value);
      }
      expect(() => LevelProgress.fromXp(-1), throwsArgumentError);
    });
    test('una recompensa suma exactamente al stat seleccionado', () {
      final game = GameState(
        missions: [
          mission(stat: LifeStat.mind, difficulty: Difficulty.ambitious),
        ],
      ).complete('a', DateTime(2026, 12, 12));
      expect(game.xp, 100);
      expect(game.level.level, 2);
      expect(game.statXp(LifeStat.mind), 100);
      expect(game.statXp(LifeStat.health), 0);
    });
    test('pulsaciones repetidas no duplican XP', () {
      var game = GameState(missions: [mission()]);
      for (var i = 0; i < 10; i++) {
        game = game.complete('a', DateTime(2026, 12, 12, i));
      }
      expect(game.xp, 25);
      expect(game.completions, hasLength(1));
    });
    test('diaria disponible al cruzar medianoche', () {
      final game = GameState(missions: [mission()])
          .complete('a', DateTime(2026, 12, 12, 23, 59))
          .complete('a', DateTime(2026, 12, 13));
      expect(game.xp, 50);
    });
    test('semanal se renueva el lunes incluso entre años', () {
      var game = GameState(
        missions: [mission(cadence: Cadence.weekly)],
      ).complete('a', DateTime(2026, 12, 31));
      game = game.complete('a', DateTime(2027, 1, 3, 23, 59));
      expect(game.xp, 25);
      game = game.complete('a', DateTime(2027, 1, 4));
      expect(game.xp, 50);
      expect(
        game.missionStreak(game.missions.first, DateTime(2027, 1, 4)).current,
        2,
      );
    });
    test('una misión única nunca se repite', () {
      final game = GameState(
        missions: [mission(cadence: Cadence.once)],
      ).complete('a', DateTime(2026)).complete('a', DateTime(2027));
      expect(game.xp, 25);
    });
    test('archivar conserva XP y bloquea nuevas recompensas', () {
      final game = GameState(missions: [mission()])
          .complete('a', DateTime(2026))
          .archive('a')
          .complete('a', DateTime(2026, 1, 2));
      expect(game.xp, 25);
      expect(game.badges, contains(BadgeId.first));
      expect(game.missions.single.archived, true);
    });
    test('misión inexistente y reloj atrasado no conceden XP', () {
      var game = GameState(
        missions: [mission()],
      ).complete('a', DateTime(2026, 12, 12));
      game = game
          .complete('unknown', DateTime(2026, 12, 13))
          .complete('a', DateTime(2026, 12, 11));
      expect(game.xp, 25);
    });
    test('rechaza títulos vacíos e ids repetidos', () {
      final game = GameState(missions: [mission()]);
      expect(() => game.add(mission()), throwsArgumentError);
      expect(
        () => GameState().add(
          const Mission(
            id: 'b',
            title: ' ',
            stat: LifeStat.mind,
            cadence: Cadence.daily,
            difficulty: Difficulty.light,
          ),
        ),
        throwsArgumentError,
      );
    });
  });
  group('rachas de calendario', () {
    test('inicio, ayer con margen, interrupción y récord', () {
      const days = ['2026-12-10', '2026-12-11', '2026-12-12'];
      expect(Streak.fromDays([], DateTime(2026)).current, 0);
      expect(Streak.fromDays(days, DateTime(2026, 12, 12)).current, 3);
      expect(Streak.fromDays(days, DateTime(2026, 12, 13)).current, 3);
      final broken = Streak.fromDays(days, DateTime(2026, 12, 14));
      expect(broken.current, 0);
      expect(broken.best, 3);
    });
    test('ordena, elimina duplicados e ignora días futuros', () {
      final streak = Streak.fromDays([
        '2026-12-12',
        '2026-12-11',
        '2026-12-11',
        '2026-12-20',
      ], DateTime(2026, 12, 12));
      expect(streak.current, 2);
      expect(streak.best, 2);
    });
    test('cambios de horario, mes, año y año bisiesto', () {
      for (final days in [
        ['2026-03-28', '2026-03-29', '2026-03-30'],
        ['2026-10-24', '2026-10-25', '2026-10-26'],
        ['2026-12-31', '2027-01-01', '2027-01-02'],
        ['2028-02-28', '2028-02-29', '2028-03-01'],
      ]) {
        final end = DateTime.parse(days.last);
        expect(Streak.fromDays(days, end).current, 3);
      }
    });
    test('un hueco reinicia la racha pero conserva el récord', () {
      final streak = Streak.fromDays([
        '2026-12-01',
        '2026-12-02',
        '2026-12-03',
        '2026-12-05',
      ], DateTime(2026, 12, 5));
      expect(streak.current, 1);
      expect(streak.best, 3);
    });
  });
  group('logros e historial', () {
    test('se desbloquean las insignias ganadas y se conservan', () {
      var game = GameState(
        missions: [
          for (final stat in LifeStat.values)
            mission(
              id: stat.name,
              stat: stat,
              difficulty: Difficulty.ambitious,
            ),
        ],
      );
      for (var i = 1; i <= 10; i++) {
        game = game.complete(
          LifeStat.values[(i - 1) % 5].name,
          DateTime(2026, 12, i),
        );
      }
      expect(game.badges, {
        BadgeId.first,
        BadgeId.ten,
        BadgeId.consistent,
        BadgeId.explorer,
        BadgeId.levelFive,
        BadgeId.boss,
      });
      expect(game.streak(DateTime(2027)).current, 0);
      expect(game.badges, {
        BadgeId.first,
        BadgeId.ten,
        BadgeId.consistent,
        BadgeId.explorer,
        BadgeId.levelFive,
        BadgeId.boss,
      });
    });
    test('serialización conserva periodos, recompensas y archivo', () {
      final game = GameState(
        missions: [mission()],
      ).complete('a', DateTime(2026)).archive('a');
      final restored = GameState.fromJson(game.toJson());
      expect(restored.toJson(), game.toJson());
      expect(restored.xp, 25);
      expect(restored.missions.single.archived, true);
      expect(() => GameState.fromJson({'version': 2}), throwsFormatException);
    });
  });
}
