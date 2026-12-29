import 'dart:io';
import 'package:athox/app.dart';
import 'package:athox/core/theme.dart';
import 'package:athox/features/onboarding/domain/profile.dart';
import 'package:athox/features/onboarding/ui/onboarding_page.dart';
import 'package:athox/features/missions/domain/mission.dart';
import 'package:athox/features/progress/domain/game.dart';
import 'package:athox/features/progress/ui/game_controller.dart';
import 'package:athox/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'app_test.dart' show capture, scrollTo;
import 'persistence_test.dart' show MemoryRepository;

const profile = PlayerProfile(
  name: 'Alex',
  areas: [LifeStat.health, LifeStat.mind, LifeStat.creativity],
  interests: ['gym', 'read', 'music'],
  obstacle: 'phone',
  minutes: 30,
);

/// Una partida con una semana de historia y todo lo diario de hoy hecho.
GameState played({bool today = true}) {
  var game = GameState().onboard(profile, missionsFor(profile));
  final now = DateTime.now();
  for (var day = 6; day >= (today ? 0 : 1); day--) {
    final at = DateTime(now.year, now.month, now.day - day, 0, 1);
    for (final m in game.missions.where(game.countsForChest).toList()) {
      game = game.complete(m.id, at).synced();
    }
  }
  return game;
}

Future<void> loadFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final roboto = FontLoader('Roboto');
  for (final weight in ['Thin', 'Light', 'Regular', 'Medium', 'Bold']) {
    final file = File(
      '$root/bin/cache/artifacts/material_fonts/Roboto-$weight.ttf',
    );
    if (file.existsSync()) {
      roboto.addFont(
        Future.value(ByteData.sublistView(file.readAsBytesSync())),
      );
    }
  }
  await roboto.load();
  final icons = FontLoader('packages/cupertino_icons/CupertinoIcons')
    ..addFont(
      rootBundle.load('packages/cupertino_icons/assets/CupertinoIcons.ttf'),
    );
  await icons.load();
}

void main() {
  setUpAll(loadFonts);

  for (final (label, size, scale) in [
    ('movil', const Size(390, 844), 1.0),
    ('pequeño', const Size(320, 640), 1.5),
  ]) {
    testWidgets('todas las pantallas sin errores: $label', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final repository = MemoryRepository()..game = played();
      final boundary = GlobalKey();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [repositoryProvider.overrideWithValue(repository)],
          child: RepaintBoundary(key: boundary, child: const AthoxApp()),
        ),
      );
      await tester.pumpAndSettle();
      Future<void> shot(String name) async {
        expect(tester.takeException(), isNull, reason: name);
        if (label == 'movil') await capture(tester, boundary, 's-$name');
      }

      await shot('hoy');
      final router = GoRouter.of(tester.element(find.byType(AppShell)));
      for (final route in [
        '/missions',
        '/profile',
        '/wardrobe',
        '/boss',
        '/week',
        '/shop',
        '/focus',
        '/room',
        '/mood',
        '/challenges',
        '/league',
        '/account',
        '/streak',
        '/evolution',
        '/letter',
        '/wrapped',
        '/duels',
        '/body',
        '/mind',
        '/game',
        '/workouts',
        '/breathe',
        '/stuck',
        '/food',
        '/water',
        '/routines',
        '/sleep',
        '/journal',
        '/study',
        '/support',
        '/day',
        '/goals',
        '/learn',
        '/review',
      ]) {
        route == '/missions' || route == '/profile'
            ? router.go(route)
            : router.push(route);
        await tester.pumpAndSettle();
        await shot(route.substring(1));
        if (router.canPop()) router.pop();
        await tester.pumpAndSettle();
      }

      // El estilo cristal no rompe ninguna pantalla.
      final container = ProviderScope.containerOf(
        tester.element(find.byType(AppShell)),
      );
      container.read(gameProvider.notifier).setGlass(true);
      for (final route in ['/', '/missions', '/profile']) {
        router.go(route);
        await tester.pumpAndSettle();
        await shot('cristal-${route.length > 1 ? route.substring(1) : 'hoy'}');
      }
      for (final route in ['/challenges', '/shop']) {
        router.push(route);
        await tester.pumpAndSettle();
        await shot('cristal-${route.substring(1)}');
        router.pop();
        await tester.pumpAndSettle();
      }

      // El cofre: tres toques, premio y una sola vez al día.
      router.go('/');
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text('¡Listo! Tócalo para abrirlo.'));
      await shot('hoy-cofre');
      final coins = repository.game.coins;
      await tester.tap(find.text('¡Listo! Tócalo para abrirlo.'));
      await tester.pumpAndSettle();
      await shot('cofre-cerrado');
      for (var i = 0; i < 3; i++) {
        await tester.tapAt(Offset(size.width / 2, size.height * .2));
        await tester.pumpAndSettle();
      }
      await shot('cofre-abierto');
      expect(repository.game.coins, greaterThan(coins));
      expect(repository.game.chests, hasLength(1));
      await tester.ensureVisible(find.text('Seguir'));
      await tester.tap(find.text('Seguir'));
      await tester.pumpAndSettle();
      expect(find.text('Cofre abierto'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('el test de bienvenida entero: $label', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final repository = MemoryRepository();
      final boundary = GlobalKey();
      var done = false;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [repositoryProvider.overrideWithValue(repository)],
          child: RepaintBoundary(
            key: boundary,
            child: MaterialApp(
              theme: athoxTheme(),
              locale: const Locale('es'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: OnboardingPage(onDone: () => done = true),
            ),
          ),
        ),
      );
      var step = 0;
      Future<void> next(String button, [String? pick]) async {
        await tester.pumpAndSettle();
        if (pick != null) {
          await scrollTo(tester, find.textContaining(pick));
          await tester.tap(find.textContaining(pick).first);
          await tester.pumpAndSettle();
        }
        expect(tester.takeException(), isNull, reason: 'paso $step');
        if (label == 'movil') await capture(tester, boundary, 's-test-$step');
        step++;
        await tester.tap(find.text(button));
        await tester.pumpAndSettle();
      }

      await next('Comenzar');
      for (final pick in [
        'De 18 a 59',
        'Trabajo',
        'Por la noche',
        'Mente',
        'Leer',
        'Dormir y descansar',
        'Superar retos',
        'A veces',
        'En casa',
        'Entre 6 y 7',
        'Pasada la medianoche',
        'A trompicones',
        'Sin lactosa',
        'Flojo',
        'Lo normal',
        'El móvil',
        'De 4 a 6',
      ]) {
        await next('Continuar', pick);
      }
      await next('Continuar'); // minutos
      await next('Crear mi personaje', 'Suave');
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await next('Empezar mi aventura');
      expect(done, isTrue);
      expect(repository.game.missions, isNotEmpty);
      final p = repository.game.profile!;
      expect(p.age, 'adult');
      expect(p.diet, ['lactosa']);
      expect(p.mood, 2);
      expect(p.soft, isTrue);
      expect(repository.game.note('diet'), 'lactosa');
      expect(repository.game.bedtime, '00:30');
      await tester.pumpWidget(const SizedBox());
    });
  }
}
