# Athox

**Vive tu vida como un juego.** MVP Flutter offline para Android e iOS. Negro, blanco y morado eléctrico `#5B16E8`.

## Ejecutar

Requiere Flutter **stable 3.44.9 o posterior**, Dart 3.12+, Android SDK y un emulador o dispositivo Android. Para iOS: macOS, Xcode y sus herramientas, más CocoaPods cuando Flutter lo solicite.

```sh
cd C:/opt/athox
flutter doctor
flutter pub get
flutter run
```

Si hay varios dispositivos, consulta `flutter devices` y usa `flutter run -d <id>`. En macOS sustituye la ruta por la de tu copia del proyecto. Abre `ios/Runner.xcworkspace` para configurar el equipo de firma de Apple antes de ejecutar en un iPhone físico. No se necesitan claves, cuentas ni variables de entorno.

```sh
flutter analyze
flutter test
flutter build apk --debug
```

El APK de prueba se genera en `build/app/outputs/flutter-apk/app-debug.apk`. La configuración de firma release del scaffold usa la clave de desarrollo: configurar una clave propia antes de distribuir en tiendas. La compilación iOS se realiza en macOS con `flutter build ios --no-codesign` (verificación sin firma) o con la firma correspondiente para distribuir.

## Qué incluye la Fase 1

- **Hoy:** nivel, barra de XP, racha global y próximas misiones pendientes.
- **Misiones:** crear hábitos diarios, misiones semanales y misiones únicas; asignar área y esfuerzo; filtrar, completar y archivar.
- **Perfil:** XP totales, misiones completadas, mejor racha, cinco áreas y cinco logros con sus requisitos.
- Animación de XP, celebración de nivel con confeti, feedback háptico y respeto por la opción de reducir animaciones.
- Almacenamiento local Hive; estado Riverpod; navegación go_router; cadenas en ARB mediante `gen-l10n`.
- Logo vectorial, iconos Android adaptativos y redondos, e iconos y pantalla de arranque iOS.

El primer inicio está vacío. Crea una misión desde Hoy o Misiones, selecciona su frecuencia, área y esfuerzo, y complétala para ganar XP. Archivar oculta la misión y conserva su historial y recompensas. Una misión completada no puede desmarcarse en este MVP.

## Reglas del juego

- Esfuerzo pequeño / medio / grande: **25 / 50 / 100 XP**. La misma cantidad se suma al área elegida: Salud, Mente, Social, Dinero o Creatividad.
- El nivel 1 necesita 100 XP; cada nivel siguiente cuesta 50 XP más. Umbrales acumulados: nivel 2 = 100, nivel 3 = 250, nivel 4 = 450, nivel 5 = 700 XP. El excedente se conserva.
- Cada área empieza en rango 1 y sube un rango por cada 100 XP. Su barra muestra el avance dentro del rango.
- Las misiones diarias recompensan una vez por fecha local. Las semanales, una vez de lunes a domingo. Las únicas, una vez para siempre.
- La racha global cuenta días seguidos con al menos una misión completada. Si avanzaste ayer, sigue activa hoy; después de un día completo sin actividad vuelve a cero. La mejor racha y los logros se conservan. Las misiones recurrentes también tienen su racha por día o semana.
- Las fechas se calculan como días civiles para evitar errores con el cambio de hora. La app actualiza la fecha al volver del segundo plano y cada 15 segundos en primer plano. Una acción usa la hora real en el momento de pulsar.
- Las pulsaciones concurrentes se serializan. No se puede cobrar dos veces en el mismo periodo. Se bloquean recompensas con una fecha anterior al último día registrado; el reloj local no es un sistema antifraude contra adelantar la fecha.

Logros: primera misión, 10 misiones, 7 días seguidos, XP en las cinco áreas y nivel 5. Son reconocimientos; no añaden XP extra.

## Arquitectura

```text
lib/
  app.dart                     # Router y navegación adaptable
  core/                        # Tema, marca y etiquetas
  features/
    missions/domain/           # Misiones, frecuencias y fechas civiles
    missions/ui/               # Lista, formulario y completar/archivar
    progress/domain/           # Reglas puras de XP, niveles, rachas y logros
    progress/data/             # Repositorio abstracto e implementación Hive
    progress/ui/               # Riverpod, Hoy y feedback de progreso
    profile/ui/                # Perfil, stats, logros y privacidad
  l10n/                        # ARB español y clases generadas
test/                          # Dominio, almacenamiento, concurrencia y UI
brand/                         # Símbolo SVG e iconos
```

El historial de completados es la fuente de XP, stats y logros. Se guarda junto a las misiones en un único registro `game.v1` de la caja Hive `athox`, con versión de esquema 1. Los cambios se publican en la UI después de persistirlos. Un error de lectura muestra una pantalla de reintento y nunca reinicia automáticamente los datos.

No se envían datos a ningún servidor ni se incluyen analítica, anuncios o permisos de notificaciones. Desinstalar o borrar los datos elimina el progreso; no hay exportación ni sincronización en esta fase. El sistema operativo puede incluir los datos en sus copias de seguridad. La base local usa el aislamiento de la aplicación del sistema operativo y no añade cifrado propio.

## Idiomas y marca

La UI está fijada en español. Para añadir inglés, crear `lib/l10n/app_en.arb` con las mismas claves y placeholders, ejecutar `flutter gen-l10n`, permitir la nueva locale en `MaterialApp` y localizar el formato de fecha de `today_page.dart`. Los nombres de misión escritos por la persona no se traducen. Las clases `app_localizations*.dart` se generan desde ARB; no editarlas directamente.

Los tokens y reglas visuales están en `DESIGN.md`; el contexto del producto en `PRODUCT.md`. Para regenerar los PNG a partir de la geometría del símbolo en Windows:

```powershell
.\tools\generate_icons.ps1
```

## Validación y límites

Las pruebas cubren límites de nivel y excedentes, stats, duplicados, medianoche, semana entre años, misiones únicas, archivo, rachas con huecos y cambio de hora, logros permanentes, serialización, reapertura real de Hive, fallos de escritura y acciones concurrentes. Los tests de widgets cubren crear/completar/subir de nivel/perfil, filtros, teléfono, tablet y texto ampliado al 160 %.

Las capturas de widgets se guardan en `.impeccable/review/*-widget.png`: son renders de prueba con datos sintéticos, no capturas de un emulador. No hay un emulador Android configurado en este entorno Windows ni simulador iOS. Validar gestos, háptica, rendimiento y apariencia nativa en dispositivos antes de publicar; iOS requiere compilación y prueba en macOS.

Verificado en este entorno: Flutter 3.44.9 stable, `flutter analyze` sin incidencias, 20 pruebas correctas y compilación Android debug correcta. No se ha compilado ni ejecutado iOS, ni se ha instalado la app en un dispositivo físico.

## Próximas fases

Fase 2: notificaciones locales, sugerencias diarias, más logros y temas. Fase 3: Supabase, cuentas, amigos, retos, gremios y ranking semanal. Estas funcionalidades no están activadas ni simuladas en el MVP.
