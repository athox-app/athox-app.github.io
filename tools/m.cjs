const fs = require("fs");
const read = (p) => fs.readFileSync(p, "utf8").replace(/\r/g, "");
function ed(p, pairs) {
  let s = read(p);
  for (const [a, b] of pairs) {
    if (!s.includes(a)) throw new Error(p + " :: " + a);
    s = s.replace(a, () => b);
  }
  fs.writeFileSync(p, s);
}
function cut(p, start, end, text) {
  const s = read(p), a = s.indexOf(start), b = s.indexOf(end, a);
  if (a < 0 || b < 0) throw new Error(p + " :: " + start);
  fs.writeFileSync(p, s.slice(0, a) + text + s.slice(b));
}

const profile = "lib/features/onboarding/domain/profile.dart";
cut(profile, "/// Misiones hechas a medida", "  final areas = profile.areas", `const _weekly = {
  LifeStat.health: ('🥾', 'Una sesión larga de ejercicio'),
  LifeStat.mind: ('🧠', 'Terminar un capítulo o una lección'),
  LifeStat.social: ('☕', 'Quedar con alguien'),
  LifeStat.money: ('🏦', 'Apartar un ahorro'),
  LifeStat.creativity: ('✨', 'Terminar algo y enseñarlo'),
};
const _challenges = {
  'start': 'Reto: 5 minutos de lo que más pospones',
  'keep': 'Reto: deja hoy preparado lo de mañana',
  'phone': 'Reto: una hora con el móvil en otra habitación',
  'time': 'Reto: apunta en qué se te va un día entero',
};

/// El plan completo: misiones del día, un objetivo semanal por área y un reto
/// contra lo que más te frena.
List<Interest> planFor(PlayerProfile profile) {
  final areas = profile.areas.isEmpty ? [LifeStat.health] : profile.areas;
  return [
    ..._routine(profile),
    for (final area in areas)
      Interest(
        'week-\${area.name}',
        _weekly[area]!.$1,
        '',
        area,
        _weekly[area]!.$2,
        Cadence.weekly,
        Difficulty.medium,
      ),
    if (_challenges[profile.obstacle] case final challenge?)
      Interest(
        'challenge',
        '🎯',
        '',
        areas.first,
        challenge,
        Cadence.once,
        Difficulty.ambitious,
      ),
  ];
}

/// El plan como misiones. El id sale del título para que no se dupliquen.
List<Mission> missionsFor(PlayerProfile profile) => [
  for (final idea in planFor(profile))
    Mission(
      id: 'plan:\${idea.mission}',
      title: idea.mission,
      stat: idea.stat,
      cadence: idea.cadence,
      difficulty: idea.difficulty,
    ),
];

/// Primero lo que le gusta dentro de lo que quiere mejorar; cada área elegida
/// recibe al menos una. Poco tiempo, pocas misiones.
List<Interest> _routine(PlayerProfile profile) {
  final limit = profile.minutes <= 15
      ? 3
      : profile.minutes <= 40
      ? 4
      : 6;
`);
ed(profile, [
  ["      final liked = profile.interests.contains(queue[round].id);\n      if (round == 0 || liked) plan.add(queue[round]);", "      plan.add(queue[round]);"],
]);

ed("lib/features/missions/domain/mission.dart", [
  ["  Map<String, dynamic> toJson() => {\n    'id': id,\n    'title'", "  Mission restore() => Mission(\n    id: id,\n    title: title,\n    stat: stat,\n    cadence: cadence,\n    difficulty: difficulty,\n  );\n  Map<String, dynamic> toJson() => {\n    'id': id,\n    'title'"],
]);

cut("lib/features/progress/domain/game.dart", "  /// Guarda el test y añade su plan", "  GameState redeem(", `  /// Guarda el test y deja activas exactamente las misiones del plan. Las que
  /// ya existían (por título) conservan su historial.
  GameState onboard(PlayerProfile profile, List<Mission> plan) {
    final wanted = plan.map((m) => m.title).toSet();
    final kept = <String>{};
    final synced = [
      for (final m in missions)
        wanted.contains(m.title) && kept.add(m.title)
            ? m.restore()
            : m.archive(),
    ];
    return plan
        .where((m) => !kept.contains(m.title))
        .fold(
          _with(profile: profile, missions: synced),
          (game, m) => game.add(m),
        );
  }

`);

const q = "lib/features/onboarding/ui/onboarding_page.dart";
cut(q, "    final stamp = DateTime.now()", "      HapticFeedback.heavyImpact();", `    try {
      await ref
          .read(gameProvider.notifier)
          .setProfile(_profile, missionsFor(_profile));
`);
ed(q, [
  ["        for (final (i, idea) in planFor(_profile).indexed)\n          Appear(\n            order: 3 + i,", "        for (final (i, idea) in planFor(_profile).indexed)\n          Appear(\n            order: 3 + math.min(i, 6),"],
]);
let s = read(q);
if (!s.includes("domain/mission.dart")) throw new Error("import");
if (!/\bMission\b/.test(s.replace(/import[^\n]*\n/g, "")) && !s.includes("LifeStat")) fs.writeFileSync(q, s.replace("import '../../missions/domain/mission.dart';\n", ""));

// Las misiones ya no se crean ni se archivan a mano.
fs.unlinkSync("lib/features/missions/ui/mission_editor.dart");
fs.unlinkSync("lib/features/missions/ui/suggestions_page.dart");
ed("lib/app.dart", [
  ["import 'features/missions/ui/mission_editor.dart';\n", ""],
  ["import 'features/missions/ui/suggestions_page.dart';\n", ""],
]);
s = read("lib/app.dart");
s = s.replace(/\n\s*GoRoute\(path: '\/(suggest|new)', builder: [^\n]*\),/g, "");
fs.writeFileSync("lib/app.dart", s);

cut("lib/features/missions/ui/missions_page.dart", "        FilledButton.icon(\n", "        Segmented<Cadence?>(", "");
const mp = "lib/features/missions/ui/missions_page.dart";
if (!read(mp).includes("context.")) ed(mp, [["import 'package:go_router/go_router.dart';\n", ""]]);
if (!read(mp).includes("CupertinoIcons")) ed(mp, [["import 'package:flutter/cupertino.dart';\n", ""]]);

const today = "lib/features/progress/ui/today_page.dart";
cut(today, "    Widget suggest() =>", "    var order = 0;", "");
cut(today, "                const SizedBox(height: 18),\n                suggest(),", "              ],\n            ),\n          ),\n        ),", `                const SizedBox(height: 18),
                Pressable(
                  child: FilledButton(
                    onPressed: () => context.push('/quiz'),
                    child: const Text('Hacer mi test'),
                  ),
                ),
`);
cut(today, "        const SizedBox(height: 14),\n        create(l.newMission),", "        if (done.isNotEmpty) ...[", "");
if (!read(today).includes("CupertinoIcons")) ed(today, [["import 'package:flutter/cupertino.dart';\n", ""]]);

const tile = "lib/features/missions/ui/mission_tile.dart";
cut(tile, "  Future<void> _archive() async {", "  @override\n  Widget build", "");
cut(tile, "                PopupMenuButton<String>(", "              ],\n            ),\n            const SizedBox(height: 12),", "");

const ctl = "lib/features/progress/ui/game_controller.dart";
s = read(ctl);
s = s.replace(/\n  Future<void> (add|addAll|archive)\([^\n]*=>\s*_commit\([^;]*;/g, "");
fs.writeFileSync(ctl, s);

ed("lib/main.dart", [
  ["    repository\n        .load(); // Validate before entering the app, never overwrite unreadable data.\n", "    // Validate before entering the app, never overwrite unreadable data.\n    final game = repository.load();\n    // Pone al día las misiones de quien ya hizo el test.\n    final profile = game.profile;\n    if (profile != null) {\n      await repository.save(game.onboard(profile, missionsFor(profile)));\n    }\n"],
  ["import 'features/onboarding/ui/onboarding_page.dart';\n", "import 'features/onboarding/domain/profile.dart';\nimport 'features/onboarding/ui/onboarding_page.dart';\n"],
]);

const arb = "lib/l10n/app_es.arb";
const j = JSON.parse(read(arb));
j.emptyBody = "Haz el test y prepararemos tus misiones.";
j.missionListSubtitle = "Preparadas para ti según tu test.";
fs.writeFileSync(arb, JSON.stringify(j, null, 2) + "\n");

cut("test/app_test.dart", "    final repository = MemoryRepository();\n", "    await scrollTo(tester, find.text('Completar'));\n    final hold", `    final repository = MemoryRepository()
      ..game = GameState(
        missions: [mission(id: 'big', difficulty: Difficulty.ambitious)],
      );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [repositoryProvider.overrideWithValue(repository)],
        child: const AthoxApp(),
      ),
    );
    await tester.pumpAndSettle();
`);
ed("test/app_test.dart", [["'crear, completar,", "'completar,"]]);
ed("test/extras_test.dart", [
  ["    expect(plan.length, lessThanOrEqualTo(3));", "    expect(plan.where((i) => i.cadence == Cadence.daily), isNotEmpty);\n    expect(plan.where((i) => i.id.startsWith('week-')), hasLength(2));"],
  ["    final missions = [\n      for (final i in plan)\n        Mission(\n          id: i.id,\n          title: i.mission,\n          stat: i.stat,\n          cadence: i.cadence,\n          difficulty: i.difficulty,\n        ),\n    ];", "    final missions = missionsFor(profile);"],
]);
console.log("ok");
