import 'package:flutter/material.dart';
import 'fx.dart';
import 'luxe.dart';

/// Pantalla suelta: fondo, cabecera y contenido con scroll.
class AthoxPage extends StatelessWidget {
  const AthoxPage({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.children,
  });
  final String eyebrow, title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => AmbientBackground(
    child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(backgroundColor: Colors.transparent),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 32),
          children: [
            Eyebrow(eyebrow, color: champagne),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w200),
            ),
            const SizedBox(height: 20),
            ...children,
          ],
        ),
      ),
    ),
  );
}
