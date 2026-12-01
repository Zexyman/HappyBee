import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import 'brand.dart';
import 'data.dart';

class CaptureResult {
  const CaptureResult(this.status, [this.bytes]);

  final EvidenceStatus status;
  final Uint8List? bytes;
}

class RoutineCamera extends StatefulWidget {
  const RoutineCamera({
    super.key,
    required this.elapsed,
    required this.captureAt,
    required this.allowCapture,
    required this.onResult,
  });

  final int elapsed;
  final int captureAt;
  final bool allowCapture;
  final ValueChanged<CaptureResult> onResult;

  @override
  State<RoutineCamera> createState() => _RoutineCameraState();
}

class _RoutineCameraState extends State<RoutineCamera>
    with WidgetsBindingObserver, AutomaticKeepAliveClientMixin<RoutineCamera> {
  late AppLifecycleState _lifecycle;
  CameraController? _controller;
  Future<void> _release = Future<void>.value();
  Future<XFile>? _pendingPhoto;
  EvidenceStatus? _openingFailure;
  bool _opening = false;
  bool _attempted = false;

  bool get _foreground => _lifecycle == AppLifecycleState.resumed;

  // The camera and the one-shot trigger belong to the session, even when the
  // scrollable guide moves the preview outside the viewport.
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _lifecycle =
        WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
    unawaited(_open());
  }

  @override
  void didUpdateWidget(RoutineCamera oldWidget) {
    super.didUpdateWidget(oldWidget);
    unawaited(_captureIfDue());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lifecycle = state;
    final initialized = _controller?.value.isInitialized ?? false;
    if (_foreground) {
      if (initialized) {
        setState(() {});
        unawaited(_captureIfDue());
      } else {
        unawaited(_open());
      }
    } else if (_controller != null &&
        (initialized || state != AppLifecycleState.inactive)) {
      // The Android permission prompt can make the app inactive while the
      // controller is still initializing. Let that permission request finish.
      setState(_releaseController);
    }
  }

  Future<void> _open() async {
    if (!_foreground ||
        _opening ||
        _controller != null ||
        _openingFailure != null) {
      return;
    }

    _opening = true;
    CameraController? openingController;
    try {
      await _release;
      if (!mounted || !_foreground) return;

      final cameras = await availableCameras();
      if (!mounted || !_foreground) return;

      final front = cameras
          .where((camera) => camera.lensDirection == CameraLensDirection.front)
          .firstOrNull;
      if (front == null) {
        _reportOpeningFailure(EvidenceStatus.unavailable);
        return;
      }

      final controller = CameraController(
        front,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      openingController = _controller = controller;
      await controller.initialize();
      if (!mounted || !identical(_controller, controller)) return;

      setState(() {});
      unawaited(_captureIfDue());
    } catch (error) {
      if (!mounted ||
          (openingController != null &&
              !identical(_controller, openingController))) {
        return;
      }
      final permissionDenied =
          error is CameraException &&
          const {
            'CameraAccessDenied',
            'CameraAccessDeniedWithoutPrompt',
            'CameraAccessRestricted',
          }.contains(error.code);
      _reportOpeningFailure(
        permissionDenied ? EvidenceStatus.denied : EvidenceStatus.unavailable,
      );
    } finally {
      _opening = false;
      // The app might have resumed while a previous open was being cancelled.
      if (mounted &&
          _foreground &&
          _controller == null &&
          _openingFailure == null) {
        unawaited(_open());
      }
    }
  }

  void _reportOpeningFailure(EvidenceStatus status) {
    setState(() {
      _openingFailure = status;
      _releaseController();
    });
    widget.onResult(CaptureResult(status));
  }

  Future<void> _captureIfDue() async {
    final controller = _controller;
    if (_attempted ||
        !_foreground ||
        !widget.allowCapture ||
        widget.elapsed < widget.captureAt ||
        controller == null ||
        !controller.value.isInitialized) {
      return;
    }

    _attempted = true;
    File? tempFile;
    try {
      final pending = _pendingPhoto = controller.takePicture();
      final photo = await pending;
      if (photo.path.isNotEmpty) tempFile = File(photo.path);
      if (!_canDeliver(controller)) return;

      final length = await photo.length();
      final bytes = length > 0 && length <= maxPhotoBytes
          ? await photo.readAsBytes()
          : null;
      if (!_canDeliver(controller)) return;
      widget.onResult(
        bytes != null && bytes.isNotEmpty && bytes.length <= maxPhotoBytes
            ? CaptureResult(EvidenceStatus.saved, bytes)
            : const CaptureResult(EvidenceStatus.unavailable),
      );
    } catch (_) {
      if (_canDeliver(controller)) {
        widget.onResult(const CaptureResult(EvidenceStatus.unavailable));
      }
    } finally {
      _pendingPhoto = null;
      if (tempFile != null) {
        try {
          await tempFile.delete();
        } on FileSystemException {
          // Android also clears files from the app cache as needed.
        }
      }
    }
  }

  bool _canDeliver(CameraController controller) =>
      mounted &&
      _foreground &&
      widget.allowCapture &&
      identical(_controller, controller);

  void _releaseController() {
    final controller = _controller;
    _controller = null;
    if (controller != null) {
      _release = _disposeCamera(controller, _pendingPhoto);
    }
  }

  Future<void> _disposeCamera(
    CameraController controller,
    Future<XFile>? pendingPhoto,
  ) async {
    if (pendingPhoto != null) {
      try {
        // Let CameraX return the temporary file so it can be deleted.
        await pendingPhoto;
      } catch (_) {
        // Capture errors are handled by the capture itself.
      }
    }
    try {
      await controller.dispose();
    } catch (error) {
      debugPrint('Cierre de cámara: ${error.runtimeType}');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _releaseController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final controller = _controller;
    final showPreview =
        _foreground && controller != null && controller.value.isInitialized;
    return Semantics(
      label: showPreview
          ? 'Vista previa de la cámara frontal'
          : _openingFailure?.label ?? 'Abriendo cámara frontal',
      child: SizedBox(
        width: 106,
        height: 132,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: ColoredBox(
            color: ink,
            child: showPreview
                ? FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: 106,
                      child: CameraPreview(controller),
                    ),
                  )
                : Center(
                    child: _openingFailure == null
                        ? const SizedBox.square(
                            dimension: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(
                            Icons.videocam_off_outlined,
                            color: Colors.white,
                          ),
                  ),
          ),
        ),
      ),
    );
  }
}
