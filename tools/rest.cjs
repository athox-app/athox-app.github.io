const fs = require("fs");
const read = (p) => fs.readFileSync(p, "utf8").replace(/\r/g, "");
function ed(p, pairs) {
  let s = read(p);
  for (const [a, b] of pairs) {
    const hit = typeof a === "string" ? s.includes(a) : a.test(s);
    if (!hit) throw new Error(p + " :: " + a);
    s = s.replace(a, () => b);
  }
  fs.writeFileSync(p, s);
}
const imports = (p, list) =>
  ed(p, [["import ", list.map((i) => `import '${i}';\n`).join("") + "import "]]);

const today = "lib/features/progress/ui/today_page.dart";
ed(today, [[/item\(\s*CharacterCard\(/, "item(const Hub()),\n      const SizedBox(height: 22),\n      item(\n        CharacterCard("]]);
imports(today, ["hub.dart"]);

const prof = "lib/features/profile/ui/profile_page.dart";
ed(prof, [[/const SizedBox\(height: 20\),\s*Appear\(child: ProgressCard\(game: game\)\),/, "const SizedBox(height: 20),\n        const Eyebrow('Estilo de la app'),\n        const SizedBox(height: 10),\n        Segmented<bool>(\n          options: const [(false, 'Clásico'), (true, 'Cristal')],\n          value: game.glass,\n          onChanged: (on) => ref.read(gameProvider.notifier).setGlass(on),\n        ),\n        const SizedBox(height: 14),\n        OutlinedButton.icon(\n          onPressed: () => context.push('/account'),\n          icon: const Icon(CupertinoIcons.person_crop_circle),\n          label: const Text('Mi cuenta'),\n        ),\n        const SizedBox(height: 20),\n        Appear(child: ProgressCard(game: game)),"]]);
if (!read(prof).includes("core/luxe.dart")) imports(prof, ["../../../core/luxe.dart"]);

const q = "lib/features/onboarding/ui/onboarding_page.dart";
ed(q, [[/hintText: '¿Cómo te llamas\?',[\s\S]*?\n          \),\n(?=        \],)/, "$&"]]);
let s = read(q);
const m = s.match(/hintText: '¿Cómo te llamas\?',[\s\S]*?\n          \),\n(?=        \],)/);
const at = m.index + m[0].length;
s = s.slice(0, at) +
  "          // Para quien cambia de móvil.\n          if (widget.onDone == null && ref.watch(cloudProvider) != null)\n            TextButton(\n              onPressed: () => Navigator.of(context).push(\n                MaterialPageRoute<void>(builder: (_) => const AccountPage()),\n              ),\n              child: const Text(\n                'Ya tengo cuenta',\n                style: TextStyle(color: champagne),\n              ),\n            ),\n" +
  s.slice(at);
fs.writeFileSync(q, s.replace(/\n\$&/g, ""));
imports(q, ["../../social/account_page.dart", "../../social/cloud.dart"]);

ed("android/app/src/main/AndroidManifest.xml", [["    <uses-permission android:name=\"android.permission.POST_NOTIFICATIONS\"/>", "    <uses-permission android:name=\"android.permission.INTERNET\"/>\n    <uses-permission android:name=\"android.permission.POST_NOTIFICATIONS\"/>"]]);

const arb = "lib/l10n/app_es.arb";
const j = JSON.parse(read(arb));
j.privacyBody = "Tus datos se guardan en este dispositivo. Sin anuncios ni seguimiento. La cuenta es opcional: si inicias sesión, se guarda en internet una copia de tu correo, tu nombre y tu progreso, y tus amigos ven tu nombre, personaje y XP semanal. El diario de ánimo nunca sale del móvil. Puedes borrar tu cuenta cuando quieras.";
fs.writeFileSync(arb, JSON.stringify(j, null, 2) + "\n");

ed("test/screens_test.dart", [
  [/'\/shop',\n      \]\) \{/, "'/shop',\n        '/focus',\n        '/room',\n        '/mood',\n        '/challenges',\n        '/league',\n        '/account',\n      ]) {"],
  [/      \/\/ El cofre: tres toques/, "      // El estilo cristal no rompe ninguna pantalla.\n      final container = ProviderScope.containerOf(\n        tester.element(find.byType(AppShell)),\n      );\n      await container.read(gameProvider.notifier).setGlass(true);\n      for (final route in ['/', '/missions', '/profile']) {\n        router.go(route);\n        await tester.pumpAndSettle();\n        await shot('cristal-${route.length > 1 ? route.substring(1) : 'hoy'}');\n      }\n      for (final route in ['/challenges', '/shop']) {\n        router.push(route);\n        await tester.pumpAndSettle();\n        await shot('cristal-${route.substring(1)}');\n        router.pop();\n        await tester.pumpAndSettle();\n      }\n\n      // El cofre: tres toques"],
]);
ed("test/extras_test.dart", [["  test('el jefe solo", "  test('foco con tope, retos, muebles y ánimo que no se sube', () {\n    final day = DateTime(2026, 1, 1, 10);\n    var game = GameState(bonus: 100).focus(60, LifeStat.mind, day);\n    game = game.focus(90, LifeStat.mind, day.add(const Duration(hours: 1)));\n    expect(game.xp, GameState.focusCap);\n    game = game.checkChallenge('read', day).checkChallenge('read', day);\n    game = game.checkChallenge('read', day);\n    expect(game.challenges['read'], hasLength(1));\n    game = game.buy('room_bed').buy('room_bed').withMood(5, day);\n    expect(game.owned, ['room_bed']);\n    final copy = GameState.fromJson(game.toJson());\n    expect(copy.moods.values.single, 5);\n    expect(copy.challenges['read'], hasLength(1));\n    expect(game.restoredFrom(GameState()).moods, game.moods);\n  });\n\n  test('el jefe solo"]]);
console.log("ok");
