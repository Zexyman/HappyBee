import 'package:flutter/material.dart';

const honey = Color(0xFFFFC94A);
const ink = Color(0xFF26352D);
const leaf = Color(0xFF237451);
const cream = Color(0xFFFFFAEC);
const mint = Color(0xFFE6F3E9);
const honeyLight = Color(0xFFFFEAB2);

ThemeData happyBeeTheme() {
  const scheme = ColorScheme.light(
    primary: leaf,
    onPrimary: Colors.white,
    primaryContainer: mint,
    onPrimaryContainer: ink,
    secondary: honey,
    onSecondary: ink,
    secondaryContainer: honeyLight,
    onSecondaryContainer: ink,
    surface: cream,
    onSurface: ink,
    error: Color(0xFFB3261E),
  );
  final theme = ThemeData(useMaterial3: true, colorScheme: scheme);
  return theme.copyWith(
    scaffoldBackgroundColor: cream,
    textTheme: theme.textTheme.apply(bodyColor: ink, displayColor: ink),
    appBarTheme: const AppBarTheme(
      backgroundColor: cream,
      foregroundColor: ink,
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
