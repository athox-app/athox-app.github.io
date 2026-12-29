import 'features/routines/routines_page.dart';
import 'core/liquid.dart';
import 'features/grow/grow_pages.dart';
import 'features/care/breathe_page.dart';
import 'features/care/doors.dart';
import 'features/care/food_page.dart';
import 'features/care/journal_page.dart';
import 'features/care/sleep_page.dart';
import 'features/care/study_page.dart';
import 'features/care/support_page.dart';
import 'features/care/workout_page.dart';
import 'features/progress/ui/streak_page.dart';
import 'features/progress/ui/evolution_page.dart';
import 'features/progress/ui/letter_page.dart';
import 'features/progress/ui/wrapped_page.dart';
import 'features/social/duels_page.dart';
import 'features/progress/ui/focus_page.dart';
import 'features/progress/ui/room_page.dart';
import 'features/progress/ui/mood_page.dart';
import 'features/progress/ui/challenges_page.dart';
import 'features/social/league_page.dart';
import 'features/social/account_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/toast.dart';
import 'core/brand.dart';
import 'core/fx.dart';
import 'core/labels.dart';
import 'core/theme.dart';
import 'features/missions/ui/missions_page.dart';
import 'features/profile/ui/profile_page.dart';
import 'features/progress/ui/boss_page.dart';
import 'features/progress/ui/wardrobe_page.dart';
import 'features/progress/ui/week_page.dart';
import 'features/onboarding/ui/onboarding_page.dart';
import 'features/progress/ui/game_controller.dart';
import 'features/progress/ui/celebration.dart';
import 'features/progress/ui/shop.dart';
import 'features/progress/ui/today_page.dart';
import 'l10n/app_localizations.dart';

Page<void> _fade(GoRouterState state, Widget child) => CustomTransitionPage(
  key: state.pageKey,
  child: child,
  transitionDuration: const Duration(milliseconds: 280),
  transitionsBuilder: (_, animation, _, child) => FadeTransition(
    opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
    child: SlideTransition(
      position: Tween(
        begin: const Offset(0, .03),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
      child: child,
    ),
  ),
);

class AthoxApp extends StatefulWidget {
  const AthoxApp({super.key});
  @override
  State<AthoxApp> createState() => _AthoxAppState();
}

class _AthoxAppState extends State<AthoxApp> {
  late final GoRouter _router = GoRouter(
    routes: [
      ShellRoute(
        builder: (context, state, child) =>
            AppShell(path: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (_, s) => _fade(s, const TodayPage()),
          ),
          GoRoute(
            path: '/missions',
            pageBuilder: (_, s) => _fade(s, const MissionsPage()),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (_, s) => _fade(s, const ProfilePage()),
          ),
        ],
      ),
      GoRoute(
        path: '/quiz',
        builder: (context, _) => OnboardingPage(onDone: () => context.go('/')),
      ),
      GoRoute(path: '/wardrobe', builder: (_, _) => const WardrobePage()),
      GoRoute(path: '/boss', builder: (_, _) => const BossPage()),
      GoRoute(path: '/week', builder: (_, _) => const WeekPage()),
      GoRoute(path: '/focus', builder: (_, _) => const FocusPage()),
      GoRoute(path: '/room', builder: (_, _) => const RoomPage()),
      GoRoute(path: '/mood', builder: (_, _) => const MoodPage()),
      GoRoute(path: '/challenges', builder: (_, _) => const ChallengesPage()),
      GoRoute(path: '/league', builder: (_, _) => const LeaguePage()),
      GoRoute(path: '/account', builder: (_, _) => const AccountPage()),
      GoRoute(path: '/streak', builder: (_, _) => const StreakPage()),
      GoRoute(path: '/evolution', builder: (_, _) => const EvolutionPage()),
      GoRoute(path: '/letter', builder: (_, _) => const LetterPage()),
      GoRoute(path: '/wrapped', builder: (_, _) => const WrappedPage()),
      GoRoute(path: '/duels', builder: (_, _) => const DuelsPage()),
      for (final door in doors.entries)
        GoRoute(path: door.key, builder: (_, _) => DoorPage(door.value)),
      GoRoute(path: '/workouts', builder: (_, _) => const WorkoutsPage()),
      GoRoute(path: '/breathe', builder: (_, _) => const BreathePage()),
      GoRoute(path: '/stuck', builder: (_, _) => const StuckPage()),
      GoRoute(path: '/food', builder: (_, _) => const FoodPage()),
      GoRoute(path: '/water', builder: (_, _) => const WaterPage()),
      GoRoute(path: '/routines', builder: (_, _) => const RoutinesPage()),
      GoRoute(path: '/sleep', builder: (_, _) => const SleepPage()),
      GoRoute(path: '/journal', builder: (_, _) => const JournalPage()),
      GoRoute(path: '/study', builder: (_, _) => const StudyPage()),
      GoRoute(path: '/support', builder: (_, _) => const SupportPage()),
      GoRoute(path: '/day', builder: (_, _) => const DayPage()),
      GoRoute(path: '/goals', builder: (_, _) => const GoalsPage()),
      GoRoute(path: '/learn', builder: (_, _) => const LearnPage()),
      GoRoute(path: '/review', builder: (_, _) => const ReviewPage()),
      GoRoute(path: '/shop', builder: (_, _) => const ShopPage()),
    ],
  );
  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Athox',
    debugShowCheckedModeBanner: false,
    theme: athoxTheme(),
    locale: const Locale('es'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: _router,
    builder: (context, child) => Consumer(
      builder: (context, ref, _) => GlassScope(
        on: ref.watch(gameProvider.select((g) => g.glass)),
        child: child!,
      ),
    ),
  );
}

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.path, required this.child});
  final String path;
  final Widget child;
  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    ref.invalidate(clockProvider);
    ref.read(gameProvider.notifier).protect(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    ref.listen(gameProvider, (before, after) {
      if (before != null && after.shieldsUsed > before.shieldsUsed) {
        showToast(
          Overlay.of(context, rootOverlay: true),
          'Tu escudo ha salvado la racha',
          body: 'Ayer quedó vacío. Hoy sigues.',
          tone: Tone.badge,
        );
      }
      if (before == null ||
          after.completions.length <= before.completions.length) {
        return;
      }
      HapticFeedback.mediumImpact();
      final fresh = after.badges.difference(before.badges);
      final badge = fresh.isNotEmpty;
      showToast(
        Overlay.of(context, rootOverlay: true),
        badge
            ? 'Insignia: ${l.badgeTitle(fresh.first)}'
            : l.reward(after.xp - before.xp),
        body: badge
            ? l.reward(after.xp - before.xp)
            : 'Un paso más hacia tu mejor versión.',
        tone: badge ? Tone.badge : Tone.reward,
      );
      if (after.level.level > before.level.level) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) showLevelUp(context, after.level.level);
        });
      }
    });
    final index = widget.path == '/missions'
        ? 1
        : widget.path == '/profile'
        ? 2
        : 0;
    const icons = [
      CupertinoIcons.sun_max,
      CupertinoIcons.checkmark_alt_circle,
      CupertinoIcons.person,
    ];
    final labels = [l.today, l.missions, l.profile];
    void select(int i) => context.go(['/', '/missions', '/profile'][i]);
    return LayoutBuilder(
      builder: (context, constraints) {
        final expanded = constraints.maxWidth >= 720;
        return AmbientBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            extendBody: true,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              scrolledUnderElevation: 0,
              title: const AthoxLogo(),
              titleSpacing: 24,
              toolbarHeight: 72,
            ),
            body: SafeArea(
              top: false,
              bottom: false,
              child: Row(
                children: [
                  if (expanded)
                    NavigationRail(
                      selectedIndex: index,
                      onDestinationSelected: select,
                      backgroundColor: Colors.black,
                      indicatorColor: athoxPurple,
                      labelType: NavigationRailLabelType.all,
                      destinations: List.generate(
                        3,
                        (i) => NavigationRailDestination(
                          icon: Icon(icons[i]),
                          label: Text(labels[i]),
                        ),
                      ),
                    ),
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 760),
                        child: widget.child,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: expanded
                ? null
                : SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: Glass(
                        child: NavigationBar(
                          height: 70,
                          backgroundColor: Colors.transparent,
                          selectedIndex: index,
                          onDestinationSelected: select,
                          destinations: List.generate(
                            3,
                            (i) => NavigationDestination(
                              icon: Icon(icons[i]),
                              label: labels[i],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }
}
