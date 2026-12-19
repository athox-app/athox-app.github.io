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
import '../food/kitchen.dart';
import '../progress/ui/game_controller.dart';

const _habits = {
  'desayuno': ('Desayunar', CupertinoIcons.sunrise_fill),
  'fruta': ('Comer fruta', CupertinoIcons.leaf_arrow_circlepath),
  'verdura': ('Comer verdura', CupertinoIcons.tree),
  'proteina': ('Legumbres, huevo, pescado o carne', CupertinoIcons.flame),
  'calma': ('Una comida sin pantallas', CupertinoIcons.device_phone_portrait),
  'cocinar': ('Preparar algo yo', CupertinoIcons.hand_thumbsup_fill),
};

const _tools = [
  ('Recetas', 'Fáciles, con filtros', CupertinoIcons.book_fill, RecipesPage()),
  (
    '¿Qué tengo en la nevera?',
    'Te digo qué cocinar',
    CupertinoIcons.search,
    FridgePage(),
  ),
  (
    'Menú semanal',
    'Con lista de la compra',
    CupertinoIcons.calendar,
    MenuPage(),
  ),
  (
    'Monta tu plato',
    'Mira qué le falta',
    CupertinoIcons.circle_grid_hex_fill,
    PlatePage(),
  ),
  (
    'Arcoíris semanal',
    'Frutas y verduras distintas',
    CupertinoIcons.color_filter_fill,
    RainbowPage(),
  ),
  (
    'Energía',
    'Examen, entreno y descanso',
    CupertinoIcons.bolt_fill,
    EnergyPage(),
  ),
  (
    'Alergias y gustos',
    'Lo que no puedes comer',
    CupertinoIcons.slider_horizontal_3,
    DietPage(),
  ),
];

/// Hábitos que suman. A propósito, ni calorías ni peso.
class FoodPage extends ConsumerWidget {
  const FoodPage({super.key});

  Future<void> _toggle(BuildContext context, WidgetRef ref, String id) async {
    HapticFeedback.selectionClick();
    final overlay = Overlay.of(context, rootOverlay: true);
    final now = DateTime.now();
    final before = ref.read(gameProvider).rewarded('food', now);
    await ref.read(gameProvider.notifier).apply((g) {
      final set = g.careOf(now, 'food').split(',').toSet()..remove('');
      if (!set.remove(id)) set.add(id);
      final next = g.setCare('food', set.join(','), now);
      return set.length >= 3
          ? next.reward('food', 15, LifeStat.health, now)
          : next;
    });
    if (!before && ref.read(gameProvider).rewarded('food', now)) {
      showToast(
        overlay,
        'Te estás alimentando bien',
        body: '+15 XP de salud',
        tone: Tone.badge,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final done = ref
        .watch(gameProvider)
        .careOf(DateTime.now(), 'food')
        .split(',')
        .toSet();
    return AthoxPage(
      eyebrow: 'Come para estar fuerte',
      title: 'Comida',
      children: [
        for (final (title, subtitle, icon, page) in _tools)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              onTap: () => openPage(context, page),
              leading: Icon(icon, color: champagne),
              title: Text(title),
              subtitle: Text(subtitle),
              trailing: const Icon(CupertinoIcons.chevron_right, size: 16),
            ),
          ),
        const SizedBox(height: 16),
        const SizedBox(height: 180, child: CustomPaint(painter: _Plate())),
        const SizedBox(height: 10),
        const Text(
          'Un plato que funciona: media verdura, un cuarto proteína y un '
          'cuarto arroz, pasta, pan o patata.',
          textAlign: TextAlign.center,
          style: TextStyle(color: athoxMuted),
        ),
        const SizedBox(height: 22),
        const Eyebrow('Hoy · con 3 sumas XP', color: champagne),
        const SizedBox(height: 10),
        for (final e in _habits.entries)
          Pressable(
            child: GestureDetector(
              onTap: () => _toggle(context, ref, e.key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  color: done.contains(e.key)
                      ? const Color(0xFF14503A)
                      : Colors.white.withValues(alpha: .06),
                ),
                child: Row(
                  children: [
                    Icon(e.value.$2, color: champagne),
                    const SizedBox(width: 14),
                    Expanded(child: Text(e.value.$1)),
                    Icon(
                      done.contains(e.key)
                          ? CupertinoIcons.checkmark_circle_fill
                          : CupertinoIcons.circle,
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 10),
        const Text(
          'No te saltes comidas. Si la comida o tu cuerpo te agobian, '
          'cuéntaselo a un médico o a alguien de confianza.',
          textAlign: TextAlign.center,
          style: TextStyle(color: athoxMuted, fontSize: 13),
        ),
      ],
    );
  }
}

class _Plate extends CustomPainter {
  const _Plate();
  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.height / 2 - 4,
    );
    canvas.drawCircle(
      r.center,
      r.width / 2 + 4,
      Paint()..color = const Color(0xFFEFE7D6),
    );
    void part(double from, double sweep, Color color) =>
        canvas.drawArc(r.deflate(6), from, sweep, true, Paint()..color = color);
    part(math.pi / 2, math.pi, const Color(0xFF2E9E63));
    part(-math.pi / 2, math.pi / 2, const Color(0xFFC0503A));
    part(0, math.pi / 2, const Color(0xFFD9A13B));
  }

  @override
  bool shouldRepaint(_Plate old) => false;
}

/// Ocho vasos, un toque cada uno.
class WaterPage extends ConsumerWidget {
  const WaterPage({super.key});
  static const goal = 8;

  Future<void> _set(WidgetRef ref, int glasses) {
    HapticFeedback.lightImpact();
    final now = DateTime.now();
    return ref.read(gameProvider.notifier).apply((g) {
      final next = g.setCare('water', '${glasses.clamp(0, 15)}', now);
      return glasses >= goal
          ? next.reward('water', 10, LifeStat.health, now)
          : next;
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final glasses =
        int.tryParse(ref.watch(gameProvider).careOf(DateTime.now(), 'water')) ??
        0;
    return AthoxPage(
      eyebrow: 'Hidrátate',
      title: 'Agua',
      children: [
        const Icon(
          CupertinoIcons.drop_fill,
          size: 90,
          color: Color(0xFF4AA8FF),
        ),
        const SizedBox(height: 16),
        Text(
          '$glasses de $goal vasos',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w200),
        ),
        const SizedBox(height: 16),
        GlowBar(
          value: (glasses / goal).clamp(0, 1).toDouble(),
          height: 12,
          colors: const [Color(0xFF1F6FD6), Color(0xFF7FD0FF)],
        ),
        const SizedBox(height: 28),
        FilledButton.icon(
          onPressed: () => _set(ref, glasses + 1),
          icon: const Icon(CupertinoIcons.drop_fill),
          label: const Text('Un vaso más'),
        ),
        TextButton(
          onPressed: glasses == 0 ? null : () => _set(ref, glasses - 1),
          child: const Text('Quitar uno'),
        ),
      ],
    );
  }
}
