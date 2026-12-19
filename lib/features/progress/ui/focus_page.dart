import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/character.dart';
import '../../../core/fx.dart';
import '../../../core/luxe.dart';
import '../../../core/theme.dart';
import '../../../core/toast.dart';
import '../../missions/domain/mission.dart';
import 'game_controller.dart';

const _activities = [
  (LifeStat.mind, 'Estudiar'),
  (LifeStat.health, 'Entrenar'),
  (LifeStat.creativity, 'Crear'),
  (LifeStat.money, 'Trabajar'),
];

/// Un temporizador en el que tu personaje trabaja contigo. 1 minuto, 1 XP.
class FocusPage extends ConsumerStatefulWidget {
  const FocusPage({super.key});
  @override
  ConsumerState<FocusPage> createState() => _FocusPageState();
}

class _FocusPageState extends ConsumerState<FocusPage> {
  int _minutes = 25;
  LifeStat _stat = LifeStat.mind;
  DateTime? _end;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    HapticFeedback.mediumImpact();
    setState(() => _end = DateTime.now().add(Duration(minutes: _minutes)));
    // Cuenta con el reloj: también vale si apagas la pantalla.
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _stop() {
    _timer?.cancel();
    setState(() => _end = null);
  }

  Future<void> _tick() async {
    final end = _end;
    if (end == null || !mounted) return;
    if (DateTime.now().isBefore(end)) return setState(() {});
    final overlay = Overlay.of(context, rootOverlay: true);
    final minutes = _minutes;
    _stop();
    HapticFeedback.heavyImpact();
    final gained = await ref
        .read(gameProvider.notifier)
        .focus(minutes, _stat, DateTime.now());
    showToast(
      overlay,
      '¡Sesión completada!',
      body: gained > 0
          ? '+$gained XP por tu concentración.'
          : 'Ya has llegado al máximo de XP de hoy. Cuenta igual.',
      tone: Tone.reward,
    );
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(gameProvider);
    final end = _end;
    final left = end == null
        ? Duration(minutes: _minutes)
        : end.difference(DateTime.now());
    final seconds = math.max(0, left.inSeconds);
    final clock =
        '${(seconds ~/ 60).toString().padLeft(2, '0')}:'
        '${(seconds % 60).toString().padLeft(2, '0')}';
    return PopScope(
      canPop: end == null,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _stop();
      },
      child: AmbientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(backgroundColor: Colors.transparent),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              children: [
                const Center(
                  child: Eyebrow('Modo concentración', color: champagne),
                ),
                const SizedBox(height: 20),
                Center(
                  child: SizedBox.square(
                    dimension: 270,
                    child: CustomPaint(
                      painter: _Ring(
                        end == null ? 0 : 1 - seconds / (_minutes * 60),
                      ),
                      child: Center(
                        child: Character(
                          form: math.max(
                            formFor(game.xp),
                            end == null ? 0 : .6,
                          ),
                          height: 180,
                          look: game.style,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    clock,
                    style: const TextStyle(
                      fontSize: 72,
                      fontWeight: FontWeight.w100,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (end == null) ...[
                  Segmented<int>(
                    options: const [
                      (15, '15 min'),
                      (25, '25 min'),
                      (45, '45 min'),
                      (60, '60 min'),
                    ],
                    value: _minutes,
                    onChanged: (v) => setState(() => _minutes = v),
                  ),
                  const SizedBox(height: 12),
                  Segmented<LifeStat>(
                    options: _activities,
                    value: _stat,
                    onChanged: (v) => setState(() => _stat = v),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(onPressed: _start, child: const Text('Empezar')),
                ] else ...[
                  const Text(
                    'Deja el móvil. Tu personaje está contigo.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: athoxMuted),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton(
                    onPressed: _stop,
                    child: const Text('Abandonar'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Ring extends CustomPainter {
  const _Ring(this.value);
  final double value;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(6);
    Paint line(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 8;
    canvas.drawArc(rect, 0, math.pi * 2, false, line(Colors.white12));
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * value.clamp(0, 1),
      false,
      line(champagne),
    );
  }

  @override
  bool shouldRepaint(_Ring old) => old.value != value;
}
