import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/fx.dart';
import '../../../core/labels.dart';
import '../../../core/luxe.dart';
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

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l.saveError)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _complete() => _run(() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final overlay = Overlay.of(context, rootOverlay: true).context;
    final box = context.findRenderObject()! as RenderBox;
    final at = box.localToGlobal(box.size.center(Offset.zero));
    // La tarjeta puede cambiar de lista al completarse: referencias previas.
    final container = ProviderScope.containerOf(context);
    final before = container.read(gameProvider).completions.length;
    // Capture the real time at the action, not the last rendered clock tick.
    await container
        .read(gameProvider.notifier)
        .complete(widget.mission.id, DateTime.now());
    if (container.read(gameProvider).completions.length == before) {
      messenger.showSnackBar(SnackBar(content: Text(l.clockError)));
    } else if (overlay.mounted) {
      showBurst(overlay, at, '+${widget.mission.difficulty.xp} XP');
    }
  });

  Future<void> _undo() => _run(() async {
    HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    await ref
        .read(gameProvider.notifier)
        .undo(widget.mission.id, DateTime.now());
  });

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
    await _run(
      () => ref.read(gameProvider.notifier).archive(widget.mission.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final game = ref.watch(gameProvider);
    final m = widget.mission;
    final done = game.isDone(m, widget.now);
    final streak = game.missionStreak(m, widget.now).current;
    final color = statColor(m.stat);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(38),
        gradient: LinearGradient(
          colors: [
            (done ? athoxPurple : color).withValues(alpha: done ? .14 : .24),
            const Color(0xE60C0C11),
          ],
          stops: const [0, .75],
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 450),
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: const Alignment(-.4, -.5),
                      colors: done
                          ? [const Color(0xFF8F5BFF), athoxPurple]
                          : [Color.lerp(color, Colors.white, .45)!, color],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (done ? athoxPurple : color).withValues(
                          alpha: done ? .25 : .55,
                        ),
                        blurRadius: 18,
                      ),
                    ],
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 600),
                    switchInCurve: Curves.elasticOut,
                    transitionBuilder: (child, a) =>
                        ScaleTransition(scale: a, child: child),
                    child: Icon(
                      done ? CupertinoIcons.checkmark_alt : statIcon(m.stat),
                      key: ValueKey(done),
                      color: Colors.white,
                      size: done ? 30 : 24,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        m.title,
                        style: text.titleMedium?.copyWith(
                          color: done ? athoxMuted : Colors.white,
                          decoration: done ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${l.stat(m.stat)} · ${l.cadence(m.cadence)}',
                        style: text.bodySmall,
                      ),
                      if (streak > 1 && m.cadence != Cadence.once)
                        Text(
                          '🔥 ${l.streakPeriods(streak)}',
                          style: text.bodySmall,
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
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 10,
              children: [
                Eyebrow('+${l.xpAmount(m.difficulty.xp)}', color: champagne),
                if (done)
                  Wrap(
                    spacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(l.completed),
                      if (game.canUndo(m, widget.now))
                        TextButton.icon(
                          onPressed: _busy ? null : _undo,
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFFB79BFF),
                          ),
                          icon: const Icon(
                            CupertinoIcons.arrow_uturn_left,
                            size: 16,
                          ),
                          label: Text(l.undo),
                        ),
                    ],
                  )
                else
                  HoldButton(
                    label: l.complete,
                    onDone: _busy ? null : _complete,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
