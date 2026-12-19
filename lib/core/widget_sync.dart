import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import '../features/missions/domain/mission.dart';
import '../features/progress/domain/extras.dart';
import '../features/progress/domain/game.dart';
import 'character.dart';

/// Lleva el personaje y lo que queda hoy al widget de la pantalla de inicio.
Future<void> syncHomeWidget(GameState game) async {
  try {
    final now = DateTime.now();
    final form = decayedForm(game.xp, idleDays(game, now));
    final left = game.missions
        .where((m) => !m.archived && !game.isDone(m, now))
        .length;
    await HomeWidget.renderFlutterWidget(
      CustomPaint(
        size: const Size(200, 260),
        painter: CharacterPainter(form, .2, 0, game.style),
      ),
      key: 'character',
      logicalSize: const Size(200, 260),
    );
    await HomeWidget.saveWidgetData<String>('stage', stageFor(form).$2);
    await HomeWidget.saveWidgetData<String>(
      'left',
      left == 0
          ? 'Todo hecho ◆'
          : left == 1
          ? 'Te queda 1 misión'
          : 'Te quedan $left misiones',
    );
    await HomeWidget.saveWidgetData<String>('day', dayKey(now));
    await HomeWidget.updateWidget(androidName: 'AthoxWidget');
  } catch (e) {
    debugPrint('Sin widget: $e');
  }
}
