import '../../../core/coin.dart';
import '../../../core/toast.dart';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/character.dart';
import '../../../core/fx.dart';
import '../../../core/luxe.dart';
import '../../../core/theme.dart';
import '../domain/cosmetics.dart';
import 'game_controller.dart';

/// Armario: elegir cómo es tu personaje y gastar monedas en él.
class WardrobePage extends ConsumerStatefulWidget {
  const WardrobePage({super.key});
  @override
  ConsumerState<WardrobePage> createState() => _WardrobePageState();
}

class _WardrobePageState extends ConsumerState<WardrobePage> {
  Slot _slot = Slot.hair;

  Future<void> _pick(Cosmetic c) async {
    final game = ref.read(gameProvider);
    if (!game.owns(c) && game.coins < c.price) {
      showToast(
        Overlay.of(context, rootOverlay: true),
        'Te faltan ${c.price - game.coins} monedas',
        body: 'Cumple misiones y abre tu cofre.',
      );
      return;
    }
    HapticFeedback.mediumImpact();
    final bought = !game.owns(c);
    final overlay = Overlay.of(context, rootOverlay: true);
    try {
      await ref.read(gameProvider.notifier).wear(c.id);
    } catch (_) {
      showToast(overlay, 'No se ha podido guardar.', tone: Tone.error);
      return;
    }
    if (bought && mounted) {
      showBurst(
        context,
        MediaQuery.sizeOf(context).center(Offset.zero),
        '¡${c.label}!',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(gameProvider);
    // Se enseña algo erguido para que la ropa se vea bien.
    final form = math.max(formFor(game.xp), .6);
    return AmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Row(
                children: [
                  const Coin(size: 24, spin: true),
                  Text(
                    ' ${game.coins}',
                    style: const TextStyle(color: champagne, fontSize: 18),
                  ),
                ],
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Character(form: form, height: 260, look: game.style),
              const SizedBox(height: 12),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final s in Slot.values)
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _slot = s);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          alignment: Alignment.center,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(99),
                            color: _slot == s
                                ? champagne
                                : const Color(0xCC121217),
                          ),
                          child: Text(
                            slotLabels[s]!,
                            style: TextStyle(
                              color: _slot == s
                                  ? const Color(0xFF17130A)
                                  : Colors.white70,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 16,
                      runSpacing: 20,
                      children: [
                        for (final c in cosmetics)
                          if (c.slot == _slot)
                            _Item(
                              item: c,
                              owned: game.owns(c),
                              worn: game.style.of(_slot).id == c.id,
                              preview: game.style.wear(c),
                              onTap: () => _pick(c),
                            ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.item,
    required this.owned,
    required this.worn,
    required this.preview,
    required this.onTap,
  });
  final Cosmetic item;
  final bool owned, worn;
  final Look preview;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: worn,
    label: item.label,
    child: GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 96,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 92,
              height: 92,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF15141C),
                boxShadow: [
                  BoxShadow(
                    color: champagne.withValues(alpha: worn ? .6 : 0),
                    blurRadius: 24,
                  ),
                ],
                border: Border.all(
                  color: worn ? champagne : Colors.transparent,
                  width: 2,
                ),
              ),
              // La mascota va a los pies; el resto se ve en la cara y el torso.
              child: OverflowBox(
                maxWidth: 170,
                maxHeight: 221,
                alignment: switch (item.slot) {
                  Slot.pet => const Alignment(.9, .85),
                  Slot.bottom => const Alignment(0, .5),
                  Slot.shoes => const Alignment(0, .95),
                  Slot.top || Slot.outfit => const Alignment(0, -.15),
                  _ => const Alignment(0, -.6),
                },
                child: CustomPaint(
                  size: const Size(150, 195),
                  painter: CharacterPainter(.68, .2, 0, preview),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(item.label, textAlign: TextAlign.center),
            if (!owned)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    CupertinoIcons.lock_fill,
                    size: 11,
                    color: athoxMuted,
                  ),
                  const SizedBox(width: 4),
                  const Coin(size: 13),
                  Text(
                    ' ${item.price}',
                    style: const TextStyle(color: champagne, fontSize: 12),
                  ),
                ],
              ),
          ],
        ),
      ),
    ),
  );
}
