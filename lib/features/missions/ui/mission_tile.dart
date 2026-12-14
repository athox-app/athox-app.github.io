import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/labels.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../progress/ui/game_controller.dart';
import '../domain/mission.dart';

class MissionTile extends ConsumerStatefulWidget {
  const MissionTile({super.key, required this.mission, required this.now});
  final Mission mission;
  final DateTime now;
  @override
  ConsumerState<MissionTile> createState() => _MissionTileState();
}

class _MissionTileState extends ConsumerState<MissionTile> {
  bool _busy = false;
  Future<void> _complete() async {
    if (_busy) return;
    final l = AppLocalizations.of(context);
    final before = ref.read(gameProvider);
    setState(() => _busy = true);
    try {
      // Capture the real time at the action, not the last rendered clock tick.
      final now = DateTime.now();
      await ref.read(gameProvider.notifier).complete(widget.mission.id, now);
      if (!mounted) return;
      final after = ref.read(gameProvider);
      if (after.completions.length == before.completions.length) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l.clockError)));
        return;
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l.saveError)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _archive() async {
    final l = AppLocalizations.of(context);
    final yes = await showAdaptiveDialog<bool>(
      context: context,
      builder: (context) => AlertDialog.adaptive(
        title: Text(l.archiveTitle),
        content: Text(l.archiveBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.archive),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(gameProvider.notifier).archive(widget.mission.id);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l.saveError)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final game = ref.watch(gameProvider);
    final m = widget.mission;
    final done = game.isDone(m, widget.now);
    final streak = game.missionStreak(m, widget.now).current;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 4, right: 16),
                child: Icon(
                  statIcon(m.stat),
                  size: 24,
                  color: done ? athoxMuted : Colors.white,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      m.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: done ? athoxMuted : Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${l.stat(m.stat)} · ${l.cadence(m.cadence)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (streak > 1 && m.cadence != Cadence.once)
                      Text(
                        l.streakPeriods(streak),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: l.archive,
                enabled: !_busy,
                icon: const Icon(CupertinoIcons.ellipsis, size: 20),
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'archive', child: Text(l.archive)),
                ],
                onSelected: (_) => _archive(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 12,
              children: [
                Text(
                  '+${l.xpAmount(m.difficulty.xp)}',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                if (done)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Icon(
                          CupertinoIcons.checkmark_alt_circle_fill,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(l.completed),
                      ],
                    ),
                  )
                else
                  FilledButton.tonal(
                    onPressed: _busy ? null : _complete,
                    style: FilledButton.styleFrom(
                      backgroundColor: athoxPurple,
                      foregroundColor: Colors.white,
                    ),
                    child: _busy
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l.complete),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
