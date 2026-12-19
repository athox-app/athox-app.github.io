import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/fx.dart';
import '../../../core/liquid.dart';
import '../../../core/luxe.dart';
import '../../../core/theme.dart';
import '../../../core/toast.dart';
import '../../missions/domain/mission.dart';
import '../domain/world.dart';
import 'game_controller.dart';

/// Retos de 30 días con insignia propia.
class ChallengesPage extends ConsumerWidget {
  const ChallengesPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final today = dayKey(DateTime.now());
    return AmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(backgroundColor: Colors.transparent),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: [
              const Eyebrow('30 días', color: champagne),
              const SizedBox(height: 8),
              const Text(
                'Retos',
                style: TextStyle(fontSize: 34, fontWeight: FontWeight.w200),
              ),
              const SizedBox(height: 20),
              for (final (i, c) in challengeCatalog.indexed)
                Appear(
                  order: i,
                  child: Liquid(
                    margin: const EdgeInsets.only(bottom: 14),
                    child: Builder(
                      builder: (context) {
                        final days = game.challenges[c.id];
                        final count = days?.length ?? 0;
                        final won = count >= Challenge.days;
                        final checked = days?.contains(today) ?? false;
                        return Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(34),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                (won ? champagne : athoxPurple).withValues(
                                  alpha: days == null ? .1 : .34,
                                ),
                                GlassScope.dark(context),
                              ],
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                c.title,
                                style: const TextStyle(fontSize: 20),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                won ? 'Insignia: ${c.badge} 🏅' : c.rule,
                                style: const TextStyle(color: athoxMuted),
                              ),
                              if (days != null) ...[
                                const SizedBox(height: 14),
                                Wrap(
                                  spacing: 5,
                                  runSpacing: 5,
                                  children: [
                                    for (var d = 0; d < Challenge.days; d++)
                                      Diamond(
                                        size: 11,
                                        color: d < count
                                            ? champagne
                                            : Colors.white24,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text('$count de ${Challenge.days} días'),
                              ],
                              if (!won) ...[
                                const SizedBox(height: 14),
                                FilledButton(
                                  onPressed: checked
                                      ? null
                                      : () async {
                                          HapticFeedback.mediumImpact();
                                          final overlay = Overlay.of(
                                            context,
                                            rootOverlay: true,
                                          );
                                          await ref
                                              .read(gameProvider.notifier)
                                              .checkChallenge(
                                                c.id,
                                                DateTime.now(),
                                              );
                                          if (count + 1 == Challenge.days &&
                                              days != null) {
                                            showToast(
                                              overlay,
                                              '¡Reto superado!',
                                              body: 'Insignia: ${c.badge}',
                                              tone: Tone.badge,
                                            );
                                          }
                                        },
                                  child: Text(
                                    days == null
                                        ? 'Aceptar el reto'
                                        : checked
                                        ? 'Hoy hecho ◆'
                                        : 'Hoy lo he cumplido',
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
