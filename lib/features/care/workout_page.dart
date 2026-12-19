import 'dart:async';
import 'dart:math' as math;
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
import 'awake.dart';
import 'figure.dart';

const exerciseInfo = {
  'jacks': ('Saltos de tijera', 'Abre piernas y sube los brazos a la vez.'),
  'squat': ('Sentadillas', 'Baja como si te sentaras, talones apoyados.'),
  'knees': ('Rodillas arriba', 'Corre en el sitio subiendo las rodillas.'),
  'pushup': ('Flexiones', 'Cuerpo recto. Si cuesta, apoya las rodillas.'),
  'plank': ('Plancha', 'Aprieta la tripa y no hundas la cadera.'),
  'lunge': ('Zancadas', 'Paso largo y baja. Alterna las piernas.'),
  'crunch': ('Abdominales', 'Sube solo los hombros, sin tirar del cuello.'),
  'stretch': ('Estiramiento', 'Inclínate a un lado y a otro, respirando.'),
};

class Workout {
  const Workout(this.title, this.exercises, this.rounds, this.color);
  final String title;
  final List<String> exercises;
  final int rounds;
  final Color color;
  static const work = 30, rest = 15;
  List<String> get steps => [for (var r = 0; r < rounds; r++) ...exercises];
  int get minutes => (steps.length * (work + rest) / 60).round();
}

const workouts = [
  Workout('Despierta', ['jacks', 'squat', 'knees'], 3, Color(0xFFD9772F)),
  Workout(
    'Fuerza',
    ['squat', 'pushup', 'lunge', 'plank', 'crunch'],
    2,
    Color(0xFFC02247),
  ),
  Workout('Cardio', ['jacks', 'knees', 'squat'], 4, Color(0xFF5B16E8)),
  Workout(
    'Antes de dormir',
    ['stretch', 'lunge', 'plank'],
    3,
    Color(0xFF0F8F6A),
  ),
];

class WorkoutsPage extends ConsumerWidget {
  const WorkoutsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => AthoxPage(
    eyebrow: 'Sin material',
    title: 'Entrenos',
    children: [
      const Text(
        'Ve a tu ritmo. Si algo duele o te mareas, para. Con una lesión o '
        'enfermedad, pregunta antes a un médico.',
        style: TextStyle(color: athoxMuted, fontSize: 13),
      ),
      const SizedBox(height: 18),
      for (final (i, w) in workouts.indexed)
        Appear(
          order: i,
          child: GestureDetector(
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => WorkoutPlayer(w))),
            child: Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                gradient: LinearGradient(
                  colors: [
                    w.color.withValues(alpha: .55),
                    const Color(0xFF0C0B12),
                  ],
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(w.title, style: const TextStyle(fontSize: 22)),
                        Text(
                          '${w.minutes} min · ${w.exercises.length} ejercicios',
                          style: const TextStyle(color: athoxMuted),
                        ),
                      ],
                    ),
                  ),
                  SizedBox.square(
                    dimension: 76,
                    child: CustomPaint(
                      painter: ExerciseFigure(
                        w.exercises.first,
                        1,
                        ref.watch(gameProvider).style,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}

class WorkoutPlayer extends ConsumerStatefulWidget {
  const WorkoutPlayer(this.workout, {super.key});
  final Workout workout;
  @override
  ConsumerState<WorkoutPlayer> createState() => _WorkoutPlayerState();
}

class _WorkoutPlayerState extends ConsumerState<WorkoutPlayer> {
  Timer? _timer;
  // Si sales de la app, el entreno se pausa: no suma solo.
  late final _life = AppLifecycleListener(
    onHide: () {
      if (_running) _toggle();
    },
  );

  @override
  void initState() {
    super.initState();
    _life;
  }

  int _step = 0, _left = 5;
  bool _resting = true, _done = false;

  bool get _running => _timer?.isActive ?? false;

  void _toggle() {
    HapticFeedback.mediumImpact();
    if (_running) {
      _timer!.cancel();
      keepAwake(false);
    } else {
      keepAwake(true);
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    }
    setState(() {});
  }

  void _tick() {
    if (--_left > 0) {
      if (_left <= 3) HapticFeedback.selectionClick();
      return setState(() {});
    }
    HapticFeedback.heavyImpact();
    if (_resting) {
      _resting = false;
      _left = Workout.work;
    } else if (_step + 1 < widget.workout.steps.length) {
      _step++;
      _resting = true;
      _left = Workout.rest;
    } else {
      _finish();
    }
    setState(() {});
  }

  Future<void> _finish() async {
    _timer?.cancel();
    keepAwake(false);
    _done = true;
    final overlay = Overlay.of(context, rootOverlay: true);
    final now = DateTime.now();
    final first = !ref.read(gameProvider).rewarded('workout', now);
    await ref
        .read(gameProvider.notifier)
        .apply((g) => g.reward('workout', 30, LifeStat.health, now));
    showToast(
      overlay,
      '¡Entreno completado!',
      body: first
          ? '+30 XP de salud'
          : 'Hoy ya habías sumado. Bien igualmente.',
      tone: Tone.badge,
    );
  }

  @override
  void dispose() {
    if (_running) keepAwake(false);
    _timer?.cancel();
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final steps = widget.workout.steps;
    final id = steps[_step];
    final (name, tip) = exerciseInfo[id]!;
    final total = _resting ? (_step == 0 ? 5 : Workout.rest) : Workout.work;
    return AthoxPage(
      eyebrow: _done ? 'Hecho' : '${_step + 1} de ${steps.length}',
      title: _done ? '¡Lo has hecho!' : name,
      children: [
        SizedBox(
          height: 250,
          child: Loop(
            duration: const Duration(milliseconds: 1600),
            builder: (_, t) => CustomPaint(
              painter: ExerciseFigure(
                id,
                _resting ? 0 : .5 - .5 * math.cos(t * math.pi * 2),
                ref.watch(gameProvider).style,
              ),
            ),
          ),
        ),
        if (!_done) ...[
          Center(
            child: Eyebrow(_resting ? 'Prepárate' : 'Dale', color: champagne),
          ),
          Center(
            child: Text(
              '$_left',
              style: const TextStyle(fontSize: 80, fontWeight: FontWeight.w100),
            ),
          ),
          GlowBar(value: 1 - _left / total, height: 6),
          const SizedBox(height: 16),
          Text(
            tip,
            textAlign: TextAlign.center,
            style: const TextStyle(color: athoxMuted),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _toggle,
            icon: Icon(
              _running ? CupertinoIcons.pause_fill : CupertinoIcons.play_fill,
            ),
            label: Text(_running ? 'Pausa' : 'Empezar'),
          ),
        ] else
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Terminar'),
          ),
      ],
    );
  }
}
