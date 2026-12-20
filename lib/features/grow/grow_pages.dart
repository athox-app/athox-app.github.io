import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/fx.dart';
import '../../core/luxe.dart';
import '../../core/page.dart';
import '../../core/theme.dart';
import '../../core/toast.dart';
import '../food/kitchen.dart';
import '../missions/domain/mission.dart';
import '../progress/ui/game_controller.dart';
import 'day.dart';
import 'lessons.dart';

/// Suma XP (una vez al día) y lo cuenta.
Future<void> earn(
  BuildContext context,
  WidgetRef ref,
  String id,
  int xp,
  LifeStat stat,
) async {
  final overlay = Overlay.of(context, rootOverlay: true);
  final now = DateTime.now();
  final first = !ref.read(gameProvider).rewarded(id, now);
  HapticFeedback.mediumImpact();
  await ref
      .read(gameProvider.notifier)
      .apply((g) => g.reward(id, xp, stat, now));
  showToast(
    overlay,
    'Bien hecho',
    body: first ? '+$xp XP' : 'Hoy ya habías sumado.',
    tone: Tone.badge,
  );
}

class DayPage extends ConsumerWidget {
  const DayPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final now = DateTime.now();
    final plan = dayPlan(game, now);
    final done = plan.where((t) => t.done).length;
    return AthoxPage(
      eyebrow: '$done de ${plan.length} hechas',
      title: 'Tu día',
      children: [
        GlowBar(value: done / plan.length, height: 8),
        const SizedBox(height: 20),
        for (final (i, task) in plan.indexed)
          Appear(
            order: i,
            child: Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Eyebrow(task.kind, color: champagne),
                    const SizedBox(height: 8),
                    Text(task.title, style: const TextStyle(fontSize: 19)),
                    if (task.why.isNotEmpty)
                      Text(
                        task.why,
                        style: const TextStyle(color: athoxMuted, fontSize: 13),
                      ),
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: task.done
                          ? null
                          : task.route == '/day'
                          ? () =>
                                earn(context, ref, 'kind', 15, LifeStat.social)
                          : () => context.push(task.route),
                      child: Text(
                        task.done
                            ? 'Hecho ◆'
                            : task.route == '/day'
                            ? 'Lo he hecho'
                            : 'Vamos',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 4),
        const Text(
          'Sale de tu test y cambia según cómo duermas y cómo te sientas.',
          textAlign: TextAlign.center,
          style: TextStyle(color: athoxMuted, fontSize: 13),
        ),
      ],
    );
  }
}

/// Cada tipo de meta trae sus pasos.
const goalSteps = {
  'Estudiar o aprobar': [
    'Apunta qué temas entran y la fecha',
    'Haz un resumen del primer tema',
    'Practica con preguntas sin mirar',
    'Haz un simulacro y repasa fallos',
  ],
  'Ponerme en forma': [
    'Dos entrenos cortos',
    'Tres entrenos cortos',
    'Tres entrenos y un paseo largo',
    'Mide cuánto has mejorado',
  ],
  'Ahorrar': [
    'Apunta todo lo que gastas',
    'Quita un gasto que no necesitas',
    'Aparta el dinero nada más tenerlo',
    'Cuenta lo ahorrado y fija el siguiente',
  ],
  'Aprender algo': [
    'Elige de dónde vas a aprender',
    'Practica tres ratos de 20 minutos',
    'Haz algo pequeño que funcione',
    'Enséñaselo a alguien',
  ],
  'Mejorar con los demás': [
    'Escribe a alguien que tienes olvidado',
    'Haz un plan sin móviles',
    'Ten esa conversación pendiente',
    'Ayuda a alguien con algo',
  ],
};

/// Metas guardadas como lista de {título, tipo, pasos hechos}.
List<Map<String, dynamic>> readGoals(String raw) =>
    raw.isEmpty ? [] : (jsonDecode(raw) as List).cast<Map<String, dynamic>>();

class GoalsPage extends ConsumerStatefulWidget {
  const GoalsPage({super.key});
  @override
  ConsumerState<GoalsPage> createState() => _GoalsPageState();
}

class _GoalsPageState extends ConsumerState<GoalsPage> {
  final _title = TextEditingController();
  String _type = goalSteps.keys.first;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save(void Function(List<Map<String, dynamic>>) change) {
    return ref.read(gameProvider.notifier).apply((g) {
      final goals = readGoals(g.note('goals'));
      change(goals);
      return g.setNote('goals', jsonEncode(goals));
    });
  }

  @override
  Widget build(BuildContext context) {
    final goals = readGoals(ref.watch(gameProvider).note('goals'));
    return AthoxPage(
      eyebrow: 'Grande en pasos pequeños',
      title: 'Mis metas',
      children: [
        for (final (i, goal) in goals.indexed)
          Card(
            margin: const EdgeInsets.only(bottom: 14),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          goal['title'] as String,
                          style: const TextStyle(fontSize: 20),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Quitar',
                        onPressed: () => _save((list) => list.removeAt(i)),
                        icon: const Icon(CupertinoIcons.xmark, size: 16),
                      ),
                    ],
                  ),
                  GlowBar(value: (goal['done'] as int) / 4, height: 6),
                  for (final (week, step)
                      in (goalSteps[goal['type']] ?? const <String>[]).indexed)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: week < (goal['done'] as int),
                      // Los pasos van en orden.
                      onChanged: week != goal['done']
                          ? null
                          : (_) async {
                              await _save((list) => list[i]['done'] = week + 1);
                              if (context.mounted) {
                                await earn(
                                  context,
                                  ref,
                                  'goal',
                                  20,
                                  LifeStat.mind,
                                );
                              }
                            },
                      title: Text('Semana ${week + 1}: $step'),
                    ),
                ],
              ),
            ),
          ),
        const Eyebrow('Nueva meta', color: champagne),
        const SizedBox(height: 10),
        TextField(
          controller: _title,
          maxLength: 60,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            counterText: '',
            hintText: 'Ej.: aprobar mates',
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final type in goalSteps.keys)
              ChoiceChip(
                label: Text(type),
                selected: _type == type,
                onSelected: (_) => setState(() => _type = type),
              ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () async {
            final title = _title.text.trim();
            if (title.isEmpty) return;
            _title.clear();
            FocusScope.of(context).unfocus();
            await _save(
              (list) => list.add({'title': title, 'type': _type, 'done': 0}),
            );
          },
          child: const Text('Crear meta'),
        ),
      ],
    );
  }
}

class LearnPage extends ConsumerWidget {
  const LearnPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final learned = noteSet(ref.watch(gameProvider), 'learned');
    return AthoxPage(
      eyebrow: '${learned.length} de ${lessons.length}',
      title: 'Aprende en 3 minutos',
      children: [
        for (final (i, l) in lessons.indexed)
          Appear(
            order: i,
            child: Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text(l.title),
                trailing: Icon(
                  learned.contains(l.id)
                      ? CupertinoIcons.checkmark_seal_fill
                      : CupertinoIcons.chevron_right,
                  color: champagne,
                ),
                onTap: () => openPage(context, LessonPage(l)),
              ),
            ),
          ),
      ],
    );
  }
}

class LessonPage extends ConsumerStatefulWidget {
  const LessonPage(this.lesson, {super.key});
  final Lesson lesson;
  @override
  ConsumerState<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends ConsumerState<LessonPage> {
  int? _picked;

  Future<void> _pick(int i) async {
    HapticFeedback.selectionClick();
    setState(() => _picked = i);
    final l = widget.lesson;
    if (i != l.right) return;
    await ref.read(gameProvider.notifier).apply((g) {
      final set = noteSet(g, 'learned')..add(l.id);
      return g.setNote('learned', set.join(','));
    });
    if (mounted) await earn(context, ref, 'lesson', 10, LifeStat.mind);
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lesson;
    return AthoxPage(
      eyebrow: 'Lección',
      title: l.title,
      children: [
        Text(l.body, style: const TextStyle(fontSize: 17, height: 1.6)),
        const SizedBox(height: 26),
        const Eyebrow('Comprueba', color: champagne),
        const SizedBox(height: 8),
        Text(l.question, style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 12),
        for (final (i, option) in l.options.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OutlinedButton(
              style: _picked == i
                  ? OutlinedButton.styleFrom(
                      backgroundColor: i == l.right
                          ? const Color(0xFF14503A)
                          : const Color(0xFF5A1426),
                    )
                  : null,
              onPressed: () => _pick(i),
              child: Text(option, textAlign: TextAlign.center),
            ),
          ),
        if (_picked != null && _picked != l.right)
          const Text(
            'Casi. Vuelve a leer y prueba otra.',
            textAlign: TextAlign.center,
          ),
      ],
    );
  }
}

const _reviewQuestions = [
  '¿Qué te ha salido bien esta semana?',
  '¿Qué te ha costado?',
  '¿Qué vas a cambiar la semana que viene?',
];

class ReviewPage extends ConsumerStatefulWidget {
  const ReviewPage({super.key});
  @override
  ConsumerState<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends ConsumerState<ReviewPage> {
  final _week = dayKey(weekStart(DateTime.now()));
  late final _fields = [
    for (var i = 0; i < 3; i++)
      TextEditingController(
        text: ref.read(gameProvider).note('review$i:$_week'),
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
    FocusScope.of(context).unfocus();
    await ref.read(gameProvider.notifier).apply((g) {
      var next = g;
      for (var i = 0; i < 3; i++) {
        next = next.setNote('review$i:$_week', _fields[i].text.trim());
      }
      return next;
    });
    if (!mounted) return;
    if (_fields.every((f) => f.text.trim().isNotEmpty)) {
      await earn(context, ref, 'review', 25, LifeStat.mind);
    } else {
      showToast(Overlay.of(context, rootOverlay: true), 'Guardado');
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(gameProvider);
    final week = weekStart(DateTime.now());
    final done = game.completions
        .where((c) => weekStart(DateTime.parse('${c.day}T00:00:00Z')) == week)
        .toList();
    final last = game.note(
      'review2:${dayKey(week.subtract(const Duration(days: 7)))}',
    );
    return AthoxPage(
      eyebrow: 'El domingo, o cuando quieras',
      title: 'Revisión semanal',
      children: [
        Text(
          'Esta semana: ${done.length} cosas hechas y ${done.fold(0, (a, c) => a + c.xp)} XP.',
          style: const TextStyle(color: champagne, fontSize: 17),
        ),
        if (last.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            'La semana pasada te propusiste: $last',
            style: const TextStyle(color: athoxMuted),
          ),
        ],
        const SizedBox(height: 18),
        for (var i = 0; i < 3; i++) ...[
          Text(_reviewQuestions[i]),
          const SizedBox(height: 8),
          TextField(
            controller: _fields[i],
            maxLength: 200,
            maxLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(counterText: ''),
          ),
          const SizedBox(height: 14),
        ],
        FilledButton(onPressed: _save, child: const Text('Guardar revisión')),
      ],
    );
  }
}
