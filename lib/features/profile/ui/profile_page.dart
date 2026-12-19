import '../../../core/luxe.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/character.dart';
import '../../../core/fx.dart';
import '../../../core/labels.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../missions/domain/mission.dart';
import '../../progress/domain/extras.dart';
import '../../progress/domain/game.dart';
import '../../progress/ui/game_controller.dart';
import '../../progress/ui/progress_card.dart';
import 'class_card.dart';
import 'streak_calendar.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final game = ref.watch(gameProvider);
    final now = ref.watch(clockProvider).asData?.value ?? DateTime.now();
    final badges = game.badges;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 130),
      children: [
        Text(l.yourProgress, style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 8),
        Text(l.profileSubtitle, style: const TextStyle(color: athoxMuted)),
        const SizedBox(height: 28),
        Appear(
          child: CharacterCard(
            xp: game.xp,
            idle: idleDays(game, now),
            look: game.style,
            footer: Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: () => context.push('/wardrobe'),
                  icon: const Icon(CupertinoIcons.wand_stars),
                  label: const Text('Armario'),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.push('/week'),
                  icon: const Icon(CupertinoIcons.share),
                  label: const Text('Mi semana'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Eyebrow('Estilo de la app'),
        const SizedBox(height: 10),
        Segmented<bool>(
          options: const [(false, 'Clásico'), (true, 'Cristal')],
          value: game.glass,
          onChanged: (on) => ref.read(gameProvider.notifier).setGlass(on),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: () => context.push('/account'),
          icon: const Icon(CupertinoIcons.person_crop_circle),
          label: const Text('Mi cuenta'),
        ),
        const SizedBox(height: 20),
        Appear(child: ProgressCard(game: game)),
        const SizedBox(height: 16),
        Appear(order: 2, child: ClassCard(game: game)),
        const SizedBox(height: 28),
        StreakCalendar(game: game, now: now),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () => context.push('/quiz'),
          icon: const Icon(CupertinoIcons.wand_stars),
          label: const Text('Repetir mi test'),
        ),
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
                    Icon(statIcon(s), size: 20, color: statColor(s)),
                    const SizedBox(width: 12),
                    Expanded(child: Text(l.stat(s))),
                    Text(l.rank(xp ~/ 100 + 1)),
                  ],
                ),
                const SizedBox(height: 10),
                Semantics(
                  label: '${l.stat(s)}: ${l.xpAmount(xp)}',
                  child: GlowBar(
                    value: (xp % 100) / 100,
                    height: 9,
                    colors: [
                      statColor(s),
                      Color.lerp(statColor(s), Colors.white, .45)!,
                    ],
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
        LayoutBuilder(
          builder: (context, c) {
            final columns = MediaQuery.textScalerOf(context).scale(1) > 1.2
                ? 1
                : 2;
            final width = (c.maxWidth - (columns - 1) * 12) / columns;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final (i, b) in BadgeId.values.indexed)
                  SizedBox(
                    width: width,
                    child: Appear(
                      order: i,
                      child: _Badge(badge: b, unlocked: badges.contains(b)),
                    ),
                  ),
              ],
            );
          },
        ),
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

class _Badge extends StatelessWidget {
  const _Badge({required this.badge, required this.unlocked});
  final BadgeId badge;
  final bool unlocked;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Pressable(
      child: GlowCard(
        glow: unlocked,
        accent: unlocked ? athoxPurple : const Color(0xFF55555E),
        padding: const EdgeInsets.all(14),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 150),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: unlocked ? athoxPurple : const Color(0xFF1D1D22),
                ),
                child: Icon(
                  unlocked ? badgeIcon(badge) : CupertinoIcons.lock_fill,
                  size: 22,
                  color: unlocked ? Colors.white : athoxMuted,
                ),
              ),
              const SizedBox(height: 10),
              Text(l.badgeTitle(badge), style: text.titleMedium),
              const SizedBox(height: 4),
              Text(l.badgeBody(badge), style: text.bodySmall),
              const SizedBox(height: 6),
              Text(
                unlocked ? l.unlocked : l.locked,
                style: text.bodySmall?.copyWith(
                  color: unlocked ? const Color(0xFFB79BFF) : athoxMuted,
                ),
              ),
            ],
          ),
        ),
      ),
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
