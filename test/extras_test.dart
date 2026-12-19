import 'package:athox/features/missions/domain/mission.dart';
import 'package:athox/features/progress/domain/extras.dart';
import 'package:athox/features/progress/domain/game.dart';
import 'package:flutter_test/flutter_test.dart';

Completion done(String day, int xp, LifeStat stat) =>
    Completion(missionId: 'm', period: day, day: day, xp: xp, stat: stat);

void main() {
  test('títulos de nivel', () {
    expect([1, 3, 5, 12, 40].map(titleIndex), [0, 2, 3, 5, 6]);
  });

  test('clase según el área dominante o el equilibrio', () {
    expect(classFor(GameState()), isNull);
    expect(
      classFor(GameState(completions: [done('2026-12-14', 50, LifeStat.mind)])),
      LifeClass.monk,
    );
    expect(
      classFor(
        GameState(
          completions: [
            for (final s in LifeStat.values) done('2026-12-14', 50, s),
          ],
        ),
      ),
      LifeClass.polymath,
    );
  });

  test('deshacer solo quita lo completado hoy', () {
    const mission = Mission(
      id: 'm',
      title: 'Leer',
      stat: LifeStat.mind,
      cadence: Cadence.daily,
      difficulty: Difficulty.light,
    );
    final today = DateTime(2026, 12, 19);
    final game = GameState(missions: [mission]).complete('m', today);
    expect(game.canUndo(mission, today), isTrue);
    expect(game.undo('m', today).xp, 0);
    final tomorrow = DateTime(2026, 12, 20);
    expect(game.canUndo(mission, tomorrow), isFalse);
    expect(game.undo('m', tomorrow).xp, 25);
  });

  test('monedas, canje y comodín de racha', () {
    var game = GameState(
      completions: [done('2026-12-17', 400, LifeStat.mind)],
    ).addReward(const Reward('r', 'Series', 20));
    expect(game.coins, 80);
    final now = DateTime(2026, 12, 19);
    expect(game.canFreeze(now), isTrue);
    game = game.freeze(now);
    expect(game.coins, 30);
    expect(game.streak(now).current, 2);
    game = game.redeem('r');
    expect(game.coins, 10);
    expect(game.redeem('r').coins, 10);
    expect(GameState.fromJson(game.toJson()).coins, 10);
  });

  test('el jefe solo recibe daño de la semana y recuerda los derrotados', () {
    final game = GameState(
      completions: [
        done('2026-12-08', 300, LifeStat.health), // semana anterior
        done('2026-12-14', 100, LifeStat.health), // lunes actual
      ],
    );
    final boss = WeeklyBoss.of(game, DateTime(2026, 12, 19));
    expect(boss.damage, 100);
    expect(boss.remaining, 200);
    expect(boss.defeated, 1);
    expect(boss.daysLeft, 2);
    expect(boss.beaten, isFalse);
  });
}
