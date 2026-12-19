import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/fx.dart';
import '../../core/luxe.dart';
import '../../core/page.dart';
import '../../core/theme.dart';
import '../missions/domain/mission.dart';
import '../progress/ui/game_controller.dart';

const _techniques = [
  (
    'Cierra y recuerda',
    'Lee una parte, tapa el libro y di lo que recuerdas. Cuesta más y se queda.',
  ),
  (
    'Repasa espaciado',
    'Vuelve al tema al día siguiente, a los 3 días y a la semana.',
  ),
  ('Bloques cortos', '25 minutos con el móvil fuera y 5 de descanso.'),
  (
    'Explícalo',
    'Cuéntaselo a alguien como si no supiera nada. Donde te atasques, repasa.',
  ),
  ('Duerme', 'La noche antes de un examen, dormir rinde más que trasnochar.'),
];

/// Qué toca estudiar según lo que falta para cada examen.
String studyPlan(int days) => days <= 0
    ? 'Es hoy. Repasa por encima y confía.'
    : days <= 2
    ? 'Recta final: preguntas y exámenes de otros años.'
    : days <= 7
    ? 'Dos bloques de 25 minutos al día.'
    : 'Un bloque de 25 minutos al día y vas sobrado.';

class StudyPage extends ConsumerStatefulWidget {
  const StudyPage({super.key});
  @override
  ConsumerState<StudyPage> createState() => _StudyPageState();
}

class _StudyPageState extends ConsumerState<StudyPage> {
  final _subject = TextEditingController();

  @override
  void dispose() {
    _subject.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final subject = _subject.text.trim();
    if (subject.isEmpty) return;
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 7)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      helpText: '¿Cuándo es el examen?',
    );
    if (date == null || !mounted) return;
    HapticFeedback.mediumImpact();
    _subject.clear();
    FocusScope.of(context).unfocus();
    await ref
        .read(gameProvider.notifier)
        .apply((g) => g.addExam(subject, date));
  }

  @override
  Widget build(BuildContext context) {
    final today = civilDay(DateTime.now());
    final exams = [
      for (final e in ref.watch(gameProvider).exams.entries)
        (
          e.key,
          DateTime.parse('${e.value}T00:00:00Z').difference(today).inDays,
        ),
    ].where((e) => e.$2 >= 0).toList()..sort((a, b) => a.$2.compareTo(b.$2));
    return AthoxPage(
      eyebrow: 'Menos agobio, más plan',
      title: 'Estudiar',
      children: [
        for (final (i, (subject, days)) in exams.indexed)
          Appear(
            order: i,
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: LinearGradient(
                  colors: [
                    (days <= 2 ? const Color(0xFFC02247) : athoxPurple)
                        .withValues(alpha: .4),
                    const Color(0xFF0C0B12),
                  ],
                ),
              ),
              child: Row(
                children: [
                  Column(
                    children: [
                      Text(
                        '$days',
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w100,
                        ),
                      ),
                      Text(
                        days == 1 ? 'día' : 'días',
                        style: const TextStyle(color: athoxMuted),
                      ),
                    ],
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(subject, style: const TextStyle(fontSize: 19)),
                        Text(
                          studyPlan(days),
                          style: const TextStyle(color: athoxMuted),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Quitar',
                    onPressed: () => ref
                        .read(gameProvider.notifier)
                        .apply((g) => g.removeExam(subject)),
                    icon: const Icon(CupertinoIcons.xmark, size: 16),
                  ),
                ],
              ),
            ),
          ),
        TextField(
          controller: _subject,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            counterText: '',
            hintText: 'Asignatura del examen',
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _add,
          icon: const Icon(CupertinoIcons.calendar_badge_plus),
          label: const Text('Añadir examen'),
        ),
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: () => context.push('/focus'),
          icon: const Icon(CupertinoIcons.timer),
          label: const Text('Ponerme a estudiar'),
        ),
        const SizedBox(height: 26),
        const Eyebrow('Cómo estudiar mejor', color: champagne),
        for (final (title, body) in _techniques)
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            shape: const Border(),
            title: Text(title),
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(body, style: const TextStyle(color: athoxMuted)),
              ),
            ],
          ),
      ],
    );
  }
}
