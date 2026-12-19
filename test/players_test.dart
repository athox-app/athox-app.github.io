import 'package:athox/features/care/breathe_page.dart';
import 'package:athox/features/care/workout_page.dart';
import 'package:athox/features/progress/domain/game.dart';
import 'package:athox/features/progress/ui/game_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'app_test.dart' show capture, scrollTo;
import 'persistence_test.dart' show MemoryRepository;
import 'screens_test.dart' show loadFonts;

void main() {
  setUpAll(loadFonts);

  Future<MemoryRepository> open(
    WidgetTester tester,
    Widget page,
    Key key,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final repository = MemoryRepository()..game = GameState();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [repositoryProvider.overrideWithValue(repository)],
        child: RepaintBoundary(
          key: key,
          child: MaterialApp(theme: ThemeData.dark(), home: page),
        ),
      ),
    );
    return repository;
  }

  testWidgets('un entreno entero suma XP', (tester) async {
    final key = GlobalKey();
    final repository = await open(tester, WorkoutPlayer(workouts.first), key);
    await scrollTo(tester, find.text('Empezar'));
    await tester.tap(find.text('Empezar'));
    await tester.pump(const Duration(seconds: 20));
    await capture(tester, key, 's-entreno');
    for (var i = 0; i < 500; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pump(const Duration(seconds: 5));
    expect(tester.takeException(), isNull);
    expect(repository.game.xp, 30);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('respirar tres minutos suma XP', (tester) async {
    final key = GlobalKey();
    final repository = await open(tester, const BreathePage(), key);
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text('Respirar'));
    await tester.pump(const Duration(seconds: 2));
    await capture(tester, key, 's-respirar');
    for (var i = 0; i < 200; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pump(const Duration(seconds: 5));
    expect(tester.takeException(), isNull);
    expect(repository.game.xp, 15);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });
}
