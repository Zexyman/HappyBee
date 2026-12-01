import 'package:flutter/material.dart';

const beeYellow = Color(0xFFFEEF2F);
const ink = Color(0xFF231F20);
const brandBlue = Color(0xFF2773BA);
const blueWhite = Color(0xFFEEF5FC);
const sky = Color(0xFFE1EEF9);
const cream = Color(0xFFFDFAD7);
const brandFont = 'LouisGeorgeCafe';

ThemeData happyBeeTheme() {
  const scheme = ColorScheme.light(
    primary: brandBlue,
    onPrimary: Colors.white,
    primaryContainer: sky,
    onPrimaryContainer: ink,
    secondary: beeYellow,
    onSecondary: ink,
    secondaryContainer: cream,
    onSecondaryContainer: ink,
    surface: blueWhite,
    onSurface: ink,
    error: Color(0xFFB3261E),
  );
  final theme = ThemeData(useMaterial3: true, colorScheme: scheme);
  final base = theme.textTheme.apply(bodyColor: ink, displayColor: brandBlue);
  TextStyle? heading(TextStyle? style) =>
      style?.copyWith(fontFamily: brandFont, fontWeight: FontWeight.w700);
  return theme.copyWith(
    scaffoldBackgroundColor: blueWhite,
    textTheme: base.copyWith(
      displayLarge: heading(base.displayLarge),
      displayMedium: heading(base.displayMedium),
      displaySmall: heading(base.displaySmall),
      headlineLarge: heading(base.headlineLarge),
      headlineMedium: heading(base.headlineMedium),
      headlineSmall: heading(base.headlineSmall),
      titleLarge: heading(base.titleLarge?.copyWith(color: brandBlue)),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: blueWhite,
      foregroundColor: brandBlue,
      scrolledUnderElevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
  );
}

class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset(
        'assets/brand/logo/logo-principal.png',
        width: 265,
        fit: BoxFit.contain,
        semanticLabel: 'Happy Bee',
      ),
    );
  }
}

class BeeMark extends StatelessWidget {
  const BeeMark({super.key, this.size = 60});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset(
        'assets/brand/logo/isotipo.png',
        width: size,
        height: size,
        excludeFromSemantics: true,
      ),
    );
  }
}

class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: children,
        ),
      ),
    );
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.child,
    this.color = Colors.white,
  });

  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: ink.withValues(alpha: 0.09)),
      ),
      child: child,
    );
  }
}

class ErrorNotice extends StatelessWidget {
  const ErrorNotice(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        message,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
        semanticsLabel: 'Error. $message',
      ),
    );
  }
}
