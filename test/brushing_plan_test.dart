import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:happybee/src/brushing_plan.dart';

void main() {
  test(
    'cambia de cuadrante cada 30 segundos y conserva el último al terminar',
    () {
      expect(routineSeconds, 120);
      for (var index = 0; index < brushingZones.length; index++) {
        expect(zoneIndex(index * 30), index);
        expect(zoneIndex(index * 30 + 29), index);
      }
      expect(zoneIndex(routineSeconds), 3);
      expect(brushingZones.map((zone) => zone.upper), [
        true,
        true,
        false,
        false,
      ]);
    },
  );

  test('la cámara se programa una vez en una ventana dentro de la rutina', () {
    final random = Random(409);
    final times = List.generate(200, (_) => chooseCaptureSecond(random));
    expect(times, everyElement(inInclusiveRange(24, 90)));
    expect(times.toSet().length, greaterThan(1));
  });

  test('formatea el temporizador con minutos y segundos', () {
    expect(clockLabel(120), '02:00');
    expect(clockLabel(61), '01:01');
    expect(clockLabel(9), '00:09');
  });
}
