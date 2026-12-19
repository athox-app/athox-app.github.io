import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/brand.dart';
import '../../core/fx.dart';
import '../../core/luxe.dart';
import '../../core/theme.dart';
import '../../core/toast.dart';
import '../progress/ui/game_controller.dart';
import 'cloud.dart';

/// Entrar con el correo y un código, sin contraseñas.
class AccountPage extends ConsumerStatefulWidget {
  const AccountPage({super.key});
  @override
  ConsumerState<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends ConsumerState<AccountPage> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  bool _sent = false, _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action, [String? done]) async {
    if (_busy) return;
    final overlay = Overlay.of(context, rootOverlay: true);
    setState(() => _busy = true);
    try {
      await action();
      if (done != null) showToast(overlay, done);
    } on CloudError catch (e) {
      showToast(overlay, e.message, tone: Tone.error);
    } catch (_) {
      showToast(
        overlay,
        'No se ha podido. Inténtalo otra vez.',
        tone: Tone.error,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _ask(String title, String body, String yes, String no) async =>
      await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black.withValues(alpha: .9),
        builder: (context) => Dialog(
          backgroundColor: const Color(0xFF111015),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(36),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w300,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: athoxMuted),
                ),
                const SizedBox(height: 22),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(yes),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(no, style: const TextStyle(color: champagne)),
                ),
              ],
            ),
          ),
        ),
      ) ??
      false;

  Future<void> _enter(Cloud cloud) async {
    // Al restaurar desde la bienvenida esta pantalla desaparece: se guardan
    // antes las referencias que hacen falta después.
    final container = ProviderScope.containerOf(context);
    await cloud.verify(_email.text.trim(), _code.text.trim());
    final remote = await cloud.download();
    final local = container.read(gameProvider);
    var restore = false;
    if (remote != null &&
        remote.profile != null &&
        (local.profile == null || remote.xp > 0)) {
      restore =
          local.profile == null ||
          (mounted &&
              await _ask(
                'Ya tienes una partida',
                'En tu cuenta: ${remote.xp} XP. En este móvil: ${local.xp} XP. '
                    '¿Cuál quieres conservar?',
                'La de mi cuenta',
                'La de este móvil',
              ));
    }
    await cloud.markLinked();
    if (restore) await container.read(gameProvider.notifier).restore(remote!);
    final game = container.read(gameProvider);
    if (game.profile != null) await cloud.upload(game);
  }

  @override
  Widget build(BuildContext context) {
    final cloud = ref.watch(cloudProvider);
    return AmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(backgroundColor: Colors.transparent),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(28, 0, 28, 32),
            children: [
              Center(
                child: CustomPaint(
                  size: const Size.square(90),
                  painter: const AthoxSymbol(),
                ),
              ),
              const SizedBox(height: 24),
              if (cloud == null)
                const Text('Las cuentas no están disponibles.')
              else if (cloud.signedIn)
                ..._account(cloud)
              else
                ..._login(cloud),
            ],
          ),
        ),
      ),
    );
  }

  Widget _title(String text) => Text(
    text,
    textAlign: TextAlign.center,
    style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w200),
  );

  Widget _field(
    TextEditingController controller,
    String hint,
    TextInputType type,
  ) => TextField(
    controller: controller,
    keyboardType: type,
    autocorrect: false,
    textAlign: TextAlign.center,
    style: const TextStyle(fontSize: 22),
    decoration: InputDecoration(
      hintText: hint,
      filled: false,
      border: const UnderlineInputBorder(),
      enabledBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: hairline),
      ),
    ),
  );

  List<Widget> _login(Cloud cloud) => [
    _title(_sent ? 'Mira tu correo' : 'Guarda tu progreso'),
    const SizedBox(height: 10),
    Text(
      _sent
          ? 'Escribe el código que te hemos enviado.'
          : 'Sin contraseñas. Se guarda en internet una copia de tu nombre y '
                'tu progreso, y podrás competir con amigos. Tu diario de ánimo '
                'no sale del móvil.',
      textAlign: TextAlign.center,
      style: const TextStyle(color: athoxMuted),
    ),
    const SizedBox(height: 24),
    _sent
        ? _field(_code, '000000', TextInputType.number)
        : _field(_email, 'tu@correo.com', TextInputType.emailAddress),
    const SizedBox(height: 24),
    FilledButton(
      onPressed: _busy
          ? null
          : () => _run(() async {
              if (!_sent) {
                if (!_email.text.contains('@')) {
                  throw const CloudError('Ese correo no parece válido.');
                }
                await cloud.sendCode(_email.text.trim());
                if (mounted) setState(() => _sent = true);
              } else {
                await _enter(cloud);
              }
            }),
      child: Text(_busy ? 'Un momento…' : (_sent ? 'Entrar' : 'Enviar código')),
    ),
    if (_sent)
      TextButton(
        onPressed: _busy ? null : () => setState(() => _sent = false),
        child: const Text(
          'Cambiar de correo',
          style: TextStyle(color: champagne),
        ),
      ),
  ];

  List<Widget> _account(Cloud cloud) => [
    _title('Tu cuenta'),
    const SizedBox(height: 8),
    Text(cloud.email ?? '', textAlign: TextAlign.center),
    const SizedBox(height: 28),
    FilledButton.icon(
      onPressed: _busy
          ? null
          : () => _run(() async {
              await cloud.markLinked();
              await cloud.upload(ref.read(gameProvider));
            }, 'Copia guardada'),
      icon: const Icon(CupertinoIcons.cloud_upload),
      label: const Text('Guardar ahora'),
    ),
    const SizedBox(height: 12),
    OutlinedButton(
      onPressed: _busy
          ? null
          : () => _run(() async {
              await cloud.signOut();
            }, 'Sesión cerrada'),
      child: const Text('Cerrar sesión'),
    ),
    const SizedBox(height: 12),
    TextButton(
      onPressed: _busy
          ? null
          : () => _run(() async {
              final sure = await _ask(
                '¿Borrar tu cuenta?',
                'Se elimina la copia de internet y sales de la liga. Lo que hay '
                    'en este móvil no se toca.',
                'Sí, borrar',
                'Cancelar',
              );
              if (sure) await cloud.deleteAccount();
            }),
      child: const Text(
        'Borrar mi cuenta',
        style: TextStyle(color: Color(0xFFFF8AA0)),
      ),
    ),
  ];
}
