import 'dart:math';
import 'package:athox/core/reminders.dart';
import 'package:athox/features/progress/domain/cosmetics.dart';
import 'game_test.dart' show mission;
import 'package:athox/features/missions/domain/mission.dart';
import 'package:athox/features/onboarding/domain/profile.dart';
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
    var game = GameState(completions: [done('2026-12-17', 400, LifeStat.mind)]);
    expect(game.coins, 80);
    final now = DateTime(2026, 12, 19);
    expect(game.canFreeze(now), isTrue);
    game = game.freeze(now);
    expect(game.coins, 30);
    expect(game.streak(now).current, 2);
    game = game.redeem('social15');
    expect(game.coins, 10);
    expect(game.redeem('social15').coins, 10);
    expect(GameState.fromJson(game.toJson()).coins, 10);
  });

  test('el test crea un plan a medida y no repite misiones', () {
    const profile = PlayerProfile(
      name: 'Ana',
      areas: [LifeStat.mind, LifeStat.health],
      interests: ['study', 'gym'],
      minutes: 15,
    );
    final plan = planFor(profile);
    expect(plan.where((i) => i.cadence == Cadence.daily), isNotEmpty);
    expect(plan.where((i) => i.id.startsWith('week-')), hasLength(2));
    expect(plan.map((i) => i.id), containsAll(['study', 'gym']));
    final missions = missionsFor(profile);
    final game = GameState().onboard(profile, missions);
    expect(game.onboard(profile, missions).missions.length, plan.length);
    expect(GameState.fromJson(game.toJson()).profile!.name, 'Ana');
  });

  test('el abandono pasa factura y los avisos lo dicen', () {
    final game = GameState(
      missions: [mission()],
    ).complete('a', DateTime(2026, 1, 1, 10));
    final now = DateTime(2026, 1, 5, 10);
    expect(idleDays(game, DateTime(2026, 1, 2)), 0);
    expect(idleDays(game, now), 3);
    final later = remindersFor(game, now);
    expect(later.every((r) => r.at.isAfter(now)), isTrue);
    expect(later.first.title, 'Tu personaje está empeorando');
    final done = remindersFor(game, DateTime(2026, 1, 1, 12));
    expect(done.first.at.day, 2);
  });

  test('cofre, armario y misiones que suben de nivel', () {
    final day = DateTime(2026, 1, 1, 10);
    var game = GameState(missions: [mission()]);
    expect(game.canOpenChest(day), isFalse);
    game = game.complete('a', day);
    final (opened, prize) = game.openChest(day, Random(1));
    expect(prize!.coins, greaterThan(0));
    expect(opened.coins, game.coins + prize.coins);
    expect(opened.openChest(day, Random(1)).$2, isNull);
    final rich = GameState(bonus: 100).wear('glasses');
    expect(rich.coins, 40);
    expect(rich.style.of(Slot.accessory).id, 'glasses');
    expect(rich.wear('gold').coins, 40);
    expect(GameState.fromJson(rich.toJson()).owned, ['glasses']);

    const profile = PlayerProfile(areas: [LifeStat.mind], interests: ['read']);
    final start = GameState().onboard(profile, missionsFor(profile));
    final later = start.onboard(profile, missionsFor(profile, 3));
    final read = later.missions.firstWhere((m) => m.title == 'Leer 20 páginas');
    expect(
      read.id,
      start.missions.firstWhere((m) => m.title == 'Leer 10 páginas').id,
    );
  });

  test('foco con tope, retos, muebles y ánimo que no se sube', () {
    final day = DateTime(2026, 1, 1, 10);
    var game = GameState(bonus: 100).focus(60, LifeStat.mind, day);
    game = game.focus(90, LifeStat.mind, day.add(const Duration(hours: 1)));
    expect(game.xp, GameState.focusCap);
    game = game.checkChallenge('read', day).checkChallenge('read', day);
    game = game.checkChallenge('read', day);
    expect(game.challenges['read'], hasLength(1));
    game = game.buy('room_bed').buy('room_bed').withMood(5, day);
    expect(game.owned, ['room_bed']);
    final copy = GameState.fromJson(game.toJson());
    expect(copy.moods.values.single, 5);
    expect(copy.challenges['read'], hasLength(1));
    expect(game.restoredFrom(GameState()).moods, game.moods);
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
