import '../../social/account_page.dart';
import '../../social/cloud.dart';
import '../../../core/toast.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/brand.dart';
import '../../../core/character.dart';
import '../../../core/fx.dart';
import '../../../core/labels.dart';
import '../../../core/luxe.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../missions/domain/mission.dart';
import '../../progress/domain/extras.dart';
import '../../progress/ui/game_controller.dart';
import '../domain/profile.dart';

const _obstacles = [
  ('start', '🚪', 'Empezar', 'Me cuesta arrancar'),
  ('keep', '🔁', 'Ser constante', 'Lo dejo a los pocos días'),
  ('phone', '📱', 'El móvil', 'Me distraigo y se va el día'),
  ('time', '⏳', 'El tiempo', 'Siento que no me da la vida'),
];
const _last = 6;

/// Test de bienvenida: una pregunta por pantalla y un plan a medida al final.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _name = TextEditingController();
  final Set<LifeStat> _areas = {};
  final Set<String> _interests = {};
  String _obstacle = '';
  int _minutes = 20;
  int _step = 0;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  PlayerProfile get _profile => PlayerProfile(
    name: _name.text.trim(),
    areas: _areas.toList(),
    interests: _interests.toList(),
    obstacle: _obstacle,
    minutes: _minutes,
  );

  void _go(int step) {
    FocusScope.of(context).unfocus();
    HapticFeedback.lightImpact();
    setState(() => _step = step);
  }

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    final l = AppLocalizations.of(context);
    final overlay = Overlay.of(context, rootOverlay: true);
    try {
      await ref
          .read(gameProvider.notifier)
          .setProfile(
            _profile,
            missionsFor(_profile, ref.read(gameProvider).level.level),
          );
      HapticFeedback.heavyImpact();
      widget.onDone?.call();
    } catch (_) {
      showToast(overlay, l.saveError, tone: Tone.error);
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final can = switch (_step) {
      1 => _areas.isNotEmpty,
      2 => _interests.isNotEmpty,
      3 => _obstacle.isNotEmpty,
      _ => true,
    };
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _go(_step == _last ? 4 : _step - 1);
      },
      child: AmbientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_step > 0 && _step < 5) _progress(),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 520),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, a) => FadeTransition(
                      opacity: a,
                      child: SlideTransition(
                        position: Tween(
                          begin: const Offset(.12, 0),
                          end: Offset.zero,
                        ).animate(a),
                        child: child,
                      ),
                    ),
                    child: KeyedSubtree(key: ValueKey(_step), child: _page()),
                  ),
                ),
                if (_step != 5)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                    child: SizedBox(
                      width: double.infinity,
                      child: Pressable(
                        child: FilledButton(
                          onPressed: !can || _saving
                              ? null
                              : _step == _last
                              ? _finish
                              : () => _go(_step + 1),
                          child: Text(
                            _step == 0
                                ? 'Comenzar'
                                : _step == 4
                                ? 'Crear mi personaje'
                                : _step == _last
                                ? 'Empezar mi aventura'
                                : 'Continuar',
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _progress() => Padding(
    padding: const EdgeInsets.fromLTRB(8, 8, 24, 0),
    child: Row(
      children: [
        IconButton(
          onPressed: () => _go(_step - 1),
          tooltip: 'Atrás',
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
        ),
        Expanded(child: GlowBar(value: _step / 4, height: 3)),
      ],
    ),
  );

  Widget _question(String eyebrow, String title, List<Widget> children) =>
      ListView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        children: [
          Eyebrow(eyebrow, color: champagne),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 34,
              height: 1.15,
              fontWeight: FontWeight.w200,
            ),
          ),
          const SizedBox(height: 28),
          for (final (i, c) in children.indexed) Appear(order: i, child: c),
        ],
      );

  Widget _page() => switch (_step) {
    0 => _welcome(),
    1 => _question('Elige hasta 3', '¿Qué quieres mejorar de tu vida?', [
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 18,
        runSpacing: 22,
        children: [for (final s in LifeStat.values) _orb(s)],
      ),
    ]),
    2 => _question('Sin límite', '¿Qué cosas te gustan?', [
      Wrap(
        spacing: 10,
        runSpacing: 12,
        children: [for (final i in interests) _bubble(i)],
      ),
    ]),
    3 => _question('Sé sincero', '¿Qué es lo que más te frena?', [
      for (final o in _obstacles) _choice(o),
    ]),
    4 => _question('Tu ritmo', '¿Cuánto tiempo al día te quieres dedicar?', [
      Center(
        child: DayRing(done: _minutes, total: 90, label: 'minutos'),
      ),
      const SizedBox(height: 24),
      Slider(
        min: 5,
        max: 90,
        divisions: 17,
        value: _minutes.toDouble(),
        label: '$_minutes min',
        onChanged: (v) {
          if (v.round() != _minutes) HapticFeedback.selectionClick();
          setState(() => _minutes = v.round());
        },
      ),
    ]),
    5 => _Forging(onDone: () => _go(_last)),
    _ => _result(),
  };

  Widget _welcome() => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 2200),
            builder: (_, v, _) => CustomPaint(
              size: const Size.square(150),
              painter: AthoxSymbol(
                outer: (v / .5).clamp(0, 1),
                inner: ((v - .2) / .5).clamp(0, 1),
                diamond: Curves.easeOutBack.transform(
                  ((v - .6) / .4).clamp(0, 1),
                ),
              ),
            ),
          ),
          const SizedBox(height: 36),
          const Text(
            'Tu vida,\nen modo juego.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 42,
              height: 1.1,
              fontWeight: FontWeight.w100,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Un minuto para conocerte y crear tu plan.',
            textAlign: TextAlign.center,
            style: TextStyle(color: athoxMuted),
          ),
          const SizedBox(height: 32),
          TextField(
            controller: _name,
            maxLength: 24,
            textAlign: TextAlign.center,
            textCapitalization: TextCapitalization.words,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w300),
            decoration: const InputDecoration(
              hintText: '¿Cómo te llamas?',
              counterText: '',
              filled: false,
              border: UnderlineInputBorder(),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: hairline),
              ),
            ),
          ),
          // Para quien cambia de móvil.
          if (widget.onDone == null && ref.watch(cloudProvider) != null)
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const AccountPage()),
              ),
              child: const Text(
                'Ya tengo cuenta',
                style: TextStyle(color: champagne),
              ),
            ),
        ],
      ),
    ),
  );

  Widget _orb(LifeStat s) {
    final l = AppLocalizations.of(context);
    final on = _areas.contains(s);
    final color = statColor(s);
    return Semantics(
      button: true,
      selected: on,
      label: l.stat(s),
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() {
            if (!_areas.remove(s) && _areas.length < 3) _areas.add(s);
          });
        },
        child: SizedBox(
          width: 130,
          child: Column(
            children: [
              AnimatedScale(
                scale: on ? 1.1 : 1,
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutBack,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: const Alignment(-.4, -.5),
                      colors: on
                          ? [Color.lerp(color, Colors.white, .5)!, color]
                          : [const Color(0xFF26262D), const Color(0xFF0E0E12)],
                    ),
                    border: Border.all(
                      color: on ? Colors.white : color.withValues(alpha: .5),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: on ? .7 : 0),
                        blurRadius: 34,
                      ),
                    ],
                  ),
                  child: Icon(
                    statIcon(s),
                    size: 36,
                    color: on ? Colors.white : color,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(l.stat(s)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bubble(Interest i) {
    final on = _interests.contains(i.id);
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() {
            if (!_interests.remove(i.id)) _interests.add(i.id);
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(horizontal: on ? 22 : 18, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            color: on ? athoxPurple : const Color(0xB3111115),
            border: Border.all(color: on ? champagne : hairline),
            boxShadow: [
              BoxShadow(
                color: athoxPurple.withValues(alpha: on ? .6 : 0),
                blurRadius: 22,
              ),
            ],
          ),
          child: Text(
            '${i.emoji}  ${i.label}',
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ),
    );
  }

  Widget _choice((String, String, String, String) o) {
    final on = _obstacle == o.$1;
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _obstacle = o.$1);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: on ? const Color(0xE6231447) : const Color(0xB30C0C10),
            border: Border.all(color: on ? champagne : hairline),
          ),
          child: Row(
            children: [
              Text(o.$2, style: const TextStyle(fontSize: 30)),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(o.$3, style: const TextStyle(fontSize: 18)),
                    Text(o.$4, style: const TextStyle(color: athoxMuted)),
                  ],
                ),
              ),
              AnimatedOpacity(
                opacity: on ? 1 : 0,
                duration: const Duration(milliseconds: 250),
                child: const Icon(Icons.check_circle, color: champagne),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _result() {
    final l = AppLocalizations.of(context);
    final lifeClass = _areas.length >= 3
        ? LifeClass.polymath
        : LifeClass.values[(_areas.firstOrNull ?? LifeStat.health).index];
    final name = _name.text.trim();
    final tip = switch (_obstacle) {
      'start' => 'Empieza por la más pequeña. Solo una.',
      'keep' => 'Tu racha es tu mayor tesoro: una al día basta.',
      'phone' => 'Haz tu primera misión antes de abrir redes.',
      _ => 'Pocas misiones, pero tuyas. Sin agobios.',
    };
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      children: [
        Appear(
          child: MemberCard(
            level: name.isEmpty ? 'Nivel 1' : name,
            title: l.className(lifeClass),
            xpText: '$_minutes MIN AL DÍA',
            remainingText: l.classBody(lifeClass),
            fraction: .06,
          ),
        ),
        const SizedBox(height: 32),
        const Appear(order: 1, child: _Avatar()),
        const SizedBox(height: 32),
        const Appear(order: 2, child: Eyebrow('Tu plan', color: champagne)),
        for (final (i, idea) in planFor(_profile).indexed)
          Appear(
            order: 3 + math.min(i, 6),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Text(idea.emoji, style: const TextStyle(fontSize: 26)),
              title: Text(idea.mission),
              subtitle: Text(
                '${l.cadence(idea.cadence)} · +${l.xpAmount(idea.difficulty.xp)}',
              ),
            ),
          ),
        const SizedBox(height: 12),
        Appear(
          order: 8,
          child: Text(
            tip,
            style: const TextStyle(color: athoxMuted, fontSize: 16),
          ),
        ),
      ],
    );
  }
}

/// Así empieza tu personaje; se puede asomar a cómo acabará.
class _Avatar extends StatefulWidget {
  const _Avatar();
  @override
  State<_Avatar> createState() => _AvatarState();
}

class _AvatarState extends State<_Avatar> {
  bool _future = false;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      const Eyebrow('Tu personaje', color: champagne),
      const SizedBox(height: 12),
      Character(form: _future ? 1 : 0, height: 250),
      const SizedBox(height: 10),
      Text(
        _future
            ? 'Así puedes acabar. Cada misión te acerca.'
            : 'Empieza hecho polvo. Como todos.',
        textAlign: TextAlign.center,
        style: const TextStyle(color: athoxMuted),
      ),
      TextButton(
        onPressed: () {
          HapticFeedback.mediumImpact();
          setState(() => _future = !_future);
        },
        child: Text(_future ? 'Volver a hoy' : 'Ver en quién me convertiré'),
      ),
    ],
  );
}

/// «Forjando tu personaje»: unos segundos de ceremonia antes del resultado.
class _Forging extends StatefulWidget {
  const _Forging({required this.onDone});
  final VoidCallback onDone;
  @override
  State<_Forging> createState() => _ForgingState();
}

class _ForgingState extends State<_Forging>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  )..forward().whenComplete(widget.onDone);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, _) {
      const steps = [
        'Leyendo tus respuestas…',
        'Eligiendo tus misiones…',
        'Forjando tu personaje…',
      ];
      final t = _c.value;
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox.square(
            dimension: 250,
            child: CustomPaint(
              painter: _Orbit(t),
              child: Center(
                child: CustomPaint(
                  size: const Size.square(110),
                  painter: AthoxSymbol(
                    outer: (t / .5).clamp(0, 1),
                    inner: ((t - .2) / .5).clamp(0, 1),
                    diamond: ((t - .6) / .3).clamp(0, 1),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            steps[math.min(2, (t * 3).floor())],
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w300),
          ),
          const SizedBox(height: 8),
          Text(
            '${(t * 100).round()} %',
            style: const TextStyle(color: champagne),
          ),
        ],
      );
    },
  );
}

class _Orbit extends CustomPainter {
  const _Orbit(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    for (var ring = 0; ring < 3; ring++) {
      final r = size.width * (.3 + ring * .09);
      final start = t * (ring.isEven ? 1 : -1) * (7 - ring * 1.5) + ring;
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        start,
        math.pi * (.5 + t),
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 2.5 - ring * .5
          ..color = [champagne, athoxPurple, const Color(0xFFB79BFF)][ring],
      );
      canvas.drawCircle(
        c + Offset(math.cos(start), math.sin(start)) * r,
        4,
        Paint()..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(_Orbit old) => old.t != t;
}
