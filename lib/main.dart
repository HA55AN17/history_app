import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/home_shell.dart';
import 'services/score_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ScoreStore.init();
  runApp(const SustainabilityApp());
}

class SustainabilityApp extends StatelessWidget {
  const SustainabilityApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF2E7D32),
      brightness: Brightness.light,
    );
    return MaterialApp(
      title: 'عالم مستدام',
      debugShowCheckedModeBanner: false,
      // واجهة عربية بالكامل (من اليمين إلى اليسار).
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: const Color(0xFFF4F8F3),
        appBarTheme: AppBarTheme(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          centerTitle: true,
        ),
      ),
      home: const HomeShell(),
    );
  }
}
