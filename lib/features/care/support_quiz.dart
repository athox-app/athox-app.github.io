import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/fx.dart';
import '../../core/luxe.dart';
import '../../core/page.dart';
import '../../core/theme.dart';

/// Un tema: lo que se pregunta y el consejo para cada respuesta.
class Topic {
  const Topic({
    required this.title,
    required this.meaning,
    required this.question,
    required this.cases,
    required this.week,
    required this.say,
  });
  final String title, meaning, question, week, say;

  /// Respuesta → qué hacer hoy.
  final Map<String, String> cases;
}

const topics = [
  Topic(
    title: 'Todo me sale mal',
    meaning:
        'Cuando se juntan varias cosas, la cabeza concluye que el problema eres '
        'tú. No lo es: estás con más peso del que se puede llevar a la vez.',
    question: '¿Qué es lo que más pesa ahora?',
    cases: {
      'No me da la vida':
          'Escribe todo lo que tienes pendiente. Marca solo lo que de verdad '
          'vence esta semana. Lo demás, a otra hoja. Hoy haz una sola cosa de '
          'la primera lista.',
      'Haga lo que haga, fallo':
          'Apunta tres cosas que hayas hecho hoy, aunque sean levantarte o '
          'ducharte. Luego elige algo que tarde menos de diez minutos y '
          'termínalo. Terminar algo pequeño corta la cadena.',
      'No tengo ganas de nada':
          'No esperes a tener ganas. Sal a la calle diez minutos, come algo y '
          'dúchate. El ánimo suele venir después de moverte, no antes.',
    },
    week:
        'Repite cada noche el diario de tres cosas buenas y deja fija una hora '
        'para acostarte. Con sueño todo se ve peor.',
    say: '«Llevo un tiempo que siento que no puedo con todo. ¿Tienes un rato?»',
  ),
  Topic(
    title: 'Se meten conmigo',
    meaning:
        'Que alguien te insulte, te aísle o difunda cosas tuyas es acoso, '
        'aunque digan que es broma. No es culpa tuya y no tienes que aguantarlo.',
    question: '¿Cómo está pasando?',
    cases: {
      'Por el móvil o redes':
          'Haz capturas con la fecha antes de borrar nada. No contestes. '
          'Bloquea, denuncia la cuenta en la app y enseña las capturas a una '
          'persona adulta.',
      'En clase o en el trabajo':
          'Apunta qué pasó, cuándo, dónde y quién estaba. Intenta no quedarte a '
          'solas con quien lo hace y acércate a alguien de confianza. Díselo '
          'hoy a un tutor, orientador o responsable.',
      'Me amenazan o me pegan':
          'Esto es grave. Cuéntaselo hoy a un adulto y, si hay peligro, llama '
          'al 112. No vayas a encontrarte con esa persona.',
    },
    week:
        'El centro tiene la obligación de actuar. Si no hacen nada en unos días, '
        'que un familiar lo pida por escrito o llamad al 900 018 018.',
    say:
        '«Hay gente que me está haciendo daño y necesito que me ayudes a pararlo.»',
  ),
  Topic(
    title: 'Problemas en casa',
    meaning:
        'Las discusiones, una separación o la falta de dinero afectan a toda la '
        'casa. Tú no las has causado y no te toca arreglarlas.',
    question: '¿Qué está pasando?',
    cases: {
      'Muchas discusiones':
          'Ten preparado un sitio al que ir o algo que hacer cuando empiecen: '
          'tu cuarto con auriculares, dar una vuelta o llamar a alguien. No te '
          'pongas en medio.',
      'Separación o una pérdida':
          'Es normal sentir rabia, pena o nada. No hay una forma correcta. Pide '
          'mantener alguna rutina tuya y habla de ello con alguien de fuera.',
      'Alguien me hace daño':
          'Nadie tiene derecho a pegarte, humillarte ni tocarte. Llama hoy a '
          'ANAR (900 20 20 10) o díselo a un profesor. Si hay peligro ahora, 112.',
    },
    week:
        'Busca a una persona adulta que pueda estar al tanto: un familiar, el '
        'orientador o el médico de cabecera.',
    say: '«En casa las cosas están mal y no sé qué hacer. ¿Puedo contártelo?»',
  ),
  Topic(
    title: 'Los estudios me superan',
    meaning:
        'Una nota dice cómo salió un examen, no cuánto vales. Casi siempre '
        'falla el método o el tiempo, y las dos cosas se pueden cambiar.',
    question: '¿Qué te pasa con los estudios?',
    cases: {
      'He suspendido':
          'Mira el examen y separa: lo que no sabías, lo que sabías mal y los '
          'despistes. Pide revisión y pregunta qué habría subido la nota.',
      'No me concentro':
          'Móvil en otra habitación, 25 minutos de reloj y una tarea concreta, '
          'no «estudiar». Descansa 5 y repite dos veces.',
      'Me bloqueo en los exámenes':
          'Practica con exámenes de otros años y con tiempo. En el examen, '
          'suelta el aire despacio tres veces y empieza por lo que te sepas.',
    },
    week:
        'Apunta tus exámenes en «Estudiar» y haz un bloque al día. Pide ayuda '
        'al profesor con una duda concreta.',
    say: '«Me está costando y quiero mejorar. ¿Por dónde debería empezar?»',
  ),
  Topic(
    title: 'Me siento solo o no encajo',
    meaning:
        'La soledad no significa que haya algo mal en ti. Las amistades salen '
        'de coincidir muchas veces con la misma gente, y eso se puede buscar.',
    question: '¿Cómo es tu situación?',
    cases: {
      'No tengo con quién quedar':
          'Apúntate a algo con día y hora fijos: un deporte, música, teatro o '
          'voluntariado. Ve al menos cuatro veces antes de decidir.',
      'Estoy con gente pero me siento fuera':
          'Elige a una sola persona y hazle una pregunta sobre algo suyo. Es '
          'más fácil conectar de uno en uno que con el grupo entero.',
      'He perdido a mis amigos':
          'Escribe a uno: «Me he acordado de ti, ¿qué tal?». Si no responde, no '
          'te define; prueba con otra persona.',
    },
    week:
        'Haz un plan fuera de casa, aunque sea corto, y reduce el rato de redes '
        'en el que te comparas.',
    say: '«Últimamente me siento bastante solo. ¿Te apetece hacer algo?»',
  ),
  Topic(
    title: 'Ansiedad o nervios',
    meaning:
        'La ansiedad es una alarma que salta aunque no haya peligro. Asusta, '
        'pero sube y luego baja sola.',
    question: '¿Cómo la notas?',
    cases: {
      'Me falta el aire o se me acelera':
          'Suelta el aire más lento de lo que lo coges durante dos minutos y '
          'apoya los pies en el suelo. Si el dolor en el pecho es nuevo o no se '
          'pasa, ve a un médico.',
      'No paro de darle vueltas':
          'Escribe la preocupación y debajo: ¿puedo hacer algo hoy? Si sí, haz '
          'el primer paso. Si no, apúntala para un rato fijo de diez minutos.',
      'Evito sitios o cosas':
          'Haz una escalera de cinco pasos, de lo más fácil a lo más difícil, y '
          'sube solo el primero esta semana.',
    },
    week:
        'Duerme a la misma hora, muévete cada día y baja las bebidas con '
        'cafeína, que la empeoran.',
    say: '«Me pongo muy nervioso y no lo controlo. Quiero pedir ayuda.»',
  ),
];

const sinceOptions = ['Unos días', 'Varias semanas', 'Meses'];
const impactOptions = ['Poco', 'Bastante', 'Mucho'];
const toldOptions = ['Sí', 'No, a nadie'];
const dangerOptions = ['No', 'Alguna vez', 'Sí, ahora'];

/// Cuándo hace falta alguien más, según lo contado.
String moreHelp(String since, String impact) =>
    since == sinceOptions[0] && impact == impactOptions[0]
    ? 'Prueba lo de arriba unos días. Si en dos semanas sigue igual o va a '
          'más, pide cita con el médico o el orientador.'
    : 'Por el tiempo que llevas o lo que te está afectando, no lo lleves por '
          'tu cuenta: pide esta semana cita con el médico de cabecera, un '
          'psicólogo o el orientador. Es lo normal, como ir por un dolor.';

class SupportQuiz extends StatefulWidget {
  const SupportQuiz({super.key});
  @override
  State<SupportQuiz> createState() => _SupportQuizState();
}

class _SupportQuizState extends State<SupportQuiz> {
  final _answers = <String>[];

  void _pick(String answer) {
    HapticFeedback.selectionClick();
    setState(() => _answers.add(answer));
  }

  @override
  Widget build(BuildContext context) {
    final step = _answers.length;
    final topic = step == 0
        ? null
        : topics.firstWhere((t) => t.title == _answers[0]);
    final questions = [
      ('¿Qué te está pasando?', [for (final t in topics) t.title]),
      if (topic != null) (topic.question, topic.cases.keys.toList()),
      ('¿Desde cuándo?', sinceOptions),
      ('¿Cuánto te afecta al sueño, la comida o el día a día?', impactOptions),
      ('¿Lo has contado a alguien?', toldOptions),
      ('¿Has pensado en hacerte daño o en no querer vivir?', dangerOptions),
    ];
    final done = step == 6;
    final page = AthoxPage(
      eyebrow: done ? 'Tu plan' : 'Pregunta ${step + 1} de 6',
      title: done ? topic!.title : questions[step].$1,
      children: [
        if (!done) ...[
          GlowBar(value: (step + 1) / 6, height: 5),
          const SizedBox(height: 22),
          for (final (i, option) in questions[step].$2.indexed)
            Appear(
              key: ValueKey('$step-$i'),
              order: i,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: OutlinedButton(
                  onPressed: () => _pick(option),
                  child: Text(option, textAlign: TextAlign.center),
                ),
              ),
            ),
          if (step > 0)
            TextButton(
              onPressed: () => setState(_answers.removeLast),
              child: const Text('Atrás'),
            ),
        ] else
          ..._plan(topic!),
      ],
    );
    return PopScope(
      canPop: step == 0 || done,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) setState(_answers.removeLast);
      },
      child: page,
    );
  }

  List<Widget> _plan(Topic topic) {
    final [_, detail, since, impact, told, danger] = _answers;
    Widget block(String title, String body, [Color color = champagne]) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Eyebrow(title, color: color),
              const SizedBox(height: 8),
              Text(body, style: const TextStyle(fontSize: 16, height: 1.5)),
            ],
          ),
        );
    return [
      if (danger != dangerOptions[0])
        Container(
          margin: const EdgeInsets.only(bottom: 24),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            color: const Color(0xFF4A0F1F),
          ),
          child: Text(
            danger == dangerOptions[2]
                ? 'Esto es lo primero y es urgente. No te quedes a solas: avisa '
                      'ya a alguien que tengas cerca y llama al 024 o al 112. '
                      'Aleja lo que pueda hacerte daño. Mereces ayuda ahora.'
                : 'Gracias por decirlo. No tienes que cargar con eso: cuéntaselo '
                      'hoy a alguien de confianza. El 024 atiende gratis a '
                      'cualquier hora, y si el peligro es ahora, 112.',
            style: const TextStyle(fontSize: 17, height: 1.5),
          ),
        ),
      block('Lo que te pasa', topic.meaning),
      block('Qué hacer hoy', topic.cases[detail]!),
      block('Esta semana', topic.week),
      block(
        told == toldOptions[0] ? 'Vuelve a hablarlo' : 'Cuéntaselo a alguien',
        '${told == toldOptions[0] ? 'Ya diste el paso más difícil. Si no te ayudó, prueba con otra persona.' : 'Elige una persona. Si hablar te cuesta, escríbeselo.'} Puedes decir: ${topic.say}',
      ),
      block('Si no mejora', moreHelp(since, impact)),
      const Text(
        'Teléfonos gratis: 024 · 112 · ANAR 900 20 20 10 · Acoso escolar '
        '900 018 018. Esto es una orientación, no un diagnóstico.',
        style: TextStyle(color: athoxMuted, fontSize: 13),
      ),
      const SizedBox(height: 18),
      OutlinedButton(
        onPressed: () => setState(_answers.clear),
        child: const Text('Repetir el test'),
      ),
    ];
  }
}
