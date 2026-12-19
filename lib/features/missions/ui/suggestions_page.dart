import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/labels.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../progress/ui/game_controller.dart';
import '../domain/mission.dart';

const _ideas = <(String, LifeStat, Cadence, Difficulty)>[
  ('Caminar 20 minutos', LifeStat.health, Cadence.daily, Difficulty.light),
  ('Entrenar', LifeStat.health, Cadence.weekly, Difficulty.ambitious),
  ('Beber 2 litros de agua', LifeStat.health, Cadence.daily, Difficulty.light),
  ('Leer 10 páginas', LifeStat.mind, Cadence.daily, Difficulty.light),
  ('Estudiar 1 hora', LifeStat.mind, Cadence.daily, Difficulty.medium),
  ('Meditar 5 minutos', LifeStat.mind, Cadence.daily, Difficulty.light),
  ('Escribir a un amigo', LifeStat.social, Cadence.daily, Difficulty.light),
  ('Quedar con alguien', LifeStat.social, Cadence.weekly, Difficulty.medium),
  ('Anotar mis gastos', LifeStat.money, Cadence.daily, Difficulty.light),
  ('Apartar un ahorro', LifeStat.money, Cadence.weekly, Difficulty.medium),
  ('Crear 15 minutos', LifeStat.creativity, Cadence.daily, Difficulty.medium),
  (
    'Aprender algo nuevo',
    LifeStat.creativity,
    Cadence.weekly,
    Difficulty.medium,
  ),
];

class SuggestionsPage extends ConsumerStatefulWidget {
  const SuggestionsPage({super.key});
  @override
  ConsumerState<SuggestionsPage> createState() => _SuggestionsPageState();
}

class _SuggestionsPageState extends ConsumerState<SuggestionsPage> {
  final Set<LifeStat> _areas = {};
  final Set<String> _skipped = {};
  bool _saving = false;

  Future<void> _save(
    List<(String, LifeStat, Cadence, Difficulty)> picks,
  ) async {
    setState(() => _saving = true);
    final stamp = DateTime.now().microsecondsSinceEpoch;
    try {
      await ref.read(gameProvider.notifier).addAll([
        for (final (i, idea) in picks.indexed)
          Mission(
            id: '$stamp-$i',
            title: idea.$1,
            stat: idea.$2,
            cadence: idea.$3,
            difficulty: idea.$4,
          ),
      ]);
      if (mounted) context.pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).saveError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final shown = _ideas.where((i) => _areas.contains(i.$2)).toList();
    final picks = shown.where((i) => !_skipped.contains(i.$1)).toList();
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                children: [
                  Text(l.suggestTitle, style: text.headlineLarge),
                  const SizedBox(height: 8),
                  Text(
                    l.suggestBody,
                    style: const TextStyle(color: athoxMuted),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final s in LifeStat.values)
                        FilterChip(
                          label: Text(l.stat(s)),
                          selected: _areas.contains(s),
                          onSelected: (on) => setState(
                            () => on ? _areas.add(s) : _areas.remove(s),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  for (final idea in shown)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: !_skipped.contains(idea.$1),
                      title: Text(idea.$1),
                      subtitle: Text(
                        '${l.cadence(idea.$3)} · ${l.xpAmount(idea.$4.xp)}',
                        style: text.bodySmall,
                      ),
                      onChanged: (on) => setState(
                        () => on!
                            ? _skipped.remove(idea.$1)
                            : _skipped.add(idea.$1),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: picks.isEmpty || _saving
                      ? null
                      : () => _save(picks),
                  child: Text(l.suggestAdd(picks.length)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
