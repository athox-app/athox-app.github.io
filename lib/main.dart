import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app.dart';
import 'core/brand.dart';
import 'core/theme.dart';
import 'features/progress/data/game_repository.dart';
import 'features/progress/ui/game_controller.dart';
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

class Startup extends StatefulWidget {
  const Startup({super.key});
  @override
  State<Startup> createState() => _StartupState();
}

class _StartupState extends State<Startup> {
  late Future<GameRepository> _loading = _load();
  Future<GameRepository> _load() async {
    await Hive.initFlutter();
    final repository = HiveGameRepository(await Hive.openBox<String>('athox'));
    repository
        .load(); // Validate before entering the app, never overwrite unreadable data.
    return repository;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<GameRepository>(
    future: _loading,
    builder: (context, snapshot) {
      if (snapshot.hasData) {
        return ProviderScope(
          overrides: [repositoryProvider.overrideWithValue(snapshot.data!)],
          child: const AthoxApp(),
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
                          const CircularProgressIndicator()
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
