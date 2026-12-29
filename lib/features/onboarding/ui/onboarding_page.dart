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

/// Opción de una pregunta: id, emoji, texto y una línea de apoyo.
typedef Opt = (String, String, String, String);

enum Kind { single, multi, areas, interests, mood, minutes }

class Step {
  const Step(
    this.id,
    this.chapter,
    this.title,
    this.kind, {
    this.options = const [],
    this.hint = '',
  });
  final String id, chapter, title, hint;
  final Kind kind;
  final List<Opt> options;
}

const _na = ('na', '🤐', 'Prefiero no decirlo', '');

/// Las 19 preguntas tras el nombre, en cinco capítulos.
const quizSteps = [
  Step(
    'age',
    'Tú',
    '¿En qué franja de edad estás?',
    Kind.single,
    hint: 'Solo para adaptar el tono.',
    options: [
      ('under16', '🌱', 'Menos de 16', ''),
      ('teen', '🎒', '16 o 17', ''),
      ('adult', '🧭', 'De 18 a 59', ''),
      ('senior', '🌿', '60 o más', ''),
      _na,
    ],
  ),
  Step(
    'occupation',
    'Tú',
    '¿A qué dedicas tus días?',
    Kind.single,
    options: [
      ('study', '📚', 'Estudio', ''),
      ('work', '💼', 'Trabajo', ''),
      ('both', '⚖️', 'Estudio y trabajo', ''),
      ('home', '🏡', 'Cuido de mi casa o familia', ''),
      ('other', '✨', 'Otra cosa', ''),
    ],
  ),
  Step(
    'chrono',
    'Tú',
    '¿Cuándo rindes más?',
    Kind.single,
    options: [
      ('early', '🌅', 'Por la mañana', 'Me levanto con energía'),
      ('day', '☀️', 'Por la tarde', 'Arranco con calma'),
      ('late', '🌙', 'Por la noche', 'Soy más de noche'),
    ],
  ),
  Step(
    'areas',
    'Tus metas',
    '¿Qué quieres mejorar de tu vida?',
    Kind.areas,
    hint: 'Elige hasta 3',
  ),
  Step(
    'interests',
    'Tus metas',
    '¿Qué cosas te gustan?',
    Kind.interests,
    hint: 'Sin límite',
  ),
  Step(
    'goal',
    'Tus metas',
    'Si en 3 meses pudieras cambiar una cosa…',
    Kind.single,
    options: [
      ('fit', '💪', 'Estar en forma', ''),
      ('study', '🎓', 'Estudiar o trabajar mejor', ''),
      ('sleep', '😴', 'Dormir y descansar mejor', ''),
      ('calm', '🧘', 'Sentirme con más calma', ''),
      ('money', '💰', 'Ahorrar', ''),
      ('people', '🫂', 'Tener mejor relación con la gente', ''),
      ('learn', '🧠', 'Aprender algo nuevo', ''),
      ('create', '🎨', 'Crear o sacar adelante algo mío', ''),
    ],
  ),
  Step(
    'motivation',
    'Tus metas',
    '¿Qué te hace seguir adelante?',
    Kind.single,
    options: [
      ('progress', '📈', 'Ver cómo avanzo', 'Barras, niveles, números'),
      ('challenge', '🎯', 'Superar retos', 'Me pica un buen desafío'),
      ('friends', '🤝', 'Hacerlo con otros', 'Amigos, duelos, equipo'),
      ('calm', '🍃', 'Sentir orden y calma', 'Sin presión'),
      ('reward', '🎁', 'Los premios', 'Cofres, monedas, cosas nuevas'),
    ],
  ),
  Step(
    'activity',
    'Cuerpo',
    '¿Cuánto te mueves ahora?',
    Kind.single,
    options: [
      ('none', '🛋️', 'Casi nada', 'Me muevo poco'),
      ('some', '🚶', 'A veces', 'Una vez por semana, más o menos'),
      ('often', '🏃', 'Bastante', '2 o 3 veces por semana'),
      ('daily', '🔥', 'Casi a diario', 'Es parte de mi vida'),
    ],
  ),
  Step(
    'place',
    'Cuerpo',
    '¿Dónde prefieres entrenar?',
    Kind.single,
    options: [
      ('home', '🏠', 'En casa', 'Sin material'),
      ('gym', '🏋️', 'En el gimnasio', ''),
      ('out', '🌳', 'Al aire libre', ''),
      ('any', '🙂', 'Me da igual', ''),
    ],
  ),
  Step(
    'sleep',
    'Cuerpo',
    '¿Cuántas horas duermes?',
    Kind.single,
    options: [
      ('lt6', '😵', 'Menos de 6', ''),
      ('s6', '🥱', 'Entre 6 y 7', ''),
      ('s7', '🙂', 'Entre 7 y 8', ''),
      ('s8', '😌', 'Más de 8', ''),
    ],
  ),
  Step(
    'bedtime',
    'Cuerpo',
    '¿A qué hora te sueles acostar?',
    Kind.single,
    hint: 'Te avisaré un rato antes.',
    options: [
      ('21:30', '🌆', 'Antes de las 22', ''),
      ('22:30', '🌃', 'Sobre las 22:30', ''),
      ('23:30', '🌙', 'Sobre las 23:30', ''),
      ('00:30', '🦉', 'Pasada la medianoche', ''),
      ('01:30', '🌌', 'Muy tarde', 'Hacia la 1:30 o después'),
    ],
  ),
  Step(
    'food',
    'Cuerpo',
    '¿Cómo comes normalmente?',
    Kind.single,
    options: [
      ('good', '🥗', 'Bastante bien', ''),
      ('ok', '🍽️', 'Regular', 'Depende del día'),
      ('messy', '⏱️', 'A trompicones', 'Me salto comidas'),
      ('fast', '🍔', 'Mucha comida rápida o dulces', ''),
    ],
  ),
  Step(
    'diet',
    'Cuerpo',
    '¿Alguna alergia o algo que no comas?',
    Kind.multi,
    hint: 'Puedes elegir varias. Filtra las recetas.',
    options: [
      ('gluten', '🌾', 'Sin gluten', ''),
      ('lactosa', '🥛', 'Sin lactosa', ''),
      ('frutos secos', '🌰', 'Alergia a frutos secos', ''),
      ('huevo', '🥚', 'Sin huevo', ''),
      ('pescado', '🐟', 'Sin pescado', ''),
      ('carne', '🥩', 'No como carne', ''),
      ('none', '✅', 'Ninguna', ''),
    ],
  ),
  Step(
    'mood',
    'Mente',
    '¿Cómo te has sentido últimamente?',
    Kind.mood,
    hint: 'Nadie más lo ve.',
  ),
  Step(
    'stress',
    'Mente',
    '¿Cuánta tensión llevas encima?',
    Kind.single,
    options: [
      ('low', '😌', 'Casi nada', ''),
      ('some', '😐', 'Lo normal', ''),
      ('high', '😣', 'Mucha', 'Voy desbordado'),
      _na,
    ],
  ),
  Step(
    'obstacle',
    'Mente',
    '¿Qué es lo que más te frena?',
    Kind.single,
    options: [
      ('start', '🚪', 'Empezar', 'Me cuesta arrancar'),
      ('keep', '🔁', 'Ser constante', 'Lo dejo a los pocos días'),
      ('phone', '📱', 'El móvil', 'Me distraigo y se va el día'),
      ('time', '⏳', 'El tiempo', 'Siento que no me da la vida'),
    ],
  ),
  Step(
    'phone',
    'Mente',
    '¿Cuánto usas el móvil al día?',
    Kind.single,
    options: [
      ('lt2', '🙂', 'Menos de 2 horas', ''),
      ('h2', '📱', 'De 2 a 4 horas', ''),
      ('h4', '😬', 'De 4 a 6 horas', ''),
      ('h6', '🫠', 'Más de 6 horas', ''),
    ],
  ),
  Step(
    'minutes',
    'Tu ritmo',
    '¿Cuánto tiempo al día te quieres dedicar?',
    Kind.minutes,
  ),
  Step(
    'tone',
    'Tu ritmo',
    '¿Cómo quieres que te hable?',
    Kind.single,
    options: [
      ('soft', '🤍', 'Suave', 'Ánimo y calma'),
      ('direct', '⚡', 'Directo', 'Sin rodeos, que me exijan'),
      ('mix', '⚖️', 'Equilibrado', 'Un poco de cada'),
    ],
  ),
];

const _total = 20;
const _forgeStep = 20;
const _resultStep = 21;

/// Test de bienvenida: 20 preguntas, una por pantalla, y un plan a medida.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _name = TextEditingController();
  final _a = <String, Set<String>>{};
  int _minutes = 20;
  int _step = 0;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Set<String> _of(String id) => _a[id] ??= {};
  String _one(String id) {
    final v = _a[id]?.firstOrNull ?? '';
    return v == 'na' ? '' : v;
  }

  PlayerProfile get _profile => PlayerProfile(
    name: _name.text.trim(),
    areas: [
      for (final s in LifeStat.values)
        if (_of('areas').contains(s.name)) s,
    ],
    interests: _of('interests').toList(),
    obstacle: _one('obstacle'),
    minutes: _minutes,
    age: _one('age'),
    occupation: _one('occupation'),
    chrono: _one('chrono'),
    goal: _one('goal'),
    motivation: _one('motivation'),
    activity: _one('activity'),
    place: _one('place'),
    sleep: _one('sleep'),
    bedtime: _one('bedtime'),
    food: _one('food'),
    diet: [
      for (final d in _of('diet'))
        if (d != 'none') d,
    ],
    mood: int.tryParse(_one('mood')) ?? 0,
    stress: _one('stress'),
    phone: _one('phone'),
    tone: _one('tone'),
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
    final profile = _profile;
    try {
      await ref
          .read(gameProvider.notifier)
          .setProfile(
            profile,
            missionsFor(profile, ref.read(gameProvider).level.level),
          );
      // Lo que contó sobre comida y sueño ya queda puesto.
      await ref.read(gameProvider.notifier).apply((g) {
        var next = g.setNote('diet', profile.diet.join(','));
        if (profile.bedtime.isNotEmpty) {
          next = next.withBedtime(profile.bedtime);
        }
        return next;
      });
      HapticFeedback.heavyImpact();
      widget.onDone?.call();
    } catch (_) {
      showToast(overlay, l.saveError, tone: Tone.error);
      if (mounted) setState(() => _saving = false);
    }
  }

  bool get _can {
    if (_step == 0 || _step > _total - 1) return true;
    final q = quizSteps[_step - 1];
    return q.kind == Kind.minutes || _of(q.id).isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _go(_step == _resultStep ? _total - 1 : _step - 1);
      },
      child: AmbientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_step > 0 && _step < _forgeStep) _progress(),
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
                if (_step != _forgeStep)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                    child: SizedBox(
                      width: double.infinity,
                      child: Pressable(
                        child: FilledButton(
                          onPressed: !_can || _saving
                              ? null
                              : _step == _resultStep
                              ? _finish
                              : () => _go(_step + 1),
                          child: Text(
                            _step == 0
                                ? 'Comenzar'
                                : _step == _total - 1
                                ? 'Crear mi personaje'
                                : _step == _resultStep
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
        Expanded(child: GlowBar(value: _step / (_total - 1), height: 3)),
      ],
    ),
  );

  Widget _question(Step q, List<Widget> children) => ListView(
    padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
    children: [
      Eyebrow(
        '${q.chapter} · ${_step + 1} de $_total'.toUpperCase(),
        color: champagne,
      ),
      const SizedBox(height: 10),
      Text(
        q.title,
        style: const TextStyle(
          fontSize: 32,
          height: 1.15,
          fontWeight: FontWeight.w200,
        ),
      ),
      if (q.hint.isNotEmpty) ...[
        const SizedBox(height: 8),
        Text(q.hint, style: const TextStyle(color: athoxMuted)),
      ],
      const SizedBox(height: 26),
      for (final (i, c) in children.indexed) Appear(order: i, child: c),
    ],
  );

  Widget _page() {
    if (_step == 0) return _welcome();
    if (_step == _forgeStep) return _Forging(onDone: () => _go(_resultStep));
    if (_step == _resultStep) return _result();
    final q = quizSteps[_step - 1];
    return switch (q.kind) {
      Kind.areas => _question(q, [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 18,
          runSpacing: 22,
          children: [for (final s in LifeStat.values) _orb(s)],
        ),
      ]),
      Kind.interests => _question(q, [
        Wrap(
          spacing: 10,
          runSpacing: 12,
          children: [for (final i in interests) _bubble(i)],
        ),
      ]),
      Kind.mood => _question(q, [_moodFaces(q)]),
      Kind.minutes => _question(q, [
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
      Kind.single ||
      Kind.multi => _question(q, [for (final o in q.options) _choice(q, o)]),
    };
  }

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
            'Veinte preguntas para conocerte y crear un plan que sea solo tuyo.',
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
    final on = _of('areas').contains(s.name);
    final color = statColor(s);
    return Semantics(
      button: true,
      selected: on,
      label: l.stat(s),
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() {
            final set = _of('areas');
            if (!set.remove(s.name) && set.length < 3) set.add(s.name);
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
    final on = _of('interests').contains(i.id);
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() {
            final set = _of('interests');
            if (!set.remove(i.id)) set.add(i.id);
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

  /// Una opción de respuesta. En las de varias, las demás se apagan al elegir
  /// «Ninguna».
  Widget _choice(Step q, Opt o) {
    final set = _of(q.id);
    final on = set.contains(o.$1);
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() {
            if (q.kind == Kind.single) {
              set
                ..clear()
                ..add(o.$1);
            } else if (o.$1 == 'none') {
              set
                ..clear()
                ..add('none');
            } else {
              set.remove('none');
              if (!set.remove(o.$1)) set.add(o.$1);
            }
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.only(bottom: 12),
          padding: EdgeInsets.symmetric(
            horizontal: 20,
            vertical: o.$4.isEmpty ? 16 : 18,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: on ? const Color(0xE6231447) : const Color(0xB30C0C10),
            border: Border.all(color: on ? champagne : hairline),
          ),
          child: Row(
            children: [
              Text(o.$2, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(o.$3, style: const TextStyle(fontSize: 17)),
                    if (o.$4.isNotEmpty)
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

  Widget _moodFaces(Step q) {
    const faces = ['😞', '🙁', '😐', '🙂', '😄'];
    const names = ['Fatal', 'Flojo', 'Normal', 'Bien', 'Genial'];
    final set = _of(q.id);
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < 5; i++)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: set.contains('${i + 1}'),
                  label: names[i],
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() {
                        set
                          ..clear()
                          ..add('${i + 1}');
                      });
                    },
                    child: Column(
                      children: [
                        AnimatedScale(
                          scale: set.contains('${i + 1}') ? 1.3 : 1,
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOutBack,
                          child: Text(
                            faces[i],
                            style: const TextStyle(fontSize: 38),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(names[i], style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        _choice(q, _na),
      ],
    );
  }

  String _label(String id, String value) {
    final q = quizSteps.firstWhere((s) => s.id == id);
    return q.options.where((o) => o.$1 == value).firstOrNull?.$3 ?? '';
  }

  /// Lo que se ha entendido de la persona, en frases cortas.
  List<String> _understood(PlayerProfile p) => [
    if (p.goal.isNotEmpty) 'Tu meta: ${_label('goal', p.goal).toLowerCase()}.',
    if (p.chrono.isNotEmpty)
      'Rindes mejor ${_label('chrono', p.chrono).toLowerCase()}.',
    if (p.sleep.isNotEmpty)
      'Duermes ${_label('sleep', p.sleep).toLowerCase()} horas.',
    if (p.activity.isNotEmpty)
      'Ahora te mueves: ${_label('activity', p.activity).toLowerCase()}.',
    if (p.diet.isNotEmpty) 'Cuidaremos tus recetas por lo que no comes.',
    if (p.phone == 'h4' || p.phone == 'h6')
      'El móvil te quita mucho tiempo: te ayudaré con eso.',
    if (p.motivation.isNotEmpty)
      'Te mueve: ${_label('motivation', p.motivation).toLowerCase()}.',
  ];

  Widget _result() {
    final l = AppLocalizations.of(context);
    final p = _profile;
    final areas = p.areas;
    final lifeClass = areas.length >= 3
        ? LifeClass.polymath
        : LifeClass.values[(areas.firstOrNull ?? LifeStat.health).index];
    final name = p.name;
    final tip = switch (p.obstacle) {
      'start' => 'Empieza por la más pequeña. Solo una.',
      'keep' => 'Tu racha es tu mayor tesoro: una al día basta.',
      'phone' => 'Haz tu primera misión antes de abrir redes.',
      _ => 'Pocas misiones, pero tuyas. Sin agobios.',
    };
    final understood = _understood(p);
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
        if (understood.isNotEmpty) ...[
          const Appear(
            order: 2,
            child: Eyebrow('Esto he entendido de ti', color: champagne),
          ),
          const SizedBox(height: 8),
          for (final line in understood)
            Appear(
              order: 2,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('◆  $line'),
              ),
            ),
          const SizedBox(height: 28),
        ],
        if (p.soft)
          Appear(
            order: 3,
            child: Container(
              margin: const EdgeInsets.only(bottom: 28),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: const Color(0xFF123B34),
              ),
              child: const Text(
                'Parece que vienes con el depósito bajo. Empezarás con pocas '
                'misiones y sin prisa. Y si en algún momento lo necesitas, en '
                'Mente tienes «Lo estoy pasando mal».',
                style: TextStyle(height: 1.5),
              ),
            ),
          ),
        const Appear(order: 3, child: Eyebrow('Tu plan', color: champagne)),
        for (final (i, idea) in planFor(p).indexed)
          Appear(
            order: 4 + math.min(i, 5),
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
          order: 9,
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
