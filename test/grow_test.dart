import 'package:athox/features/food/kitchen.dart';
import 'package:athox/features/food/recipes.dart';
import 'package:athox/features/grow/day.dart';
import 'package:athox/features/grow/grow_pages.dart';
import 'package:athox/features/grow/lessons.dart';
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

  test('las recetas respetan las alergias y usan alimentos que existen', () {
    for (final r in recipes) {
      expect(r.ingredients.every(foods.containsKey), isTrue, reason: r.name);
    }
    final avoid = {...diets};
    for (final meal in Meal.values) {
      expect(
        recipes.any((r) => r.meal == meal && r.allowed(avoid)),
        isTrue,
        reason: 'sin nada para ${meal.name} evitando todo',
      );
    }
    expect(
      cookWith(
        {'huevo', 'tomate'},
        {'huevo'},
      ).any((m) => m.$1.ingredients.contains('huevo')),
      isFalse,
    );
    expect(
      weekMenu({'gluten'}, 3, {}).every((d) => d.$1!.allowed({'gluten'})),
      isTrue,
    );
    expect(
      plateAdvice(['brocoli', 'pollo', 'arroz']),
      startsWith('¡Plato completo'),
    );
  });

  test('el día se suaviza tras dormir mal y las lecciones son válidas', () {
    final now = DateTime(2026, 3, 20);
    final tired = GameState().setCare('sleep', 'mal', now);
    expect(dayPlan(tired, now).map((t) => t.route), [
      '/water',
      '/breathe',
      '/day',
    ]);
    for (final l in lessons) {
      expect(l.right, inInclusiveRange(0, l.options.length - 1));
    }
  });

  testWidgets('las pantallas nuevas de comida y metas funcionan', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    final repository = MemoryRepository()..game = GameState();
    final key = GlobalKey();
    Future<void> open(Widget page) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [repositoryProvider.overrideWithValue(repository)],
          child: RepaintBoundary(
            key: key,
            child: MaterialApp(
              key: UniqueKey(),
              theme: ThemeData.dark(),
              home: page,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '${page.runtimeType}');
    }

    for (final (name, page) in [
      ('recetas', const RecipesPage()),
      ('receta', RecipePage(recipes[5])),
      ('nevera', const FridgePage()),
      ('plato', const PlatePage()),
      ('menu', const MenuPage()),
      ('arcoiris', const RainbowPage()),
      ('alergias', const DietPage()),
      ('energia', const EnergyPage()),
      ('leccion', LessonPage(lessons.first)),
      ('metas', const GoalsPage()),
    ]) {
      await open(page);
      await capture(tester, key, 's-$name');
    }

    await scrollTo(tester, find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'Aprobar mates');
    await scrollTo(tester, find.text('Crear meta'));
    await tester.tap(find.text('Crear meta'));
    await tester.pumpAndSettle();
    expect(readGoals(repository.game.note('goals')), hasLength(1));
    await tester.pumpWidget(const SizedBox());
  });
}
