import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/luxe.dart';
import '../../core/page.dart';
import '../../core/theme.dart';
import '../../core/toast.dart';
import '../missions/domain/mission.dart';
import '../progress/ui/game_controller.dart';

const _hints = [
  'Algo que ha salido bien',
  'Alguien a quien agradecer',
  'Algo que me enorgullece',
];

/// Tres cosas buenas del día. Solo en este móvil.
class JournalPage extends ConsumerStatefulWidget {
  const JournalPage({super.key});
  @override
  ConsumerState<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends ConsumerState<JournalPage> {
  late final _fields = [
    for (var i = 0; i < 3; i++)
      TextEditingController(
        text: ref.read(gameProvider).careOf(DateTime.now(), 'good$i'),
      ),
  ];

  @override
  void dispose() {
    for (final f in _fields) {
      f.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final overlay = Overlay.of(context, rootOverlay: true);
    FocusScope.of(context).unfocus();
    HapticFeedback.mediumImpact();
    final now = DateTime.now();
    await ref.read(gameProvider.notifier).apply((g) {
      var next = g;
      for (var i = 0; i < 3; i++) {
        next = next.setCare('good$i', _fields[i].text.trim(), now);
      }
      return _fields.every((f) => f.text.trim().isNotEmpty)
          ? next.reward('journal', 15, LifeStat.mind, now)
          : next;
    });
    showToast(overlay, 'Guardado', body: 'Buenas noches.', tone: Tone.badge);
  }

  @override
  Widget build(BuildContext context) {
    final care = ref.watch(gameProvider).care;
    String entry(String day) => [
      for (var i = 0; i < 3; i++)
        if ((care[day]!['good$i'] ?? '').isNotEmpty)
          '◆ ${care[day]!['good$i']}',
    ].join('\n');
    final past = care.keys.where((d) => entry(d).isNotEmpty).toList()
      ..sort((a, b) => b.compareTo(a));
    return AthoxPage(
      eyebrow: 'Solo para ti',
      title: 'Tres cosas buenas',
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextField(
              controller: _fields[i],
              maxLength: 140,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(counterText: '', hintText: _hints[i]),
            ),
          ),
        FilledButton(onPressed: _save, child: const Text('Guardar')),
        if (past.isNotEmpty) ...[
          const SizedBox(height: 28),
          const Eyebrow('Para un mal día', color: champagne),
          for (final day in past.take(10))
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(
                '$day\n${entry(day)}',
                style: const TextStyle(color: athoxMuted, height: 1.5),
              ),
            ),
        ],
      ],
    );
  }
}
