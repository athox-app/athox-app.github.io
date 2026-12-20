import 'features/social/cloud.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app.dart';
import 'core/brand.dart';
import 'core/fx.dart';
import 'core/intro.dart';
import 'core/reminders.dart';
import 'core/theme.dart';
import 'core/widget_sync.dart';
import 'features/progress/data/game_repository.dart';
import 'features/progress/ui/game_controller.dart';
import 'features/onboarding/ui/onboarding_page.dart';
import 'features/onboarding/ui/tour_page.dart';
import 'l10n/app_localizations.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle.light.copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.black,
    ),
  );
  runApp(const Startup());
}

class _Gate extends ConsumerStatefulWidget {
  const _Gate();
  @override
  ConsumerState<_Gate> createState() => _GateState();
}

class _GateState extends ConsumerState<_Gate> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.listenManual(gameProvider, (_, game) {
      if (game.profile != null) {
        syncReminders(game);
        syncHomeWidget(game);
        ref.read(cloudProvider)?.push(game);
      }
    }, fireImmediately: true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final game = ref.read(gameProvider);
    if (state == AppLifecycleState.resumed && game.profile != null) {
      syncReminders(game);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ready = ref.watch(gameProvider.select((g) => g.profile != null));
    final toured = ref.watch(
      gameProvider.select((g) => g.note('tour').isNotEmpty),
    );
    if (ready && toured) return const AthoxApp();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: athoxTheme(),
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ready
          ? TourPage(
              onDone: () => ref
                  .read(gameProvider.notifier)
                  .apply((g) => g.setNote('tour', 'done')),
            )
          : const OnboardingPage(),
    );
  }
}

class Startup extends StatefulWidget {
  const Startup({super.key});
  @override
  State<Startup> createState() => _StartupState();
}

class _StartupState extends State<Startup> {
  late Future<GameRepository> _loading = _load();
  bool _introDone = false;
  Cloud? _cloud;
  Future<GameRepository> _load() async {
    await Hive.initFlutter();
    final box = await Hive.openBox<String>('athox');
    final repository = HiveGameRepository(box);
    _cloud = Cloud(box);
    // Validate before entering the app, never overwrite unreadable data.
    final game = repository.load();
    // Pone al día las misiones de quien ya hizo el test.
    if (game.profile != null) {
      await repository.save(game.synced().protect(DateTime.now()));
    }
    return repository;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<GameRepository>(
    future: _loading,
    builder: (context, snapshot) {
      if (!_introDone) {
        return Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery.fromView(
            view: View.of(context),
            child: AthoxIntro(onDone: () => setState(() => _introDone = true)),
          ),
        );
      }
      if (snapshot.hasData) {
        return ProviderScope(
          overrides: [
            repositoryProvider.overrideWithValue(snapshot.data!),
            cloudProvider.overrideWithValue(_cloud),
          ],
          child: const _Gate(),
        );
      }
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: athoxTheme(),
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            final l = AppLocalizations.of(context);
            return Scaffold(
              body: SafeArea(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const AthoxLogo(size: 48),
                        const SizedBox(height: 32),
                        if (!snapshot.hasError)
                          Loop(
                            duration: const Duration(seconds: 2),
                            builder: (_, t) => CustomPaint(
                              size: const Size.square(64),
                              painter: AthoxSymbol(
                                outer: (t * 2).clamp(0, 1),
                                inner: (t * 2 - .3).clamp(0, 1),
                                diamond: (t * 2 - .7).clamp(0, 1),
                              ),
                            ),
                          )
                        else ...[
                          Text(
                            l.loadErrorTitle,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 16),
                          Text(l.loadErrorBody),
                          const SizedBox(height: 24),
                          FilledButton(
                            onPressed: () => setState(() => _loading = _load()),
                            child: Text(l.retry),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
    },
  );
}
