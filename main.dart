import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'adhan_service.dart';
import 'shell_page.dart';

const Color kNavy = Color(0xFF0F4C3A); // emerald
const Color kGold = Color(0xFFD9B35B);

/// true = dark mode (saved in settings).
final ValueNotifier<bool> darkMode = ValueNotifier<bool>(false);

/// Warm paper mode (used when dark mode is off).
final ValueNotifier<bool> sepiaMode = ValueNotifier<bool>(false);

bool isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
Color kCard(BuildContext c) {
  Theme.of(c); // rebuild when the theme changes
  if (isDark(c)) return const Color(0xFF163328);
  return sepiaMode.value ? const Color(0xFFFBF3DF) : Colors.white;
}
Color kText(BuildContext c) => isDark(c) ? const Color(0xFFEDE8DA) : Colors.black87;
Color kAccent(BuildContext c) => isDark(c) ? kGold : kNavy;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final p = await SharedPreferences.getInstance();
    darkMode.value = p.getBool('dark') ?? false;
    sepiaMode.value = p.getBool('sepia') ?? false;
  } catch (_) {}
  runApp(const MushafApp());
  scheduleAdhan();
}

class MushafApp extends StatelessWidget {
  const MushafApp({super.key});

  ThemeData _theme(Brightness b) {
    final scheme = ColorScheme.fromSeed(seedColor: kNavy, brightness: b);
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final dark = b == Brightness.dark;
    return base.copyWith(
      textTheme: GoogleFonts.tajawalTextTheme(base.textTheme),
      scaffoldBackgroundColor: dark
          ? const Color(0xFF121A17)
          : sepiaMode.value
              ? const Color(0xFFF1E4C6)
              : const Color(0xFFF8F5EC),
      appBarTheme: const AppBarTheme(
        backgroundColor: kNavy,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([darkMode, sepiaMode]),
      builder: (_, __) => MaterialApp(
        title: 'المصحف الشريف',
        debugShowCheckedModeBanner: false,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        themeMode: darkMode.value ? ThemeMode.dark : ThemeMode.light,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        home: const ShellPage(),
      ),
    );
  }
}
