import 'package:athox/app.dart';
import 'package:athox/features/onboarding/domain/profile.dart';
import 'package:athox/features/progress/domain/game.dart';
import 'package:athox/features/progress/ui/game_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'persistence_test.dart' show MemoryRepository;
import 'screens_test.dart' show loadFonts, played, profile;

const routes = [
  '/', '/missions', '/profile', '/wardrobe', '/boss', '/week', '/shop',
  '/focus', '/room', '/mood', '/challenges', '/league', '/account', //
  '/streak', '/evolution', '/letter', '/wrapped', '/duels', '/body', '/mind',
  '/game',
  '/workouts',
  '/breathe',
  '/stuck',
  '/food',
  '/water',
  '/routines',
  '/sleep',
  '/journal', '/study', '/support', '/day', '/goals', '/learn', '/review',
];

/// Pulsa todo lo que se puede pulsar en cada pantalla y apunta los errores.
void main() {
  setUpAll(loadFonts);

  final games = {
    'nueva': () => GameState().onboard(profile, missionsFor(profile)),
    'con historia': played,
  };
  for (final entry in games.entries) {
    testWidgets('pulsar todo: ${entry.key}', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 740);
      addTearDown(tester.view.reset);
      final problems = <String>{};
      final buttons = find.byWidgetPredicate(
        (w) =>
            w is ButtonStyleButton ||
            w is IconButton ||
            w is ListTile ||
            w is RawChip ||
            w is GestureDetector && w.onTap != null,
      );
      Future<void> settle() async {
        // Hay animaciones sin fin: se avanza a saltos.
        for (var i = 0; i < 12; i++) {
          await tester.pump(const Duration(milliseconds: 120));
        }
      }

      for (final route in routes) {
        for (var index = 0; index < 40; index++) {
          final repository = MemoryRepository()..game = entry.value();
          await tester.pumpWidget(
            ProviderScope(
              key: UniqueKey(),
              overrides: [repositoryProvider.overrideWithValue(repository)],
              child: const AthoxApp(),
            ),
          );
          await settle();
          final router = GoRouter.of(tester.element(find.byType(AppShell)));
          if (route != '/') router.push(route);
          await settle();
          var error = tester.takeException();
          if (error != null) problems.add('$route abrir: $error');
          final found = buttons.hitTestable();
          if (index >= found.evaluate().length) break;
          final what = found.evaluate().elementAt(index).widget.runtimeType;
          await tester.tap(found.at(index), warnIfMissed: false);
          await settle();
          error = tester.takeException();
          if (error != null) {
            problems.add('$route botón $index ($what): $error');
          }
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 30));
          error = tester.takeException();
          if (error != null) problems.add('$route cerrar $index: $error');
        }
      }
      expect(problems, isEmpty, reason: problems.join('\n\n'));
    }, timeout: const Timeout(Duration(minutes: 5)));
  }
}
