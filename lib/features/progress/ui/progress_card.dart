import 'package:flutter/material.dart';
import '../../../core/brand.dart';
import '../../../core/labels.dart';
import '../../../core/theme.dart';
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
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: athoxSurface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 450),
                  child: Align(
                    key: ValueKey(level.level),
                    alignment: Alignment.centerLeft,
                    child: Text(
                      l.level(level.level),
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                  ),
                ),
              ),
              const AthoxLogo(wordmark: false, size: 48),
            ],
          ),
          Text(
            l.levelTitle(titleIndex(level.level)),
            style: const TextStyle(color: athoxMuted, letterSpacing: 1.5),
          ),
          const SizedBox(height: 20),
          Semantics(
            label: l.xpProgress(level.earned, level.required),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: level.fraction),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 650),
              curve: Curves.easeOutCubic,
              builder: (_, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 5,
                borderRadius: BorderRadius.circular(4),
                color: athoxPurple,
                backgroundColor: const Color(0xFF353538),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l.xpRemaining(level.required - level.earned),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 4),
          Text(l.xpProgress(level.earned, level.required)),
        ],
      ),
    );
  }
}
