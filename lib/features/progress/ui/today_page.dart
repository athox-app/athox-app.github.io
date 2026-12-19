import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../missions/ui/mission_tile.dart';
import '../domain/extras.dart';
import 'boss_card.dart';
import 'game_controller.dart';
import 'progress_card.dart';

class TodayPage extends ConsumerWidget {
  const TodayPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final now = ref.watch(clockProvider).asData?.value ?? DateTime.now();
    final game = ref.watch(gameProvider);
    final active = game.missions.where((m) => !m.archived).toList();
    final pending = active.where((m) => !game.isDone(m, now)).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      children: [
        Text(
          DateFormat.MMMMEEEEd('es').format(now),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        Text(l.yourNextLevel, style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 12),
        Text(l.todaySubtitle, style: const TextStyle(color: athoxMuted)),
        const SizedBox(height: 28),
        ProgressCard(game: game),
        const SizedBox(height: 20),
        Row(
          children: [
            const Icon(CupertinoIcons.flame, size: 20),
            const SizedBox(width: 8),
            Text(l.streakDays(game.streak(now).current)),
          ],
        ),
        if (active.isNotEmpty) ...[
          const SizedBox(height: 20),
          BossCard(boss: WeeklyBoss.of(game, now)),
        ],
        const SizedBox(height: 28),
        Row(
          children: [
            Expanded(
              child: Text(
                l.dailyMissions,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            TextButton(
              onPressed: () => context.go('/missions'),
              child: Text(
                l.viewAll,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (active.isEmpty) ...[
          const SizedBox(height: 12),
          Text(l.emptyTitle, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Text(l.emptyBody, style: const TextStyle(color: athoxMuted)),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => context.push('/suggest'),
            icon: const Icon(CupertinoIcons.sparkles),
            label: Text(l.suggestButton),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => context.push('/new'),
            icon: const Icon(CupertinoIcons.plus),
            label: Text(l.createFirst),
          ),
        ] else if (pending.isEmpty) ...[
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Icon(CupertinoIcons.checkmark_seal, size: 40),
            ),
          ),
          Text(l.allDoneTitle, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(l.allDoneBody, style: const TextStyle(color: athoxMuted)),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () => context.push('/new'),
            icon: const Icon(CupertinoIcons.plus),
            label: Text(l.newMission),
          ),
        ] else ...[
          ...pending
              .take(3)
              .map(
                (m) => Column(
                  children: [
                    MissionTile(key: ValueKey(m.id), mission: m, now: now),
                    const Divider(height: 1),
                  ],
                ),
              ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () => context.push('/new'),
            icon: const Icon(CupertinoIcons.plus),
            label: Text(l.newMission),
          ),
        ],
      ],
    );
  }
}
