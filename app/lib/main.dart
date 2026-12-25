// 言路 KotobaPath 应用入口
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import 'common.dart';
import 'models.dart';
import 'screens/onboarding.dart';
import 'screens/shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = await ContentRepository.load();
  final state = await AppState.load(repo);
  runApp(KotobaApp(repo: repo, state: state));
}

ThemeData _buildTheme(bool dark) {
  final brightness = dark ? Brightness.dark : Brightness.light;
  final scheme = ColorScheme.fromSeed(
    seedColor: kTeal,
    brightness: brightness,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: brightness,
    scaffoldBackgroundColor: dark ? const Color(0xFF111A1A) : kPaper,
    fontFamily: Platform.isWindows ? 'Yu Gothic UI' : null,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: scheme.onSurface,
        fontSize: 20,
        fontWeight: FontWeight.w800,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? const Color(0xFF1D2A2A) : Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.primary, width: 1.6),
      ),
    ),
  );
}

class KotobaApp extends StatelessWidget {
  final ContentRepository repo;
  final AppState state;
  const KotobaApp({super.key, required this.repo, required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: '言路 KotobaPath',
          themeMode: state.settings.darkMode ? ThemeMode.dark : ThemeMode.light,
          theme: _buildTheme(false),
          darkTheme: _buildTheme(true),
          home: state.settings.onboardingDone
              ? MainShell(repo: repo, state: state)
              : OnboardingPage(repo: repo, state: state),
        );
      },
    );
  }
}
