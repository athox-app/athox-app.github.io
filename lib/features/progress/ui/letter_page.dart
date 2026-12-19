import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/fx.dart';
import '../../../core/luxe.dart';
import '../../../core/page.dart';
import '../../../core/theme.dart';
import '../domain/game.dart';
import 'game_controller.dart';

/// Carta a tu yo de dentro de 30 días.
class LetterPage extends ConsumerStatefulWidget {
  const LetterPage({super.key});
  @override
  ConsumerState<LetterPage> createState() => _LetterPageState();
}

class _LetterPageState extends ConsumerState<LetterPage> {
  final _text = TextEditingController();
  bool _open = false, _writing = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _seal() async {
    if (_text.text.trim().isEmpty) return;
    HapticFeedback.heavyImpact();
    FocusScope.of(context).unfocus();
    await ref
        .read(gameProvider.notifier)
        .writeLetter(_text.text, DateTime.now());
    if (mounted) {
      setState(() {
        _writing = false;
        _text.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final letter = ref.watch(gameProvider.select((g) => g.letter));
    final left = letter?.daysLeft(DateTime.now()) ?? 0;
    return AthoxPage(
      eyebrow: 'Solo para tus ojos',
      title: 'Carta a tu yo futuro',
      children: [
        if (letter == null || _writing) ...[
          const Text(
            '¿Quién quieres ser dentro de 30 días? Escríbelo. Se sella y no '
            'podrás leerla hasta entonces.',
            style: TextStyle(color: athoxMuted),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _text,
            minLines: 8,
            maxLines: 14,
            maxLength: 1200,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(hintText: 'Querido yo…'),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _seal,
            icon: const Icon(CupertinoIcons.lock_fill),
            label: const Text('Sellar la carta'),
          ),
        ] else if (_open && left == 0) ...[
          Appear(
            child: Container(
              padding: const EdgeInsets.all(26),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                color: const Color(0xFFF3EBDA),
              ),
              child: Text(
                letter.text,
                style: const TextStyle(
                  color: Color(0xFF2A2115),
                  fontSize: 17,
                  height: 1.6,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton(
            onPressed: () => setState(() => _writing = true),
            child: const Text('Escribir la siguiente'),
          ),
        ] else ...[
          Appear(
            child: SizedBox(
              height: 210,
              child: CustomPaint(painter: const _Envelope()),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            left == 0
                ? 'Han pasado ${Letter.days} días. Tu carta te espera.'
                : 'Sellada. Se abre en $left ${left == 1 ? 'día' : 'días'}.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 18),
          if (left == 0)
            FilledButton(
              onPressed: () {
                HapticFeedback.heavyImpact();
                setState(() => _open = true);
              },
              child: const Text('Abrir la carta'),
            )
          else
            Center(child: Diamond(size: 16, color: champagne)),
        ],
      ],
    );
  }
}

class _Envelope extends CustomPainter {
  const _Envelope();
  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: size.width * .82,
      height: size.height * .86,
    );
    final paper = RRect.fromRectAndRadius(r, const Radius.circular(18));
    canvas.drawRRect(
      paper,
      Paint()
        ..color = champagne.withValues(alpha: .35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30),
    );
    canvas.drawRRect(paper, Paint()..color = const Color(0xFFE9DFC8));
    final line = Paint()
      ..color = const Color(0xFFB9A57A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawPath(
      Path()
        ..moveTo(r.left, r.bottom - 8)
        ..lineTo(r.center.dx, r.center.dy)
        ..lineTo(r.right, r.bottom - 8),
      line,
    );
    canvas.drawPath(
      Path()
        ..moveTo(r.left + 6, r.top + 4)
        ..lineTo(r.center.dx, r.center.dy + 14)
        ..lineTo(r.right - 6, r.top + 4),
      line,
    );
    final seal = r.center.translate(0, 14);
    canvas.drawCircle(seal, 30, Paint()..color = const Color(0xFF7B1530));
    canvas.drawCircle(seal, 23, line..color = const Color(0xFFD99AAA));
    canvas.drawPath(
      Path()
        ..moveTo(seal.dx, seal.dy - 12)
        ..lineTo(seal.dx + 10, seal.dy)
        ..lineTo(seal.dx, seal.dy + 12)
        ..lineTo(seal.dx - 10, seal.dy)
        ..close(),
      Paint()..color = const Color(0xFFF2D7DD),
    );
  }

  @override
  bool shouldRepaint(_Envelope old) => false;
}
