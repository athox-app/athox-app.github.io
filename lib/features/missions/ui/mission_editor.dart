import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/labels.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../progress/ui/game_controller.dart';
import '../domain/mission.dart';

class MissionEditor extends ConsumerStatefulWidget {
  const MissionEditor({super.key});
  @override
  ConsumerState<MissionEditor> createState() => _MissionEditorState();
}

class _MissionEditorState extends ConsumerState<MissionEditor> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  LifeStat _stat = LifeStat.health;
  Cadence _cadence = Cadence.daily;
  Difficulty _difficulty = Difficulty.light;
  bool _saving = false;
  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      await ref
          .read(gameProvider.notifier)
          .add(
            Mission(
              id: DateTime.now().microsecondsSinceEpoch.toString(),
              title: _title.text.trim(),
              stat: _stat,
              cadence: _cadence,
              difficulty: _difficulty,
            ),
          );
      HapticFeedback.lightImpact();
      if (mounted) context.pop();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).saveError)),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.newMission)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Text(
                    l.editorSubtitle,
                    style: const TextStyle(color: athoxMuted),
                  ),
                  const SizedBox(height: 28),
                  TextFormField(
                    controller: _title,
                    maxLength: 80,
                    textCapitalization: TextCapitalization.sentences,
                    enabled: !_saving,
                    decoration: InputDecoration(
                      labelText: l.missionName,
                      hintText: l.missionHint,
                      alignLabelWithHint: true,
                    ),
                    maxLines: 2,
                    minLines: 1,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? l.nameRequired : null,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l.statLabel,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: LifeStat.values
                        .map(
                          (s) => ChoiceChip(
                            avatar: Icon(statIcon(s), size: 18),
                            label: Text(l.stat(s)),
                            selected: _stat == s,
                            onSelected: _saving
                                ? null
                                : (_) => setState(() => _stat = s),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    l.frequency,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: Cadence.values
                        .map(
                          (c) => ChoiceChip(
                            label: Text(l.cadence(c)),
                            selected: _cadence == c,
                            onSelected: _saving
                                ? null
                                : (_) => setState(() => _cadence = c),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l.cadenceHelp(_cadence),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 28),
                  Text(
                    l.difficulty,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  ...Difficulty.values.map(
                    (d) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Semantics(
                        selected: _difficulty == d,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: _difficulty == d
                                ? athoxPurple
                                : athoxSurface,
                            side: BorderSide(
                              color: _difficulty == d
                                  ? athoxPurple
                                  : const Color(0xFF414145),
                            ),
                            padding: const EdgeInsets.all(16),
                          ),
                          onPressed: _saving
                              ? null
                              : () => setState(() => _difficulty = d),
                          child: Row(
                            children: [
                              Expanded(child: Text(l.effort(d))),
                              Text('+${l.xpAmount(d.xp)}'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox.square(
                            dimension: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l.save),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: _saving ? null : () => context.pop(),
                    child: Text(
                      l.cancel,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
