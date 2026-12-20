import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/character.dart';
import '../../../core/fx.dart';
import '../../../core/labels.dart';
import '../../../core/luxe.dart';
import '../../../core/page.dart';
import '../../../core/share_card.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/extras.dart';
import '../domain/month.dart';
import 'game_controller.dart';

const _months = [
  'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', //
  'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
];
const _weekdays = [
  'lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo', //
];

String _count(int n, String one, String many) => '$n ${n == 1 ? one : many}';

/// Tu mes contado en tarjetas que se pasan con el dedo.
class WrappedPage extends ConsumerStatefulWidget {
  const WrappedPage({super.key});
  @override
  ConsumerState<WrappedPage> createState() => _WrappedPageState();
}

class _WrappedPageState extends ConsumerState<WrappedPage> {
  final _pages = PageController();
  int _page = 0;
  bool _previous = false;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final game = ref.watch(gameProvider);
    final now = DateTime.now();
    final month = DateTime.utc(now.year, now.month - (_previous ? 1 : 0));
    final recap = MonthRecap.of(game, month);
    final name = _months[month.month - 1];
    final form = decayedForm(game.xp, idleDays(game, now));

    Widget slide(String top, String big, String bottom, Color color) =>
        Container(
          padding: const EdgeInsets.all(28),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(36),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color, const Color(0xFF07060C)],
            ),
          ),
          child: Center(
            child: Appear(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: 260,
                  child: Column(
                    children: [
                      Text(
                        top,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 20),
                      ),
                      const SizedBox(height: 14),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          big,
                          style: const TextStyle(
                            fontSize: 96,
                            fontWeight: FontWeight.w100,
                            color: champagne,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        bottom,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: athoxMuted),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );

    final slides = [
      slide(
        'En $name cumpliste',
        '${recap.missions}',
        'misiones. Cada una cuenta.',
        const Color(0xFF3A1690),
      ),
      slide(
        'Apareciste',
        '${recap.activeDays}',
        '${recap.activeDays == 1 ? 'día' : 'días'}. Tu mejor racha del mes: ${recap.bestRun}.',
        const Color(0xFF8A3A0E),
      ),
      if (recap.topStat != null)
        slide(
          'Donde más creciste',
          l.stat(recap.topStat!),
          'Ahí se te nota.',
          const Color(0xFF0F5F4A),
        ),
      if (recap.topWeekday != null)
        slide(
          'Tu día más fuerte',
          _weekdays[recap.topWeekday! - 1],
          'Aprovéchalo para lo difícil.',
          const Color(0xFF7A1030),
        ),
      SingleChildScrollView(
        child: ShareCard(
          file: 'mi-mes-athox',
          label: 'Compartir mi mes',
          child: Column(
            children: [
              Eyebrow('Mi $name', color: champagne),
              const SizedBox(height: 8),
              Character(form: form, height: 190, look: game.style),
              const SizedBox(height: 8),
              Text(
                '${recap.xp} XP',
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w100,
                ),
              ),
              Text(
                '${_count(recap.missions, 'misión', 'misiones')} · '
                '${_count(recap.activeDays, 'día', 'días')} · '
                '${_count(recap.chests, 'cofre', 'cofres')}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: athoxMuted),
              ),
            ],
          ),
        ),
      ),
    ];
    final current = _page.clamp(0, slides.length - 1);

    return AthoxPage(
      eyebrow: 'Resumen',
      title: 'Tu $name',
      children: [
        Segmented<bool>(
          value: _previous,
          options: const [(false, 'Este mes'), (true, 'El anterior')],
          onChanged: (v) {
            HapticFeedback.selectionClick();
            setState(() {
              _previous = v;
              _page = 0;
            });
            if (_pages.hasClients) _pages.jumpToPage(0);
          },
        ),
        const SizedBox(height: 16),
        if (recap.missions == 0)
          const Padding(
            padding: EdgeInsets.all(30),
            child: Text(
              'Aún no hay nada que contar de este mes.',
              textAlign: TextAlign.center,
              style: TextStyle(color: athoxMuted),
            ),
          )
        else ...[
          SizedBox(
            height: 520,
            child: PageView(
              controller: _pages,
              onPageChanged: (i) => setState(() => _page = i),
              children: slides,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < slides.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Diamond(
                    size: 9,
                    color: i == current ? champagne : Colors.white24,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
