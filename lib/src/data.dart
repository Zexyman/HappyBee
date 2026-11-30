import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

const int maxPhotoBytes = 5 * 1024 * 1024;

enum ChildAvatar {
  bee('Abeja'),
  star('Estrella'),
  flower('Flor');

  const ChildAvatar(this.label);
  final String label;
}

class ChildProfile {
  const ChildProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.avatar,
  });

  static const primaryId = 'principal';

  factory ChildProfile.fromMap(String id, Map<String, dynamic> data) {
    return ChildProfile(
      id: id,
      name: (data['nombre'] ?? data['alias']) as String? ?? '',
      age: data['edad'] as int? ?? 7,
      avatar: ChildAvatar.values.firstWhere(
        (value) => value.name == data['avatar'],
        orElse: () => ChildAvatar.bee,
      ),
    );
  }

  final String id;
  final String name;
  final int age;
  final ChildAvatar avatar;

  Map<String, Object> toMap() => {
    'nombre': name,
    'edad': age,
    'avatar': avatar.name,
  };
}

enum EvidenceStatus {
  saved('guardada', 'Foto guardada'),
  noConsent('sin_consentimiento', 'Cámara sin autorización'),
  skipped('omitida', 'Foto omitida'),
  denied('permiso_denegado', 'Permiso denegado'),
  unavailable('camara_no_disponible', 'Cámara no disponible'),
  uploadFailed('error_subida', 'Foto sin subir');

  const EvidenceStatus(this.key, this.label);
  final String key;
  final String label;
}

class BrushingSession {
  const BrushingSession({
    required this.id,
    required this.startedAt,
    required this.seconds,
    required this.completed,
    required this.evidence,
    required this.photoPath,
  });

  factory BrushingSession.fromMap(String id, Map<String, dynamic> data) {
    final receivedPath = data['evidenciaRuta'] ?? data['evidenciaUrl'];
    final photoPath =
        receivedPath is String && receivedPath.startsWith('evidence/')
        ? receivedPath
        : null;
    return BrushingSession(
      id: id,
      startedAt: (data['fecha'] as Timestamp).toDate(),
      seconds: data['duracion'] as int,
      completed: data['estado'] == 'completada',
      evidence: EvidenceStatus.values.firstWhere(
        (value) => value.key == data['estadoEvidencia'],
        orElse: () =>
            photoPath == null ? EvidenceStatus.skipped : EvidenceStatus.saved,
      ),
      photoPath: photoPath,
    );
  }

  final String id;
  final DateTime startedAt;
  final int seconds;
  final bool completed;
  final EvidenceStatus evidence;
  final String? photoPath;

  Map<String, Object?> toMap() => {
    'fecha': Timestamp.fromDate(startedAt),
    'duracion': seconds,
    'estado': completed ? 'completada' : 'interrumpida',
    'evidenciaRuta': photoPath,
    'estadoEvidencia': evidence.key,
  };
}

class GuardianRepository {
  GuardianRepository(this.user) : _db = FirebaseFirestore.instance;

  final User user;
  final FirebaseFirestore _db;
  FirebaseStorage get _storage => FirebaseStorage.instance;

  DocumentReference<Map<String, dynamic>> get _guardian =>
      _db.collection('users').doc(user.uid);

  DocumentReference<Map<String, dynamic>> _child(String id) =>
      _guardian.collection('children').doc(id);

  CollectionReference<Map<String, dynamic>> _sessions(String childId) =>
      _child(childId).collection('brushing_sessions');

  Future<void> saveGuardian() {
    final displayName = user.displayName?.trim();
    return _guardian.set({
      'nombre': displayName != null && displayName.length >= 2
          ? displayName
          : 'Apoderado',
      'email': user.email!,
      'rol': 'apoderado',
    });
  }

  Stream<ChildProfile?> watchChild() =>
      _child(ChildProfile.primaryId).snapshots().map((snapshot) {
        final data = snapshot.data();
        return data == null ? null : ChildProfile.fromMap(snapshot.id, data);
      });

  Future<void> saveChild(ChildProfile child) =>
      _child(child.id).set(child.toMap());

  Stream<List<BrushingSession>> watchSessions(String childId) =>
      _sessions(childId)
          .orderBy('fecha', descending: true)
          .limit(30)
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
                .map((doc) => BrushingSession.fromMap(doc.id, doc.data()))
                .toList(growable: false),
          );

  String newSessionId(String childId) => _sessions(childId).doc().id;

  Future<String> uploadPhoto(String sessionId, Uint8List bytes) async {
    final path = 'evidence/${user.uid}/$sessionId.jpg';
    final upload = _storage
        .ref(path)
        .putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
    try {
      await upload.timeout(const Duration(seconds: 20));
    } finally {
      if (upload.snapshot.state == TaskState.running ||
          upload.snapshot.state == TaskState.paused) {
        await upload.cancel();
      }
    }
    return path;
  }

  Future<void> saveSession(String childId, BrushingSession session) =>
      _sessions(childId).doc(session.id).set(session.toMap());

  Future<Uint8List?> readPhoto(String path) async {
    if (!path.startsWith('evidence/${user.uid}/')) {
      return null;
    }
    return _storage
        .ref(path)
        .getData(maxPhotoBytes)
        .timeout(const Duration(seconds: 20));
  }
}

String dataError(Object error) {
  if (error is FirebaseException && error.code == 'permission-denied') {
    return 'Acceso denegado. Confirma tu cuenta y las reglas de Firebase.';
  }
  return 'No se pudo conectar con Firebase. Revisa Internet e inténtalo de nuevo.';
}
