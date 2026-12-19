import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/luxe.dart';
import '../../core/page.dart';
import '../../core/theme.dart';
import '../missions/domain/mission.dart';
import '../progress/ui/game_controller.dart';

class SleepPage extends ConsumerWidget {
  const SleepPage({super.key});

  Future<void> _pick(
    BuildContext context,
    WidgetRef ref,
    String? current,
  ) async {
    final parts = (current ?? '23:00').split(':');
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      ),
    );
    if (time == null) return;
    String two(int n) => n.toString().padLeft(2, '0');
    await ref
        .read(gameProvider.notifier)
        .apply((g) => g.withBedtime('${two(time.hour)}:${two(time.minute)}'));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final now = DateTime.now();
    final slept = game.careOf(now, 'sleep');
    return AthoxPage(
      eyebrow: 'Descansar también es entrenar',
      title: 'Sueño',
      children: [
        const Icon(CupertinoIcons.moon_stars_fill, size: 90, color: champagne),
        const SizedBox(height: 18),
        Text(
          game.bedtime == null
              ? '¿A qué hora te acuestas?'
              : 'A la cama a las ${game.bedtime}',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w200),
        ),
        const SizedBox(height: 6),
        const Text(
          'Te aviso media hora antes. Los adolescentes necesitan de 8 a 10 '
          'horas; los adultos, de 7 a 9.',
          textAlign: TextAlign.center,
          style: TextStyle(color: athoxMuted),
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: () => _pick(context, ref, game.bedtime),
          child: Text(game.bedtime == null ? 'Elegir hora' : 'Cambiar hora'),
        ),
        const SizedBox(height: 28),
        const Eyebrow('Anoche dormiste', color: champagne),
        const SizedBox(height: 10),
        Segmented<String>(
          value: slept,
          options: const [
            ('mal', 'Mal'),
            ('regular', 'Regular'),
            ('bien', 'Bien'),
          ],
          onChanged: (v) {
            HapticFeedback.selectionClick();
            ref
                .read(gameProvider.notifier)
                .apply(
                  (g) => g
                      .setCare('sleep', v, now)
                      .reward('sleep', 10, LifeStat.health, now),
                );
          },
        ),
        if (slept == 'mal') ...[
          const SizedBox(height: 14),
          const Text(
            'Hoy: sin café ni bebidas energéticas por la tarde y sin móvil en la cama.',
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}
