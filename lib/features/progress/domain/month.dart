import '../../missions/domain/mission.dart';
import 'game.dart';

/// Resumen de un mes, calculado del historial.
class MonthRecap {
  const MonthRecap({
    required this.missions,
    required this.xp,
    required this.activeDays,
    required this.bestRun,
    required this.chests,
    this.topStat,
    this.topWeekday,
  });
  final int missions, xp, activeDays, bestRun, chests;
  final LifeStat? topStat;

  /// 1 = lunes.
  final int? topWeekday;

  factory MonthRecap.of(GameState game, DateTime month) {
    final prefix = dayKey(month).substring(0, 7);
    final done = game.completions
        .where((c) => c.day.startsWith(prefix))
        .toList();
    final days = {for (final c in done) c.day};
    final stats = <LifeStat, int>{};
    final weekdays = <int, int>{};
    for (final c in done) {
      stats[c.stat] = (stats[c.stat] ?? 0) + c.xp;
      final weekday = DateTime.parse('${c.day}T00:00:00Z').weekday;
      weekdays[weekday] = (weekdays[weekday] ?? 0) + c.xp;
    }
    K? top<K>(Map<K, int> m) => m.isEmpty
        ? null
        : m.entries.reduce((a, b) => b.value > a.value ? b : a).key;
    return MonthRecap(
      missions: done.where((c) => !c.missionId.contains(':')).length,
      xp: done.fold(0, (a, c) => a + c.xp),
      activeDays: days.length,
      bestRun: Streak.fromDays(days, DateTime.utc(9999)).best,
      chests: game.chests.where((d) => d.startsWith(prefix)).length,
      topStat: top(stats),
      topWeekday: top(weekdays),
    );
  }
}
