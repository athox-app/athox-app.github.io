import '../../../core/liquid.dart';
import '../../../core/coin.dart';
import '../../../core/toast.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/fx.dart';
import '../../../core/luxe.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/game.dart';
import 'game_controller.dart';

const _icons = {
  'social15': CupertinoIcons.device_phone_portrait,
  'episode': CupertinoIcons.tv,
  'game30': CupertinoIcons.game_controller,
  'social60': CupertinoIcons.time,
  'treat': CupertinoIcons.heart_fill,
  'movie': CupertinoIcons.film,
  'dayoff': CupertinoIcons.sun_max,
};

/// Acceso a la tienda desde Hoy, con el comodín de racha cuando hace falta.
class ShopRow extends ConsumerWidget {
  const ShopRow({super.key, required this.game, required this.now});
  final GameState game;
  final DateTime now;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Column(
      children: [
        Semantics(
          button: true,
          child: GestureDetector(
            onTap: () => context.push('/shop'),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.fromLTRB(16, 12, 20, 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(99),
                gradient: const LinearGradient(
                  colors: [Color(0x33F2B93B), Color(0xE60C0C11)],
                ),
              ),
              child: Row(
                children: [
                  const Coin(size: 46, spin: true),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.coins(game.coins),
                          style: const TextStyle(
                            fontSize: 18,
                            color: Color(0xFFFFE08A),
                          ),
                        ),
                        Text(
                          l.shopTitle,
                          style: const TextStyle(
                            color: athoxMuted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(CupertinoIcons.chevron_right, size: 18),
                ],
              ),
            ),
          ),
        ),
        if (game.canFreeze(now))
          OutlinedButton.icon(
            onPressed: () {
              HapticFeedback.mediumImpact();
              ref.read(gameProvider.notifier).freeze(DateTime.now());
            },
            icon: const Icon(CupertinoIcons.snow),
            label: Text(l.freezeButton(GameState.freezeCost)),
          ),
      ],
    );
  }
}

class ShopPage extends ConsumerStatefulWidget {
  const ShopPage({super.key});
  @override
  ConsumerState<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends ConsumerState<ShopPage> {
  Future<void> _guard(Future<void> Function() action) async {
    final l = AppLocalizations.of(context);
    final overlay = Overlay.of(context, rootOverlay: true);
    try {
      await action();
    } catch (_) {
      showToast(overlay, l.saveError, tone: Tone.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final game = ref.watch(gameProvider);
    final notifier = ref.read(gameProvider.notifier);
    return AmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(backgroundColor: Colors.transparent),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
          children: [
            Eyebrow(l.shopTitle, color: champagne),
            const SizedBox(height: 8),
            Row(
              children: [
                const Coin(size: 62, spin: true),
                const SizedBox(width: 16),
                CountUp(
                  game.coins,
                  style: const TextStyle(
                    fontSize: 72,
                    fontWeight: FontWeight.w100,
                    color: Color(0xFFFFE08A),
                  ),
                ),
              ],
            ),
            Text(l.shopBody, style: const TextStyle(color: athoxMuted)),
            const SizedBox(height: 24),
            for (final (i, r) in rewardCatalog.indexed)
              Appear(
                order: i,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(38),
                    gradient: LinearGradient(
                      colors: [
                        champagne.withValues(
                          alpha: game.coins < r.cost ? .05 : .22,
                        ),
                        GlassScope.dark(context),
                      ],
                      stops: const [0, .75],
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            center: Alignment(-.4, -.5),
                            colors: [Color(0xFF9B6BFF), athoxPurple],
                          ),
                        ),
                        child: Icon(_icons[r.id], color: Colors.white),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.title, style: text.titleMedium),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Coin(size: 16),
                                Text(
                                  ' ${r.cost}',
                                  style: const TextStyle(color: champagne),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Opacity(
                        opacity: game.coins < r.cost ? .35 : 1,
                        child: HoldButton(
                          label: l.redeem,
                          onDone: game.coins < r.cost
                              ? null
                              : () => _guard(() async {
                                  await notifier.redeem(r.id);
                                  if (!context.mounted) return;
                                  showBurst(
                                    context,
                                    MediaQuery.sizeOf(
                                      context,
                                    ).center(Offset.zero),
                                    r.title,
                                  );
                                }),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
