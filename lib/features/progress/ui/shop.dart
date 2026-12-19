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
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(CupertinoIcons.gift, color: champagne),
          title: Text(l.shopTitle),
          subtitle: Text(l.coins(game.coins)),
          trailing: const Icon(CupertinoIcons.chevron_right, size: 18),
          onTap: () => context.push('/shop'),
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
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l.saveError)));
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
            CountUp(
              game.coins,
              style: const TextStyle(fontSize: 72, fontWeight: FontWeight.w100),
            ),
            Text(l.shopBody, style: const TextStyle(color: athoxMuted)),
            const SizedBox(height: 24),
            for (final r in rewardCatalog)
              Container(
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: hairline)),
                ),
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.title, style: text.titleMedium),
                          const SizedBox(height: 6),
                          Eyebrow(l.coins(r.cost), color: champagne),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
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
          ],
        ),
      ),
    );
  }
}
