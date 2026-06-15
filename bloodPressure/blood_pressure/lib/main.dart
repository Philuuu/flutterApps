import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'providers/blood_pressure_provider.dart';
import 'providers/language_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BloodPressureApp());
}

class BloodPressureApp extends StatelessWidget {
  const BloodPressureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => BloodPressureProvider()..init()),
      ],
      child: Consumer2<LanguageProvider, ThemeProvider>(
        builder: (context, languageProvider, themeProvider, _) {
          final isDark = themeProvider.isDarkMode;

          final lightScheme = ColorScheme.fromSeed(
            seedColor: const Color(0xFF1565C0),
            brightness: Brightness.light,
          ).copyWith(
            primary: const Color(0xFF1565C0),
            secondary: const Color(0xFF42A5F5),
            surface: const Color(0xFFF0F4FF),
          );

          final darkScheme = ColorScheme.fromSeed(
            seedColor: const Color(0xFF1565C0),
            brightness: Brightness.dark,
          ).copyWith(
            primary: const Color(0xFF42A5F5),
            secondary: const Color(0xFF1565C0),
            surface: const Color(0xFF0A0E1A),
          );

          final scheme = isDark ? darkScheme : lightScheme;

          final theme = ThemeData(
            useMaterial3: true,
            colorScheme: scheme,
            brightness: isDark ? Brightness.dark : Brightness.light,
            scaffoldBackgroundColor: scheme.surface,
            appBarTheme: AppBarTheme(
              centerTitle: false,
              elevation: 0,
              backgroundColor: Colors.transparent,
              foregroundColor: isDark ? Colors.white : const Color(0xFF0D47A1),
            ),
            cardTheme: CardThemeData(
              elevation: 0,
              color: isDark ? const Color(0xFF141C2E) : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            floatingActionButtonTheme: FloatingActionButtonThemeData(
              elevation: 0,
              backgroundColor: isDark ? const Color(0xFF42A5F5) : const Color(0xFF1565C0),
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
            ),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                backgroundColor: isDark ? const Color(0xFF42A5F5) : const Color(0xFF1565C0),
                foregroundColor: Colors.white,
              ),
            ),
          );

          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Blutdruck',
            locale: languageProvider.locale,
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('de'), Locale('en')],
            theme: theme,
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
