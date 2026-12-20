import '../../../core/toast.dart';
import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/brand.dart';
import '../../../core/character.dart';
import '../../../core/fx.dart';
import '../../../core/luxe.dart';
import '../../missions/domain/mission.dart';
import '../domain/extras.dart';
import '../domain/game.dart';
import 'game_controller.dart';

/// Tu semana en una tarjeta que se puede compartir.
class WeekPage extends ConsumerStatefulWidget {
  const WeekPage({super.key});
  @override
  ConsumerState<WeekPage> createState() => _WeekPageState();
}

class _WeekPageState extends ConsumerState<WeekPage> {
  final _card = GlobalKey();

  Future<void> _share() async {
    final overlay = Overlay.of(context, rootOverlay: true);
    try {
      final box = _card.currentContext!.findRenderObject()!;
      final image = await (box as RenderRepaintBoundary).toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(data!.buffer.asUint8List(), mimeType: 'image/png'),
          ],
          fileNameOverrides: ['mi-semana-athox.png'],
          sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } catch (_) {
      showToast(overlay, 'No se ha podido compartir.', tone: Tone.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(gameProvider);
    final now = DateTime.now();
    final week = weekStart(now);
    final done = [
      for (final c in game.completions)
        if (weekStart(DateTime.parse('${c.day}T00:00:00Z')) == week) c,
    ];
    final form = decayedForm(game.xp, idleDays(game, now));
    final name = game.profile?.name ?? '';
    Widget figure(String value, String label) => Expanded(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Column(
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w100,
                ),
              ),
              Eyebrow(label),
            ],
          ),
        ),
      ),
    );
    return AmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(backgroundColor: Colors.transparent),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            children: [
              Appear(
                child: RepaintBoundary(
                  key: _card,
                  child: Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(36),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF241052),
                          Color(0xFF07060C),
                          Color(0xFF1B1610),
                        ],
                      ),
                    ),
                    child: Column(
                      children: [
                        const AthoxLogo(size: 26),
                        const SizedBox(height: 18),
                        Eyebrow(
                          name.isEmpty ? 'Mi semana' : 'La semana de $name',
                          color: champagne,
                        ),
                        const SizedBox(height: 12),
                        Character(form: form, height: 230, look: game.style),
                        const SizedBox(height: 10),
                        Text(
                          stageFor(form).$2,
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w200,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            figure(
                              '${done.where(GameState.isMission).length}',
                              'misiones',
                            ),
                            figure('${done.fold(0, (a, c) => a + c.xp)}', 'XP'),
                            figure('${game.streak(now).current}', 'racha'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _share,
                icon: const Icon(CupertinoIcons.share),
                label: const Text('Compartir mi semana'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
