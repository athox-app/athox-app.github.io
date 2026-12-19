import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/luxe.dart';
import '../../core/page.dart';
import '../../core/theme.dart';
import '../../core/toast.dart';
import '../missions/domain/mission.dart';
import '../progress/ui/game_controller.dart';
import 'awake.dart';

/// Nombre y segundos de coger, aguantar, soltar y esperar.
const patterns = {
  'calma': ('Calma', [4, 0, 6, 0]),
  'caja': ('Centrarme', [4, 4, 4, 4]),
  'dormir': ('Dormir', [4, 7, 8, 0]),
};
const _phases = ['Coge aire', 'Aguanta', 'Suelta', 'Espera'];

/// Círculo que respira contigo.
class Breather extends StatefulWidget {
  const Breather({
    super.key,
    required this.pattern,
    required this.seconds,
    this.onDone,
  });
  final List<int> pattern;
  final int seconds;
  final VoidCallback? onDone;
  @override
  State<Breather> createState() => _BreatherState();
}

class _BreatherState extends State<Breather> {
  Timer? _timer;
  int _phase = 0, _left = 0, _total = 0;

  void _start() {
    keepAwake(true);
    setState(() {
      _phase = 0;
      _left = widget.pattern[0];
      _total = 0;
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    });
    HapticFeedback.mediumImpact();
  }

  void _tick() {
    _total++;
    if (--_left <= 0) {
      // Los tiempos a cero se saltan.
      do {
        _phase = (_phase + 1) % 4;
      } while (widget.pattern[_phase] == 0);
      // Solo se acaba al empezar otra ronda, para no cortar a media respiración.
      if (_phase == 0 && _total >= widget.seconds) {
        _stop();
        widget.onDone?.call();
        return;
      }
      _left = widget.pattern[_phase];
      HapticFeedback.lightImpact();
    }
    setState(() {});
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
    keepAwake(false);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (_timer != null) keepAwake(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final running = _timer != null;
    final big = running && (_phase == 0 || _phase == 1);
    return Column(
      children: [
        SizedBox(
          height: 270,
          child: Center(
            child: AnimatedContainer(
              duration: Duration(
                seconds: running && _phase.isEven ? widget.pattern[_phase] : 1,
              ),
              curve: Curves.easeInOut,
              width: big ? 260 : 150,
              height: big ? 260 : 150,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF2BAF86),
                    const Color(0xFF0F8F6A).withValues(alpha: .2),
                  ],
                ),
                boxShadow: const [
                  BoxShadow(color: Color(0x660F8F6A), blurRadius: 60),
                ],
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  running ? '${_phases[_phase]}\n$_left' : 'Listo',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: running ? _stop : _start,
          child: Text(running ? 'Parar' : 'Respirar'),
        ),
      ],
    );
  }
}

Future<void> _earn(
  BuildContext context,
  WidgetRef ref,
  String id,
  int xp,
) async {
  final overlay = Overlay.of(context, rootOverlay: true);
  final now = DateTime.now();
  final first = !ref.read(gameProvider).rewarded(id, now);
  await ref
      .read(gameProvider.notifier)
      .apply((g) => g.reward(id, xp, LifeStat.mind, now));
  HapticFeedback.heavyImpact();
  showToast(
    overlay,
    'Muy bien',
    body: first ? '+$xp XP de mente' : 'Te has parado a cuidarte.',
    tone: Tone.badge,
  );
}

class BreathePage extends ConsumerStatefulWidget {
  const BreathePage({super.key});
  @override
  ConsumerState<BreathePage> createState() => _BreathePageState();
}

class _BreathePageState extends ConsumerState<BreathePage> {
  String _pattern = 'calma';
  @override
  Widget build(BuildContext context) => AthoxPage(
    eyebrow: 'Tres minutos',
    title: 'Respira',
    children: [
      Segmented<String>(
        value: _pattern,
        options: [for (final e in patterns.entries) (e.key, e.value.$1)],
        onChanged: (v) => setState(() => _pattern = v),
      ),
      const SizedBox(height: 24),
      Breather(
        key: ValueKey(_pattern),
        pattern: patterns[_pattern]!.$2,
        seconds: 180,
        onDone: () => _earn(context, ref, 'breathe', 15),
      ),
      const SizedBox(height: 12),
      const Text(
        'Hazlo sentado. Si te mareas, respira normal.',
        textAlign: TextAlign.center,
        style: TextStyle(color: athoxMuted, fontSize: 13),
      ),
    ],
  );
}

const _reasons = {
  'movil': (
    'El móvil me atrapa',
    'Deja el móvil en otra habitación y bebe un vaso de agua.',
  ),
  'pereza': (
    'No tengo ganas',
    'Haz solo dos minutos de lo que toca. Luego decides si sigues.',
  ),
  'nervios': (
    'Tengo ansiedad',
    'Mira alrededor y nombra 5 cosas que ves, 4 que tocas y 3 que oyes.',
  ),
  'triste': (
    'Estoy mal',
    'Escribe o llama a alguien de confianza. Solo un «¿hablamos?».',
  ),
};

/// El botón para el momento difícil: parar, respirar y un paso pequeño.
class StuckPage extends ConsumerStatefulWidget {
  const StuckPage({super.key});
  @override
  ConsumerState<StuckPage> createState() => _StuckPageState();
}

class _StuckPageState extends ConsumerState<StuckPage> {
  String? _reason;
  bool _breathed = false;

  @override
  Widget build(BuildContext context) {
    final reason = _reason == null ? null : _reasons[_reason]!;
    return AthoxPage(
      eyebrow: 'Para un momento',
      title: reason == null ? '¿Qué pasa?' : reason.$1,
      children: [
        if (reason == null)
          for (final e in _reasons.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: OutlinedButton(
                onPressed: () => setState(() => _reason = e.key),
                child: Text(e.value.$1),
              ),
            )
        else if (!_breathed) ...[
          const Text(
            'Primero, un minuto respirando.',
            textAlign: TextAlign.center,
            style: TextStyle(color: athoxMuted),
          ),
          Breather(
            pattern: patterns['calma']!.$2,
            seconds: 60,
            onDone: () => setState(() => _breathed = true),
          ),
          TextButton(
            onPressed: () => setState(() => _breathed = true),
            child: const Text('Saltar'),
          ),
        ] else ...[
          const Eyebrow('Ahora solo esto', color: champagne),
          const SizedBox(height: 12),
          Text(
            reason.$2,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w300),
          ),
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: () async {
              await _earn(context, ref, 'stuck', 10);
              if (context.mounted) context.pop();
            },
            icon: const Icon(CupertinoIcons.checkmark_alt),
            label: const Text('Hecho'),
          ),
        ],
        if (_reason == 'triste' || _reason == 'nervios') ...[
          const SizedBox(height: 14),
          OutlinedButton(
            onPressed: () => context.push('/support'),
            child: const Text('Necesito más ayuda'),
          ),
        ],
      ],
    );
  }
}
