import 'package:flutter/material.dart';
import '../../../core/luxe.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../missions/domain/mission.dart';
import '../../progress/domain/game.dart';

/// Las últimas 16 semanas: cuanto más XP, más intenso. En champán, comodines.
class StreakCalendar extends StatelessWidget {
  const StreakCalendar({super.key, required this.game, required this.now});
  final GameState game;
  final DateTime now;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final xp = <String, int>{};
    for (final c in game.completions) {
      xp[c.day] = (xp[c.day] ?? 0) + c.xp;
    }
    final today = civilDay(now);
    final start = weekStart(now).subtract(const Duration(days: 15 * 7));
    Color color(DateTime day) {
      if (day.isAfter(today)) return Colors.transparent;
      if (game.frozen.contains(dayKey(day))) return champagne;
      final value = xp[dayKey(day)] ?? 0;
      if (value == 0) return const Color(0xFF18181D);
      return athoxPurple.withValues(alpha: (.35 + value / 150).clamp(0, 1));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Eyebrow(l.calendarTitle),
        const SizedBox(height: 14),
        Semantics(
          label: l.activeDays(xp.length),
          child: Row(
            children: [
              for (var week = 0; week < 16; week++)
                Expanded(
                  child: Column(
                    children: [
                      for (var d = 0; d < 7; d++)
                        AspectRatio(
                          aspectRatio: 1,
                          child: Container(
                            margin: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: color(
                                start.add(Duration(days: week * 7 + d)),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          l.activeDays(xp.length),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
