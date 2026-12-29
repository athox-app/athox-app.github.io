import 'package:athox/core/reminders.dart';
import 'package:athox/features/onboarding/domain/profile.dart';
import 'package:athox/features/progress/domain/game.dart';
import 'package:athox/features/progress/ui/game_controller.dart';
import 'package:athox/features/routines/routine.dart';
import 'package:athox/features/routines/routines_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'persistence_test.dart' show MemoryRepository;
import 'screens_test.dart' show loadFonts, profile;

void main() {
  setUpAll(loadFonts);
  final now = DateTime(2026, 1, 5, 10);

  test('se guardan, se leen y las rutas sugeridas tienen 3 a 8 pasos', () {
    final ideas = suggestedRoutines(profile);
    final game = withRoutines(GameState(), ideas);
    expect(routinesOf(game).length, ideas.length);
    expect(
      routinesOf(game).first.steps.first.title,
      ideas.first.steps.first.title,
    );
    for (final p in [
      null,
      profile,
      PlayerProfile(
        name: 'a',
        areas: const [],
        interests: const [],
        obstacle: 'start',
        minutes: 10,
        occupation: 'study',
        mood: 1,
        bedtime: '00:30',
        chrono: 'late',
      ),
    ]) {
      for (final r in suggestedRoutines(p)) {
        expect(r.steps.length, inInclusiveRange(3, 8), reason: r.name);
        expect(r.hour, inInclusiveRange(0, 23));
      }
    }
    // Acostarse a las 00:30: se apaga el día a las 23:30.
    final late = suggestedRoutines(
      PlayerProfile(
        name: 'a',
        areas: const [],
        interests: const [],
        obstacle: 'start',
        minutes: 10,
        bedtime: '00:30',
      ),
    );
    expect(late.last.time, '23:30');
  });

  test('la racha de rutinas cuenta días seguidos y hoy no la rompe', () {
    final r = suggestedRoutines(profile).first;
    var g = withRoutines(GameState(), [r]);
    expect(routineStreak(g, now), 0);
    for (final d in [2, 3, 4]) {
      g = g.reward(
        routineRewardId(r),
        10,
        profile.areas.first,
        DateTime(2026, 1, d, 9),
      );
    }
    expect(routineStreak(g, now), 3);
    final today = g.reward(routineRewardId(r), 10, profile.areas.first, now);
    expect(routineStreak(today, now), 4);
    expect(routineDone(today, r, now), isTrue);
    expect(routineStreak(g, DateTime(2026, 1, 8)), 0);
  });

  test('los avisos de rutinas salen a su hora y no si ya está hecha', () {
    final r = suggestedRoutines(profile).first.copy(time: '18:15');
    final g = withRoutines(GameState(), [r]);
    final at = remindersFor(g, now).where((x) => x.title.contains(r.name));
    expect(at.length, 7);
    expect(at.every((x) => x.at.hour == 18 && x.at.minute == 15), isTrue);
    final done = g.reward(routineRewardId(r), 10, profile.areas.first, now);
    expect(
      remindersFor(done, now).where((x) => x.title.contains(r.name)).length,
      6,
    );
    final off = withRoutines(GameState(), [r.copy(remind: false)]);
    expect(
      remindersFor(off, now).where((x) => x.title.contains(r.name)),
      isEmpty,
    );
  });

  testWidgets('añadir una sugerida, crear una propia y completarla', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(384, 1400);
    addTearDown(tester.view.reset);
    final repository = MemoryRepository()
      ..game = GameState().onboard(profile, missionsFor(profile));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [repositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(home: RoutinesPage()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.textContaining('Añadir «Mañana tranquila»'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(routinesOf(repository.game).length, 1);

    // Crear una propia.
    await tester.tap(find.text('Crear una rutina mía'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await tester.enterText(find.byType(TextField).first, 'Mi noche');
    await tester.pump();
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Guardar rutina'),
          )
          .onPressed,
      isNull,
      reason: 'con menos de 3 pasos no se puede guardar',
    );
    await tester.tap(find.textContaining('Noche').first);
    await tester.pump();
    await tester.enterText(find.byType(TextField).last, 'Apagar luces');
    await tester.tap(find.byTooltip('Añadir paso'));
    await tester.pump();
    await tester.tap(find.textContaining('Un vaso de agua').first);
    await tester.pump();
    await tester.tap(find.textContaining('Respirar').first);
    await tester.pump();
    expect(find.text('Apagar luces'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar rutina'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    final mine = routinesOf(repository.game);
    expect(mine.length, 2);
    expect(mine.last.name, 'Mi noche');
    expect(mine.last.slot, Slot.night);
    expect(mine.last.steps.length, 3);

    // Recorrer la primera.
    await tester.tap(find.text('Empezar').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    final steps = mine.first.steps.length;
    for (var i = 0; i < steps; i++) {
      expect(find.textContaining('PASO ${i + 1} DE $steps'), findsOneWidget);
      await tester.tap(
        find.widgetWithText(
          FilledButton,
          i + 1 == steps ? 'Terminar' : 'Hecho',
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));
    }
    expect(find.text('Rutina completa'), findsWidgets);
    final today = DateTime.now();
    expect(
      repository.game.rewarded(routineRewardId(mine.first), today),
      isTrue,
    );
    expect(routineStreak(repository.game, today), 1);
    await tester.tap(find.text('Volver'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('✓ Hecha hoy'), findsOneWidget);

    // Borrar la propia.
    await tester.tap(find.byTooltip('Editar').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await tester.ensureVisible(find.text('Borrar rutina'));
    await tester.tap(find.text('Borrar rutina'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    expect(routinesOf(repository.game).length, 1);
    await tester.pumpWidget(const SizedBox());
  });
}
