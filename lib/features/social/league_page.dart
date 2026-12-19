import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/character.dart';
import '../../core/fx.dart';
import '../../core/liquid.dart';
import '../../core/luxe.dart';
import '../../core/theme.dart';
import '../../core/toast.dart';
import '../progress/domain/cosmetics.dart';
import '../progress/ui/game_controller.dart';
import 'cloud.dart';

/// Liga semanal con amigos: se ven sus personajes y su XP de la semana.
class LeaguePage extends ConsumerStatefulWidget {
  const LeaguePage({super.key});
  @override
  ConsumerState<LeaguePage> createState() => _LeaguePageState();
}

class _LeaguePageState extends ConsumerState<LeaguePage> {
  final _code = TextEditingController();
  Future<List<Player>>? _players;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final cloud = ref.read(cloudProvider);
    if (cloud == null || !cloud.signedIn) return;
    final game = ref.read(gameProvider);
    _players = cloud.upload(game).then((_) => cloud.league());
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final overlay = Overlay.of(context, rootOverlay: true);
    try {
      await ref.read(cloudProvider)!.addFriend(_code.text);
      _code.clear();
      showToast(overlay, '¡Ya estáis en la misma liga!', tone: Tone.badge);
      if (mounted) setState(_load);
    } on CloudError catch (e) {
      showToast(overlay, e.message, tone: Tone.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cloud = ref.watch(cloudProvider);
    final signed = cloud?.signedIn ?? false;
    return AmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(backgroundColor: Colors.transparent),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            children: [
              const Eyebrow('Esta semana', color: champagne),
              const SizedBox(height: 8),
              const Text(
                'Liga de amigos',
                style: TextStyle(fontSize: 34, fontWeight: FontWeight.w200),
              ),
              const SizedBox(height: 20),
              if (!signed) ...[
                const Text(
                  'Inicia sesión para competir con tus amigos.',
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
                FutureBuilder<List<Player>>(
                  future: _players,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Column(
                        children: [
                          Text(
                            '${snapshot.error}',
                            textAlign: TextAlign.center,
                          ),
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
                    return _list(snapshot.data!, cloud!.userId);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _list(List<Player> players, String? me) {
    final mine = players.where((p) => p.id == me).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, p) in players.indexed)
          Appear(
            order: i,
            child: Liquid(
              radius: 40,
              margin: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.fromLTRB(18, 8, 22, 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(40),
                  gradient: LinearGradient(
                    colors: [
                      (p.id == me ? athoxPurple : champagne).withValues(
                        alpha: i == 0 || p.id == me ? .34 : .08,
                      ),
                      GlassScope.dark(context),
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      i < 3 ? ['🥇', '🥈', '🥉'][i] : '${i + 1}',
                      style: const TextStyle(fontSize: 24),
                    ),
                    const SizedBox(width: 10),
                    CustomPaint(
                      size: const Size(58, 75),
                      painter: CharacterPainter(p.form, .2, 0, Look(p.look)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        p.id == me
                            ? 'Tú'
                            : (p.name.isEmpty ? 'Jugador' : p.name),
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                    Text(
                      '${p.weekXp} XP',
                      style: const TextStyle(color: champagne, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 20),
        if (mine != null)
          OutlinedButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: mine.code));
              showToast(
                Overlay.of(context, rootOverlay: true),
                'Código copiado',
                body: 'Pásaselo a tus amigos.',
              );
            },
            icon: const Icon(CupertinoIcons.doc_on_doc),
            label: Text('Mi código: ${mine.code}'),
          ),
        const SizedBox(height: 16),
        TextField(
          controller: _code,
          textAlign: TextAlign.center,
          textCapitalization: TextCapitalization.characters,
          maxLength: 8,
          decoration: const InputDecoration(
            hintText: 'Código de un amigo',
            counterText: '',
            filled: false,
            border: UnderlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(onPressed: _add, child: const Text('Añadir amigo')),
      ],
    );
  }
}
