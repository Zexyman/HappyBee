# Requerimientos de Happy Bee

Versión 1.0 · Alcance de la evaluación CP-430-0

Happy Bee acompaña a niñas y niños de 7 a 12 años en una rutina de higiene bucal. El apoderado controla su cuenta, un perfil infantil y el historial. La demostración usa un alias ficticio y fotografía un objeto sin personas. La pauta entregada es la fuente del alcance y de los identificadores RF.

| ID | Resultado verificable | Especificación | Pruebas |
| --- | --- | --- | --- |
| RF-01, RF-02 | Registro, inicio y cierre de sesión con correo y contraseña en Firebase Authentication. | 001 | P-01, P-02, P-03, P-05, P-13 |
| RF-03 | Crear, consultar y editar un perfil privado, asociado a la cuenta. | 002 | P-04, P-05, P-10 |
| RF-05 | Guardar hora, fecha, segundos, estado y perfil asociado, con un ID estable. | 003 | P-09, P-14, P-15 |
| RF-06 | Guía interactiva de unos dos minutos con temporizador. | 003 | P-06, P-09, P-14 |
| RF-07 | Explicar el barrido y orientar por cuatro zonas. | 003 | P-06 |
| RF-08 | Capturar una foto real en un momento aleatorio, con autorización, y permitir guardar si la cámara falla. | 004 | P-07, P-08, P-10, P-16 |
| RF-26 | Mostrar perfil, historial y seguimiento básico del apoderado. | 005 | P-05, P-10, P-11 |

## Restricciones

- Android con Flutter y Dart. Firebase Authentication, Cloud Firestore, Cloud Storage y Firebase Security Rules.
- APK release probado en Android y alojado en GitHub Releases. AAB release firmado con una clave propia.
- Datos ficticios. La cámara se habilita voluntariamente en cada sesión. El historial sigue funcionando si se omite la foto.
- Se excluyen nutrición, citas, pagos, notificaciones, sincronización offline avanzada e implementaciones web e iOS.
