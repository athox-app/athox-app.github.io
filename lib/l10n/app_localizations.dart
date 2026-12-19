import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('es')];

  /// No description provided for @tagline.
  ///
  /// In es, this message translates to:
  /// **'Vive tu vida como un juego'**
  String get tagline;

  /// No description provided for @today.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get today;

  /// No description provided for @missions.
  ///
  /// In es, this message translates to:
  /// **'Misiones'**
  String get missions;

  /// No description provided for @profile.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get profile;

  /// No description provided for @yourNextLevel.
  ///
  /// In es, this message translates to:
  /// **'Tu siguiente nivel empieza hoy.'**
  String get yourNextLevel;

  /// No description provided for @todaySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Pequeñas acciones. Progreso real.'**
  String get todaySubtitle;

  /// No description provided for @level.
  ///
  /// In es, this message translates to:
  /// **'Nivel {value}'**
  String level(int value);

  /// No description provided for @xpProgress.
  ///
  /// In es, this message translates to:
  /// **'{earned} / {required} XP'**
  String xpProgress(int earned, int required);

  /// No description provided for @xpRemaining.
  ///
  /// In es, this message translates to:
  /// **'{value} XP para el siguiente nivel'**
  String xpRemaining(int value);

  /// No description provided for @xpAmount.
  ///
  /// In es, this message translates to:
  /// **'{value} XP'**
  String xpAmount(int value);

  /// No description provided for @streakDays.
  ///
  /// In es, this message translates to:
  /// **'{value, plural, =0{Sin racha todavía} =1{1 día de racha} other{{value} días de racha}}'**
  String streakDays(int value);

  /// No description provided for @streakPeriods.
  ///
  /// In es, this message translates to:
  /// **'Racha: {value}'**
  String streakPeriods(int value);

  /// No description provided for @dailyMissions.
  ///
  /// In es, this message translates to:
  /// **'Tu próxima misión'**
  String get dailyMissions;

  /// No description provided for @viewAll.
  ///
  /// In es, this message translates to:
  /// **'Ver todas'**
  String get viewAll;

  /// No description provided for @newMission.
  ///
  /// In es, this message translates to:
  /// **'Nueva misión'**
  String get newMission;

  /// No description provided for @emptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Toda aventura empieza con algo pequeño.'**
  String get emptyTitle;

  /// No description provided for @emptyBody.
  ///
  /// In es, this message translates to:
  /// **'Crea tu primer hábito o misión. Tú eliges qué significa avanzar.'**
  String get emptyBody;

  /// No description provided for @createFirst.
  ///
  /// In es, this message translates to:
  /// **'Crear mi primera misión'**
  String get createFirst;

  /// No description provided for @allDoneTitle.
  ///
  /// In es, this message translates to:
  /// **'Por hoy, misión cumplida.'**
  String get allDoneTitle;

  /// No description provided for @allDoneBody.
  ///
  /// In es, this message translates to:
  /// **'Disfruta lo que has conseguido. No tienes misiones pendientes.'**
  String get allDoneBody;

  /// No description provided for @missionListSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Dale una intención a tu día.'**
  String get missionListSubtitle;

  /// No description provided for @all.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get all;

  /// No description provided for @daily.
  ///
  /// In es, this message translates to:
  /// **'Diaria'**
  String get daily;

  /// No description provided for @weekly.
  ///
  /// In es, this message translates to:
  /// **'Semanal'**
  String get weekly;

  /// No description provided for @once.
  ///
  /// In es, this message translates to:
  /// **'Una vez'**
  String get once;

  /// No description provided for @dailyHelp.
  ///
  /// In es, this message translates to:
  /// **'Disponible una vez cada día.'**
  String get dailyHelp;

  /// No description provided for @weeklyHelp.
  ///
  /// In es, this message translates to:
  /// **'Disponible una vez por semana, de lunes a domingo.'**
  String get weeklyHelp;

  /// No description provided for @onceHelp.
  ///
  /// In es, this message translates to:
  /// **'Una misión que solo se completa una vez.'**
  String get onceHelp;

  /// No description provided for @noFilterResults.
  ///
  /// In es, this message translates to:
  /// **'No hay misiones con esta frecuencia.'**
  String get noFilterResults;

  /// No description provided for @health.
  ///
  /// In es, this message translates to:
  /// **'Salud'**
  String get health;

  /// No description provided for @mind.
  ///
  /// In es, this message translates to:
  /// **'Mente'**
  String get mind;

  /// No description provided for @social.
  ///
  /// In es, this message translates to:
  /// **'Social'**
  String get social;

  /// No description provided for @money.
  ///
  /// In es, this message translates to:
  /// **'Dinero'**
  String get money;

  /// No description provided for @creativity.
  ///
  /// In es, this message translates to:
  /// **'Creatividad'**
  String get creativity;

  /// No description provided for @complete.
  ///
  /// In es, this message translates to:
  /// **'Completar'**
  String get complete;

  /// No description provided for @completed.
  ///
  /// In es, this message translates to:
  /// **'Completada'**
  String get completed;

  /// No description provided for @archive.
  ///
  /// In es, this message translates to:
  /// **'Archivar misión'**
  String get archive;

  /// No description provided for @archiveTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Archivar esta misión?'**
  String get archiveTitle;

  /// No description provided for @archiveBody.
  ///
  /// In es, this message translates to:
  /// **'Dejará de aparecer en tus misiones. Conservarás los XP, las estadísticas y los logros que has ganado.'**
  String get archiveBody;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Crear misión'**
  String get save;

  /// No description provided for @missionName.
  ///
  /// In es, this message translates to:
  /// **'¿Qué quieres conseguir?'**
  String get missionName;

  /// No description provided for @missionHint.
  ///
  /// In es, this message translates to:
  /// **'Por ejemplo: leer durante 20 minutos'**
  String get missionHint;

  /// No description provided for @nameRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe un nombre para tu misión.'**
  String get nameRequired;

  /// No description provided for @statLabel.
  ///
  /// In es, this message translates to:
  /// **'Área de tu vida'**
  String get statLabel;

  /// No description provided for @frequency.
  ///
  /// In es, this message translates to:
  /// **'Frecuencia'**
  String get frequency;

  /// No description provided for @difficulty.
  ///
  /// In es, this message translates to:
  /// **'Esfuerzo y recompensa'**
  String get difficulty;

  /// No description provided for @light.
  ///
  /// In es, this message translates to:
  /// **'Pequeño paso'**
  String get light;

  /// No description provided for @medium.
  ///
  /// In es, this message translates to:
  /// **'Buen desafío'**
  String get medium;

  /// No description provided for @ambitious.
  ///
  /// In es, this message translates to:
  /// **'Gran misión'**
  String get ambitious;

  /// No description provided for @editorSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Hazla concreta, alcanzable y tuya.'**
  String get editorSubtitle;

  /// No description provided for @saveError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido guardar. Inténtalo de nuevo; tu progreso no ha cambiado.'**
  String get saveError;

  /// No description provided for @reward.
  ///
  /// In es, this message translates to:
  /// **'+{value} XP. Un paso más.'**
  String reward(int value);

  /// No description provided for @newBadge.
  ///
  /// In es, this message translates to:
  /// **'Nuevo logro desbloqueado'**
  String get newBadge;

  /// No description provided for @levelUp.
  ///
  /// In es, this message translates to:
  /// **'¡Has subido de nivel!'**
  String get levelUp;

  /// No description provided for @levelUpBody.
  ///
  /// In es, this message translates to:
  /// **'Lo que haces cada día cuenta.'**
  String get levelUpBody;

  /// No description provided for @continueAction.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get continueAction;

  /// No description provided for @yourProgress.
  ///
  /// In es, this message translates to:
  /// **'Tu progreso'**
  String get yourProgress;

  /// No description provided for @profileSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Una versión de ti que sigue creciendo.'**
  String get profileSubtitle;

  /// No description provided for @totalXp.
  ///
  /// In es, this message translates to:
  /// **'XP totales'**
  String get totalXp;

  /// No description provided for @completedMissions.
  ///
  /// In es, this message translates to:
  /// **'Misiones completadas'**
  String get completedMissions;

  /// No description provided for @bestStreak.
  ///
  /// In es, this message translates to:
  /// **'Mejor racha (días)'**
  String get bestStreak;

  /// No description provided for @lifeStats.
  ///
  /// In es, this message translates to:
  /// **'Tus áreas de vida'**
  String get lifeStats;

  /// No description provided for @statsHelp.
  ///
  /// In es, this message translates to:
  /// **'Cada misión suma sus XP al área que has elegido. Cada 100 XP alcanzas un nuevo rango en esa área.'**
  String get statsHelp;

  /// No description provided for @rank.
  ///
  /// In es, this message translates to:
  /// **'Rango {value}'**
  String rank(int value);

  /// No description provided for @achievements.
  ///
  /// In es, this message translates to:
  /// **'Logros'**
  String get achievements;

  /// No description provided for @badgeCount.
  ///
  /// In es, this message translates to:
  /// **'{earned} de {total} desbloqueados'**
  String badgeCount(int earned, int total);

  /// No description provided for @badgeFirst.
  ///
  /// In es, this message translates to:
  /// **'El primer paso'**
  String get badgeFirst;

  /// No description provided for @badgeFirstBody.
  ///
  /// In es, this message translates to:
  /// **'Completa tu primera misión.'**
  String get badgeFirstBody;

  /// No description provided for @badgeTen.
  ///
  /// In es, this message translates to:
  /// **'En movimiento'**
  String get badgeTen;

  /// No description provided for @badgeTenBody.
  ///
  /// In es, this message translates to:
  /// **'Completa 10 misiones.'**
  String get badgeTenBody;

  /// No description provided for @badgeConsistent.
  ///
  /// In es, this message translates to:
  /// **'Constancia'**
  String get badgeConsistent;

  /// No description provided for @badgeConsistentBody.
  ///
  /// In es, this message translates to:
  /// **'Completa alguna misión durante 7 días seguidos.'**
  String get badgeConsistentBody;

  /// No description provided for @badgeExplorer.
  ///
  /// In es, this message translates to:
  /// **'Vida en equilibrio'**
  String get badgeExplorer;

  /// No description provided for @badgeExplorerBody.
  ///
  /// In es, this message translates to:
  /// **'Gana XP en las cinco áreas de vida.'**
  String get badgeExplorerBody;

  /// No description provided for @badgeLevelFive.
  ///
  /// In es, this message translates to:
  /// **'Otro nivel'**
  String get badgeLevelFive;

  /// No description provided for @badgeLevelFiveBody.
  ///
  /// In es, this message translates to:
  /// **'Alcanza el nivel 5.'**
  String get badgeLevelFiveBody;

  /// No description provided for @unlocked.
  ///
  /// In es, this message translates to:
  /// **'Desbloqueado'**
  String get unlocked;

  /// No description provided for @locked.
  ///
  /// In es, this message translates to:
  /// **'Por descubrir'**
  String get locked;

  /// No description provided for @privacyTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu vida se queda contigo.'**
  String get privacyTitle;

  /// No description provided for @privacyBody.
  ///
  /// In es, this message translates to:
  /// **'Tus datos se guardan en este dispositivo. Sin cuentas, anuncios ni seguimiento. Si desinstalas la app o borras sus datos, perderás tu progreso. El sistema operativo puede incluirlos en sus copias de seguridad.'**
  String get privacyBody;

  /// No description provided for @rulesTitle.
  ///
  /// In es, this message translates to:
  /// **'Cómo funciona el progreso'**
  String get rulesTitle;

  /// No description provided for @rulesBody.
  ///
  /// In es, this message translates to:
  /// **'Gana 25, 50 o 100 XP por misión según su esfuerzo. El nivel 1 necesita 100 XP; cada nivel siguiente pide 50 XP más. Tu racha cuenta los días seguidos con alguna misión completada y se mantiene si ayer avanzaste. Los XP y logros ganados se conservan siempre. Las misiones semanales se renuevan los lunes, según la fecha local del dispositivo.'**
  String get rulesBody;

  /// No description provided for @loadErrorTitle.
  ///
  /// In es, this message translates to:
  /// **'No hemos podido abrir tus datos'**
  String get loadErrorTitle;

  /// No description provided for @loadErrorBody.
  ///
  /// In es, this message translates to:
  /// **'Cierra y vuelve a abrir Athox. No borres los datos de la app: tu progreso sigue guardado en el dispositivo.'**
  String get loadErrorBody;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Volver a intentar'**
  String get retry;

  /// No description provided for @clockError.
  ///
  /// In es, this message translates to:
  /// **'Revisa la fecha del dispositivo para continuar.'**
  String get clockError;

  /// No description provided for @offline.
  ///
  /// In es, this message translates to:
  /// **'Solo en tu dispositivo'**
  String get offline;

  /// No description provided for @close.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get close;

  /// No description provided for @titleNovice.
  ///
  /// In es, this message translates to:
  /// **'Novato'**
  String get titleNovice;

  /// No description provided for @titleApprentice.
  ///
  /// In es, this message translates to:
  /// **'Aprendiz'**
  String get titleApprentice;

  /// No description provided for @titleExplorer.
  ///
  /// In es, this message translates to:
  /// **'Explorador'**
  String get titleExplorer;

  /// No description provided for @titleAdventurer.
  ///
  /// In es, this message translates to:
  /// **'Aventurero'**
  String get titleAdventurer;

  /// No description provided for @titleVeteran.
  ///
  /// In es, this message translates to:
  /// **'Veterano'**
  String get titleVeteran;

  /// No description provided for @titleMaster.
  ///
  /// In es, this message translates to:
  /// **'Maestro'**
  String get titleMaster;

  /// No description provided for @titleLegend.
  ///
  /// In es, this message translates to:
  /// **'Leyenda'**
  String get titleLegend;

  /// No description provided for @weeklyBoss.
  ///
  /// In es, this message translates to:
  /// **'Jefe de la semana'**
  String get weeklyBoss;

  /// No description provided for @bossSloth.
  ///
  /// In es, this message translates to:
  /// **'La Pereza'**
  String get bossSloth;

  /// No description provided for @bossDelay.
  ///
  /// In es, this message translates to:
  /// **'El Aplazador'**
  String get bossDelay;

  /// No description provided for @bossScroll.
  ///
  /// In es, this message translates to:
  /// **'El Scroll Infinito'**
  String get bossScroll;

  /// No description provided for @bossExcuses.
  ///
  /// In es, this message translates to:
  /// **'El Señor de las Excusas'**
  String get bossExcuses;

  /// No description provided for @bossHp.
  ///
  /// In es, this message translates to:
  /// **'Le quedan {hp} de vida · {days, plural, =1{último día} other{{days} días}}'**
  String bossHp(int hp, int days);

  /// No description provided for @bossBeaten.
  ///
  /// In es, this message translates to:
  /// **'¡Derrotado! El lunes llega otro.'**
  String get bossBeaten;

  /// No description provided for @bossCount.
  ///
  /// In es, this message translates to:
  /// **'Jefes derrotados: {value}'**
  String bossCount(int value);

  /// No description provided for @yourClass.
  ///
  /// In es, this message translates to:
  /// **'Tu clase'**
  String get yourClass;

  /// No description provided for @classNone.
  ///
  /// In es, this message translates to:
  /// **'Sin clase todavía'**
  String get classNone;

  /// No description provided for @classNoneBody.
  ///
  /// In es, this message translates to:
  /// **'Completa misiones y tu clase aparecerá.'**
  String get classNoneBody;

  /// No description provided for @classAthlete.
  ///
  /// In es, this message translates to:
  /// **'Atleta'**
  String get classAthlete;

  /// No description provided for @classAthleteBody.
  ///
  /// In es, this message translates to:
  /// **'Tu cuerpo es tu motor.'**
  String get classAthleteBody;

  /// No description provided for @classMonk.
  ///
  /// In es, this message translates to:
  /// **'Monje'**
  String get classMonk;

  /// No description provided for @classMonkBody.
  ///
  /// In es, this message translates to:
  /// **'Mente afilada y foco.'**
  String get classMonkBody;

  /// No description provided for @classBard.
  ///
  /// In es, this message translates to:
  /// **'Bardo'**
  String get classBard;

  /// No description provided for @classBardBody.
  ///
  /// In es, this message translates to:
  /// **'Las personas son tu fuerza.'**
  String get classBardBody;

  /// No description provided for @classMerchant.
  ///
  /// In es, this message translates to:
  /// **'Mercader'**
  String get classMerchant;

  /// No description provided for @classMerchantBody.
  ///
  /// In es, this message translates to:
  /// **'Construyes tu futuro.'**
  String get classMerchantBody;

  /// No description provided for @classArtisan.
  ///
  /// In es, this message translates to:
  /// **'Artífice'**
  String get classArtisan;

  /// No description provided for @classArtisanBody.
  ///
  /// In es, this message translates to:
  /// **'Creas lo que antes no existía.'**
  String get classArtisanBody;

  /// No description provided for @classPolymath.
  ///
  /// In es, this message translates to:
  /// **'Polímata'**
  String get classPolymath;

  /// No description provided for @classPolymathBody.
  ///
  /// In es, this message translates to:
  /// **'Equilibrado en todo. Rara vez se ve.'**
  String get classPolymathBody;

  /// No description provided for @suggestButton.
  ///
  /// In es, this message translates to:
  /// **'Elegir misiones sugeridas'**
  String get suggestButton;

  /// No description provided for @suggestTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Qué quieres mejorar?'**
  String get suggestTitle;

  /// No description provided for @suggestBody.
  ///
  /// In es, this message translates to:
  /// **'Elige tus áreas y quédate con las misiones que te encajen.'**
  String get suggestBody;

  /// No description provided for @suggestAdd.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Elige un área} =1{Añadir 1 misión} other{Añadir {count} misiones}}'**
  String suggestAdd(int count);

  /// No description provided for @undo.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get undo;

  /// No description provided for @doneToday.
  ///
  /// In es, this message translates to:
  /// **'Hechas hoy'**
  String get doneToday;

  /// No description provided for @xpToday.
  ///
  /// In es, this message translates to:
  /// **'XP hoy'**
  String get xpToday;

  /// No description provided for @doneShort.
  ///
  /// In es, this message translates to:
  /// **'Hechas'**
  String get doneShort;

  /// No description provided for @streakShort.
  ///
  /// In es, this message translates to:
  /// **'Racha'**
  String get streakShort;

  /// No description provided for @badgeFifty.
  ///
  /// In es, this message translates to:
  /// **'Imparable'**
  String get badgeFifty;

  /// No description provided for @badgeFiftyBody.
  ///
  /// In es, this message translates to:
  /// **'Completa 50 misiones.'**
  String get badgeFiftyBody;

  /// No description provided for @badgeHundred.
  ///
  /// In es, this message translates to:
  /// **'Centenario'**
  String get badgeHundred;

  /// No description provided for @badgeHundredBody.
  ///
  /// In es, this message translates to:
  /// **'Completa 100 misiones.'**
  String get badgeHundredBody;

  /// No description provided for @badgeMonth.
  ///
  /// In es, this message translates to:
  /// **'Un mes entero'**
  String get badgeMonth;

  /// No description provided for @badgeMonthBody.
  ///
  /// In es, this message translates to:
  /// **'Mantén una racha de 30 días.'**
  String get badgeMonthBody;

  /// No description provided for @badgeLevelTen.
  ///
  /// In es, this message translates to:
  /// **'Doble dígito'**
  String get badgeLevelTen;

  /// No description provided for @badgeLevelTenBody.
  ///
  /// In es, this message translates to:
  /// **'Alcanza el nivel 10.'**
  String get badgeLevelTenBody;

  /// No description provided for @badgeBoss.
  ///
  /// In es, this message translates to:
  /// **'Cazajefes'**
  String get badgeBoss;

  /// No description provided for @badgeBossBody.
  ///
  /// In es, this message translates to:
  /// **'Derrota a un jefe semanal.'**
  String get badgeBossBody;

  /// No description provided for @calendarTitle.
  ///
  /// In es, this message translates to:
  /// **'Tus últimas 16 semanas'**
  String get calendarTitle;

  /// No description provided for @activeDays.
  ///
  /// In es, this message translates to:
  /// **'{value, plural, =1{1 día activo} other{{value} días activos}}'**
  String activeDays(int value);

  /// No description provided for @shopTitle.
  ///
  /// In es, this message translates to:
  /// **'Tus recompensas'**
  String get shopTitle;

  /// No description provided for @shopBody.
  ///
  /// In es, this message translates to:
  /// **'Ganas 1 moneda por cada 5 XP. Gástalas en premios que tú decides. Desliza para borrar.'**
  String get shopBody;

  /// No description provided for @coins.
  ///
  /// In es, this message translates to:
  /// **'{value, plural, =1{1 moneda} other{{value} monedas}}'**
  String coins(int value);

  /// No description provided for @freezeButton.
  ///
  /// In es, this message translates to:
  /// **'Salvar la racha de ayer · {cost} monedas'**
  String freezeButton(int cost);

  /// No description provided for @redeem.
  ///
  /// In es, this message translates to:
  /// **'Canjear'**
  String get redeem;

  /// No description provided for @rewardHint.
  ///
  /// In es, this message translates to:
  /// **'Por ejemplo: 1 hora de series'**
  String get rewardHint;

  /// No description provided for @addReward.
  ///
  /// In es, this message translates to:
  /// **'Añadir recompensa'**
  String get addReward;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
