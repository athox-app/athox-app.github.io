import '../../missions/domain/mission.dart';
import 'game.dart';

/// Título según el nivel: índice de 0 (Novato) a 6 (Leyenda).
int titleIndex(int level) {
  const from = [1, 2, 3, 4, 6, 9, 13];
  return from.lastIndexWhere((min) => level >= min);
}

enum LifeClass { athlete, monk, bard, merchant, artisan, polymath }

/// La clase sale del área dominante; si las cinco están muy igualadas, Polímata.
LifeClass? classFor(GameState game) {
  final values = LifeStat.values.map(game.statXp).toList();
  final top = values.reduce((a, b) => a > b ? a : b);
  if (top == 0) return null;
  final low = values.reduce((a, b) => a < b ? a : b);
  if (low >= top * .75) return LifeClass.polymath;
  return LifeClass.values[values.indexOf(top)];
}

/// Jefe semanal: cada XP ganado de lunes a domingo le quita vida.
/// Se calcula a partir del historial, así que no hay que guardar nada nuevo.
/// Días enteros sin cumplir nada antes de hoy. Sin historial, cero.
int idleDays(GameState game, DateTime now) {
  final days = [...game.completions.map((c) => c.day), ...game.frozen]..sort();
  if (days.isEmpty) return 0;
  final last = DateTime.parse('${days.last}T00:00:00Z');
  final gap = civilDay(now).difference(last).inDays - 1;
  return gap < 0 ? 0 : gap;
}

class WeeklyBoss {
  const WeeklyBoss(this.index, this.damage, this.defeated, this.daysLeft);
  static const hp = 300;
  static const count = 4;
  final int index;
  final int damage;
  final int defeated;
  final int daysLeft;
  int get remaining => damage >= hp ? 0 : hp - damage;
  bool get beaten => damage >= hp;

  factory WeeklyBoss.of(GameState game, DateTime now) {
    final start = weekStart(now);
    final weeks = <DateTime, int>{};
    for (final c in game.completions) {
      final week = weekStart(DateTime.parse('${c.day}T00:00:00Z'));
      weeks[week] = (weeks[week] ?? 0) + c.xp;
    }
    return WeeklyBoss(
      (start.difference(DateTime.utc(2024)).inDays ~/ 7) % count,
      weeks[start] ?? 0,
      weeks.values.where((xp) => xp >= hp).length,
      7 - (civilDay(now).weekday - 1),
    );
  }
}
