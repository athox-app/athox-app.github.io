import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/character.dart';
import '../../../core/fx.dart';
import '../../../core/luxe.dart';
import '../../../core/page.dart';
import '../../../core/share_card.dart';
import '../../../core/theme.dart';
import '../../missions/domain/mission.dart';
import '../domain/cosmetics.dart';
import '../domain/extras.dart';
import 'game_controller.dart';

/// Antes y ahora: cómo empezaste frente a cómo estás.
class EvolutionPage extends ConsumerWidget {
  const EvolutionPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final now = DateTime.now();
    final form = decayedForm(game.xp, idleDays(game, now));
    final days = {for (final c in game.completions) c.day}.toList()..sort();
    final since = days.isEmpty
        ? 1
        : civilDay(
                now,
              ).difference(DateTime.parse('${days.first}T00:00:00Z')).inDays +
              1;
    Widget side(String tag, double form, Look look, Color color) => Expanded(
      child: Column(
        children: [
          Eyebrow(tag, color: color),
          const SizedBox(height: 8),
          FittedBox(
            child: Character(form: form, height: 210, look: look),
          ),
          const SizedBox(height: 8),
          Text(
            stageFor(form).$2,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17),
          ),
          Text(
            '${(form * 100).round()} %',
            style: TextStyle(
              color: color,
              fontSize: 30,
              fontWeight: FontWeight.w200,
            ),
          ),
        ],
      ),
    );
    Widget figure(String value, String label) => Expanded(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Column(
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w100,
                ),
              ),
              Eyebrow(label),
            ],
          ),
        ),
      ),
    );
    return AthoxPage(
      eyebrow: 'Antes y ahora',
      title: 'Tu evolución',
      children: [
        Appear(
          child: ShareCard(
            file: 'mi-evolucion-athox',
            label: 'Compartir mi evolución',
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    side(
                      'Día 1',
                      decayedForm(0, 0),
                      Look(const {}),
                      athoxMuted,
                    ),
                    const SizedBox(width: 8),
                    side(
                      since == 1 ? 'Hoy' : 'Día $since',
                      form,
                      game.style,
                      champagne,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    figure('${game.missionDone.length}', 'misiones'),
                    figure('${game.xp}', 'XP'),
                    figure('${game.level.level}', 'nivel'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
