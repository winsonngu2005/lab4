import 'package:flutter/material.dart';

import 'aesthetic_screen.dart';
import 'auth_screen.dart';
import 'database.dart';
import 'models.dart';
import 'theme.dart';
import 'theme_prefs.dart';
import 'wardrobe_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  db = await AppDatabase.open();
  final isDarkMode = await ThemePrefs.loadThemeMode();
  runApp(StyleApp(initialIsDarkMode: isDarkMode));
}

class StyleApp extends StatefulWidget {
  const StyleApp({super.key, this.initialIsDarkMode = true});

  final bool initialIsDarkMode;

  @override
  State<StyleApp> createState() => _StyleAppState();
}

class _StyleAppState extends State<StyleApp> {
  User? _user;
  bool _changingStyle = false;
  late bool _isDarkMode = widget.initialIsDarkMode;
  bool _savingTheme = false;

  Future<void> _toggleTheme() async {
    if (_savingTheme) return;

    final nextMode = !_isDarkMode;
    _savingTheme = true;
    try {
      await ThemePrefs.saveThemeMode(nextMode);
      if (mounted) setState(() => _isDarkMode = nextMode);
    } finally {
      _savingTheme = false;
    }
  }

  void _logOut() {
    setState(() {
      _user = null;
      _changingStyle = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    final aesthetic = aestheticById(user?.aesthetic);
    final accent = aesthetic == null ? AppColors.brand : Color(aesthetic.color);

    final Widget screen;

    if (user == null) {
      screen = AuthScreen(
        onToggleTheme: _toggleTheme,
        onLogin: (loggedInUser) => setState(() => _user = loggedInUser),
      );
    } else if (aesthetic == null || _changingStyle) {
      screen = AestheticPickerScreen(
        user: user,
        onSaved: (id) {
          setState(() {
            _user = User(user.id, user.email, id);
            _changingStyle = false;
          });
        },
        onLogout: _logOut,
        onCancel: aesthetic == null
            ? null
            : () => setState(() => _changingStyle = false),
      );
    } else {
      screen = WardrobeScreen(
        key: ValueKey('${user.id}:${aesthetic.id}'),
        user: user,
        onChangeStyle: () => setState(() => _changingStyle = true),
        onToggleTheme: _toggleTheme,
        onLogout: _logOut,
      );
    }

    return MaterialApp(
      title: 'StyleTS',
      debugShowCheckedModeBanner: false,
      theme: appTheme(accent, brightness: Brightness.light),
      darkTheme: appTheme(accent),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      themeAnimationDuration: Duration.zero,
      home: screen,
    );
  }
}
