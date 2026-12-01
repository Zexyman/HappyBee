# Happy Bee

Happy Bee guía a niñas y niños de 7 a 12 años durante cuatro zonas de cepillado. El apoderado crea un perfil, registra la rutina y consulta su historial privado. Si autoriza la cámara, puede guardar una fotografía opcional tomada durante la sesión.

## Ejecutar el proyecto

1. Abre [la guía de Windows](docs/installation.md) para preparar Flutter, Android y Firebase.
2. En Firebase, registra el paquete Android `cl.happybee.happybee`, activa Authentication con correo y contraseña y crea Firestore y Storage. Copia `google-services.json` en `android/app/` y publica las reglas del repositorio.
3. Con un dispositivo conectado, ejecuta:

   ```powershell
   flutter pub get
   flutter analyze
   flutter test
   flutter run
   ```

Se usaron Flutter 3.44.6 y Dart 3.12.2 para preparar el proyecto. El teléfono necesita Android 7.0 o superior. Para la firma, usa Java de Android Studio y tu propio keystore. La conexión real a Firebase requiere Internet. Configurar Cloud Storage requiere un proyecto en el plan Blaze.

## Especificación, pruebas y entrega

- [Requerimientos y trazabilidad](requirements.md) y [especificaciones](specs).
- [Plan de implementación](tasks/implementation-plan.md) y [matriz de pruebas](tasks/test-plan.md).
- [Arquitectura](docs/architecture.md), [modelo de datos](docs/database-model.md) y [manual de usuario](docs/user-manual.md).
- [Evidencias, bitácora y defensa](docs/evidencias.md) y [seis capturas](screenshots/README.md).
- [Manual de marca](assets/brand/brand-guidelines.md), [material gráfico](assets/play-store) y [ficha comercial](assets/play-store/ficha-comercial.md).
- [Política de privacidad de demostración](docs/privacy-policy.md) y [uso de IA y recursos](docs/autoría.md).

- [GitHub Release v1.0.0 con el APK firmado](https://github.com/Zexyman/HappyBee/releases/tag/v1.0.0)
- SHA-256 del APK: `ff08ca14ec90337ea579413f0c6288fcbb5b85550fc1e38642266bd329af9ae2`
