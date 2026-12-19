import 'package:flutter/cupertino.dart';
import '../../../core/luxe.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/fx.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../missions/domain/mission.dart';
import '../domain/game.dart';

/// Tres fichas de un vistazo: racha, XP de hoy y misiones hechas hoy.
class StatTiles extends StatelessWidget {
  const StatTiles({super.key, required this.game, required this.now});
  final GameState game;
  final DateTime now;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final today = game.completions.where((c) => c.day == dayKey(now)).toList();
    final streak = game.streak(now).current;
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border.symmetric(horizontal: BorderSide(color: hairline)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Row(
          children: [
            _Figure(streak, l.streakShort, semantics: l.streakDays(streak)),
            const SizedBox(height: 46, child: VerticalDivider(color: hairline)),
            _Figure(today.fold(0, (sum, c) => sum + c.xp), l.xpToday),
            const SizedBox(height: 46, child: VerticalDivider(color: hairline)),
            _Figure(today.length, l.doneShort),
          ],
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure(this.value, this.label, {this.semantics});
  final int value;
  final String label;
  final String? semantics;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Semantics(
      label: semantics,
      child: Column(
        children: [
          CountUp(
            value,
            style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w200),
          ),
          FittedBox(child: Eyebrow(label)),
        ],
      ),
    ),
  );
}

/// Los siete días de esta semana; se encienden los que has avanzado.
class WeekStrip extends StatelessWidget {
  const WeekStrip({super.key, required this.game, required this.now});
  final GameState game;
  final DateTime now;
  @override
  Widget build(BuildContext context) {
    final start = weekStart(now);
    final active = game.completions.map((c) => c.day).toSet();
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(child: _day(start.add(Duration(days: i)), active)),
      ],
    );
  }

  Widget _day(DateTime day, Set<String> active) {
    final on = active.contains(dayKey(day));
    final today = dayKey(day) == dayKey(now);
    return Column(
      children: [
        FittedBox(
          child: Text(
            DateFormat.E('es').format(day).substring(0, 1).toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              color: today ? Colors.white : athoxMuted,
              fontWeight: today ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
        const SizedBox(height: 8),
        AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          width: on ? 30 : 26,
          height: on ? 30 : 26,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: on ? athoxPurple : const Color(0xFF17171B),
            border: Border.all(
              color: today ? Colors.white : const Color(0xFF2A2A31),
              width: today ? 1.6 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: athoxPurple.withValues(alpha: on ? 1 : 0),
                blurRadius: 14,
              ),
            ],
          ),
          child: on ? const Icon(CupertinoIcons.checkmark_alt, size: 16) : null,
        ),
      ],
    );
  }
}
