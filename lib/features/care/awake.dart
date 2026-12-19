import 'package:wakelock_plus/wakelock_plus.dart';

/// Que la pantalla no se apague a mitad de un ejercicio.
void keepAwake(bool on) => WakelockPlus.toggle(enable: on).catchError((_) {});
