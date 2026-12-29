import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/fx.dart';
import '../../core/luxe.dart';
import '../../core/page.dart';
import '../../core/theme.dart';
import '../../core/toast.dart';
import '../missions/domain/mission.dart';
import '../progress/ui/game_controller.dart';
import 'routine.dart';

Future<void> _save(WidgetRef ref, List<Routine> Function(List<Routine>) fn) =>
    ref
        .read(gameProvider.notifier)
        .apply((g) => withRoutines(g, fn(routinesOf(g))));

String _fmt(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

/// Tus rutinas: mañana, tarde y noche, con pasos y hora.
class RoutinesPage extends ConsumerWidget {
  const RoutinesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final now = DateTime.now();
    final mine = routinesOf(game);
    final have = {for (final r in mine) r.id};
    final ideas = [
      for (final r in suggestedRoutines(game.profile))
        if (!have.contains(r.id)) r,
    ];
    final streak = routineStreak(game, now);
    return AthoxPage(
      eyebrow: 'Hazlo sin pensar',
      title: 'Rutinas',
      children: [
        if (mine.isNotEmpty)
          GlowCard(
            glow: streak > 0,
            child: Row(
              children: [
                const Text('🔥', style: TextStyle(fontSize: 30)),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    streak == 0
                        ? 'Haz una rutina hoy y empieza tu racha.'
                        : '$streak ${streak == 1 ? 'día' : 'días'} seguidos con rutina',
                  ),
                ),
              ],
            ),
          ),
        if (mine.isNotEmpty) const SizedBox(height: 18),
        for (final r in mine) ...[
          _RoutineCard(routine: r, done: routineDone(game, r, now)),
          const SizedBox(height: 12),
        ],
        if (mine.isEmpty)
          const Padding(
            padding: EdgeInsets.only(bottom: 14),
            child: Text(
              'Una rutina es una lista corta de pasos que haces siempre igual. '
              'Así no tienes que decidir: solo seguir. Empieza con una de las '
              'tuyas.',
              style: TextStyle(color: athoxMuted, height: 1.5),
            ),
          ),
        if (ideas.isNotEmpty) ...[
          const SizedBox(height: 6),
          const Eyebrow('Pensadas para ti', color: champagne),
          const SizedBox(height: 10),
          for (final r in ideas)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlowCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${r.slot.emoji}  ${r.name}',
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${r.time} · ${r.steps.length} pasos · ${r.minutes} min',
                      style: const TextStyle(color: athoxMuted),
                    ),
                    const SizedBox(height: 8),
                    for (final s in r.steps)
                      Text(
                        '${s.emoji}  ${s.title}',
                        style: const TextStyle(color: athoxMuted),
                      ),
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: () {
                        HapticFeedback.mediumImpact();
                        _save(ref, (l) => [...l, r]);
                      },
                      style: TextButton.styleFrom(foregroundColor: champagne),
                      child: Text('Añadir «${r.name}»'),
                    ),
                  ],
                ),
              ),
            ),
        ],
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const RoutineEditPage()),
          ),
          icon: const Icon(CupertinoIcons.add),
          label: const Text('Crear una rutina mía'),
        ),
      ],
    );
  }
}

class _RoutineCard extends ConsumerWidget {
  const _RoutineCard({required this.routine, required this.done});
  final Routine routine;
  final bool done;

  @override
  Widget build(BuildContext context, WidgetRef ref) => GlowCard(
    glow: !done,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(routine.slot.emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(routine.name, style: const TextStyle(fontSize: 18)),
                  Text(
                    '${routine.time} · ${routine.steps.length} pasos · ${routine.minutes} min',
                    style: const TextStyle(color: athoxMuted),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Editar',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => RoutineEditPage(routine: routine),
                ),
              ),
              icon: const Icon(CupertinoIcons.pencil),
            ),
          ],
        ),
        const SizedBox(height: 12),
        done
            ? const Center(
                child: Text(
                  '✓ Hecha hoy',
                  style: TextStyle(color: champagne, fontSize: 16),
                ),
              )
            : Pressable(
                child: FilledButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RoutineRunPage(routine: routine),
                    ),
                  ),
                  child: const Text('Empezar'),
                ),
              ),
      ],
    ),
  );
}

const _quick = [
  ('💧', 'Un vaso de agua', 0),
  ('🤸', 'Estirar', 180),
  ('🌬️', 'Respirar', 180),
  ('📓', 'Escribir 3 cosas buenas', 0),
  ('📖', 'Leer', 600),
  ('🚶', 'Dar un paseo', 600),
  ('📵', 'Móvil lejos', 0),
  ('🎒', 'Preparar lo de mañana', 0),
];

/// Crear o editar una rutina.
class RoutineEditPage extends ConsumerStatefulWidget {
  const RoutineEditPage({super.key, this.routine});
  final Routine? routine;
  @override
  ConsumerState<RoutineEditPage> createState() => _RoutineEditState();
}

class _RoutineEditState extends ConsumerState<RoutineEditPage> {
  late final _name = TextEditingController(text: widget.routine?.name ?? '');
  final _step = TextEditingController();
  late Slot _slot = widget.routine?.slot ?? Slot.morning;
  late String _time = widget.routine?.time ?? '08:00';
  late bool _remind = widget.routine?.remind ?? true;
  late final List<RStep> _steps = [...?widget.routine?.steps];
  int _seconds = 0;

  @override
  void dispose() {
    _name.dispose();
    _step.dispose();
    super.dispose();
  }

  bool get _ok =>
      _name.text.trim().isNotEmpty &&
      _steps.length >= Routine.minSteps &&
      _steps.length <= Routine.maxSteps;

  void _add(String title, int seconds, [String emoji = '◆']) {
    final t = title.trim();
    if (t.isEmpty || _steps.length >= Routine.maxSteps) return;
    HapticFeedback.selectionClick();
    setState(() {
      _steps.add(RStep(t, emoji: emoji, seconds: seconds));
      _step.clear();
    });
  }

  Future<void> _pickTime() async {
    final p = _time.split(':');
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1])),
    );
    if (t == null) return;
    setState(
      () => _time =
          '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}',
    );
  }

  Future<void> _store() async {
    final old = widget.routine;
    final r = Routine(
      id: old?.id ?? 'r${DateTime.now().millisecondsSinceEpoch}',
      name: _name.text.trim(),
      slot: _slot,
      time: _time,
      steps: _steps,
      remind: _remind,
    );
    await _save(
      ref,
      (l) =>
          old == null ? [...l, r] : [for (final x in l) x.id == old.id ? r : x],
    );
    HapticFeedback.mediumImpact();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => AthoxPage(
    eyebrow: widget.routine == null ? 'Nueva' : 'Editar',
    title: 'Tu rutina',
    children: [
      TextField(
        controller: _name,
        maxLength: 30,
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(labelText: 'Nombre', counterText: ''),
      ),
      const SizedBox(height: 16),
      Segmented<Slot>(
        options: [for (final s in Slot.values) (s, '${s.emoji} ${s.label}')],
        value: _slot,
        onChanged: (s) => setState(() => _slot = s),
      ),
      const SizedBox(height: 14),
      ListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Hora'),
        trailing: Text(_time, style: const TextStyle(color: champagne)),
        onTap: _pickTime,
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Avisarme a esa hora'),
        value: _remind,
        onChanged: (v) => setState(() => _remind = v),
      ),
      const SizedBox(height: 10),
      Eyebrow(
        'Pasos · ${_steps.length} de ${Routine.minSteps}–${Routine.maxSteps}',
        color: champagne,
      ),
      const SizedBox(height: 8),
      for (final (i, s) in _steps.indexed)
        ListTile(
          key: ValueKey('step$i'),
          contentPadding: EdgeInsets.zero,
          leading: Text(s.emoji, style: const TextStyle(fontSize: 24)),
          title: Text(s.title),
          subtitle: s.seconds > 0 ? Text(_fmt(s.seconds)) : null,
          trailing: IconButton(
            tooltip: 'Quitar paso',
            onPressed: () => setState(() => _steps.removeAt(i)),
            icon: const Icon(CupertinoIcons.minus_circle),
          ),
        ),
      if (_steps.length < Routine.maxSteps) ...[
        const SizedBox(height: 8),
        TextField(
          controller: _step,
          maxLength: 40,
          onSubmitted: (v) => _add(v, _seconds),
          decoration: InputDecoration(
            labelText: 'Escribe un paso',
            counterText: '',
            suffixIcon: IconButton(
              tooltip: 'Añadir paso',
              onPressed: () => _add(_step.text, _seconds),
              icon: const Icon(CupertinoIcons.add_circled_solid),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: [
            for (final (label, s) in const [
              ('Sin cuenta atrás', 0),
              ('1 min', 60),
              ('3 min', 180),
              ('5 min', 300),
              ('10 min', 600),
            ])
              ChoiceChip(
                label: Text(label),
                selected: _seconds == s,
                onSelected: (_) => setState(() => _seconds = s),
              ),
          ],
        ),
        const SizedBox(height: 14),
        const Text('O elige uno rápido', style: TextStyle(color: athoxMuted)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (e, t, s) in _quick)
              ActionChip(label: Text('$e $t'), onPressed: () => _add(t, s, e)),
          ],
        ),
      ],
      const SizedBox(height: 26),
      Pressable(
        child: FilledButton(
          onPressed: _ok ? _store : null,
          child: const Text('Guardar rutina'),
        ),
      ),
      if (widget.routine != null)
        TextButton(
          onPressed: () async {
            await _save(
              ref,
              (l) => [
                for (final x in l)
                  if (x.id != widget.routine!.id) x,
              ],
            );
            if (context.mounted) Navigator.of(context).pop();
          },
          child: const Text(
            'Borrar rutina',
            style: TextStyle(color: Color(0xFFFF6B6B)),
          ),
        ),
    ],
  );
}

/// Modo rutina: un paso cada vez, con cuenta atrás si la lleva.
class RoutineRunPage extends ConsumerStatefulWidget {
  const RoutineRunPage({super.key, required this.routine});
  final Routine routine;
  @override
  ConsumerState<RoutineRunPage> createState() => _RoutineRunState();
}

class _RoutineRunState extends ConsumerState<RoutineRunPage> {
  int _i = 0;
  int _left = 0;
  Timer? _timer;
  bool _finished = false;
  bool _first = true;

  RStep get _cur => widget.routine.steps[_i];

  @override
  void initState() {
    super.initState();
    _begin();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _begin() {
    _timer?.cancel();
    _left = _cur.seconds;
    if (_left > 0) {
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) return;
        setState(() => _left--);
        if (_left <= 0) {
          t.cancel();
          HapticFeedback.heavyImpact();
        }
      });
    }
  }

  Future<void> _next() async {
    HapticFeedback.mediumImpact();
    if (_i + 1 < widget.routine.steps.length) {
      setState(() => _i++);
      _begin();
      return;
    }
    _timer?.cancel();
    final r = widget.routine;
    final now = DateTime.now();
    final overlay = Overlay.of(context, rootOverlay: true);
    _first = !ref.read(gameProvider).rewarded(routineRewardId(r), now);
    final xp = (10 + r.steps.length * 3).clamp(10, 30);
    await ref
        .read(gameProvider.notifier)
        .apply(
          (g) => g.reward(
            routineRewardId(r),
            xp,
            r.slot == Slot.morning ? LifeStat.health : LifeStat.mind,
            now,
          ),
        );
    if (!mounted) return;
    HapticFeedback.heavyImpact();
    showToast(
      overlay,
      'Rutina completa',
      body: _first ? '+$xp XP' : 'Hoy ya la habías sumado.',
      tone: Tone.badge,
    );
    setState(() => _finished = true);
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.routine;
    final streak = routineStreak(ref.watch(gameProvider), DateTime.now());
    return PopScope(
      canPop: _finished || _i == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) {
          setState(() => _i--);
          _begin();
        }
      },
      child: AmbientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(backgroundColor: Colors.transparent),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: _finished
                  ? _done(streak)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Eyebrow(
                          '${r.name} · paso ${_i + 1} de ${r.steps.length}',
                          color: champagne,
                        ),
                        const SizedBox(height: 12),
                        GlowBar(value: _i / r.steps.length, height: 4),
                        const Spacer(),
                        Center(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 400),
                            child: Column(
                              key: ValueKey(_i),
                              children: [
                                Text(
                                  _cur.emoji,
                                  style: const TextStyle(fontSize: 84),
                                ),
                                const SizedBox(height: 22),
                                Text(
                                  _cur.title,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w200,
                                    height: 1.2,
                                  ),
                                ),
                                if (_cur.seconds > 0) ...[
                                  const SizedBox(height: 24),
                                  Text(
                                    _fmt(_left.clamp(0, 99999)),
                                    style: const TextStyle(
                                      fontSize: 48,
                                      color: champagne,
                                      fontWeight: FontWeight.w100,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const Spacer(),
                        Pressable(
                          child: FilledButton(
                            onPressed: _next,
                            child: Text(
                              _i + 1 == r.steps.length ? 'Terminar' : 'Hecho',
                            ),
                          ),
                        ),
                        if (_cur.seconds > 0 && _left > 0)
                          TextButton(
                            onPressed: _next,
                            child: const Text('Saltar la espera'),
                          ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _done(int streak) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const Text('✨', style: TextStyle(fontSize: 80)),
      const SizedBox(height: 18),
      const Text(
        'Rutina completa',
        style: TextStyle(fontSize: 32, fontWeight: FontWeight.w200),
      ),
      const SizedBox(height: 10),
      Text(
        '$streak ${streak == 1 ? 'día' : 'días'} seguidos con rutina',
        style: const TextStyle(color: champagne),
      ),
      const SizedBox(height: 32),
      Pressable(
        child: FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Volver'),
        ),
      ),
    ],
  );
}
