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
  final _title = TextEditingController();
  int _cost = 50;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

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
            for (final r in game.rewards)
              Dismissible(
                key: ValueKey(r.id),
                onDismissed: (_) => _guard(() => notifier.removeReward(r.id)),
                child: Container(
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: hairline)),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.title, style: text.titleMedium),
                            Text(l.coins(r.cost), style: text.bodySmall),
                          ],
                        ),
                      ),
                      HoldButton(
                        label: l.redeem,
                        onDone: game.coins < r.cost
                            ? null
                            : () => _guard(() => notifier.redeem(r.id)),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 24),
            TextField(
              controller: _title,
              maxLength: 60,
              decoration: InputDecoration(hintText: l.rewardHint),
              onChanged: (_) => setState(() {}),
            ),
            Wrap(
              spacing: 10,
              children: [
                for (final cost in [20, 50, 100, 250])
                  ChoiceChip(
                    label: Text(l.coins(cost)),
                    selected: _cost == cost,
                    onSelected: (_) => setState(() => _cost = cost),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _title.text.trim().isEmpty
                  ? null
                  : () => _guard(() async {
                      await notifier.addReward(
                        Reward(
                          '${DateTime.now().microsecondsSinceEpoch}',
                          _title.text.trim(),
                          _cost,
                        ),
                      );
                      _title.clear();
                      if (mounted) setState(() {});
                    }),
              child: Text(l.addReward),
            ),
          ],
        ),
      ),
    );
  }
}
