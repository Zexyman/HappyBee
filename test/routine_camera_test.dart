import 'dart:async';
import 'dart:typed_data';

import 'package:camera/camera.dart' show CameraPreview;
import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:happybee/src/brand.dart';
import 'package:happybee/src/camera_evidence.dart';
import 'package:happybee/src/data.dart';
import 'package:happybee/src/routine.dart';

void main() {
  late _TestCameraPlatform camera;

  setUp(() {
    final original = CameraPlatform.instance;
    camera = _TestCameraPlatform();
    CameraPlatform.instance = camera;
    addTearDown(() => CameraPlatform.instance = original);
  });

  testWidgets('toma una sola foto al llegar al segundo programado', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final results = <CaptureResult>[];

    Widget screen(int elapsed) => MaterialApp(
      home: Scaffold(
        body: RoutineCamera(
          elapsed: elapsed,
          captureAt: 30,
          allowCapture: true,
          onResult: results.add,
        ),
      ),
    );

    await tester.pumpWidget(screen(29));
    await tester.pump();
    final preview = find.byType(CameraPreview);
    expect(preview, findsOneWidget);
    final controller = tester.widget<CameraPreview>(preview).controller;
    expect(camera.opened, [CameraLensDirection.front]);
    expect(camera.captured, isEmpty);

    await tester.pumpWidget(screen(30));
    await tester.pump();
    expect(camera.captured, [1]);
    expect(tester.widget<CameraPreview>(preview).controller, same(controller));

    final bytes = Uint8List.fromList([0xff, 0xd8, 0xff, 0xd9]);
    camera.photo.complete(XFile.fromData(bytes, mimeType: 'image/jpeg'));
    await tester.pump();
    expect(results, hasLength(1));
    expect(results.single.status, EvidenceStatus.saved);
    expect(results.single.bytes, orderedEquals(bytes));

    await tester.pumpWidget(screen(40));
    expect(camera.captured, [1]);
    expect(tester.widget<CameraPreview>(preview).controller, same(controller));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(camera.closed, [1]);
    expect(preview, findsNothing);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();
    expect(preview, findsOneWidget);
    expect(camera.opened, [
      CameraLensDirection.front,
      CameraLensDirection.front,
    ]);
    expect(camera.captured, [1]);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('descarta una captura pendiente al apagar la cámara', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final results = <CaptureResult>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RoutineCamera(
            elapsed: 30,
            captureAt: 30,
            allowCapture: true,
            onResult: results.add,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(camera.captured, [1]);

    await tester.pumpWidget(const SizedBox.shrink());
    camera.photo.complete(XFile.fromData(Uint8List.fromList([1, 2, 3])));
    await tester.pump();

    expect(camera.closed, [1]);
    expect(results, isEmpty);
  });

  testWidgets('la guía y su animación siguen visibles junto a la cámara', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 820));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpWidget(
      MaterialApp(
        theme: happyBeeTheme(),
        home: RoutinePage(
          repository: _RoutineRepository(),
          child: const ChildProfile(
            id: 'principal',
            name: 'Perfil de prueba',
            age: 9,
            avatar: ChildAvatar.bee,
          ),
        ),
      ),
    );

    expect(camera.opened, isEmpty);
    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();
    final start = find.text('Comenzar rutina');
    await tester.scrollUntilVisible(start, 120);
    await tester.ensureVisible(start);
    await tester.pump();
    await tester.tap(start);
    await tester.pump();
    await tester.pump();

    expect(find.text('02:00'), findsOneWidget);
    final preview = find.byType(CameraPreview);
    expect(preview, findsOneWidget);

    final motion = find.byType(SweepMotion);
    final animation = find.descendant(
      of: motion,
      matching: find.byType(CustomPaint),
    );
    final painter = tester.widget<CustomPaint>(animation).painter!;
    await tester.pump(const Duration(milliseconds: 250));
    expect(
      tester.widget<CustomPaint>(animation).painter!.shouldRepaint(painter),
      isTrue,
    );
    expect(preview, findsOneWidget);

    final disable = find.text('Desactivar cámara');
    await tester.scrollUntilVisible(disable, 120);
    await tester.ensureVisible(disable);
    await tester.pump();
    await tester.tap(disable);
    await tester.pump();
    expect(find.byType(CameraPreview), findsNothing);
    expect(find.byType(SweepMotion), findsOneWidget);
    expect(camera.closed, [1]);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}

class _RoutineRepository extends Fake implements GuardianRepository {
  @override
  String newSessionId(String childId) => 'sesion-prueba';
}

class _TestCameraPlatform extends CameraPlatform {
  final opened = <CameraLensDirection>[];
  final closed = <int>[];
  final captured = <int>[];
  late final photo = Completer<XFile>();

  @override
  Future<List<CameraDescription>> availableCameras() async => const [
    CameraDescription(
      name: 'trasera',
      lensDirection: CameraLensDirection.back,
      sensorOrientation: 90,
    ),
    CameraDescription(
      name: 'frontal',
      lensDirection: CameraLensDirection.front,
      sensorOrientation: 270,
    ),
  ];

  @override
  Future<int> createCameraWithSettings(
    CameraDescription cameraDescription,
    MediaSettings mediaSettings,
  ) async {
    opened.add(cameraDescription.lensDirection);
    return opened.length;
  }

  @override
  Future<void> initializeCamera(
    int cameraId, {
    ImageFormatGroup imageFormatGroup = ImageFormatGroup.unknown,
  }) async {}

  @override
  Stream<CameraInitializedEvent> onCameraInitialized(int cameraId) =>
      Stream.value(
        CameraInitializedEvent(
          cameraId,
          640,
          480,
          ExposureMode.auto,
          false,
          FocusMode.auto,
          false,
        ),
      );

  @override
  Stream<CameraErrorEvent> onCameraError(int cameraId) =>
      Stream.fromFuture(Completer<CameraErrorEvent>().future);

  @override
  Stream<DeviceOrientationChangedEvent> onDeviceOrientationChanged() =>
      const Stream.empty();

  @override
  Widget buildPreview(int cameraId) => const ColoredBox(color: Colors.blueGrey);

  @override
  Future<XFile> takePicture(int cameraId) {
    captured.add(cameraId);
    return photo.future;
  }

  @override
  Future<void> dispose(int cameraId) async => closed.add(cameraId);
}
