import 'package:athox/core/reminders.dart';
import 'package:athox/features/care/figure.dart';
import 'package:athox/features/care/workout_page.dart';
import 'package:athox/features/progress/domain/cosmetics.dart';
import 'package:athox/features/progress/domain/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:athox/features/missions/domain/mission.dart';

void main() {
  final now = DateTime(2026, 3, 20, 12);

  test('cada cuidado da XP una vez al día', () {
    final game = GameState().reward('water', 10, LifeStat.health, now);
    expect(game.xp, 10);
    expect(
      identical(game.reward('water', 10, LifeStat.health, now), game),
      isTrue,
    );
    expect(
      game
          .reward(
            'water',
            10,
            LifeStat.health,
            now.add(const Duration(days: 1)),
          )
          .xp,
      20,
    );
  });

  test('lo privado se guarda y sobrevive a restaurar', () {
    final game = GameState()
        .setCare('water', '3', now)
        .withBedtime('23:00')
        .addExam('Mates', now);
    final copy = GameState.fromJson(game.toJson());
    expect(copy.careOf(now, 'water'), '3');
    expect(copy.exams, hasLength(1));
    expect(game.restoredFrom(GameState()).bedtime, '23:00');
    expect(copy.removeExam('Mates').exams, isEmpty);
    expect(
      remindersFor(copy, now).where((r) => r.title.contains('dormir')),
      hasLength(7),
    );
  });

  test('todos los ejercicios tienen dibujo e instrucciones', () {
    for (final w in workouts) {
      for (final id in w.exercises) {
        expect(exerciseInfo, contains(id));
        final (a, b) = poses[id]!;
        expect(a.split(' '), hasLength(11), reason: id);
        expect(b.split(' '), hasLength(11), reason: id);
      }
    }
  });

  testWidgets('el muñeco se pinta en las dos posturas', (tester) async {
    for (final id in poses.keys) {
      for (final t in [0.0, 1.0]) {
        await tester.pumpWidget(
          CustomPaint(painter: ExerciseFigure(id, t, Look(const {}))),
        );
        expect(tester.takeException(), isNull);
      }
    }
  });
}
