import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import '../features/missions/domain/mission.dart';
import '../features/progress/domain/extras.dart';
import '../features/progress/domain/game.dart';

class Reminder {
  const Reminder(this.at, this.title, this.body);
  final DateTime at;
  final String title, body;
}

/// Los avisos de la próxima semana. Se recalculan con cada cambio, así que el
/// de la noche de hoy desaparece en cuanto se completa algo.
List<Reminder> remindersFor(GameState game, DateTime now) {
  final name = game.profile?.name ?? '';
  final hi = name.isEmpty ? '' : ', $name';
  final today = dayKey(now);
  final doneToday = game.completions.any((c) => c.day == today);
  final streak = game.streak(now).current;
  final idle = idleDays(game, now);
  final list = <Reminder>[];
  for (var i = 0; i < 7; i++) {
    final morning = DateTime(now.year, now.month, now.day + i, 9);
    final evening = DateTime(now.year, now.month, now.day + i, 21);
    if (morning.isAfter(now)) {
      list.add(
        Reminder(
          morning,
          'Buenos días$hi ◆',
          'Tus misiones de hoy están listas.',
        ),
      );
    }
    if (!evening.isAfter(now) || (i == 0 && doneToday)) continue;
    final away = idle + i;
    list.add(
      away >= 2
          ? Reminder(
              evening,
              'Tu personaje está empeorando',
              'Lleva $away días sin ti. Una misión lo levanta.',
            )
          : i == 0 && streak > 0
          ? Reminder(
              evening,
              '🔥 No pierdas tu racha de $streak ${streak == 1 ? 'día' : 'días'}',
              'Te queda una misión para salvarla.',
            )
          : Reminder(
              evening,
              'Tu personaje te espera',
              'Cumple una misión antes de dormir.',
            ),
    );
  }
  return list;
}

final _plugin = FlutterLocalNotificationsPlugin();
Future<bool>? _ready;
Future<void> _queue = Future.value();

Future<bool> _init() async {
  await _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_stat_athox'),
      iOS: DarwinInitializationSettings(),
    ),
  );
  await _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.requestNotificationsPermission();
  return true;
}

/// Sustituye los avisos programados. Si el teléfono no deja, la app sigue igual.
Future<void> syncReminders(GameState game) => _queue = _queue.then((_) async {
  try {
    await (_ready ??= _init());
    await _plugin.cancelAll();
    for (final (i, r) in remindersFor(game, DateTime.now()).indexed) {
      await _plugin.zonedSchedule(
        id: i,
        title: r.title,
        body: r.body,
        // El instante es absoluto, no hace falta conocer la zona horaria.
        scheduledDate: tz.TZDateTime.from(r.at, tz.UTC),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'athox.daily',
            'Recordatorios',
            channelDescription: 'Tus misiones y tu racha',
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  } catch (e) {
    _ready = null;
    debugPrint('Sin recordatorios: $e');
  }
});
