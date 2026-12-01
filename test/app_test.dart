import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:happybee/main.dart';
import 'package:happybee/src/auth.dart';
import 'package:happybee/src/brand.dart';

void main() {
  testWidgets('la bienvenida muestra la marca y permite abrir el ingreso', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: happyBeeTheme(),
        home: AuthPage(onSubmitting: (_) {}),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(BrandWordmark), findsOneWidget);
    expect(find.text('Dos minutos para cuidar tu sonrisa'), findsOneWidget);
    expect(happyBeeTheme().textTheme.headlineMedium?.fontFamily, brandFont);
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('Correo electrónico'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('la app informa qué hacer si falta la configuración Firebase', (
    tester,
  ) async {
    await tester.pumpWidget(const HappyBeeApp(configured: false));
    await tester.pumpAndSettle();
    expect(find.text('Conecta Happy Bee a Firebase'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
