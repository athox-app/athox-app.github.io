import 'dart:io';
import 'dart:ui' as ui;
import 'package:athox/app.dart';
import 'package:athox/features/missions/domain/mission.dart';
import 'package:athox/features/progress/domain/game.dart';
import 'package:athox/features/progress/ui/game_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'game_test.dart' show mission;
import 'persistence_test.dart' show MemoryRepository;

Future<void> capture(WidgetTester tester, GlobalKey key, String name) async {
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final directory = Directory('.impeccable/review')
      ..createSync(recursive: true);
    await File(
      '${directory.path}/$name.png',
    ).writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  testWidgets('crear, completar, subir de nivel y consultar perfil', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = MemoryRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [repositoryProvider.overrideWithValue(repository)],
        child: const AthoxApp(),
      ),
    );
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('Crear mi primera misión'));
    await tester.tap(find.text('Crear mi primera misión'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Leer 20 minutos');
    await scrollTo(tester, find.text('Gran misión'));
    await tester.tap(find.text('Gran misión'));
    await scrollTo(tester, find.text('Crear misión'));
    await tester.tap(find.text('Crear misión'));
    await tester.pumpAndSettle();
    expect(repository.game.missions.single.difficulty, Difficulty.ambitious);
    await scrollTo(tester, find.text('Completar'));
    final hold = await tester.startGesture(
      tester.getCenter(find.text('Completar')),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 800));
    await hold.up();
    await tester.pumpAndSettle();
    expect(repository.game.xp, 100);
    expect(find.text('¡Has subido de nivel!'), findsOneWidget);
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Nivel 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('pantallas de teléfono y tablet, texto ampliado y filtros', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final repository = MemoryRepository()
      ..game = GameState(
        missions: [
          const Mission(
            id: 'read',
            title: 'Leer 20 minutos',
            stat: LifeStat.mind,
            cadence: Cadence.daily,
            difficulty: Difficulty.light,
          ),
          const Mission(
            id: 'walk',
            title: 'Salir a caminar sin el móvil',
            stat: LifeStat.health,
            cadence: Cadence.daily,
            difficulty: Difficulty.medium,
          ),
          mission(id: 'weekly', cadence: Cadence.weekly),
        ],
      );
    final boundary = GlobalKey();
    for (final size in [const Size(390, 844), const Size(834, 1194)]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(
        ProviderScope(
          key: ValueKey(size),
          overrides: [repositoryProvider.overrideWithValue(repository)],
          child: RepaintBoundary(key: boundary, child: const AthoxApp()),
        ),
      );
      await tester.pumpAndSettle();
      await capture(
        tester,
        boundary,
        size.width < 720 ? 'phone-widget' : 'tablet-widget',
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Misiones'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Semanal'));
      await tester.pumpAndSettle();
      expect(find.text('Leer 20 minutos'), findsNothing);
      expect(find.text('Caminar'), findsOneWidget);
      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();
      await capture(
        tester,
        boundary,
        size.width < 720 ? 'profile-widget' : 'profile-tablet-widget',
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
    tester.view.physicalSize = const Size(320, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [repositoryProvider.overrideWithValue(repository)],
        child: const AthoxApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Misiones'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('Completar'));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}

Future<void> scrollTo(WidgetTester tester, Finder target) async {
  for (var i = 0; i < 20 && target.evaluate().isEmpty; i++) {
    await tester.drag(find.byType(ListView).last, const Offset(0, -180));
    await tester.pumpAndSettle();
  }
  await tester.ensureVisible(target.first);
  await tester.pumpAndSettle();
}
