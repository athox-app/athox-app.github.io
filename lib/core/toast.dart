import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'luxe.dart';
import 'theme.dart';

enum Tone { reward, badge, info, error }

OverlayEntry? _current;

void hideToast() {
  // Aunque aún no se haya dibujado: si no, con dos seguidos el primero se
  // quedaba pegado para siempre.
  _current?.remove();
  _current = null;
}

/// El aviso de athox: una cápsula que baja desde arriba, con orbe de color y
/// una línea que marca cuánto le queda. Solo hay uno a la vez.
void showToast(
  OverlayState overlay,
  String title, {
  String? body,
  Tone tone = Tone.info,
}) {
  if (!overlay.mounted) return;
  hideToast();
  if (tone == Tone.error) {
    HapticFeedback.heavyImpact();
  } else {
    HapticFeedback.lightImpact();
  }
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _Toast(
      title: title,
      body: body,
      tone: tone,
      onGone: () {
        if (_current == entry) hideToast();
      },
    ),
  );
  _current = entry;
  overlay.insert(entry);
}

class _Toast extends StatefulWidget {
  const _Toast({
    required this.title,
    required this.body,
    required this.tone,
    required this.onGone,
  });
  final String title;
  final String? body;
  final Tone tone;
  final VoidCallback onGone;
  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  )..forward().whenComplete(widget.onGone);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (widget.tone) {
      Tone.reward => (CupertinoIcons.bolt_fill, champagne),
      Tone.badge => (CupertinoIcons.rosette, const Color(0xFFFFC94D)),
      Tone.info => (CupertinoIcons.sparkles, const Color(0xFFB79BFF)),
      Tone.error => (CupertinoIcons.exclamationmark, const Color(0xFFFF5C7A)),
    };
    return Positioned(
      top: MediaQuery.paddingOf(context).top + 10,
      left: 14,
      right: 14,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, child) {
          final enter = Curves.easeOutBack.transform(
            (_c.value * 8).clamp(0, 1),
          );
          final leave = Curves.easeInCubic.transform(
            ((_c.value - .9) * 10).clamp(0, 1),
          );
          return Transform.translate(
            offset: Offset(0, -60 * (1 - enter) - 30 * leave),
            child: Opacity(
              opacity: (enter.clamp(0, 1) * (1 - leave)).toDouble(),
              child: child,
            ),
          );
        },
        child: Semantics(
          liveRegion: true,
          child: GestureDetector(
            onTap: widget.onGone,
            onVerticalDragEnd: (_) => widget.onGone(),
            child: Material(
              type: MaterialType.transparency,
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(34),
                  gradient: LinearGradient(
                    colors: [
                      Color.alphaBlend(
                        color.withValues(alpha: .22),
                        const Color(0xFF111015),
                      ),
                      const Color(0xFF111015),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: .28),
                      blurRadius: 30,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 12, 22, 14),
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: color,
                            ),
                            child: Icon(icon, color: const Color(0xFF17130A)),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  widget.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (widget.body != null)
                                  Text(
                                    widget.body!,
                                    style: const TextStyle(
                                      color: athoxMuted,
                                      fontSize: 13,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 34,
                      right: 34,
                      bottom: 0,
                      child: AnimatedBuilder(
                        animation: _c,
                        builder: (_, _) => FractionallySizedBox(
                          widthFactor: 1 - _c.value,
                          child: Container(height: 2, color: color),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
