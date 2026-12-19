import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/luxe.dart';
import '../../core/page.dart';
import '../../core/theme.dart';
import '../../core/toast.dart';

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

const _topics = [
  (
    'Todo me sale mal',
    'Una mala época no dice quién eres. Elige una sola cosa pequeña para hoy: '
        'ducharte, salir diez minutos o hacer una tarea. Mañana, otra.',
  ),
  (
    'Se meten conmigo',
    'No es culpa tuya. Guarda capturas, no respondas y cuéntaselo hoy a alguien '
        'adulto, en casa o en el centro.',
  ),
  (
    'Problemas en casa',
    'No te toca arreglarlos. Habla con un familiar, un profesor o el orientador. '
        'ANAR también escucha.',
  ),
  (
    'He suspendido',
    'Un suspenso es información. Mira qué falló, pide ayuda en clase y haz un '
        'plan de poco cada día.',
  ),
  (
    'No encajo',
    'Manda un mensaje corto a alguien. Apúntate a algo con horario fijo: '
        'deporte, música o un taller.',
  ),
  (
    'Ansiedad',
    'Suelta el aire más lento de lo que lo coges. Si se repite o no te deja '
        'hacer tu vida, pide cita con un profesional.',
  ),
];

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  Future<void> _call(BuildContext context, String number) async {
    final overlay = Overlay.of(context, rootOverlay: true);
    HapticFeedback.mediumImpact();
    var opened = false;
    try {
      opened = await launchUrl(Uri(scheme: 'tel', path: number));
    } catch (_) {}
    if (!opened) {
      await Clipboard.setData(ClipboardData(text: number));
      showToast(overlay, 'Número copiado', body: number);
    }
  }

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
            onTap: () => _call(context, number),
            title: Text('$name · $number'),
            subtitle: Text(help),
            trailing: const Icon(CupertinoIcons.phone_fill, color: champagne),
          ),
        ),
      const SizedBox(height: 20),
      const Eyebrow('Qué puedo hacer', color: champagne),
      for (final (title, body) in _topics)
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          shape: const Border(),
          title: Text(title),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(body, style: const TextStyle(color: athoxMuted)),
            ),
          ],
        ),
    ],
  );
}
