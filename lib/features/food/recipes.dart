/// Lo que puede haber en casa. El grupo sirve para montar el plato.
enum Group { verdura, fruta, proteina, energia, otro }

class Food {
  const Food(this.name, this.emoji, this.group, [this.has = const {}]);
  final String name, emoji;
  final Group group;

  /// Alérgenos o motivos por los que alguien no lo toma.
  final Set<String> has;
}

const foods = {
  'huevo': Food('Huevos', '🥚', Group.proteina, {'huevo'}),
  'pollo': Food('Pollo', '🍗', Group.proteina, {'carne'}),
  'atun': Food('Atún', '🐟', Group.proteina, {'pescado'}),
  'lentejas': Food('Lentejas', '🫘', Group.proteina),
  'garbanzos': Food('Garbanzos', '🧆', Group.proteina),
  'yogur': Food('Yogur', '🥛', Group.proteina, {'lactosa'}),
  'queso': Food('Queso', '🧀', Group.proteina, {'lactosa'}),
  'leche': Food('Leche', '🥛', Group.proteina, {'lactosa'}),
  'nueces': Food('Nueces', '🌰', Group.otro, {'frutos secos'}),
  'arroz': Food('Arroz', '🍚', Group.energia),
  'pasta': Food('Pasta', '🍝', Group.energia, {'gluten'}),
  'pan': Food('Pan', '🍞', Group.energia, {'gluten'}),
  'avena': Food('Avena', '🌾', Group.energia, {'gluten'}),
  'patata': Food('Patata', '🥔', Group.energia),
  'tomate': Food('Tomate', '🍅', Group.verdura),
  'lechuga': Food('Lechuga', '🥬', Group.verdura),
  'zanahoria': Food('Zanahoria', '🥕', Group.verdura),
  'cebolla': Food('Cebolla', '🧅', Group.verdura),
  'pimiento': Food('Pimiento', '🫑', Group.verdura),
  'brocoli': Food('Brócoli', '🥦', Group.verdura),
  'calabacin': Food('Calabacín', '🥒', Group.verdura),
  'espinacas': Food('Espinacas', '🍃', Group.verdura),
  'platano': Food('Plátano', '🍌', Group.fruta),
  'manzana': Food('Manzana', '🍎', Group.fruta),
  'fresa': Food('Fresas', '🍓', Group.fruta),
  'naranja': Food('Naranja', '🍊', Group.fruta),
  'uva': Food('Uvas', '🍇', Group.fruta),
  'kiwi': Food('Kiwi', '🥝', Group.fruta),
  'aguacate': Food('Aguacate', '🥑', Group.otro),
  'aceite': Food('Aceite de oliva', '🫒', Group.otro),
};

const diets = [
  'gluten',
  'lactosa',
  'frutos secos',
  'huevo',
  'pescado',
  'carne',
];
const dietLabels = {
  'gluten': 'Sin gluten',
  'lactosa': 'Sin lactosa',
  'frutos secos': 'Sin frutos secos',
  'huevo': 'Sin huevo',
  'pescado': 'Sin pescado',
  'carne': 'Sin carne',
};

enum Meal { desayuno, comida, merienda, cena }

const mealLabels = {
  Meal.desayuno: 'Desayuno',
  Meal.comida: 'Comida',
  Meal.merienda: 'Merienda',
  Meal.cena: 'Cena',
};

class Recipe {
  const Recipe(
    this.name,
    this.meal,
    this.minutes,
    this.ingredients,
    this.steps, {
    this.oven = false,
    this.takeAway = false,
  });
  final String name;
  final Meal meal;
  final int minutes;
  final List<String> ingredients, steps;
  final bool oven, takeAway;

  bool allowed(Set<String> avoid) =>
      ingredients.every((i) => foods[i]!.has.intersection(avoid).isEmpty);
}

const recipes = [
  Recipe(
    'Avena con plátano',
    Meal.desayuno,
    5,
    ['avena', 'leche', 'platano'],
    [
      'Calienta la leche con 4 cucharadas de avena 2 minutos.',
      'Remueve y pon el plátano en rodajas.',
    ],
  ),
  Recipe(
    'Tostada con tomate',
    Meal.desayuno,
    5,
    ['pan', 'tomate', 'aceite'],
    ['Tuesta el pan.', 'Ralla el tomate encima y añade un chorro de aceite.'],
  ),
  Recipe(
    'Yogur con fruta y nueces',
    Meal.desayuno,
    3,
    ['yogur', 'fresa', 'nueces'],
    ['Echa el yogur en un bol.', 'Añade las fresas cortadas y las nueces.'],
    takeAway: true,
  ),
  Recipe(
    'Revuelto de desayuno',
    Meal.desayuno,
    8,
    ['huevo', 'aceite', 'tomate'],
    [
      'Bate los huevos.',
      'Cuájalos a fuego bajo removiendo y sirve con tomate.',
    ],
  ),
  Recipe(
    'Batido de fresa y plátano',
    Meal.desayuno,
    4,
    ['leche', 'fresa', 'platano'],
    ['Tritura todo junto y bébelo al momento.'],
  ),
  Recipe(
    'Bol de fruta y aguacate',
    Meal.desayuno,
    6,
    ['platano', 'kiwi', 'aguacate'],
    ['Corta la fruta y el aguacate y mézclalo en un bol.'],
    takeAway: true,
  ),
  Recipe(
    'Arroz con pollo y verduras',
    Meal.comida,
    30,
    ['arroz', 'pollo', 'pimiento', 'cebolla', 'aceite'],
    [
      'Sofríe la cebolla y el pimiento.',
      'Añade el pollo en trozos hasta que no quede rosa por dentro.',
      'Echa el arroz y el doble de agua. Cuece 18 minutos.',
    ],
    takeAway: true,
  ),
  Recipe(
    'Lentejas rápidas',
    Meal.comida,
    20,
    ['lentejas', 'zanahoria', 'cebolla', 'aceite'],
    [
      'Sofríe cebolla y zanahoria picadas.',
      'Añade lentejas cocidas de bote y un vaso de agua. 10 minutos.',
    ],
    takeAway: true,
  ),
  Recipe(
    'Pasta con tomate y atún',
    Meal.comida,
    15,
    ['pasta', 'atun', 'tomate', 'aceite'],
    ['Cuece la pasta.', 'Saltea el tomate, añade el atún y mezcla.'],
    takeAway: true,
  ),
  Recipe(
    'Ensalada de garbanzos',
    Meal.comida,
    10,
    ['garbanzos', 'tomate', 'lechuga', 'aceite'],
    [
      'Lava los garbanzos de bote.',
      'Mezcla con la verdura troceada y el aliño.',
    ],
    takeAway: true,
  ),
  Recipe(
    'Pollo al horno con patatas',
    Meal.comida,
    50,
    ['pollo', 'patata', 'cebolla', 'aceite'],
    [
      'Corta patatas y cebolla en láminas y ponlas en la bandeja.',
      'Coloca el pollo encima, aceite y sal.',
      'Horno a 190 °C unos 40 minutos, hasta que no quede rosa. Pide ayuda si no lo has usado nunca.',
    ],
    oven: true,
  ),
  Recipe(
    'Arroz con huevo y tomate',
    Meal.comida,
    22,
    ['arroz', 'huevo', 'tomate', 'aceite'],
    ['Cuece el arroz.', 'Haz el huevo a la plancha y sirve con tomate.'],
  ),
  Recipe(
    'Bocadillo completo',
    Meal.merienda,
    5,
    ['pan', 'queso', 'tomate'],
    ['Abre el pan y rellénalo.'],
    takeAway: true,
  ),
  Recipe(
    'Manzana con nueces',
    Meal.merienda,
    2,
    ['manzana', 'nueces'],
    ['Corta la manzana y acompáñala con un puñado de nueces.'],
    takeAway: true,
  ),
  Recipe(
    'Macedonia',
    Meal.merienda,
    8,
    ['naranja', 'kiwi', 'uva', 'manzana'],
    ['Corta la fruta y riégala con el zumo de la naranja.'],
    takeAway: true,
  ),
  Recipe(
    'Palitos con hummus casero',
    Meal.merienda,
    10,
    ['garbanzos', 'aceite', 'zanahoria', 'pimiento'],
    [
      'Tritura garbanzos con aceite, sal y un poco de agua.',
      'Corta la verdura en palitos para mojar.',
    ],
    takeAway: true,
  ),
  Recipe(
    'Tortilla francesa con ensalada',
    Meal.cena,
    10,
    ['huevo', 'lechuga', 'tomate', 'aceite'],
    ['Bate 2 huevos y cuaja la tortilla.', 'Acompaña con ensalada.'],
  ),
  Recipe(
    'Crema de calabacín',
    Meal.cena,
    25,
    ['calabacin', 'cebolla', 'patata', 'aceite'],
    [
      'Rehoga la cebolla, añade calabacín y patata.',
      'Cubre con agua, cuece 20 minutos y tritura.',
    ],
    takeAway: true,
  ),
  Recipe(
    'Brócoli con patata y atún',
    Meal.cena,
    20,
    ['brocoli', 'patata', 'atun', 'aceite'],
    ['Cuece la patata y el brócoli.', 'Añade el atún y un chorro de aceite.'],
  ),
  Recipe(
    'Espinacas con garbanzos',
    Meal.cena,
    15,
    ['espinacas', 'garbanzos', 'aceite'],
    ['Saltea las espinacas.', 'Añade garbanzos de bote y deja 5 minutos.'],
  ),
  Recipe(
    'Pollo a la plancha con pimientos',
    Meal.cena,
    20,
    ['pollo', 'pimiento', 'cebolla', 'pan', 'aceite'],
    [
      'Saltea pimiento y cebolla.',
      'Haz el pollo en filetes finos hasta que no quede rosa.',
    ],
  ),
  Recipe(
    'Ensalada de arroz',
    Meal.cena,
    25,
    ['arroz', 'zanahoria', 'tomate', 'garbanzos', 'aceite'],
    ['Cuece el arroz y enfríalo.', 'Mezcla con la verdura y los garbanzos.'],
    takeAway: true,
  ),
  Recipe(
    'Tostada de aguacate',
    Meal.cena,
    8,
    ['pan', 'aguacate', 'tomate'],
    ['Tuesta el pan, aplasta el aguacate y pon tomate.'],
  ),
];

/// Recetas ordenadas por lo poco que te falta.
List<(Recipe, List<String>)> cookWith(Set<String> have, Set<String> avoid) {
  final list = [
    for (final r in recipes)
      if (r.allowed(avoid) && r.ingredients.any(have.contains))
        (r, r.ingredients.where((i) => !have.contains(i)).toList()),
  ];
  return list..sort((a, b) {
    final missing = a.$2.length.compareTo(b.$2.length);
    return missing != 0 ? missing : a.$1.minutes.compareTo(b.$1.minutes);
  });
}

/// Comidas y cenas de la semana. `shift` cambia una elección concreta.
List<(Recipe?, Recipe?)> weekMenu(
  Set<String> avoid,
  int week,
  Map<int, int> shift,
) {
  final lunches = recipes
      .where((r) => r.meal == Meal.comida && r.allowed(avoid))
      .toList();
  final dinners = recipes
      .where((r) => r.meal == Meal.cena && r.allowed(avoid))
      .toList();
  Recipe? pick(List<Recipe> from, int i) =>
      from.isEmpty ? null : from[i % from.length];
  return [
    for (var d = 0; d < 7; d++)
      (
        pick(lunches, week + d + (shift[d * 2] ?? 0)),
        pick(dinners, week * 3 + d + (shift[d * 2 + 1] ?? 0)),
      ),
  ];
}

/// Lo que falta en el plato, en palabras.
String plateAdvice(Iterable<String> chosen) {
  final groups = {for (final id in chosen) foods[id]!.group};
  if (groups.isEmpty) return 'Toca alimentos para montar tu plato.';
  final missing = [
    if (!groups.contains(Group.verdura)) 'verdura',
    if (!groups.contains(Group.proteina)) 'algo de proteína',
    if (!groups.contains(Group.energia)) 'energía (arroz, pasta, pan o patata)',
  ];
  return missing.isEmpty
      ? '¡Plato completo! Te va a sostener toda la tarde.'
      : 'Le falta ${missing.join(' y ')}.';
}
