import '../features/routines/routine.dart';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import '../features/missions/domain/mission.dart';
import '../features/progress/domain/cosmetics.dart';
import '../features/progress/domain/extras.dart';
import '../features/progress/domain/game.dart';
import 'character.dart';
import 'theme.dart';

class Reminder {
  const Reminder(this.at, this.title, this.body, [this.form = 0]);
  final DateTime at;
  final String title, body;

  /// Cómo estará tu personaje cuando llegue el aviso.
  final double form;
}

/// Los avisos de la próxima semana. Se recalculan con cada cambio, así que el
/// de la noche de hoy desaparece en cuanto se completa algo.
const _mornings = [
  'Tus misiones te esperan. Hoy se gana.',
  'Un día más para parecerte a quien quieres ser.',
  'Empieza por la más pequeña. Lo demás viene solo.',
  'Tu cofre de hoy está cerrado. Ábrelo cumpliendo.',
  'Nadie lo hará por ti. Y tú puedes.',
  'Cinco minutos ya cuentan.',
  'La versión de mañana se construye hoy.',
];

List<Reminder> remindersFor(GameState game, DateTime now) {
  final name = game.profile?.name ?? '';
  final hi = name.isEmpty ? '' : ', $name';
  final today = dayKey(now);
  final doneToday = game.completions.any((c) => c.day == today);
  final streak = game.streak(now).current;
  final idle = idleDays(game, now);
  final list = <Reminder>[];
  // Quien pidió trato suave, o va con el depósito bajo, no recibe amenazas.
  final gentle = game.profile?.tone == 'soft' || (game.profile?.soft ?? false);
  for (var i = 0; i < 7; i++) {
    final morning = DateTime(
      now.year,
      now.month,
      now.day + i,
      switch (game.profile?.chrono) {
        'early' => 7,
        'late' => 11,
        _ => 9,
      },
    );
    final evening = DateTime(now.year, now.month, now.day + i, 21);
    if (morning.isAfter(now)) {
      list.add(
        Reminder(
          morning,
          'Buenos días$hi ◆',
          _mornings[(now.weekday + i) % _mornings.length],
          decayedForm(game.xp, idle + i),
        ),
      );
    }
    if (!evening.isAfter(now) || (i == 0 && doneToday)) continue;
    final away = idle + i;
    list.add(
      gentle && away >= 2
          ? Reminder(
              evening,
              'Aquí sigues siendo bienvenido$hi',
              'Sin prisa. Una misión pequeña y listo.',
              decayedForm(game.xp, away),
            )
          : away >= 2
          ? Reminder(
              evening,
              'Tu personaje está empeorando',
              'Lleva $away días sin ti. Una misión lo levanta.',
              decayedForm(game.xp, away),
            )
          : i == 0 && streak > 0
          ? Reminder(
              evening,
              '🔥 No pierdas tu racha de $streak ${streak == 1 ? 'día' : 'días'}',
              gentle
                  ? 'Con una misión pequeña la mantienes.'
                  : 'Te queda una misión para salvarla.',
              decayedForm(game.xp, away),
            )
          : Reminder(
              evening,
              'Tu personaje te espera',
              'Cumple una misión antes de dormir.',
              decayedForm(game.xp, away),
            ),
    );
  }
  for (final r in routinesOf(game)) {
    if (!r.remind) continue;
    for (var i = 0; i < 7; i++) {
      final at = DateTime(now.year, now.month, now.day + i, r.hour, r.minute);
      if (!at.isAfter(now) || (i == 0 && routineDone(game, r, now))) continue;
      list.add(
        Reminder(
          at,
          '${r.slot.emoji} ${r.name}',
          'Son ${r.steps.length} pasos, ${r.minutes} min. Un paso cada vez.',
          decayedForm(game.xp, idle + i),
        ),
      );
    }
  }
  final bed = game.bedtime?.split(':');
  if (bed != null) {
    for (var i = 0; i < 7; i++) {
      final at = DateTime(
        now.year,
        now.month,
        now.day + i,
        int.parse(bed[0]),
        int.parse(bed[1]) - 30,
      );
      if (!at.isAfter(now)) continue;
      list.add(
        Reminder(
          at,
          'En media hora, a dormir 🌙',
          'Deja el móvil. Mañana tu personaje lo nota.',
          decayedForm(game.xp, idle + i),
        ),
      );
    }
  }
  return list;
}

final _plugin = FlutterLocalNotificationsPlugin();
Future<bool>? _ready;
Future<void> _queue = Future.value();
String? _scheduled;

/// El personaje en PNG para ponerlo en el aviso.
Future<Uint8List> _portrait(double form, Look look) async {
  final recorder = ui.PictureRecorder();
  CharacterPainter(
    form,
    .2,
    0,
    look,
  ).paint(ui.Canvas(recorder), const ui.Size(200, 260));
  final image = await recorder.endRecording().toImage(200, 260);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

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
    final reminders = remindersFor(game, DateTime.now());
    final plan = [
      game.style.worn,
      for (final r in reminders) [r.at, r.title, r.body, r.form],
    ].toString();
    if (plan == _scheduled) return;
    _scheduled = null;
    await _plugin.cancelAll();
    for (final (i, r) in reminders.indexed) {
      final portrait = await _portrait(r.form, game.style);
      await _plugin.zonedSchedule(
        id: i,
        title: r.title,
        body: r.body,
        // El instante es absoluto, no hace falta conocer la zona horaria.
        scheduledDate: tz.TZDateTime.from(r.at, tz.UTC),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'athox.daily',
            'Recordatorios',
            channelDescription: 'Tus misiones y tu racha',
            color: athoxPurple,
            largeIcon: ByteArrayAndroidBitmap(portrait),
            styleInformation: BigTextStyleInformation(
              r.body,
              summaryText: 'Tu mejor versión',
            ),
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
    _scheduled = plan;
  } catch (e) {
    _ready = null;
    debugPrint('Sin recordatorios: $e');
  }
});
