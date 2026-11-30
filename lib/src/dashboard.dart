import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'brand.dart';
import 'data.dart';
import 'profile.dart';
import 'routine.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, required this.user});

  final User user;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late final _repository = GuardianRepository(widget.user);
  late final _child = _repository.watchChild();
  String? _guardianError;

  @override
  void initState() {
    super.initState();
    _saveGuardian();
  }

  Future<void> _saveGuardian() async {
    try {
      await _repository.saveGuardian();
      if (mounted && _guardianError != null) {
        setState(() => _guardianError = null);
      }
    } catch (error) {
      if (mounted) setState(() => _guardianError = dataError(error));
    }
  }

  void _edit(ChildProfile? child) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ProfilePage(repository: _repository, child: child),
      ),
    );
  }

  void _brushing(ChildProfile child) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => RoutinePage(repository: _repository, child: child),
      ),
    );
  }

  Future<void> _logout() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo cerrar la sesión. Reintenta.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('HappyBee'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: StreamBuilder<ChildProfile?>(
          stream: _child,
          builder: (context, snapshot) {
            final child = snapshot.data;
            return PageBody(
              children: [
                Text(
                  'Panel del apoderado',
                  style: text.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.user.displayName ?? widget.user.email ?? 'Apoderado',
                ),
                const SizedBox(height: 18),
                if (_guardianError != null) ...[
                  ErrorNotice(_guardianError!),
                  TextButton(
                    onPressed: _saveGuardian,
                    child: const Text('Reintentar datos de la cuenta'),
                  ),
                ],
                if (snapshot.hasError)
                  ErrorNotice(dataError(snapshot.error!))
                else if (snapshot.connectionState == ConnectionState.waiting)
                  const Center(child: CircularProgressIndicator())
                else if (child == null)
                  SectionCard(
                    color: honeyLight,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const BeeMark(),
                        const SizedBox(height: 12),
                        Text('Crea el perfil infantil', style: text.titleLarge),
                        const SizedBox(height: 6),
                        const Text(
                          'Usa un alias ficticio para iniciar su rutina.',
                        ),
                        const SizedBox(height: 14),
                        FilledButton(
                          onPressed: () => _edit(null),
                          child: const Text('Crear perfil'),
                        ),
                      ],
                    ),
                  )
                else ...[
                  SectionCard(
                    color: honeyLight,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            AvatarBadge(child.avatar),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    child.name,
                                    style: text.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text('${child.age} años'),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Editar perfil',
                              onPressed: () => _edit(child),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: () => _brushing(child),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text('Iniciar cepillado'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SessionHistory(
                    key: ValueKey(child.id),
                    repository: _repository,
                    childId: child.id,
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class SessionHistory extends StatefulWidget {
  const SessionHistory({
    super.key,
    required this.repository,
    required this.childId,
  });

  final GuardianRepository repository;
  final String childId;

  @override
  State<SessionHistory> createState() => _SessionHistoryState();
}

class _SessionHistoryState extends State<SessionHistory> {
  late final _sessions = widget.repository.watchSessions(widget.childId);

  String _date(BuildContext context, DateTime date) {
    final localizations = MaterialLocalizations.of(context);
    final local = date.toLocal();
    return '${localizations.formatCompactDate(local)} · '
        '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(local), alwaysUse24HourFormat: true)}';
  }

  Future<void> _showPhoto(BrushingSession session) async {
    final image = widget.repository.readPhoto(session.photoPath!);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Foto de la sesión'),
        content: SizedBox(
          width: 380,
          child: FutureBuilder<Uint8List?>(
            future: image,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const SizedBox(
                  height: 100,
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final bytes = snapshot.data;
              if (snapshot.hasError || bytes == null) {
                return const Text(
                  'No se pudo abrir la foto. Revisa la conexión e inténtalo nuevamente.',
                );
              }
              return Image.memory(
                bytes,
                fit: BoxFit.contain,
                semanticLabel: 'Evidencia de cepillado',
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return StreamBuilder<List<BrushingSession>>(
      stream: _sessions,
      builder: (context, snapshot) {
        final sessions = snapshot.data ?? const <BrushingSession>[];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Historial',
              style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            if (snapshot.hasError)
              ErrorNotice(dataError(snapshot.error!))
            else if (snapshot.connectionState == ConnectionState.waiting)
              const Center(child: CircularProgressIndicator())
            else ...[
              SectionCard(
                color: mint,
                child: Text(
                  '${sessions.length} registradas · '
                  '${sessions.where((session) => session.completed).length} completas',
                  style: text.titleMedium,
                ),
              ),
              const SizedBox(height: 8),
              if (sessions.isEmpty)
                const Text('Las rutinas guardadas aparecerán aquí.'),
              for (final session in sessions)
                Card(
                  margin: const EdgeInsets.only(top: 8),
                  color: Colors.white,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 5,
                    ),
                    leading: Icon(
                      session.completed ? Icons.check_circle : Icons.timelapse,
                      color: leaf,
                    ),
                    title: Text(_date(context, session.startedAt)),
                    subtitle: Text(
                      '${session.completed ? 'Completada' : 'Interrumpida'} · '
                      '${session.seconds} s\n${session.evidence.label}',
                    ),
                    trailing: session.photoPath != null
                        ? const Icon(Icons.photo_outlined)
                        : null,
                    onTap: session.photoPath != null
                        ? () => _showPhoto(session)
                        : null,
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}
