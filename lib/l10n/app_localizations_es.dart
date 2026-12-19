// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get tagline => 'Vive tu vida como un juego';

  @override
  String get today => 'Hoy';

  @override
  String get missions => 'Misiones';

  @override
  String get profile => 'Perfil';

  @override
  String get yourNextLevel => 'Tu siguiente nivel empieza hoy.';

  @override
  String get todaySubtitle => 'Pequeñas acciones. Progreso real.';

  @override
  String level(int value) {
    return 'Nivel $value';
  }

  @override
  String xpProgress(int earned, int required) {
    return '$earned / $required XP';
  }

  @override
  String xpRemaining(int value) {
    return '$value XP para el siguiente nivel';
  }

  @override
  String xpAmount(int value) {
    return '$value XP';
  }

  @override
  String streakDays(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value días de racha',
      one: '1 día de racha',
      zero: 'Sin racha todavía',
    );
    return '$_temp0';
  }

  @override
  String streakPeriods(int value) {
    return 'Racha: $value';
  }

  @override
  String get dailyMissions => 'Tu próxima misión';

  @override
  String get viewAll => 'Ver todas';

  @override
  String get newMission => 'Nueva misión';

  @override
  String get emptyTitle => 'Toda aventura empieza con algo pequeño.';

  @override
  String get emptyBody => 'Haz el test y prepararemos tus misiones.';

  @override
  String get createFirst => 'Crear mi primera misión';

  @override
  String get allDoneTitle => 'Por hoy, misión cumplida.';

  @override
  String get allDoneBody =>
      'Disfruta lo que has conseguido. No tienes misiones pendientes.';

  @override
  String get missionListSubtitle => 'Preparadas para ti según tu test.';

  @override
  String get all => 'Todas';

  @override
  String get daily => 'Diaria';

  @override
  String get weekly => 'Semanal';

  @override
  String get once => 'Una vez';

  @override
  String get dailyHelp => 'Disponible una vez cada día.';

  @override
  String get weeklyHelp => 'Disponible una vez por semana, de lunes a domingo.';

  @override
  String get onceHelp => 'Una misión que solo se completa una vez.';

  @override
  String get noFilterResults => 'No hay misiones con esta frecuencia.';

  @override
  String get health => 'Salud';

  @override
  String get mind => 'Mente';

  @override
  String get social => 'Social';

  @override
  String get money => 'Dinero';

  @override
  String get creativity => 'Creatividad';

  @override
  String get complete => 'Completar';

  @override
  String get completed => 'Completada';

  @override
  String get archive => 'Archivar misión';

  @override
  String get archiveTitle => '¿Archivar esta misión?';

  @override
  String get archiveBody =>
      'Dejará de aparecer en tus misiones. Conservarás los XP, las estadísticas y los logros que has ganado.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Crear misión';

  @override
  String get missionName => '¿Qué quieres conseguir?';

  @override
  String get missionHint => 'Por ejemplo: leer durante 20 minutos';

  @override
  String get nameRequired => 'Escribe un nombre para tu misión.';

  @override
  String get statLabel => 'Área de tu vida';

  @override
  String get frequency => 'Frecuencia';

  @override
  String get difficulty => 'Esfuerzo y recompensa';

  @override
  String get light => 'Pequeño paso';

  @override
  String get medium => 'Buen desafío';

  @override
  String get ambitious => 'Gran misión';

  @override
  String get editorSubtitle => 'Hazla concreta, alcanzable y tuya.';

  @override
  String get saveError =>
      'No se ha podido guardar. Inténtalo de nuevo; tu progreso no ha cambiado.';

  @override
  String reward(int value) {
    return '+$value XP. Un paso más.';
  }

  @override
  String get newBadge => 'Nuevo logro desbloqueado';

  @override
  String get levelUp => '¡Has subido de nivel!';

  @override
  String get levelUpBody => 'Lo que haces cada día cuenta.';

  @override
  String get continueAction => 'Continuar';

  @override
  String get yourProgress => 'Tu progreso';

  @override
  String get profileSubtitle => 'Una versión de ti que sigue creciendo.';

  @override
  String get totalXp => 'XP totales';

  @override
  String get completedMissions => 'Misiones completadas';

  @override
  String get bestStreak => 'Mejor racha (días)';

  @override
  String get lifeStats => 'Tus áreas de vida';

  @override
  String get statsHelp =>
      'Cada misión suma sus XP al área que has elegido. Cada 100 XP alcanzas un nuevo rango en esa área.';

  @override
  String rank(int value) {
    return 'Rango $value';
  }

  @override
  String get achievements => 'Logros';

  @override
  String badgeCount(int earned, int total) {
    return '$earned de $total desbloqueados';
  }

  @override
  String get badgeFirst => 'El primer paso';

  @override
  String get badgeFirstBody => 'Completa tu primera misión.';

  @override
  String get badgeTen => 'En movimiento';

  @override
  String get badgeTenBody => 'Completa 10 misiones.';

  @override
  String get badgeConsistent => 'Constancia';

  @override
  String get badgeConsistentBody =>
      'Completa alguna misión durante 7 días seguidos.';

  @override
  String get badgeExplorer => 'Vida en equilibrio';

  @override
  String get badgeExplorerBody => 'Gana XP en las cinco áreas de vida.';

  @override
  String get badgeLevelFive => 'Otro nivel';

  @override
  String get badgeLevelFiveBody => 'Alcanza el nivel 5.';

  @override
  String get unlocked => 'Desbloqueado';

  @override
  String get locked => 'Por descubrir';

  @override
  String get privacyTitle => 'Tu vida se queda contigo.';

  @override
  String get privacyBody =>
      'Tus datos se guardan en este dispositivo. Sin anuncios ni seguimiento. La cuenta es opcional: si inicias sesión, se guarda en internet una copia de tu correo, tu nombre y tu progreso, y tus amigos ven tu nombre, personaje y XP semanal. Los diarios, la carta, el sueño, la comida, el agua, los exámenes, las alergias, las metas y las revisiones nunca salen del móvil. Puedes borrar tu cuenta cuando quieras.';

  @override
  String get rulesTitle => 'Cómo funciona el progreso';

  @override
  String get rulesBody =>
      'Gana 25, 50 o 100 XP por misión según su esfuerzo. El nivel 1 necesita 100 XP; cada nivel siguiente pide 50 XP más. Tu racha cuenta los días seguidos con alguna misión completada y se mantiene si ayer avanzaste. Los XP y logros ganados se conservan siempre. Las misiones semanales se renuevan los lunes, según la fecha local del dispositivo.';

  @override
  String get loadErrorTitle => 'No hemos podido abrir tus datos';

  @override
  String get loadErrorBody =>
      'Cierra y vuelve a abrir Athox. No borres los datos de la app: tu progreso sigue guardado en el dispositivo.';

  @override
  String get retry => 'Volver a intentar';

  @override
  String get clockError => 'Revisa la fecha del dispositivo para continuar.';

  @override
  String get offline => 'Solo en tu dispositivo';

  @override
  String get close => 'Cerrar';

  @override
  String get titleNovice => 'Novato';

  @override
  String get titleApprentice => 'Aprendiz';

  @override
  String get titleExplorer => 'Explorador';

  @override
  String get titleAdventurer => 'Aventurero';

  @override
  String get titleVeteran => 'Veterano';

  @override
  String get titleMaster => 'Maestro';

  @override
  String get titleLegend => 'Leyenda';

  @override
  String get weeklyBoss => 'Jefe de la semana';

  @override
  String get bossSloth => 'La Pereza';

  @override
  String get bossDelay => 'El Aplazador';

  @override
  String get bossScroll => 'El Scroll Infinito';

  @override
  String get bossExcuses => 'El Señor de las Excusas';

  @override
  String bossHp(int hp, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: 'último día',
    );
    return 'Le quedan $hp de vida · $_temp0';
  }

  @override
  String get bossBeaten => '¡Derrotado! El lunes llega otro.';

  @override
  String bossCount(int value) {
    return 'Jefes derrotados: $value';
  }

  @override
  String get yourClass => 'Tu clase';

  @override
  String get classNone => 'Sin clase todavía';

  @override
  String get classNoneBody => 'Completa misiones y tu clase aparecerá.';

  @override
  String get classAthlete => 'Atleta';

  @override
  String get classAthleteBody => 'Tu cuerpo es tu motor.';

  @override
  String get classMonk => 'Monje';

  @override
  String get classMonkBody => 'Mente afilada y foco.';

  @override
  String get classBard => 'Bardo';

  @override
  String get classBardBody => 'Las personas son tu fuerza.';

  @override
  String get classMerchant => 'Mercader';

  @override
  String get classMerchantBody => 'Construyes tu futuro.';

  @override
  String get classArtisan => 'Artífice';

  @override
  String get classArtisanBody => 'Creas lo que antes no existía.';

  @override
  String get classPolymath => 'Polímata';

  @override
  String get classPolymathBody => 'Equilibrado en todo. Rara vez se ve.';

  @override
  String get suggestButton => 'Elegir misiones sugeridas';

  @override
  String get suggestTitle => '¿Qué quieres mejorar?';

  @override
  String get suggestBody =>
      'Elige tus áreas y quédate con las misiones que te encajen.';

  @override
  String suggestAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadir $count misiones',
      one: 'Añadir 1 misión',
      zero: 'Elige un área',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Deshacer';

  @override
  String get doneToday => 'Hechas hoy';

  @override
  String get xpToday => 'XP hoy';

  @override
  String get doneShort => 'Hechas';

  @override
  String get streakShort => 'Racha';

  @override
  String get badgeFifty => 'Imparable';

  @override
  String get badgeFiftyBody => 'Completa 50 misiones.';

  @override
  String get badgeHundred => 'Centenario';

  @override
  String get badgeHundredBody => 'Completa 100 misiones.';

  @override
  String get badgeMonth => 'Un mes entero';

  @override
  String get badgeMonthBody => 'Mantén una racha de 30 días.';

  @override
  String get badgeLevelTen => 'Doble dígito';

  @override
  String get badgeLevelTenBody => 'Alcanza el nivel 10.';

  @override
  String get badgeBoss => 'Cazajefes';

  @override
  String get badgeBossBody => 'Derrota a un jefe semanal.';

  @override
  String get calendarTitle => 'Tus últimas 16 semanas';

  @override
  String activeDays(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value días activos',
      one: '1 día activo',
    );
    return '$_temp0';
  }

  @override
  String get shopTitle => 'Tus recompensas';

  @override
  String get shopBody =>
      'Ganas 1 moneda por cada 5 XP. Mantén pulsado para canjear.';

  @override
  String coins(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value monedas',
      one: '1 moneda',
    );
    return '$_temp0';
  }

  @override
  String freezeButton(int cost) {
    return 'Salvar la racha de ayer · $cost monedas';
  }

  @override
  String get redeem => 'Canjear';
}
