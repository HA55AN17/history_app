import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/home_shell.dart';
import 'services/score_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ScoreStore.init();
  runApp(const HeritageApp());
}

class HeritageApp extends StatelessWidget {
  const HeritageApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFFA6492F),
      brightness: Brightness.light,
    ).copyWith(primary: const Color(0xFF9C432B));
    return MaterialApp(
      title: 'ذاكرة المكان',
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
        scaffoldBackgroundColor: const Color(0xFFFAF3EA),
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
