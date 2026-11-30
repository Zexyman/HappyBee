import 'package:flutter_test/flutter_test.dart';
import 'package:happybee/main.dart';

void main() {
  testWidgets('la app informa qué hacer si falta la configuración Firebase', (
    tester,
  ) async {
    await tester.pumpWidget(const HappyBeeApp(configured: false));
    await tester.pumpAndSettle();
    expect(find.text('Conecta HappyBee a Firebase'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
