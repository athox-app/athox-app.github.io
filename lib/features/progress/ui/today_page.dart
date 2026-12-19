import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/character.dart';
import '../../../core/fx.dart';
import '../../../core/luxe.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../missions/ui/mission_tile.dart';
import '../domain/extras.dart';
import 'boss_card.dart';
import 'dashboard.dart';
import 'game_controller.dart';
import 'progress_card.dart';
import 'shop.dart';

class TodayPage extends ConsumerWidget {
  const TodayPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final now = ref.watch(clockProvider).asData?.value ?? DateTime.now();
    final game = ref.watch(gameProvider);
    final active = game.missions.where((m) => !m.archived).toList();
    final pending = active.where((m) => !game.isDone(m, now)).toList();
    final done = active.where((m) => game.canUndo(m, now)).toList();
    Widget suggest() => Pressable(
      child: FilledButton.icon(
        onPressed: () => context.push('/suggest'),
        icon: const Icon(CupertinoIcons.sparkles),
        label: Text(l.suggestButton),
      ),
    );
    Widget create(String label) => Pressable(
      child: OutlinedButton.icon(
        onPressed: () => context.push('/new'),
        icon: const Icon(CupertinoIcons.plus),
        label: Text(label),
      ),
    );
    var order = 0;
    Widget item(Widget child, {Key? key}) =>
        Appear(key: key, order: order++, child: child);

    final children = <Widget>[
      item(Eyebrow(DateFormat.MMMMEEEEd('es').format(now))),
      const SizedBox(height: 8),
      item(
        Text(
          (game.profile?.name ?? '').isEmpty
              ? l.yourNextLevel
              : 'Hola, ${game.profile!.name}.\nA por tu siguiente nivel.',
          style: text.headlineLarge?.copyWith(
            fontWeight: FontWeight.w200,
            height: 1.15,
          ),
        ),
      ),
      const SizedBox(height: 24),
      if (active.isEmpty) ...[
        item(
          GlowCard(
            glow: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.emptyTitle, style: text.titleLarge),
                const SizedBox(height: 8),
                Text(l.emptyBody, style: const TextStyle(color: athoxMuted)),
                const SizedBox(height: 18),
                suggest(),
                const SizedBox(height: 10),
                create(l.createFirst),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
      ],
      item(CharacterCard(xp: game.xp)),
      const SizedBox(height: 18),
      item(ProgressCard(game: game)),
      const SizedBox(height: 30),
      if (active.isNotEmpty) ...[
        item(
          Center(
            child: DayRing(
              done: active.length - pending.length,
              total: active.length,
              label: l.today,
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
      item(StatTiles(game: game, now: now)),
      const SizedBox(height: 20),
      item(WeekStrip(game: game, now: now)),
      const SizedBox(height: 18),
      item(ShopRow(game: game, now: now)),
      if (active.isNotEmpty) ...[
        const SizedBox(height: 22),
        item(BossCard(boss: WeeklyBoss.of(game, now))),
        const SizedBox(height: 14),
        item(
          Row(
            children: [
              Expanded(child: Text(l.dailyMissions, style: text.titleLarge)),
              TextButton(
                onPressed: () => context.go('/missions'),
                child: Text(
                  l.viewAll,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (pending.isEmpty)
          item(
            GlowCard(
              glow: true,
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  children: [
                    const Text('🏆', style: TextStyle(fontSize: 44)),
                    Text(l.allDoneTitle, style: text.titleLarge),
                    const SizedBox(height: 6),
                    Text(l.allDoneBody, textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
          )
        else
          for (final m in pending.take(3))
            item(
              MissionTile(mission: m, now: now),
              key: ValueKey(m.id),
            ),
        const SizedBox(height: 14),
        create(l.newMission),
        const SizedBox(height: 10),
        suggest(),
        if (done.isNotEmpty) ...[
          const SizedBox(height: 26),
          Text(l.doneToday, style: text.titleLarge),
          const SizedBox(height: 14),
          for (final m in done)
            item(
              MissionTile(mission: m, now: now),
              key: ValueKey(m.id),
            ),
        ],
      ],
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 130),
      children: children,
    );
  }
}
