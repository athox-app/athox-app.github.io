import 'package:athox/app.dart';
import 'package:athox/features/onboarding/domain/profile.dart';
import 'package:athox/features/progress/domain/game.dart';
import 'package:athox/features/progress/ui/game_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'app_test.dart' show capture;
import 'monkey_test.dart' show routes;
import 'persistence_test.dart' show MemoryRepository;
import 'screens_test.dart' show loadFonts, profile;

/// Cada pantalla de una cuenta nueva, al tamaño de un móvil real.
void main() {
  setUpAll(loadFonts);
  testWidgets('capturas de una cuenta recién creada', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(384, 832);
    tester.view.padding = const FakeViewPadding(top: 32, bottom: 20);
    addTearDown(tester.view.reset);
    final repository = MemoryRepository()
      ..game = GameState().onboard(profile, missionsFor(profile));
    final key = GlobalKey();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [repositoryProvider.overrideWithValue(repository)],
        child: RepaintBoundary(key: key, child: const AthoxApp()),
      ),
    );
    Future<void> settle() async {
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 120));
      }
    }

    await settle();
    final router = GoRouter.of(tester.element(find.byType(AppShell)));
    for (final route in routes) {
      if (route != '/') router.push(route);
      await settle();
      final name = route == '/' ? 'hoy' : route.substring(1);
      await capture(tester, key, 'n-$name');
      final lists = find.byType(Scrollable).hitTestable();
      if (lists.evaluate().isNotEmpty) {
        final position = tester.state<ScrollableState>(lists.first).position;
        if (position.axis == Axis.vertical && position.maxScrollExtent > 60) {
          position.jumpTo(position.maxScrollExtent);
          await settle();
          await capture(tester, key, 'n-$name-abajo');
          position.jumpTo(0);
        }
      }
      expect(tester.takeException(), isNull, reason: route);
      if (router.canPop()) router.pop();
      await settle();
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 30));
  });
}
