import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'brand.dart';
import 'brushing_plan.dart';
import 'camera_evidence.dart';
import 'data.dart';

enum RoutinePhase { ready, active, review }

class RoutinePage extends StatefulWidget {
  const RoutinePage({super.key, required this.repository, required this.child});

  final GuardianRepository repository;
  final ChildProfile child;

  @override
  State<RoutinePage> createState() => _RoutinePageState();
}

class _RoutinePageState extends State<RoutinePage> with WidgetsBindingObserver {
  final _clock = Stopwatch();
  Timer? _ticker;
  RoutinePhase _phase = RoutinePhase.ready;
  bool _consent = false;
  bool _foreground = true;
  bool _confirming = false;
  bool _saving = false;
  int? _captureAt;
  int _elapsed = 0;
  late String _sessionId;
  late DateTime _startedAt;
  EvidenceStatus _evidence = EvidenceStatus.noConsent;
  Uint8List? _photo;
  BrushingSession? _pendingSession;
  String? _error;

  @override
  void initState() {
    super.initState();
    _foreground =
        (WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed) ==
        AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (_foreground) {
      _resumeClock();
    } else {
      _clock.stop();
    }
  }

  void _resumeClock() {
    if (_foreground && !_confirming && _phase == RoutinePhase.active) {
      _clock.start();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    _clock.stop();
    super.dispose();
  }

  void _start() {
    if (_phase != RoutinePhase.ready) return;
    _sessionId = widget.repository.newSessionId(widget.child.id);
    _startedAt = DateTime.now();
    _captureAt = _consent ? chooseCaptureSecond(Random()) : null;
    _evidence = _consent ? EvidenceStatus.skipped : EvidenceStatus.noConsent;
    setState(() => _phase = RoutinePhase.active);
    _resumeClock();
    _ticker = Timer.periodic(const Duration(milliseconds: 150), (_) => _tick());
  }

  void _tick() {
    if (!_clock.isRunning) return;
    final elapsed = _clock.elapsed.inSeconds;
    if (elapsed >= routineSeconds) {
      _review();
      return;
    }
    if (elapsed != _elapsed) setState(() => _elapsed = elapsed);
  }

  void _receiveCapture(CaptureResult result) {
    if (_phase != RoutinePhase.active ||
        _captureAt == null ||
        (_confirming && result.bytes != null)) {
      return;
    }
    setState(() {
      _photo = result.bytes;
      _evidence = result.status;
    });
  }

  void _disableCamera() {
    setState(() {
      _captureAt = null;
      _photo = null;
      _evidence = EvidenceStatus.skipped;
    });
  }

  void _review() {
    _clock.stop();
    _ticker?.cancel();
    setState(() {
      _elapsed = min(_clock.elapsed.inSeconds, routineSeconds);
      _captureAt = null;
      _phase = RoutinePhase.review;
    });
  }

  Future<void> _interrupt() async {
    if (_confirming || _phase != RoutinePhase.active) return;
    setState(() => _confirming = true);
    _clock.stop();
    final stop = await _confirm(
      '¿Terminar el cepillado?',
      'Podrás guardar el tiempo realizado como una sesión interrumpida.',
      'Terminar',
    );
    if (!mounted) return;
    if (stop) {
      _confirming = false;
      _review();
    } else {
      setState(() => _confirming = false);
      _resumeClock();
    }
  }

  Future<bool> _confirm(String title, String message, String accept) async {
    final answer = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(accept),
          ),
        ],
      ),
    );
    return answer ?? false;
  }

  Future<void> _requestExit() async {
    if (_confirming || _saving) return;
    if (_phase == RoutinePhase.active) {
      await _interrupt();
    } else if (_phase == RoutinePhase.review) {
      _confirming = true;
      final exit = await _confirm(
        '¿Volver al panel?',
        'Puedes quedarte en esta pantalla para guardar o reintentar el registro.',
        'Volver al panel',
      );
      if (!mounted) return;
      _confirming = false;
      if (exit) Navigator.of(context).pop();
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _save() async {
    if (_phase != RoutinePhase.review || _saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (_pendingSession == null) {
        final bytes = _photo;
        String? path;
        if (bytes != null) {
          try {
            path = await widget.repository.uploadPhoto(_sessionId, bytes);
          } catch (_) {
            _evidence = EvidenceStatus.uploadFailed;
          }
        }
        _photo = null;
        _pendingSession = BrushingSession(
          id: _sessionId,
          startedAt: _startedAt,
          seconds: _elapsed,
          completed: _elapsed == routineSeconds,
          evidence: _evidence,
          photoPath: path,
        );
      }
      await widget.repository
          .saveSession(widget.child.id, _pendingSession!)
          .timeout(const Duration(seconds: 20));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Cepillado guardado. ${_evidence.label}.')),
      );
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = dataError(error);
        });
      }
    }
  }

  List<Widget> _ready(TextTheme text) => [
    const BeeMark(size: 80),
    const SizedBox(height: 16),
    Text(
      'Es hora de cepillarse',
      style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
    ),
    const SizedBox(height: 8),
    Text(
      '${widget.child.name}, recorre cuatro zonas en dos minutos.',
      style: text.bodyLarge,
    ),
    const SizedBox(height: 16),
    SectionCard(
      color: sky,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Material(
            type: MaterialType.transparency,
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _consent,
              onChanged: (value) => setState(() => _consent = value),
              title: const Text('Autorizar foto opcional'),
            ),
          ),
          const Text(
            'La cámara frontal estará activa durante el cepillado y tomará '
            'una sola foto en un momento aleatorio. Puedes apagarla y descartar '
            'la foto en cualquier momento de la rutina. Para la demostración, '
            'encuadra un objeto sin personas.',
          ),
        ],
      ),
    ),
    const SizedBox(height: 20),
    FilledButton.icon(
      onPressed: _start,
      icon: const Icon(Icons.play_arrow_rounded),
      label: const Text('Comenzar rutina'),
    ),
  ];

  List<Widget> _active(TextTheme text) {
    final index = zoneIndex(_elapsed);
    final zone = brushingZones[index];
    final captureAt = _captureAt;
    return [
      SectionCard(
        color: cream,
        child: Column(
          children: [
            Text(
              clockLabel(routineSeconds - _elapsed),
              style: text.displayLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            LinearProgressIndicator(
              value: _elapsed / routineSeconds,
              minHeight: 9,
              borderRadius: BorderRadius.circular(12),
              semanticsLabel: 'Progreso del cepillado',
            ),
            const SizedBox(height: 9),
            Text('Zona ${index + 1} de ${brushingZones.length}'),
          ],
        ),
      ),
      const SizedBox(height: 12),
      SectionCard(
        child: Column(
          children: [
            Text(
              zone.name,
              textAlign: TextAlign.center,
              style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              zone.instruction,
              textAlign: TextAlign.center,
              style: text.bodyLarge,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SweepMotion(
                        key: ValueKey(index),
                        upper: zone.upper,
                      ),
                    ),
                  ),
                ),
                if (captureAt != null) ...[
                  const SizedBox(width: 8),
                  RoutineCamera(
                    elapsed: _elapsed,
                    captureAt: captureAt,
                    allowCapture: !_confirming,
                    onResult: _receiveCapture,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Pasa por la cara exterior, interior y de masticación.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            ZoneMap(active: index),
          ],
        ),
      ),
      if (_consent &&
          (_evidence != EvidenceStatus.skipped || captureAt == null))
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            _photo == null ? _evidence.label : 'Foto tomada',
            textAlign: TextAlign.center,
          ),
        ),
      if (captureAt != null)
        TextButton.icon(
          onPressed: _disableCamera,
          icon: const Icon(Icons.videocam_off_outlined),
          label: const Text('Desactivar cámara'),
        ),
      TextButton(onPressed: _interrupt, child: const Text('Terminar antes')),
    ];
  }

  List<Widget> _reviewBody(TextTheme text) => [
    const BeeMark(size: 95),
    const SizedBox(height: 12),
    Text(
      _elapsed == routineSeconds
          ? '¡Rutina completada!'
          : 'Rutina interrumpida',
      textAlign: TextAlign.center,
      style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
    ),
    const SizedBox(height: 16),
    SectionCard(
      color: sky,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.child.name, style: text.titleLarge),
          const SizedBox(height: 5),
          Text('Tiempo de cepillado: ${clockLabel(_elapsed)}'),
          Text(_photo != null ? 'Foto lista para subir' : _evidence.label),
        ],
      ),
    ),
    if (_error != null) ErrorNotice(_error!),
    const SizedBox(height: 20),
    FilledButton(
      onPressed: _saving ? null : _save,
      child: Text(_saving ? 'Guardando…' : 'Guardar cepillado'),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return PopScope(
      canPop: _phase == RoutinePhase.ready,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _requestExit();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Cepillado guiado'),
          leading: IconButton(
            tooltip: 'Volver',
            onPressed: _saving ? null : _requestExit,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
        ),
        body: SafeArea(
          child: PageBody(
            key: ValueKey(_phase),
            children: switch (_phase) {
              RoutinePhase.ready => _ready(text),
              RoutinePhase.active => _active(text),
              RoutinePhase.review => _reviewBody(text),
            },
          ),
        ),
      ),
    );
  }
}

class ZoneMap extends StatelessWidget {
  const ZoneMap({super.key, required this.active});

  final int active;

  Widget _tile(int index) {
    final selected = index == active;
    return Expanded(
      child: Semantics(
        selected: selected,
        label: brushingZones[index].name,
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: selected ? brandBlue : sky,
          ),
          child: Text(
            brushingZones[index].shortName,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.white : ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text('Arriba'),
        Row(children: [_tile(0), const SizedBox(width: 6), _tile(1)]),
        const SizedBox(height: 6),
        Row(children: [_tile(3), const SizedBox(width: 6), _tile(2)]),
        const Text('Abajo'),
      ],
    );
  }
}

class SweepMotion extends StatefulWidget {
  const SweepMotion({super.key, required this.upper});

  final bool upper;

  @override
  State<SweepMotion> createState() => _SweepMotionState();
}

class _SweepMotionState extends State<SweepMotion>
    with SingleTickerProviderStateMixin {
  late final _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _motion.stop();
    } else if (!_motion.isAnimating) {
      _motion.repeat();
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: 152,
      height: 68,
      child: AnimatedBuilder(
        animation: _motion,
        builder: (context, _) =>
            CustomPaint(painter: _SweepPainter(widget.upper, _motion.value)),
      ),
    ),
  );
}

class _SweepPainter extends CustomPainter {
  const _SweepPainter(this.upper, this.position);

  final bool upper;
  final double position;

  @override
  void paint(Canvas canvas, Size size) {
    final brushY = upper ? 18 + position * 30 : 48 - position * 30;
    final arrowX = size.width - 22;
    final paint = Paint()
      ..color = brandBlue
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(arrowX, 12), Offset(arrowX, 55), paint);
    final tip = upper ? 55.0 : 12.0;
    final base = upper ? 46.0 : 21.0;
    canvas.drawLine(Offset(arrowX, tip), Offset(arrowX - 7, base), paint);
    canvas.drawLine(Offset(arrowX, tip), Offset(arrowX + 7, base), paint);
    paint.color = beeYellow;
    canvas.drawRRect(
      RRect.fromLTRBR(12, brushY, 104, brushY + 10, const Radius.circular(5)),
      paint,
    );
    paint.color = brandBlue;
    for (var x = 17.0; x <= 47; x += 6) {
      canvas.drawLine(Offset(x, brushY - 5), Offset(x, brushY), paint);
    }
  }

  @override
  bool shouldRepaint(_SweepPainter oldDelegate) =>
      oldDelegate.upper != upper || oldDelegate.position != position;
}
