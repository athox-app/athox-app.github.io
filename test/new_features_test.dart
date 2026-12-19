import 'package:athox/features/missions/domain/mission.dart';
import 'package:athox/features/progress/domain/game.dart';
import 'package:athox/features/progress/domain/month.dart';
import 'package:flutter_test/flutter_test.dart';

GameState streakOf(int days, DateTime last) => GameState(
  completions: [
    for (var i = days - 1; i >= 0; i--)
      Completion(
        missionId: 'm$i',
        period: dayKey(last.subtract(Duration(days: i))),
        day: dayKey(last.subtract(Duration(days: i))),
        xp: 10,
        stat: LifeStat.mind,
      ),
  ],
);

void main() {
  final today = DateTime(2026, 3, 20);

  test('un escudo por cada 7 días, y como mucho tres', () {
    expect(streakOf(6, today).shields, 0);
    expect(streakOf(14, today).shields, 2);
    expect(streakOf(70, today).shields, GameState.maxShields);
  });

  test('el escudo salva ayer y solo se gasta una vez', () {
    final missed = streakOf(7, today.subtract(const Duration(days: 2)));
    final saved = missed.protect(today);
    expect(saved.streak(today).current, 8);
    expect(saved.shields, 0);
    expect(identical(saved.protect(today), saved), isTrue);
    // Dos días perdidos ya no se salvan.
    final gone = streakOf(7, today.subtract(const Duration(days: 3)));
    expect(identical(gone.protect(today), gone), isTrue);
  });

  test('la carta queda sellada 30 días y sobrevive a guardar y restaurar', () {
    final game = GameState().writeLetter('  Hola  ', today);
    expect(game.letter!.text, 'Hola');
    expect(game.letter!.daysLeft(today), 30);
    expect(identical(game.writeLetter('otra', today), game), isTrue);
    expect(game.letter!.daysLeft(today.add(const Duration(days: 30))), 0);
    expect(GameState.fromJson(game.toJson()).letter!.text, 'Hola');
    expect(game.restoredFrom(GameState()).letter!.text, 'Hola');
  });

  test('el resumen solo cuenta su mes', () {
    final recap = MonthRecap.of(streakOf(25, today), today);
    expect(recap.missions, 20);
    expect(recap.activeDays, 20);
    expect(recap.bestRun, 20);
    expect(recap.topStat, LifeStat.mind);
    expect(MonthRecap.of(GameState(), today).topStat, isNull);
  });
}
