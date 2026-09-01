import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_theme.dart';
import 'l10n/app_localizations.dart';
import 'screens/setup_screen.dart';
import 'screens/table_screen.dart';
import 'state/game_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FlipSevenApp());
}

class FlipSevenApp extends StatefulWidget {
  const FlipSevenApp({super.key});

  @override
  State<FlipSevenApp> createState() => _FlipSevenAppState();
}

class _FlipSevenAppState extends State<FlipSevenApp> {
  final GameController game = GameController();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: game,
      builder: (context, _) {
        return MaterialApp(
          title: 'Flip7 Card Counter',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(false),
          darkTheme: buildTheme(true),
          themeMode: game.dark ? ThemeMode.dark : ThemeMode.light,
          locale: game.locale == AppLocale.tr
              ? const Locale('tr')
              : const Locale('en'),
          supportedLocales: const [Locale('en'), Locale('tr')],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: game.started
              ? TableScreen(game: game)
              : SetupScreen(game: game),
        );
      },
    );
  }
}
