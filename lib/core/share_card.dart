import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';
import 'brand.dart';
import 'toast.dart';

/// Tarjeta con la marca que se comparte como imagen.
class ShareCard extends StatefulWidget {
  const ShareCard({
    super.key,
    required this.file,
    required this.label,
    required this.child,
    this.accent = const Color(0xFF241052),
  });
  final String file, label;
  final Widget child;
  final Color accent;
  @override
  State<ShareCard> createState() => _ShareCardState();
}

class _ShareCardState extends State<ShareCard> {
  final _card = GlobalKey();

  Future<void> _share() async {
    final overlay = Overlay.of(context, rootOverlay: true);
    try {
      final box = _card.currentContext!.findRenderObject()!;
      final image = await (box as RenderRepaintBoundary).toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(data!.buffer.asUint8List(), mimeType: 'image/png'),
          ],
          fileNameOverrides: ['${widget.file}.png'],
          sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } catch (_) {
      showToast(overlay, 'No se ha podido compartir.', tone: Tone.error);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      RepaintBoundary(
        key: _card,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(36),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                widget.accent,
                const Color(0xFF07060C),
                const Color(0xFF1B1610),
              ],
            ),
          ),
          child: Column(
            children: [
              const AthoxLogo(size: 24),
              const SizedBox(height: 16),
              widget.child,
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      FilledButton.icon(
        onPressed: _share,
        icon: const Icon(CupertinoIcons.share),
        label: Text(widget.label),
      ),
    ],
  );
}
