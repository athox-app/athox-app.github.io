import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/character.dart';
import '../../../core/fx.dart';
import '../../../core/labels.dart';
import '../../../core/luxe.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../missions/domain/mission.dart';
import '../domain/extras.dart';
import 'boss_card.dart';
import 'game_controller.dart';

/// La pelea de la semana: cada misión cumplida es un golpe.
class BossPage extends ConsumerStatefulWidget {
  const BossPage({super.key});
  @override
  ConsumerState<BossPage> createState() => _BossPageState();
}

class _BossPageState extends ConsumerState<BossPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);
  int _round = -1;

  void _fight(int hits) {
    _c.duration = Duration(milliseconds: 800 * math.max(1, hits));
    _round = -1;
    _c.forward(from: 0);
  }

  List<int> _hits() {
    final week = weekStart(DateTime.now());
    return [
      for (final c in ref.read(gameProvider).completions)
        if (weekStart(DateTime.parse('${c.day}T00:00:00Z')) == week) c.xp,
    ];
  }

  @override
  void initState() {
    super.initState();
    _c.addListener(() {
      final hits = _hits().length;
      final round = (_c.value * hits).floor();
      if (round != _round && round < hits) {
        _round = round;
        HapticFeedback.mediumImpact();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _fight(_hits().length));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final game = ref.watch(gameProvider);
    final boss = WeeklyBoss.of(game, DateTime.now());
    final hits = _hits();
    final color = boss.beaten ? athoxPurple : bossColors[boss.index];
    return AmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(backgroundColor: Colors.transparent),
        body: SafeArea(
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, _) {
              final at = _c.value * hits.length;
              final index = math.min(at.floor(), hits.length - 1);
              final swing = at >= hits.length ? 0.0 : at - at.floor();
              final lunge = math.sin(swing * math.pi);
              final landed = hits
                  .take(at.floor())
                  .fold<int>(0, (a, b) => a + b);
              final left = math.max(0, WeeklyBoss.hp - landed);
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Eyebrow(l.weeklyBoss, color: color),
                    const SizedBox(height: 8),
                    Text(
                      l.bossName(boss.index),
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w200,
                      ),
                    ),
                    const SizedBox(height: 16),
                    GlowBar(
                      value: left / WeeklyBoss.hp,
                      colors: [color, Color.lerp(color, Colors.white, .5)!],
                      height: 14,
                    ),
                    const SizedBox(height: 8),
                    Text('$left / ${WeeklyBoss.hp} HP'),
                    Expanded(
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Align(
                            alignment: Alignment(-.9 + lunge * .9, .7),
                            child: CustomPaint(
                              size: const Size(150, 195),
                              painter: CharacterPainter(
                                formFor(game.xp),
                                swing,
                                lunge,
                                game.style,
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment(
                              .9 +
                                  (swing > .5 ? math.sin(swing * 40) * .06 : 0),
                              .3,
                            ),
                            child: CustomPaint(
                              size: const Size.square(160),
                              painter: MonsterPainter(
                                swing,
                                color,
                                left == 0,
                                swing > .5 ? (1 - swing) * 2 : 0,
                              ),
                            ),
                          ),
                          if (index >= 0 && swing > .45)
                            Align(
                              alignment: Alignment(.6, -.3 - swing * .4),
                              child: Text(
                                '-${hits[index]}',
                                style: const TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.w800,
                                  color: champagne,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Text(
                      hits.isEmpty
                          ? 'Aún no has dado ningún golpe. Cumple una misión.'
                          : left == 0
                          ? l.bossBeaten
                          : l.bossHp(left, boss.daysLeft),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    if (hits.isNotEmpty)
                      FilledButton(
                        onPressed: () => _fight(hits.length),
                        child: const Text('Repetir la pelea'),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
