import 'package:flutter/material.dart';
import '../../../core/labels.dart';
import '../../../core/luxe.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/extras.dart';
import '../domain/game.dart';

class ProgressCard extends StatelessWidget {
  const ProgressCard({super.key, required this.game});
  final GameState game;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final level = game.level;
    return MemberCard(
      level: l.level(level.level),
      title: l.levelTitle(titleIndex(level.level)),
      xpText: l.xpProgress(level.earned, level.required),
      remainingText: l.xpRemaining(level.required - level.earned),
      fraction: level.fraction,
    );
  }
}
