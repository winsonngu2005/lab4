import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import 'models.dart';

class AppColors {
  static const bg = Color(0xFF0B0B0E);
  static const surface = Color(0xFF141418);
  static const surfaceHigh = Color(0xFF1D1D23);
  static const line = Color(0x1AFFFFFF);
  static const brand = Color(0xFFB8A1E3);
}

TextStyle serif(
  double size, {
  FontWeight weight = FontWeight.w700,
  FontStyle? style,
  Color? color,
  double height = 1.08,
}) {
  return TextStyle(
    fontFamily: 'Georgia',
    fontFamilyFallback: const ['serif', 'Noto Serif', 'Times New Roman'],
    fontSize: size,
    fontWeight: weight,
    fontStyle: style,
    color: color,
    height: height,
    letterSpacing: -0.4,
  );
}

Color onColor(Color color) {
  return ThemeData.estimateBrightnessForColor(color) == Brightness.dark
      ? Colors.white
      : const Color(0xFF111114);
}

Color readable(Color color) {
  return color.computeLuminance() < 0.15
      ? Color.lerp(color, Colors.white, 0.4)!
      : color;
}

ThemeData appTheme(Color accent, {Brightness brightness = Brightness.dark}) {
  if (brightness == Brightness.light) {
    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        shape: StadiumBorder(),
      ),
    );
  }

  final onAccent = onColor(accent);
  final scheme =
      ColorScheme.fromSeed(
        seedColor: accent,
        brightness: Brightness.dark,
      ).copyWith(
        primary: accent,
        onPrimary: onAccent,
        surface: AppColors.surface,
        onSurface: Colors.white,
        surfaceContainerHigh: AppColors.surfaceHigh,
        surfaceContainerHighest: AppColors.surfaceHigh,
        outlineVariant: AppColors.line,
      );

  final fieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: const BorderSide(color: AppColors.line),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.bg,
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.05),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      border: fieldBorder,
      enabledBorder: fieldBorder,
      focusedBorder: fieldBorder.copyWith(
        borderSide: BorderSide(color: accent, width: 1.6),
      ),
      labelStyle: const TextStyle(color: Colors.white60),
      floatingLabelStyle: TextStyle(
        color: readable(accent),
        fontWeight: FontWeight.w600,
      ),
      hintStyle: const TextStyle(color: Colors.white30),
      prefixIconColor: Colors.white54,
      suffixIconColor: Colors.white54,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: onAccent,
        disabledBackgroundColor: Colors.white.withValues(alpha: 0.08),
        disabledForegroundColor: Colors.white38,
        minimumSize: const Size(64, 56),
        padding: const EdgeInsets.symmetric(horizontal: 28),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: readable(accent),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: accent,
      foregroundColor: onAccent,
      shape: const StadiumBorder(),
      extendedTextStyle: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surfaceHigh,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: Colors.white24,
      modalBarrierColor: Color(0xB3000000),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.surfaceHigh,
      contentTextStyle: const TextStyle(color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: accent,
      selectionColor: accent.withValues(alpha: 0.35),
      selectionHandleColor: accent,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: readable(accent)),
  );
}

IconData aestheticIcon(String id) => switch (id) {
  'grunge' => Icons.grain,
  'indie' => Icons.headphones,
  'rock_punk' => Icons.bolt,
  'soft_boy' => Icons.spa_outlined,
  'y2k' => Icons.auto_awesome,
  'dark_academia' => Icons.menu_book,
  'streetwear' => Icons.skateboarding,
  _ => Icons.checkroom,
};

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String formatDate(String iso) {
  final date = DateTime.tryParse(iso);
  if (date == null) return '';
  return '${date.day} ${_months[date.month - 1]} ${date.year}';
}

String displayName(String email) {
  final name = email
      .split('@')
      .first
      .split(RegExp(r'[._\-+0-9]'))
      .firstWhere((part) => part.isNotEmpty, orElse: () => email);

  if (name.isEmpty) return '';
  return name[0].toUpperCase() + name.substring(1);
}

class GlowBackground extends StatelessWidget {
  const GlowBackground({
    super.key,
    required this.color,
    this.extra = const [],
    required this.child,
  });

  final Color color;
  final List<Color> extra;
  final Widget child;

  static const _spots = [
    Alignment(1.3, -0.2),
    Alignment(-1.2, 0.9),
    Alignment(1.1, 1.2),
  ];

  Widget _glow(Alignment center, Color color, double alpha, double radius) {
    return Positioned.fill(
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: center,
              radius: radius,
              colors: [
                color.withValues(alpha: alpha),
                color.withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: color),
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOut,
        child: child,
        builder: (context, currentColor, child) {
          return Stack(
            fit: StackFit.expand,
            children: [
              _glow(
                const Alignment(-1, -1.1),
                currentColor ?? color,
                0.38,
                1.1,
              ),
              for (var i = 0; i < extra.length && i < _spots.length; i++)
                _glow(_spots[i], extra[i], 0.2, 0.9),
              child!,
            ],
          );
        },
      ),
    );
  }
}

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    this.padding = const EdgeInsets.all(20),
    required this.child,
  });

  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(28);

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.onSurface
                .withValues(alpha: 0.06),
            borderRadius: radius,
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 2.2,
        color: color ?? Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class StylePill extends StatelessWidget {
  const StylePill({
    super.key,
    required this.aesthetic,
    this.onTap,
    this.trailing,
  });

  final Aesthetic aesthetic;
  final VoidCallback? onTap;
  final IconData? trailing;

  @override
  Widget build(BuildContext context) {
    final color = Color(aesthetic.color);
    final shape = StadiumBorder(
      side: BorderSide(color: color.withValues(alpha: 0.55)),
    );

    return Material(
      color: color.withValues(alpha: 0.16),
      shape: shape,
      child: InkWell(
        customBorder: shape,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 14, 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                aestheticIcon(aesthetic.id),
                size: 16,
                color: Theme.of(context).brightness == Brightness.dark
                    ? readable(color)
                    : Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                aesthetic.name,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 6),
                Icon(
                  trailing,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class ErrorBanner extends StatelessWidget {
  const ErrorBanner(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: errorColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: errorColor.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: errorColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: errorColor, fontSize: 13.5),
            ),
          ),
        ],
      ),
    );
  }
}

class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key, required this.onToggle});

  final Future<void> Function() onToggle;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
      icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
      onPressed: () async {
        try {
          await onToggle();
        } catch (_) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not save the theme.')),
          );
        }
      },
    );
  }
}
