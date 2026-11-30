import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'brand.dart';
import 'dashboard.dart';

enum AuthMode { welcome, signIn, register }

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _stream = FirebaseAuth.instance.userChanges();
  bool _submitting = false;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text('No se pudo recuperar la sesión.')),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = snapshot.data;
        if (user != null && !_submitting) {
          return DashboardPage(key: ValueKey(user.uid), user: user);
        }
        return AuthPage(
          onSubmitting: (value) => setState(() => _submitting = value),
        );
      },
    );
  }
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key, required this.onSubmitting});

  final ValueChanged<bool> onSubmitting;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  AuthMode _mode = AuthMode.welcome;
  bool _busy = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _show(AuthMode mode) {
    _password.clear();
    setState(() {
      _mode = mode;
      _obscure = true;
      _error = null;
    });
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    widget.onSubmitting(true);
    try {
      final auth = FirebaseAuth.instance;
      final email = _email.text.trim();
      if (_mode == AuthMode.register) {
        final result = await auth.createUserWithEmailAndPassword(
          email: email,
          password: _password.text,
        );
        try {
          await result.user!.updateDisplayName(_name.text.trim());
        } on FirebaseAuthException catch (error) {
          debugPrint('Nombre de Authentication: ${error.code}');
        }
      } else {
        await auth.signInWithEmailAndPassword(
          email: email,
          password: _password.text,
        );
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) setState(() => _error = _message(error.code));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        widget.onSubmitting(false);
      }
    }
  }

  String _message(String code) => switch (code) {
    'invalid-email' => 'Revisa el formato del correo.',
    'email-already-in-use' => 'Ese correo ya está registrado.',
    'weak-password' => 'Elige una contraseña más larga.',
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => 'El correo o la contraseña son incorrectos.',
    'network-request-failed' =>
      'Sin conexión. Revisa Internet y vuelve a intentar.',
    'too-many-requests' => 'Demasiados intentos. Espera y vuelve a intentar.',
    'operation-not-allowed' =>
      'Activa el proveedor correo y contraseña en Firebase.',
    _ => 'No se pudo completar la solicitud. Inténtalo nuevamente.',
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final register = _mode == AuthMode.register;
    if (_mode == AuthMode.welcome) {
      return Scaffold(
        body: SafeArea(
          child: PageBody(
            children: [
              const SizedBox(height: 35),
              const SectionCard(
                color: honeyLight,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 22),
                  child: BeeMark(size: 155),
                ),
              ),
              const SizedBox(height: 26),
              Text(
                'HappyBee',
                textAlign: TextAlign.center,
                style: text.displaySmall?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              Text(
                'Dos minutos para cuidar tu sonrisa',
                textAlign: TextAlign.center,
                style: text.titleLarge,
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: () => _show(AuthMode.signIn),
                child: const Text('Iniciar sesión'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => _show(AuthMode.register),
                child: const Text('Crear cuenta de apoderado'),
              ),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Volver a bienvenida',
          onPressed: _busy ? null : () => _show(AuthMode.welcome),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('HappyBee'),
      ),
      body: SafeArea(
        child: PageBody(
          children: [
            const BeeMark(size: 74),
            const SizedBox(height: 16),
            Text(
              register ? 'Crea tu cuenta' : 'Bienvenido de nuevo',
              style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            Form(
              key: _form,
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (register) ...[
                      TextFormField(
                        controller: _name,
                        enabled: !_busy,
                        maxLength: 80,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        decoration: const InputDecoration(
                          labelText: 'Nombre del apoderado',
                        ),
                        validator: (value) => (value?.trim().length ?? 0) < 2
                            ? 'Escribe al menos dos caracteres.'
                            : null,
                      ),
                      const SizedBox(height: 8),
                    ],
                    TextFormField(
                      controller: _email,
                      enabled: !_busy,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico',
                      ),
                      validator: (value) =>
                          !RegExp(
                            r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                          ).hasMatch(value?.trim() ?? '')
                          ? 'Escribe un correo válido.'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _password,
                      enabled: !_busy,
                      obscureText: _obscure,
                      autofillHints: [
                        register
                            ? AutofillHints.newPassword
                            : AutofillHints.password,
                      ],
                      decoration: InputDecoration(
                        labelText: 'Contraseña',
                        suffixIcon: IconButton(
                          tooltip: _obscure
                              ? 'Mostrar contraseña'
                              : 'Ocultar contraseña',
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                      ),
                      onFieldSubmitted: (_) => _submit(),
                      validator: (value) => (value?.length ?? 0) < 6
                          ? 'Usa al menos seis caracteres.'
                          : null,
                    ),
                    if (_error != null) ErrorNotice(_error!),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: Text(
                        _busy
                            ? 'Conectando…'
                            : register
                            ? 'Crear cuenta'
                            : 'Iniciar sesión',
                      ),
                    ),
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => _show(
                              register ? AuthMode.signIn : AuthMode.register,
                            ),
                      child: Text(
                        register ? 'Ya tengo una cuenta' : 'Crear una cuenta',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
