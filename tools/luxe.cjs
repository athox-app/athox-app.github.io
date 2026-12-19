const fs = require("fs");
const read = (p) => fs.readFileSync(p, "utf8").replace(/\r/g, "");
const write = (p, s) => fs.writeFileSync(p, s);
function ed(p, pairs) {
  let s = read(p);
  for (const [a, b] of pairs) {
    if (!s.includes(a)) throw new Error(p + " :: " + a);
    s = s.replace(a, () => b);
  }
  write(p, s);
}
function between(p, start, end, text) {
  const s = read(p);
  const a = s.indexOf(start);
  const b = s.indexOf(end, a);
  if (a < 0 || b < 0) throw new Error(p + " :: " + start);
  write(p, s.slice(0, a) + text + s.slice(b));
}

// Las tarjetas pasan a ser cristal sobrio: filo fino, sin neón.
const fx = "lib/core/fx.dart";
between(fx, "/// Tarjeta con borde degradado", "/// Barra con degradado", `/// Panel de cristal sobrio: filo fino y, si destaca, un reflejo champán.
class GlowCard extends StatelessWidget {
  const GlowCard({
    super.key,
    required this.child,
    this.glow = false,
    this.padding = const EdgeInsets.all(22),
    this.accent = athoxPurple,
  });
  final Widget child;
  final bool glow;
  final EdgeInsets padding;
  final Color accent;
  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 400),
    padding: const EdgeInsets.all(.8),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          glow ? const Color(0x99E9D9B6) : const Color(0x2EFFFFFF),
          const Color(0x0AFFFFFF),
          accent.withValues(alpha: glow ? .7 : .14),
        ],
      ),
    ),
    child: Material(
      type: MaterialType.transparency,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(17),
          color: const Color(0xE60B0B0E),
        ),
        child: child,
      ),
    ),
  );
}

`);
ed(fx, [
  ["      size.width * .85,\n      .34,", "      size.width * .85,\n      .2,"],
  ["      size.width * .75,\n      .2,", "      size.width * .75,\n      .1,"],
  ["    for (var i = 0; i < 26; i++) {", "    for (var i = 0; i < 12; i++) {"],
]);

write("lib/features/progress/ui/progress_card.dart", `import 'package:flutter/material.dart';
import '../../../core/labels.dart';
import '../../../core/luxe.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/extras.dart';
import '../domain/game.dart';

class ProgressCard extends StatelessWidget {
  const ProgressCard({super.key, required this.game});
  final GameState game;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final level = game.level;
    return MemberCard(
      level: l.level(level.level),
      title: l.levelTitle(titleIndex(level.level)),
      xpText: l.xpProgress(level.earned, level.required),
      remainingText: l.xpRemaining(level.required - level.earned),
      fraction: level.fraction,
    );
  }
}
`);

// Fichas: tres cifras finas separadas por líneas, sin cajas.
const dash = "lib/features/progress/ui/dashboard.dart";
between(dash, "    return Row(\n      children: [\n        _Tile(", "/// Los siete días", `    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border.symmetric(horizontal: BorderSide(color: hairline)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Row(
          children: [
            _Figure(streak, l.streakShort, semantics: l.streakDays(streak)),
            const SizedBox(height: 46, child: VerticalDivider(color: hairline)),
            _Figure(today.fold(0, (sum, c) => sum + c.xp), l.xpToday),
            const SizedBox(height: 46, child: VerticalDivider(color: hairline)),
            _Figure(today.length, l.doneShort),
          ],
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure(this.value, this.label, {this.semantics});
  final int value;
  final String label;
  final String? semantics;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Semantics(
      label: semantics,
      child: Column(
        children: [
          CountUp(
            value,
            style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w200),
          ),
          FittedBox(child: Eyebrow(label)),
        ],
      ),
    ),
  );
}

`);
ed(dash, [
  ["import 'package:flutter/cupertino.dart';\n", "import 'package:flutter/cupertino.dart';\nimport '../../../core/luxe.dart';\n"],
]);

// Misiones: filas editoriales y mantener pulsado.
const tile = "lib/features/missions/ui/mission_tile.dart";
ed(tile, [
  ["import '../../../core/labels.dart';\n", "import '../../../core/labels.dart';\nimport '../../../core/luxe.dart';\n"],
  [`                    FilledButton(
                      onPressed: _busy ? null : _complete,
                      child: Text(l.complete),
                    ),`, `                    HoldButton(
                      label: l.complete,
                      onDone: _busy ? null : _complete,
                    ),`],
  [`    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Pressable(
        child: GlowCard(
          accent: done ? athoxPurple : color,
          glow: done,
          padding: const EdgeInsets.all(16),
          child: Column(`, `    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: hairline)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Material(
          type: MaterialType.transparency,
          child: Column(`],
  [`                      borderRadius: BorderRadius.circular(done ? 24 : 15),
                      color: done ? athoxPurple : color.withValues(alpha: .18),`, `                      shape: BoxShape.circle,
                      color: done ? athoxPurple : Colors.transparent,
                      border: Border.all(
                        color: done ? champagne : color.withValues(alpha: .7),
                      ),`],
  [`                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x1AFFFFFF),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      '+\${l.xpAmount(m.difficulty.xp)}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),`, `                  Eyebrow('+\${l.xpAmount(m.difficulty.xp)}', color: champagne),`],
  [`            ],
          ),
        ),
      ),
    );
  }
}`, `            ],
          ),
        ),
    );
  }
}`],
]);

// Hoy: saludo, anillo del día y la tarjeta de socio.
const today = "lib/features/progress/ui/today_page.dart";
ed(today, [
  ["import '../../../core/fx.dart';\n", "import '../../../core/fx.dart';\nimport '../../../core/luxe.dart';\n"],
  ["      item(\n        Text(DateFormat.MMMMEEEEd('es').format(now), style: text.bodySmall),\n      ),", "      item(Eyebrow(DateFormat.MMMMEEEEd('es').format(now))),"],
  [`      item(ProgressCard(game: game)),
      const SizedBox(height: 14),`, `      item(ProgressCard(game: game)),
      const SizedBox(height: 34),
      if (active.isNotEmpty) ...[
        item(
          Center(
            child: DayRing(
              done: active.length - pending.length,
              total: active.length,
              label: l.today,
            ),
          ),
        ),
        const SizedBox(height: 30),
      ],`],
]);
between(today, "      item(\n        ShaderMask(", "      const SizedBox(height: 20),\n      if (active.isEmpty)", `      item(
        Text(
          l.yourNextLevel,
          style: text.headlineLarge?.copyWith(
            fontWeight: FontWeight.w200,
            height: 1.15,
          ),
        ),
      ),
`);

// Botones en píldora y champán.
ed("lib/core/theme.dart", [
  ["        minimumSize: const Size(48, 52),\n        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),\n      ),\n    ),\n    outlinedButtonTheme", "        minimumSize: const Size(48, 54),\n        shape: const StadiumBorder(),\n      ),\n    ),\n    outlinedButtonTheme"],
  ["        foregroundColor: Colors.white,\n        minimumSize: const Size(48, 52),\n        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),", "        foregroundColor: Colors.white,\n        minimumSize: const Size(48, 54),\n        side: const BorderSide(color: Color(0x55E9D9B6)),\n        shape: const StadiumBorder(),"],
]);

// El test mantiene pulsado como haría una persona.
ed("test/app_test.dart", [
  ["await tester.tap(find.text('Completar'));", "final hold = await tester.startGesture(\n      tester.getCenter(find.text('Completar')),\n    );\n    await tester.pump(const Duration(milliseconds: 200));\n    await tester.pump(const Duration(milliseconds: 800));\n    await hold.up();"],
]);
console.log("ok");
