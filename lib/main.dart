import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'src/auth.dart';
import 'src/brand.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var configured = false;
  try {
    await Firebase.initializeApp();
    configured = true;
  } on FirebaseException catch (error) {
    debugPrint('Inicialización de Firebase: ${error.code}');
  } catch (error) {
    debugPrint('Inicialización de Firebase: ${error.runtimeType}');
  }
  runApp(HappyBeeApp(configured: configured));
}

class HappyBeeApp extends StatelessWidget {
  const HappyBeeApp({super.key, required this.configured});

  final bool configured;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Happy Bee',
      debugShowCheckedModeBanner: false,
      locale: const Locale('es', 'CL'),
      supportedLocales: const [Locale('es', 'CL'), Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: happyBeeTheme(),
      home: configured ? const AuthGate() : const FirebaseSetupPage(),
    );
  }
}

class FirebaseSetupPage extends StatelessWidget {
  const FirebaseSetupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: PageBody(
          children: [
            SizedBox(height: 38),
            BeeMark(size: 86),
            SizedBox(height: 20),
            Text('Conecta Happy Bee a Firebase', textAlign: TextAlign.center),
            SizedBox(height: 12),
            Text(
              'Copia google-services.json en android/app y recompila la aplicación. '
              'Consulta docs/installation.md.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
