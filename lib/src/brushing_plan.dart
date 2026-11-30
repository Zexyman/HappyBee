import 'dart:math';

class BrushingZone {
  const BrushingZone(this.name, this.shortName, this.upper);

  final String name;
  final String shortName;
  final bool upper;

  String get instruction => upper
      ? 'Desde la encía de arriba, barre suavemente hacia abajo.'
      : 'Desde la encía de abajo, barre suavemente hacia arriba.';
}

const brushingZones = [
  BrushingZone('Arriba a tu izquierda', 'Izquierda', true),
  BrushingZone('Arriba a tu derecha', 'Derecha', true),
  BrushingZone('Abajo a tu derecha', 'Derecha', false),
  BrushingZone('Abajo a tu izquierda', 'Izquierda', false),
];

const secondsPerZone = 30;
const routineSeconds = secondsPerZone * 4;

int zoneIndex(int elapsed) =>
    (elapsed ~/ secondsPerZone).clamp(0, brushingZones.length - 1);

int chooseCaptureSecond(Random random) {
  final earliest = routineSeconds ~/ 5;
  final latest = routineSeconds * 3 ~/ 4;
  return earliest + random.nextInt(latest - earliest + 1);
}

String clockLabel(int seconds) =>
    '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
