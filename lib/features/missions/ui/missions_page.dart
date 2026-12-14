import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/labels.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../progress/ui/game_controller.dart';
import '../domain/mission.dart';
import 'mission_tile.dart';

class MissionsPage extends ConsumerStatefulWidget {
  const MissionsPage({super.key});
  @override
  ConsumerState<MissionsPage> createState() => _MissionsPageState();
}

class _MissionsPageState extends ConsumerState<MissionsPage> {
  Cadence? _filter;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final now = ref.watch(clockProvider).asData?.value ?? DateTime.now();
    final game = ref.watch(gameProvider);
    final active = game.missions.where((m) => !m.archived).toList();
    final visible =
        active.where((m) => _filter == null || m.cadence == _filter).toList()
          ..sort(
            (a, b) => (game.isDone(a, now) ? 1 : 0).compareTo(
              game.isDone(b, now) ? 1 : 0,
            ),
          );
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      children: [
        Text(l.missions, style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 8),
        Text(l.missionListSubtitle, style: const TextStyle(color: athoxMuted)),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () => context.push('/new'),
          icon: const Icon(CupertinoIcons.plus),
          label: Text(l.newMission),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: Text(l.all),
              selected: _filter == null,
              onSelected: (_) => setState(() => _filter = null),
            ),
            ...Cadence.values.map(
              (c) => ChoiceChip(
                label: Text(l.cadence(c)),
                selected: _filter == c,
                onSelected: (_) => setState(() => _filter = c),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (visible.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Text(
              active.isEmpty ? l.emptyBody : l.noFilterResults,
              style: const TextStyle(color: athoxMuted),
            ),
          ),
        ...visible.map(
          (m) => Column(
            children: [
              MissionTile(key: ValueKey(m.id), mission: m, now: now),
              const Divider(height: 1),
            ],
          ),
        ),
      ],
    );
  }
}
