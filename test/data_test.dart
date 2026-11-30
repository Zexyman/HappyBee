import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:happybee/src/data.dart';

void main() {
  test(
    'convierte una respuesta de perfil en un objeto y conserva el esquema',
    () {
      final profile = ChildProfile.fromMap('principal', {
        'alias': 'Luna de prueba',
        'edad': 9,
        'avatar': 'star',
      });
      expect(profile.id, 'principal');
      expect(profile.avatar, ChildAvatar.star);
      expect(profile.toMap(), {
        'nombre': 'Luna de prueba',
        'edad': 9,
        'avatar': 'star',
      });
    },
  );

  test(
    'lee una ruta antigua de evidencia y vuelve a usar el campo vigente',
    () {
      final timestamp = Timestamp.fromDate(DateTime.utc(2026, 12, 1, 12));
      final session = BrushingSession.fromMap('sesion', {
        'fecha': timestamp,
        'duracion': 120,
        'estado': 'completada',
        'evidenciaUrl': 'evidence/uid/sesion.jpg',
      });
      expect(session.completed, true);
      expect(session.evidence, EvidenceStatus.saved);
      expect(session.toMap()['evidenciaRuta'], 'evidence/uid/sesion.jpg');
      expect(session.toMap()['fecha'], timestamp);
    },
  );

  test('los enlaces públicos antiguos no son rutas privadas utilizables', () {
    final session = BrushingSession.fromMap('sesion', {
      'fecha': Timestamp.now(),
      'duracion': 18,
      'estado': 'interrumpida',
      'evidenciaUrl': 'https://example.invalid/antigua.jpg',
    });
    expect(session.photoPath, isNull);
    expect(session.evidence, EvidenceStatus.skipped);
  });
}
