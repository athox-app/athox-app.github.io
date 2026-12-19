import 'package:flutter/material.dart';
import '../../core/luxe.dart';
import '../../core/page.dart';
import '../../core/theme.dart';
import 'support_quiz.dart';

/// Teléfonos gratuitos en España.
const helplines = [
  ('112', 'Emergencias', 'Si tú o alguien corre peligro ahora.'),
  (
    '024',
    'Atención a la conducta suicida',
    'Si piensas en hacerte daño o no quieres seguir. 24 horas.',
  ),
  (
    '900202010',
    'Fundación ANAR',
    'Niños y adolescentes, cualquier problema. 24 horas.',
  ),
  (
    '900018018',
    'Acoso escolar',
    'Si se meten contigo o ves que le pasa a otra persona.',
  ),
];

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  @override
  Widget build(BuildContext context) => AthoxPage(
    eyebrow: 'No tienes que pasarlo solo',
    title: 'Lo estoy pasando mal',
    children: [
      const Text(
        'Pedir ayuda es de valientes. Athox acompaña, pero no sustituye a una '
        'persona ni a un profesional.',
        style: TextStyle(color: athoxMuted),
      ),
      const SizedBox(height: 18),
      for (final (number, name, help) in helplines)
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            title: Text(name),
            isThreeLine: true,
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText(
                  number,
                  style: const TextStyle(color: champagne, fontSize: 22),
                ),
                Text(help),
              ],
            ),
          ),
        ),
      const SizedBox(height: 20),
      const Eyebrow('Qué puedo hacer', color: champagne),
      const SizedBox(height: 10),
      const Text(
        'Seis preguntas sobre lo que te pasa y un plan para ti. No se guarda '
        'ni sale de tu móvil.',
        style: TextStyle(color: athoxMuted),
      ),
      const SizedBox(height: 14),
      FilledButton(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const SupportQuiz())),
        child: const Text('Cuéntame qué pasa'),
      ),
    ],
  );
}
