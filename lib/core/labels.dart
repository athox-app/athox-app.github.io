import 'package:flutter/cupertino.dart';
import '../l10n/app_localizations.dart';
import '../features/missions/domain/mission.dart';
import '../features/progress/domain/extras.dart';
import '../features/progress/domain/game.dart';

extension AppLabels on AppLocalizations {
  String stat(LifeStat s) => switch (s) {
    LifeStat.health => health,
    LifeStat.mind => mind,
    LifeStat.social => social,
    LifeStat.money => money,
    LifeStat.creativity => creativity,
  };
  String levelTitle(int i) => [
    titleNovice,
    titleApprentice,
    titleExplorer,
    titleAdventurer,
    titleVeteran,
    titleMaster,
    titleLegend,
  ][i];
  String bossName(int i) => [bossSloth, bossDelay, bossScroll, bossExcuses][i];
  String className(LifeClass? c) => switch (c) {
    LifeClass.athlete => classAthlete,
    LifeClass.monk => classMonk,
    LifeClass.bard => classBard,
    LifeClass.merchant => classMerchant,
    LifeClass.artisan => classArtisan,
    LifeClass.polymath => classPolymath,
    null => classNone,
  };
  String classBody(LifeClass? c) => switch (c) {
    LifeClass.athlete => classAthleteBody,
    LifeClass.monk => classMonkBody,
    LifeClass.bard => classBardBody,
    LifeClass.merchant => classMerchantBody,
    LifeClass.artisan => classArtisanBody,
    LifeClass.polymath => classPolymathBody,
    null => classNoneBody,
  };
  String cadence(Cadence c) => switch (c) {
    Cadence.daily => daily,
    Cadence.weekly => weekly,
    Cadence.once => once,
  };
  String cadenceHelp(Cadence c) => switch (c) {
    Cadence.daily => dailyHelp,
    Cadence.weekly => weeklyHelp,
    Cadence.once => onceHelp,
  };
  String effort(Difficulty d) => switch (d) {
    Difficulty.light => light,
    Difficulty.medium => medium,
    Difficulty.ambitious => ambitious,
  };
  String badgeTitle(BadgeId b) => switch (b) {
    BadgeId.first => badgeFirst,
    BadgeId.ten => badgeTen,
    BadgeId.consistent => badgeConsistent,
    BadgeId.explorer => badgeExplorer,
    BadgeId.levelFive => badgeLevelFive,
    BadgeId.fifty => badgeFifty,
    BadgeId.hundred => badgeHundred,
    BadgeId.month => badgeMonth,
    BadgeId.levelTen => badgeLevelTen,
    BadgeId.boss => badgeBoss,
  };
  String badgeBody(BadgeId b) => switch (b) {
    BadgeId.first => badgeFirstBody,
    BadgeId.ten => badgeTenBody,
    BadgeId.consistent => badgeConsistentBody,
    BadgeId.explorer => badgeExplorerBody,
    BadgeId.levelFive => badgeLevelFiveBody,
    BadgeId.fifty => badgeFiftyBody,
    BadgeId.hundred => badgeHundredBody,
    BadgeId.month => badgeMonthBody,
    BadgeId.levelTen => badgeLevelTenBody,
    BadgeId.boss => badgeBossBody,
  };
}

Color statColor(LifeStat s) => switch (s) {
  LifeStat.health => const Color(0xFFFF4D7D),
  LifeStat.mind => const Color(0xFF4DA3FF),
  LifeStat.social => const Color(0xFFFF8A3D),
  LifeStat.money => const Color(0xFF3DDC97),
  LifeStat.creativity => const Color(0xFFB77BFF),
};
IconData statIcon(LifeStat s) => switch (s) {
  LifeStat.health => CupertinoIcons.heart,
  LifeStat.mind => CupertinoIcons.book,
  LifeStat.social => CupertinoIcons.person_2,
  LifeStat.money => CupertinoIcons.creditcard,
  LifeStat.creativity => CupertinoIcons.lightbulb,
};
IconData badgeIcon(BadgeId b) => switch (b) {
  BadgeId.first => CupertinoIcons.flag,
  BadgeId.ten => CupertinoIcons.bolt,
  BadgeId.consistent => CupertinoIcons.flame,
  BadgeId.explorer => CupertinoIcons.compass,
  BadgeId.levelFive => CupertinoIcons.star,
  BadgeId.fifty => CupertinoIcons.rocket,
  BadgeId.hundred => CupertinoIcons.sparkles,
  BadgeId.month => CupertinoIcons.calendar,
  BadgeId.levelTen => CupertinoIcons.star_circle,
  BadgeId.boss => CupertinoIcons.shield,
};
