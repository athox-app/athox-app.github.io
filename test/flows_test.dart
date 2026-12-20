import 'package:athox/app.dart';
import 'package:athox/features/progress/domain/game.dart';
import 'package:athox/features/progress/ui/game_controller.dart';
import 'package:athox/features/onboarding/domain/profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'app_test.dart' show capture;
import 'persistence_test.dart' show MemoryRepository;
import 'screens_test.dart' show loadFonts, profile;

/// Recorre las acciones como una persona y apunta todo lo que falla.
void main() {
  setUpAll(loadFonts);
  testWidgets(
    'todas las acciones, de cuenta nueva a nivel alto',
    (tester) async {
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
      final problems = <String>[];
      var where = '';
      Future<void> settle([int n = 14]) async {
        for (var i = 0; i < n; i++) {
          await tester.pump(const Duration(milliseconds: 120));
          final e = tester.takeException();
          if (e != null) problems.add('$where: ${'$e'.split('\n').first}');
        }
      }

      await settle();
      final router = GoRouter.of(tester.element(find.byType(AppShell)));
      GameState game() => repository.game;
      Future<void> open(String route) async {
        where = route;
        while (router.canPop()) {
          router.pop();
          await settle(8);
        }
        route == '/' || route == '/missions' || route == '/profile'
            ? router.go(route)
            : router.push(route);
        await settle();
      }

      /// Desliza hasta verlo y lo toca; si no se puede, es un fallo.
      Future<bool> tap(Finder finder, [String? name]) async {
        for (
          var i = 0;
          i < 40 && finder.hitTestable().evaluate().isEmpty;
          i++
        ) {
          final lists = find.byType(Scrollable).hitTestable();
          if (lists.evaluate().isEmpty) break;
          await tester.drag(
            lists.first,
            const Offset(0, -250),
            warnIfMissed: false,
          );
          await settle(3);
        }
        if (finder.hitTestable().evaluate().isEmpty) {
          problems.add('$where: no se puede pulsar ${name ?? finder}');
          return false;
        }
        await tester.tap(finder.hitTestable().first);
        await settle();
        return true;
      }

      Future<void> text(String label) => tap(find.text(label), label);
      void check(bool ok, String what) {
        if (!ok) problems.add('$where: $what');
      }

      // Misiones: completar todas, incluida la última, y deshacer.
      await open('/missions');
      final total = game().missions.where((m) => !m.archived).length;
      for (var i = 0; i < total; i++) {
        final button = find.text('Completar');
        final list = find.byType(Scrollable).hitTestable().first;
        for (
          var j = 0;
          j < 30 && button.hitTestable().evaluate().isEmpty;
          j++
        ) {
          await tester.drag(list, const Offset(0, -200), warnIfMissed: false);
          await settle(3);
        }
        if (button.hitTestable().evaluate().isEmpty) break;
        // Se completa manteniendo pulsado.
        final press = await tester.startGesture(
          tester.getCenter(button.hitTestable().first),
        );
        await settle(20);
        await press.up();
        await settle();
        // La celebración de nivel tapa la pantalla: se cierra.
        if (find.text('Continuar').evaluate().isNotEmpty) {
          await text('Continuar');
        }
      }
      check(
        game().missionDone.length == total,
        'solo ${game().missionDone.length} de $total misiones',
      );
      await capture(tester, key, 'f-misiones');

      await open('/day');
      await text('Lo he hecho');
      check(game().rewarded('kind', DateTime.now()), 'el gesto no suma');

      await open('/water');
      for (var i = 0; i < 8; i++) {
        await text('Un vaso más');
      }
      check(game().rewarded('water', DateTime.now()), '8 vasos no suman');
      await text('Quitar uno');

      await open('/food');
      for (final habit in ['Desayunar', 'Comer fruta', 'Comer verdura']) {
        await text(habit);
      }
      check(game().rewarded('food', DateTime.now()), '3 hábitos no suman');

      await open('/sleep');
      await text('Bien');
      check(game().rewarded('sleep', DateTime.now()), 'el sueño no suma');
      await text('Elegir hora');
      await capture(tester, key, 'f-selector${where.substring(1)}');
      await tap(find.textContaining(RegExp('^[Aa](ceptar|CEPTAR)')), 'Aceptar');
      check(game().bedtime != null, 'no guarda la hora de dormir');

      await open('/journal');
      for (var i = 0; i < 3; i++) {
        await tester.enterText(find.byType(TextField).at(i), 'cosa $i');
      }
      await text('Guardar');
      check(game().rewarded('journal', DateTime.now()), 'el diario no suma');

      await open('/mood');
      await text('Flojo');
      check(game().moods.isNotEmpty, 'no guarda el ánimo');
      await text('No tienes que pasarlo solo');
      await text('Cuéntame qué pasa');
      for (final a in [
        'Se meten conmigo',
        'Por el móvil o redes',
        'Unos días',
        'Poco',
        'Sí',
        'No',
      ]) {
        await text(a);
      }
      await text('Repetir el test');

      await open('/study');
      await tester.enterText(find.byType(TextField), 'Mates');
      await text('Añadir examen');
      await capture(tester, key, 'f-selector${where.substring(1)}');
      await tap(find.textContaining(RegExp('^[Aa](ceptar|CEPTAR)')), 'Aceptar');
      check(game().exams.isNotEmpty, 'no añade el examen');
      await capture(tester, key, 'f-estudio');
      await tap(find.byTooltip('Quitar'), 'quitar examen');
      check(game().exams.isEmpty, 'no quita el examen');

      await open('/goals');
      await tester.enterText(find.byType(TextField), 'Aprobar');
      await text('Crear meta');
      await tap(find.byType(CheckboxListTile), 'paso 1 de la meta');
      check(game().rewarded('goal', DateTime.now()), 'la meta no suma');
      await tap(find.byTooltip('Quitar'), 'quitar meta');

      await open('/learn');
      await text('Guarda antes de gastar');
      await text('Nada más recibirlo');
      check(game().rewarded('lesson', DateTime.now()), 'la lección no suma');

      await open('/review');
      for (var i = 0; i < 3; i++) {
        await tap(find.byType(TextField).at(i), 'campo $i');
        await tester.enterText(find.byType(TextField).at(i), 'algo');
      }
      await text('Guardar revisión');
      check(game().rewarded('review', DateTime.now()), 'la revisión no suma');

      await open('/letter');
      await tester.enterText(find.byType(TextField), 'Hola yo');
      await text('Sellar la carta');
      check(game().letter != null, 'no sella la carta');

      await open('/profile');
      await text('Armario');
      await text('Melena');
      check(game().look.values.contains('long'), 'no cambia el peinado');

      await open('/room');
      final coins = game().coins;
      await text('Cama hecha');
      check(
        coins < 30 || game().owned.isNotEmpty,
        'no compra el mueble con $coins monedas',
      );
      await capture(tester, key, 'f-cuarto');

      await open('/challenges');
      await text('Aceptar el reto');
      await text('Hoy lo he cumplido');
      check(
        game().challenges.values.any((d) => d.length == 1),
        'no marca el reto',
      );

      await open('/shop');
      final before = game().coins;
      await tester.longPress(find.text('Canjear').first, warnIfMissed: false);
      await tester.pump(const Duration(seconds: 3));
      await settle();
      await capture(tester, key, 'f-tienda');

      await open('/focus');
      await text('Empezar');
      await capture(tester, key, 'f-foco');
      where = '/focus atrás';
      router.pop();
      await settle();

      for (final route in [
        '/game',
        '/streak',
        '/evolution',
        '/wrapped',
        '/week',
        '/boss',
        '/league',
        '/duels',
      ]) {
        await open(route);
        await capture(tester, key, 'f-${route.substring(1)}');
      }
      await open('/wrapped');
      await text('El anterior');
      await text('Este mes');
      check(find.byType(PageView).evaluate().isNotEmpty, "sin tarjetas");
      for (
        var i = 0;
        i < 5 && find.byType(PageView).evaluate().isNotEmpty;
        i++
      ) {
        await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
        await settle();
      }
      await capture(tester, key, 'f-mes-final');

      await open('/profile');
      await text('Cristal');
      await open('/');
      await capture(tester, key, 'f-hoy-cristal');
      // Repetir el test desde el perfil.
      await open('/profile');
      await tap(find.textContaining('test'), 'repetir test');
      await capture(tester, key, 'f-retest');

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 60));
      expect(
        problems,
        isEmpty,
        reason: '\n${problems.toSet().join('\n')}\nmonedas $before',
      );
    },
    timeout: const Timeout(Duration(minutes: 8)),
  );
}
