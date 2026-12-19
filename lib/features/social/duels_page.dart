import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/character.dart';
import '../../core/fx.dart';
import '../../core/luxe.dart';
import '../../core/page.dart';
import '../../core/theme.dart';
import '../../core/toast.dart';
import '../missions/domain/mission.dart';
import '../progress/domain/cosmetics.dart';
import '../progress/ui/game_controller.dart';
import 'cloud.dart';

/// Uno contra uno: quién suma más XP esta semana.
class DuelsPage extends ConsumerStatefulWidget {
  const DuelsPage({super.key});
  @override
  ConsumerState<DuelsPage> createState() => _DuelsPageState();
}

class _DuelsPageState extends ConsumerState<DuelsPage> {
  Future<(List<Player>, List<Duel>)>? _data;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final cloud = ref.read(cloudProvider);
    if (cloud == null || !cloud.signedIn) return;
    final game = ref.read(gameProvider);
    _data = () async {
      await cloud.upload(game);
      return (await cloud.league(), await cloud.duels());
    }();
  }

  Future<void> _challenge(Player rival) async {
    HapticFeedback.heavyImpact();
    final overlay = Overlay.of(context, rootOverlay: true);
    try {
      await ref.read(cloudProvider)!.challenge(rival.id);
      showToast(
        overlay,
        '¡Duelo en marcha!',
        body: 'Tienes hasta el domingo.',
        tone: Tone.badge,
      );
      if (mounted) setState(_load);
    } on CloudError catch (e) {
      showToast(overlay, e.message, tone: Tone.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cloud = ref.watch(cloudProvider);
    final signed = cloud?.signedIn ?? false;
    return AthoxPage(
      eyebrow: 'Uno contra uno',
      title: 'Duelos',
      children: [
        if (!signed) ...[
          const Text(
            'Inicia sesión para retar a tus amigos.',
            style: TextStyle(color: athoxMuted),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () async {
              await context.push('/account');
              if (mounted) setState(_load);
            },
            child: const Text('Iniciar sesión'),
          ),
        ] else
          FutureBuilder(
            future: _data,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Column(
                  children: [
                    Text('${snapshot.error}', textAlign: TextAlign.center),
                    const SizedBox(height: 14),
                    OutlinedButton(
                      onPressed: () => setState(_load),
                      child: const Text('Reintentar'),
                    ),
                  ],
                );
              }
              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(40),
                  child: GlowBar(value: .7, height: 3),
                );
              }
              final (players, duels) = snapshot.data!;
              return _list(players, duels, cloud!.userId);
            },
          ),
      ],
    );
  }

  Widget _list(List<Player> players, List<Duel> duels, String? me) {
    final week = dayKey(weekStart(DateTime.now()));
    final byId = {for (final p in players) p.id: p};
    final mine = byId[me];
    final active = duels.where((d) => d.week == week).toList();
    final past = duels.where((d) => d.week != week).toList();
    final free = players
        .where((p) => p.id != me && !active.any((d) => d.rival == p.id))
        .toList();
    Widget fighter(Player? p, String name, int xp, bool ahead) => Expanded(
      child: Column(
        children: [
          CustomPaint(
            size: const Size(84, 110),
            painter: CharacterPainter(
              p?.form ?? 0,
              .2,
              0,
              Look(p?.look ?? const {}),
            ),
          ),
          Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(
            '$xp XP',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w200,
              color: ahead ? champagne : athoxMuted,
            ),
          ),
        ],
      ),
    );
    String name(String id) {
      final n = byId[id]?.name ?? '';
      return n.isEmpty ? 'Jugador' : n;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, d) in active.indexed)
          Appear(
            order: i,
            child: Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                gradient: const LinearGradient(
                  colors: [Color(0xFF241052), Color(0xFF3A0B18)],
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      fighter(mine, 'Tú', d.mine, d.mine >= d.theirs),
                      const Text(
                        'VS',
                        style: TextStyle(fontSize: 20, color: champagne),
                      ),
                      fighter(
                        byId[d.rival],
                        name(d.rival),
                        d.theirs,
                        d.theirs >= d.mine,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  GlowBar(
                    value: d.mine + d.theirs == 0
                        ? .5
                        : d.mine / (d.mine + d.theirs),
                    height: 6,
                  ),
                ],
              ),
            ),
          ),
        if (free.isNotEmpty) ...[
          const SizedBox(height: 10),
          const Eyebrow('Retar a'),
          const SizedBox(height: 8),
          for (final p in free)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: OutlinedButton(
                onPressed: () => _challenge(p),
                child: Text(name(p.id)),
              ),
            ),
        ] else if (active.isEmpty) ...[
          const Text(
            'Añade amigos en la Liga para poder retarlos.',
            textAlign: TextAlign.center,
            style: TextStyle(color: athoxMuted),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: () async {
              await context.push('/league');
              if (mounted) setState(_load);
            },
            child: const Text('Ir a la Liga'),
          ),
        ],
        if (past.isNotEmpty) ...[
          const SizedBox(height: 18),
          const Eyebrow('Terminados'),
          for (final d in past)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Text(
                d.mine > d.theirs
                    ? '🏆'
                    : d.mine == d.theirs
                    ? '🤝'
                    : '💀',
                style: const TextStyle(fontSize: 24),
              ),
              title: Text(name(d.rival)),
              trailing: Text('${d.mine} - ${d.theirs}'),
            ),
        ],
      ],
    );
  }
}
