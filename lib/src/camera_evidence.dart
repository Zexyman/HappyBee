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

class CameraEvidencePage extends StatefulWidget {
  const CameraEvidencePage({super.key});

  @override
  State<CameraEvidencePage> createState() => _CameraEvidencePageState();
}

class _CameraEvidencePageState extends State<CameraEvidencePage>
    with WidgetsBindingObserver {
  CameraController? _controller;
  Timer? _countdownTimer;
  CaptureResult? _failure;
  bool _initializing = true;
  bool _taking = false;
  bool _closing = false;
  int _countdown = 5;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _openCamera();
  }

  Future<void> _openCamera() async {
    try {
      final cameras = await availableCameras();
      if (!mounted || _closing) return;
      if (cameras.isEmpty ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        _fail(EvidenceStatus.unavailable);
        return;
      }
      final selected = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        selected,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      _controller = controller;
      await controller.initialize();
      if (!mounted || _closing) return;
      // On Android the permission callback can arrive before onResume.
      for (var attempt = 0; attempt < 15; attempt++) {
        if (WidgetsBinding.instance.lifecycleState ==
            AppLifecycleState.resumed) {
          break;
        }
        await Future<void>.delayed(const Duration(milliseconds: 100));
        if (!mounted || _closing) return;
      }
      if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        _fail(EvidenceStatus.unavailable);
        return;
      }
      setState(() => _initializing = false);
      _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted || _closing) {
          timer.cancel();
          return;
        }
        setState(() => _countdown--);
        if (_countdown == 0) {
          timer.cancel();
          _takePhoto(controller);
        }
      });
    } on CameraException catch (error) {
      final status = switch (error.code) {
        'CameraAccessDenied' ||
        'CameraAccessDeniedWithoutPrompt' ||
        'CameraAccessRestricted' => EvidenceStatus.denied,
        _ => EvidenceStatus.unavailable,
      };
      _fail(status);
    } catch (_) {
      _fail(EvidenceStatus.unavailable);
    }
  }

  Future<void> _takePhoto(CameraController controller) async {
    if (_taking ||
        _closing ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      _fail(EvidenceStatus.unavailable);
      return;
    }
    setState(() => _taking = true);
    File? file;
    try {
      final captured = await controller.takePicture();
      file = File(captured.path);
      if (!mounted || _closing) return;
      if (await file.length() > maxPhotoBytes) {
        _fail(EvidenceStatus.unavailable);
        return;
      }
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        _fail(EvidenceStatus.unavailable);
        return;
      }
      _exit(CaptureResult(EvidenceStatus.saved, bytes));
    } catch (_) {
      _fail(EvidenceStatus.unavailable);
    } finally {
      if (file != null) {
        try {
          await file.delete();
        } on FileSystemException {
          // Android also clears files from the app cache as needed.
        }
      }
    }
  }

  void _fail(EvidenceStatus status) {
    if (!mounted || _closing || _failure != null) return;
    _countdownTimer?.cancel();
    final controller = _controller;
    _controller = null;
    setState(() {
      _failure = CaptureResult(status);
      _initializing = false;
      _taking = false;
    });
    if (controller != null) unawaited(_disposeCamera(controller));
  }

  void _exit(CaptureResult result) {
    if (!mounted || _closing) return;
    _closing = true;
    _countdownTimer?.cancel();
    Navigator.of(context).pop(result);
  }

  Future<void> _disposeCamera(CameraController controller) async {
    try {
      await controller.dispose();
    } catch (error) {
      debugPrint('Cierre de cámara: ${error.runtimeType}');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_initializing || _controller == null || _closing) return;
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      _fail(EvidenceStatus.unavailable);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _countdownTimer?.cancel();
    final controller = _controller;
    if (controller != null) unawaited(_disposeCamera(controller));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final failure = _failure;
    final controller = _controller;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _exit(failure ?? const CaptureResult(EvidenceStatus.skipped));
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Foto de la rutina'),
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child: PageBody(
            children: [
              if (failure != null) ...[
                Text(failure.status.label, style: text.headlineSmall),
                const SizedBox(height: 8),
                const Text('Puedes continuar y guardar tu cepillado sin foto.'),
              ] else ...[
                Text('Apunta a un objeto de prueba', style: text.headlineSmall),
                const SizedBox(height: 8),
                const Text('Mantén a las personas fuera del encuadre.'),
                const SizedBox(height: 16),
                if (_initializing)
                  const SectionCard(
                    color: mint,
                    child: Column(
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 12),
                        Text('Abriendo la cámara de Android…'),
                      ],
                    ),
                  )
                else if (controller != null) ...[
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 280,
                        maxHeight: 310,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: CameraPreview(controller),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _taking ? 'Tomando la foto…' : 'Foto en $_countdown s',
                    textAlign: TextAlign.center,
                    style: text.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ],
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: _taking && failure == null
                    ? null
                    : () => _exit(
                        failure ?? const CaptureResult(EvidenceStatus.skipped),
                      ),
                child: Text(
                  failure == null ? 'Omitir foto' : 'Continuar sin foto',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
