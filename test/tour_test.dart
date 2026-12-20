import 'package:athox/features/grow/day.dart';
import 'package:athox/features/onboarding/domain/profile.dart';
import 'package:athox/features/onboarding/ui/tour_page.dart';
import 'package:athox/features/progress/domain/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'app_test.dart' show capture;
import 'screens_test.dart' show loadFonts;

void main() {
  setUpAll(loadFonts);

  test('tu día sale de lo que contaste en el test', () {
    final game = GameState(
      profile: const PlayerProfile(
        interests: ['study'],
        obstacle: 'phone',
        minutes: 10,
      ),
    );
    final routes = {
      for (var d = 1; d <= 9; d++) dayPlan(game, DateTime(2026, 3, d))[1].route,
    };
    expect(routes, containsAll(['/study', '/focus']));
    final bodies = [
      for (var d = 1; d <= 9; d++) dayPlan(game, DateTime(2026, 3, d))[0],
    ];
    expect(bodies.map((t) => t.title), contains('El entreno de 7 minutos'));
  });

  testWidgets('el recorrido se ve en pequeño y termina', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    var done = false;
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          theme: ThemeData.dark(),
          home: TourPage(onDone: () => done = true),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await capture(tester, key, 's-tour');
    for (final label in ['Siguiente', 'Siguiente', 'Empezar']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    expect(done, isTrue);
    await tester.pumpWidget(const SizedBox());
  });
}
