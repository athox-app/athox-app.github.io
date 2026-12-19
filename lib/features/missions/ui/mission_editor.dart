import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/fx.dart';
import '../../../core/labels.dart';
import '../../../core/luxe.dart';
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

  Widget _area(LifeStat s) {
    final l = AppLocalizations.of(context);
    final on = _stat == s;
    final color = statColor(s);
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        onTap: _saving
            ? null
            : () {
                HapticFeedback.selectionClick();
                setState(() => _stat = s);
              },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: on ? color : Colors.transparent,
                border: Border.all(color: color.withValues(alpha: .7)),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: on ? .7 : 0),
                    blurRadius: 22,
                  ),
                ],
              ),
              child: Icon(statIcon(s), color: on ? Colors.white : color),
            ),
            const SizedBox(height: 6),
            Text(l.stat(s), style: const TextStyle(fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _effort(Difficulty d, int gems) {
    final l = AppLocalizations.of(context);
    final on = _difficulty == d;
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        onTap: _saving
            ? null
            : () {
                HapticFeedback.selectionClick();
                setState(() => _difficulty = d);
              },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: on ? const Color(0xE6231447) : const Color(0x990C0C10),
            border: Border.all(color: on ? champagne : hairline),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 52,
                child: Text(
                  '◆' * gems,
                  style: TextStyle(color: on ? champagne : athoxMuted),
                ),
              ),
              Expanded(child: Text(l.effort(d))),
              Text('+${l.xpAmount(d.xp)}'),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return AmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(backgroundColor: Colors.transparent),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Form(
                key: _form,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                  children: [
                    Eyebrow(l.newMission, color: champagne),
                    const SizedBox(height: 8),
                    Text(
                      l.editorSubtitle,
                      style: text.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w200,
                      ),
                    ),
                    const SizedBox(height: 28),
                    TextFormField(
                      controller: _title,
                      maxLength: 80,
                      textCapitalization: TextCapitalization.sentences,
                      enabled: !_saving,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w300,
                      ),
                      decoration: InputDecoration(
                        labelText: l.missionName,
                        hintText: l.missionHint,
                        filled: false,
                        border: const UnderlineInputBorder(),
                        enabledBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: hairline),
                        ),
                      ),
                      maxLines: 2,
                      minLines: 1,
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? l.nameRequired : null,
                    ),
                    const SizedBox(height: 24),
                    Eyebrow(l.statLabel),
                    const SizedBox(height: 16),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 6,
                      runSpacing: 14,
                      children: [for (final s in LifeStat.values) _area(s)],
                    ),
                    const SizedBox(height: 30),
                    Eyebrow(l.frequency),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final c in Cadence.values)
                          ChoiceChip(
                            shape: const StadiumBorder(),
                            showCheckmark: false,
                            label: Text(l.cadence(c)),
                            selected: _cadence == c,
                            onSelected: _saving
                                ? null
                                : (_) => setState(() => _cadence = c),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(l.cadenceHelp(_cadence), style: text.bodySmall),
                    const SizedBox(height: 30),
                    Eyebrow(l.difficulty),
                    const SizedBox(height: 14),
                    for (final (i, d) in Difficulty.values.indexed)
                      _effort(d, i + 1),
                    const SizedBox(height: 24),
                    Pressable(
                      child: FilledButton(
                        onPressed: _saving ? null : _save,
                        child: _saving
                            ? const SizedBox.square(
                                dimension: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(l.save),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
