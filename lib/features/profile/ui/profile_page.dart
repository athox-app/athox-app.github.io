import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/labels.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../missions/domain/mission.dart';
import '../../progress/domain/game.dart';
import '../../progress/ui/game_controller.dart';
import '../../progress/ui/progress_card.dart';
import 'class_card.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final game = ref.watch(gameProvider);
    final now = ref.watch(clockProvider).asData?.value ?? DateTime.now();
    final badges = game.badges;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
      children: [
        Text(l.yourProgress, style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 8),
        Text(l.profileSubtitle, style: const TextStyle(color: athoxMuted)),
        const SizedBox(height: 28),
        ProgressCard(game: game),
        const SizedBox(height: 16),
        ClassCard(game: game),
        const SizedBox(height: 24),
        _Metric(label: l.totalXp, value: '${game.xp}'),
        _Metric(
          label: l.completedMissions,
          value: '${game.completions.length}',
        ),
        _Metric(label: l.bestStreak, value: '${game.streak(now).best}'),
        const SizedBox(height: 28),
        Text(l.lifeStats, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(l.statsHelp, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 20),
        ...LifeStat.values.map((s) {
          final xp = game.statXp(s);
          return Padding(
            padding: const EdgeInsets.only(bottom: 22),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(statIcon(s), size: 20),
                    const SizedBox(width: 12),
                    Expanded(child: Text(l.stat(s))),
                    Text(l.rank(xp ~/ 100 + 1)),
                  ],
                ),
                const SizedBox(height: 10),
                Semantics(
                  label: '${l.stat(s)}: ${l.xpAmount(xp)}',
                  child: LinearProgressIndicator(
                    value: (xp % 100) / 100,
                    minHeight: 3,
                    color: athoxPurple,
                    backgroundColor: const Color(0xFF353538),
                  ),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    l.xpAmount(xp),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 16),
        Text(l.achievements, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(
          l.badgeCount(badges.length, BadgeId.values.length),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        ...BadgeId.values.map((b) {
          final unlocked = badges.contains(b);
          return Semantics(
            label: unlocked ? l.unlocked : l.locked,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: unlocked ? athoxPurple : athoxSurface,
                    ),
                    child: Icon(
                      badgeIcon(b),
                      size: 22,
                      color: unlocked ? Colors.white : athoxMuted,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.badgeTitle(b),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l.badgeBody(b),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          unlocked ? l.unlocked : l.locked,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 24),
        const Divider(),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text(l.rulesTitle),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Text(
                l.rulesBody,
                style: const TextStyle(color: athoxMuted),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        const Icon(CupertinoIcons.lock_shield, size: 28),
        const SizedBox(height: 16),
        Text(
          l.privacyTitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Text(
          l.privacyBody,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 28),
        Text(
          l.tagline,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: athoxMuted)),
        ),
        const SizedBox(width: 16),
        Text(value, style: Theme.of(context).textTheme.titleLarge),
      ],
    ),
  );
}
