# Política de privacidad de demostración

Happy Bee es un prototipo de evaluación. Usa cuentas de prueba y alias ficticios. Para la fotografía, encuadra un objeto sin personas. El apoderado puede usar la guía sin activar la cámara.

## Datos y finalidad

Authentication gestiona el correo, contraseña y nombre de demostración del apoderado. Firestore guarda el nombre y correo del apoderado, alias infantil, edad, avatar, fecha, duración y estado de los cepillados, además del estado de evidencia. Si hay una captura, Firebase Storage almacena el archivo y Firestore registra su ruta. Estos datos permiten acceder a la cuenta, guiar la rutina y revisar su historial.

## Cámara y acceso

La autorización es voluntaria en cada rutina y Android puede pedir permiso adicional. Mientras está habilitada, la cámara frontal muestra una vista previa durante la guía y toma una foto automáticamente en un momento aleatorio. Puedes desactivarla durante la rutina para detener la vista previa y descartar cualquier foto tomada. La app usa cámara sin audio. Las rutas de base de datos y Storage restringen el acceso desde la app al UID del apoderado. El operador del proyecto administra el servicio Firebase y puede gestionar dichos datos.

## Eliminación

Al terminar la evaluación, la persona que administra el proyecto puede eliminar las cuentas de prueba y los datos relacionados desde Firebase Console. El proceso incluye los documentos de cada subcolección y los archivos del bucket. Para pedir la eliminación, contacta al responsable que facilitó la demostración. El tratamiento descrito corresponde al prototipo y a sus datos de prueba.
