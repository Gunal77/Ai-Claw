import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/home_screen.dart';
import 'screens/chart_screen.dart';
import 'screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AiClawApp());
}

class AiClawApp extends StatelessWidget {
  const AiClawApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Claw Assistant',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      home: const MainShell(),
    );
  }

  ThemeData _buildTheme() {
    const bgDark    = Color(0xFF0A0E1A);
    const bgCard    = Color(0xFF111827);
    const accent    = Color(0xFFFF5A36);   // OpenClaw coral
    const accentSoft= Color(0xFF1ECFB0);   // teal glow
    const textPrim  = Color(0xFFF0EEE8);
    const textMuted = Color(0xFF6B7280);

    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgDark,
      colorScheme: const ColorScheme.dark(
        primary: accent,
        secondary: accentSoft,
        surface: bgCard,
        onPrimary: Colors.white,
        onSurface: textPrim,
      ),
      fontFamily: 'Courier',
      textTheme: const TextTheme(
        displayLarge: TextStyle(color: textPrim, fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.5),
        titleLarge:   TextStyle(color: textPrim, fontSize: 18, fontWeight: FontWeight.w600),
        bodyMedium:   TextStyle(color: textMuted, fontSize: 14, height: 1.6),
        labelSmall:   TextStyle(color: accent,   fontSize: 11, letterSpacing: 1.4, fontWeight: FontWeight.w700),
      ),
      cardTheme: CardThemeData(
        color: bgCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF1F2937), width: 1),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: bgDark,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrim,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          fontFamily: 'Courier',
        ),
        iconTheme: IconThemeData(color: textPrim),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final _screens = const [
    HomeScreen(),
    ChartScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: _BottomNav(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const _BottomNav({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    const accent  = Color(0xFFFF5A36);
    const bgCard  = Color(0xFF111827);
    const muted   = Color(0xFF4B5563);

    return Container(
      decoration: const BoxDecoration(
        color: bgCard,
        border: Border(top: BorderSide(color: Color(0xFF1F2937))),
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTap,
        backgroundColor: bgCard,
        selectedItemColor: accent,
        unselectedItemColor: muted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.8),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.mic_rounded),        label: 'VOICE'),
          BottomNavigationBarItem(icon: Icon(Icons.account_tree_rounded),label: 'CHART'),
          BottomNavigationBarItem(icon: Icon(Icons.tune_rounded),        label: 'SETTINGS'),
        ],
      ),
    );
  }
}
