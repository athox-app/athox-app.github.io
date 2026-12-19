import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../core/labels.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/extras.dart';

class BossCard extends StatelessWidget {
  const BossCard({super.key, required this.boss});
  final WeeklyBoss boss;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: athoxSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: boss.beaten ? athoxPurple : const Color(0xFF28282C),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.weeklyBoss, style: text.bodySmall),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(l.bossName(boss.index), style: text.titleLarge),
              ),
              Icon(
                boss.beaten
                    ? CupertinoIcons.checkmark_seal_fill
                    : CupertinoIcons.bolt_fill,
                color: athoxPurple,
                size: 28,
              ),
            ],
          ),
          const SizedBox(height: 16),
          TweenAnimationBuilder<double>(
            tween: Tween(end: boss.remaining / WeeklyBoss.hp),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (_, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 10,
              borderRadius: BorderRadius.circular(6),
              color: Colors.white,
              backgroundColor: const Color(0xFF353538),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            boss.beaten
                ? l.bossBeaten
                : l.bossHp(boss.remaining, boss.daysLeft),
            style: text.bodySmall,
          ),
          if (boss.defeated > 0) ...[
            const SizedBox(height: 4),
            Text(l.bossCount(boss.defeated), style: text.bodySmall),
          ],
        ],
      ),
    );
  }
}
