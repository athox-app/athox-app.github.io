import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/fx.dart';
import '../../core/luxe.dart';
import '../../core/page.dart';
import '../../core/theme.dart';
import '../missions/domain/mission.dart';
import '../progress/domain/game.dart';
import '../progress/ui/game_controller.dart';
import 'recipes.dart';

/// Lo que se evita, guardado como «gluten,lactosa».
Set<String> noteSet(GameState game, String key) =>
    game.note(key).split(',').where((v) => v.isNotEmpty).toSet();

Future<void> toggleNote(WidgetRef ref, String key, String value) {
  HapticFeedback.selectionClick();
  return ref.read(gameProvider.notifier).apply((g) {
    final set = noteSet(g, key);
    if (!set.remove(value)) set.add(value);
    return g.setNote(key, set.join(','));
  });
}

void openPage(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

Widget recipeCard(BuildContext context, Recipe r, [String? extra]) => Padding(
  padding: const EdgeInsets.only(bottom: 10),
  child: Card(
    child: ListTile(
      onTap: () => openPage(context, RecipePage(r)),
      leading: Text(
        foods[r.ingredients.first]!.emoji,
        style: const TextStyle(fontSize: 30),
      ),
      title: Text(r.name),
      subtitle: Text(
        extra ??
            '${mealLabels[r.meal]} · ${r.minutes} min${r.takeAway ? ' · para llevar' : ''}',
      ),
    ),
  ),
);

class RecipePage extends StatelessWidget {
  const RecipePage(this.recipe, {super.key});
  final Recipe recipe;
  @override
  Widget build(BuildContext context) => AthoxPage(
    eyebrow: '${mealLabels[recipe.meal]} · ${recipe.minutes} min',
    title: recipe.name,
    children: [
      Appear(
        child: Container(
          padding: const EdgeInsets.all(26),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFEFE7D6),
          ),
          child: SizedBox(
            height: 150,
            child: Center(
              child: FittedBox(
                child: Text(
                  recipe.ingredients.map((i) => foods[i]!.emoji).join(' '),
                  style: const TextStyle(fontSize: 46),
                ),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 20),
      const Eyebrow('Necesitas', color: champagne),
      const SizedBox(height: 8),
      Text(recipe.ingredients.map((i) => foods[i]!.name).join(' · ')),
      const SizedBox(height: 20),
      const Eyebrow('Cómo se hace', color: champagne),
      for (final (i, step) in recipe.steps.indexed)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(
            '${i + 1}. $step',
            style: const TextStyle(fontSize: 16, height: 1.4),
          ),
        ),
      const SizedBox(height: 22),
      const Text(
        'Si tienes alergia, revisa siempre las etiquetas. Cuidado con '
        'cuchillos y fuego.',
        style: TextStyle(color: athoxMuted, fontSize: 13),
      ),
    ],
  );
}

class RecipesPage extends ConsumerStatefulWidget {
  const RecipesPage({super.key});
  @override
  ConsumerState<RecipesPage> createState() => _RecipesPageState();
}

class _RecipesPageState extends ConsumerState<RecipesPage> {
  Meal? _meal;
  final _filters = <String>{};

  @override
  Widget build(BuildContext context) {
    final avoid = noteSet(ref.watch(gameProvider), 'diet');
    final list = recipes.where(
      (r) =>
          r.allowed(avoid) &&
          (_meal == null || r.meal == _meal) &&
          (!_filters.contains('fast') || r.minutes <= 10) &&
          (!_filters.contains('noOven') || !r.oven) &&
          (!_filters.contains('away') || r.takeAway),
    );
    Widget chip(String label, bool on, VoidCallback tap) => FilterChip(
      label: Text(label),
      selected: on,
      onSelected: (_) => setState(tap),
    );
    return AthoxPage(
      eyebrow: 'Fáciles y baratas',
      title: 'Recetas',
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final m in Meal.values)
              chip(
                mealLabels[m]!,
                _meal == m,
                () => _meal = _meal == m ? null : m,
              ),
            for (final (id, label) in const [
              ('fast', 'En 10 minutos'),
              ('noOven', 'Sin horno'),
              ('away', 'Para llevar'),
            ])
              chip(label, _filters.contains(id), () {
                if (!_filters.remove(id)) _filters.add(id);
              }),
          ],
        ),
        const SizedBox(height: 14),
        for (final r in list) recipeCard(context, r),
        if (list.isEmpty)
          const Text(
            'Nada con esos filtros.',
            style: TextStyle(color: athoxMuted),
          ),
      ],
    );
  }
}

class FridgePage extends ConsumerWidget {
  const FridgePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final avoid = noteSet(game, 'diet');
    final have = noteSet(game, 'fridge');
    final matches = cookWith(have, avoid);
    return AthoxPage(
      eyebrow: 'Marca lo que hay',
      title: '¿Qué tengo en la nevera?',
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final e in foods.entries)
              if (e.value.has.intersection(avoid).isEmpty)
                FilterChip(
                  label: Text('${e.value.emoji} ${e.value.name}'),
                  selected: have.contains(e.key),
                  onSelected: (_) => toggleNote(ref, 'fridge', e.key),
                ),
          ],
        ),
        const SizedBox(height: 18),
        if (matches.isEmpty)
          const Text(
            'Marca algo y te propongo platos.',
            style: TextStyle(color: athoxMuted),
          ),
        for (final (r, missing) in matches.take(8))
          recipeCard(
            context,
            r,
            missing.isEmpty
                ? 'Lo tienes todo · ${r.minutes} min'
                : 'Te falta: ${missing.map((i) => foods[i]!.name.toLowerCase()).join(', ')}',
          ),
      ],
    );
  }
}

class PlatePage extends ConsumerStatefulWidget {
  const PlatePage({super.key});
  @override
  ConsumerState<PlatePage> createState() => _PlatePageState();
}

class _PlatePageState extends ConsumerState<PlatePage> {
  final _plate = <String>[];

  @override
  Widget build(BuildContext context) {
    final avoid = noteSet(ref.watch(gameProvider), 'diet');
    return AthoxPage(
      eyebrow: 'Sin números',
      title: 'Monta tu plato',
      children: [
        Center(
          child: Container(
            width: 250,
            height: 250,
            padding: const EdgeInsets.all(30),
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFEFE7D6),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: 180,
                child: Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    for (final id in _plate)
                      GestureDetector(
                        onTap: () => setState(() => _plate.remove(id)),
                        child: Text(
                          foods[id]!.emoji,
                          style: const TextStyle(fontSize: 38),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          plateAdvice(_plate),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 17),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: [
            for (final e in foods.entries)
              if (e.value.has.intersection(avoid).isEmpty)
                ActionChip(
                  label: Text('${e.value.emoji} ${e.value.name}'),
                  onPressed: _plate.contains(e.key) || _plate.length >= 8
                      ? null
                      : () {
                          HapticFeedback.selectionClick();
                          setState(() => _plate.add(e.key));
                        },
                ),
          ],
        ),
      ],
    );
  }
}

class MenuPage extends ConsumerWidget {
  const MenuPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final monday = weekStart(DateTime.now());
    final week = monday.difference(DateTime.utc(2024)).inDays ~/ 7;
    // Los cambios a mano solo valen para su semana: «semana:hueco=veces».
    final shift = <int, int>{
      for (final part in noteSet(game, 'menu'))
        if (part.startsWith('$week:'))
          int.parse(part.split(':')[1].split('=')[0]): int.parse(
            part.split('=')[1],
          ),
    };
    final menu = weekMenu(noteSet(game, 'diet'), week, shift);
    final needed = <String>{
      for (final (a, b) in menu) ...[...?a?.ingredients, ...?b?.ingredients],
    };
    final bought = noteSet(game, 'bought$week');
    Future<void> change(int slot) {
      final next = {...shift, slot: (shift[slot] ?? 0) + 1};
      return ref
          .read(gameProvider.notifier)
          .apply(
            (g) => g.setNote(
              'menu',
              [
                for (final e in next.entries) '$week:${e.key}=${e.value}',
              ].join(','),
            ),
          );
    }

    Widget meal(Recipe? r, String label, int slot) => r == null
        ? Text('$label: sin opciones con tus filtros')
        : Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => openPage(context, RecipePage(r)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text('$label · ${r.name}'),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Cambiar',
                onPressed: () => change(slot),
                icon: const Icon(CupertinoIcons.arrow_2_circlepath, size: 18),
              ),
            ],
          );

    const days = [
      'Lunes',
      'Martes',
      'Miércoles',
      'Jueves',
      'Viernes',
      'Sábado',
      'Domingo',
    ];
    return AthoxPage(
      eyebrow: 'Sin pensar cada día',
      title: 'Menú semanal',
      children: [
        for (final (d, (lunch, dinner)) in menu.indexed)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow(days[d], color: champagne),
                  meal(lunch, 'Comida', d * 2),
                  meal(dinner, 'Cena', d * 2 + 1),
                ],
              ),
            ),
          ),
        const SizedBox(height: 14),
        const Eyebrow('Lista de la compra', color: champagne),
        for (final id in needed)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: bought.contains(id),
            onChanged: (_) => toggleNote(ref, 'bought$week', id),
            title: Text('${foods[id]!.emoji} ${foods[id]!.name}'),
          ),
      ],
    );
  }
}

class RainbowPage extends ConsumerWidget {
  const RainbowPage({super.key});
  static const goal = 8;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final now = DateTime.now();
    final week = dayKey(weekStart(now));
    final eaten = noteSet(game, 'rainbow$week');
    return AthoxPage(
      eyebrow: 'Come de colores',
      title: 'Arcoíris semanal',
      children: [
        Text(
          '${eaten.length} de $goal distintos esta semana',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w200),
        ),
        const SizedBox(height: 14),
        GlowBar(
          value: (eaten.length / goal).clamp(0, 1).toDouble(),
          height: 12,
          colors: const [
            Color(0xFFE5484D),
            Color(0xFFF5B83D),
            Color(0xFF3FB56B),
            Color(0xFF8A5CF6),
          ],
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 8,
          children: [
            for (final e in foods.entries)
              if (e.value.group == Group.fruta ||
                  e.value.group == Group.verdura)
                FilterChip(
                  label: Text('${e.value.emoji} ${e.value.name}'),
                  selected: eaten.contains(e.key),
                  onSelected: (_) async {
                    await toggleNote(ref, 'rainbow$week', e.key);
                    if (noteSet(
                          ref.read(gameProvider),
                          'rainbow$week',
                        ).length >=
                        goal) {
                      await ref
                          .read(gameProvider.notifier)
                          .apply(
                            (g) =>
                                g.reward('rainbow', 20, LifeStat.health, now),
                          );
                    }
                  },
                ),
          ],
        ),
      ],
    );
  }
}

class DietPage extends ConsumerWidget {
  const DietPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final avoid = noteSet(ref.watch(gameProvider), 'diet');
    return AthoxPage(
      eyebrow: 'Para proponerte bien',
      title: 'Alergias y gustos',
      children: [
        for (final d in diets)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(dietLabels[d]!),
            value: avoid.contains(d),
            onChanged: (_) => toggleNote(ref, 'diet', d),
          ),
        const Text(
          'Sirve para filtrar recetas. No sustituye leer las etiquetas, y una '
          'alergia la tiene que confirmar un médico.',
          style: TextStyle(color: athoxMuted, fontSize: 13),
        ),
      ],
    );
  }
}

const _moments = [
  (
    'Antes de un examen',
    'Desayuna algo con pan o avena y algo de proteína. Lleva agua. Las bebidas energéticas te aceleran y luego te dejan sin concentración.',
  ),
  (
    'Antes de entrenar',
    'Una hora antes, fruta o un bocadillo pequeño. Bebe agua antes, durante y después.',
  ),
  (
    'Después de entrenar',
    'Comida normal con proteína y arroz, pasta o patata. No hacen falta batidos caros.',
  ),
  (
    'Para dormir bien',
    'Cena ligera al menos una hora antes. Sin cafeína desde media tarde.',
  ),
  (
    'Cuando hay ansia de picar',
    'Primero un vaso de agua. Si es hambre, fruta, yogur o pan. Comer algo rico de vez en cuando está bien.',
  ),
];

class EnergyPage extends StatelessWidget {
  const EnergyPage({super.key});
  @override
  Widget build(BuildContext context) => AthoxPage(
    eyebrow: 'Según el momento',
    title: 'Energía',
    children: [
      for (final (i, (title, body)) in _moments.indexed)
        Appear(
          order: i,
          child: Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(title),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(body),
              ),
            ),
          ),
        ),
    ],
  );
}
