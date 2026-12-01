# Plan y matriz de pruebas

## Verificación local de la base

`flutter analyze --no-pub` finalizó sin observaciones. `flutter test --no-pub` aprobó ocho casos que cubren bienvenida, navegación al ingreso, temporizador, programación aleatoria, lectura de datos, compatibilidad del modelo y aviso de configuración Firebase. Se aprobaron 21 comprobaciones adicionales con Firebase Emulator Suite. Quince comprobaron validación de cuenta, perfil, sesión, repetición de guardado y aislamiento de Firestore. Seis comprobaron carga, tipo y acceso de Storage con propietario, otra cuenta y sesión anónima. Los escenarios de la matriz corresponden a la validación final en el proyecto y dispositivo de demostración.

**Preparación.** Usa el Firebase de demostración con reglas publicadas, un teléfono Android físico, dos cuentas de apoderado, un alias ficticio y un objeto. Ejecuta primero `flutter analyze` y `flutter test`. Anota la versión de APK, fecha, versión Android, responsable y referencia de la evidencia.

| ID | Escenario y acción | Resultado esperado | Estado y evidencia |
| --- | --- | --- | --- |
| P-01 | Desde bienvenida, registra apoderado A con datos válidos. | Authentication muestra el UID y se abre el panel. | Pendiente en dispositivo |
| P-02 | Cierra sesión e ingresa con credenciales de A. | Acceso al panel y a sus datos. | Pendiente en dispositivo |
| P-03 | Intenta entrar con contraseña incorrecta de seis o más caracteres. | Mensaje de credenciales incorrectas y acceso rechazado. | Pendiente en dispositivo |
| P-04 | Crea un perfil, edita alias, edad o avatar. Intenta guardar sin edad. | Perfil válido persistido en Firestore. El formulario rechaza el incompleto. | Pendiente en dispositivo |
| P-05 | Después de guardar perfil y rutina, cierra completamente y reabre. | Cuenta restaurada, perfil editado y sesión visibles. | Pendiente en dispositivo |
| P-06 | Autoriza la cámara, inicia el reloj y espera el cambio de zona. Pon la app en segundo plano brevemente y vuelve. | Empieza en 02:00. Con la vista previa frontal activa, la animación sigue y las zonas cambian cada 30 s. El reloj se pausa y la cámara se libera en segundo plano. Al volver, el reloj continúa si la rutina sigue activa y la vista previa se reanuda si la cámara sigue habilitada. | Pendiente en dispositivo |
| P-07 | Autoriza foto y acepta el permiso. Encuadra un objeto con la cámara frontal, registra el segundo de captura en varias rutinas y guarda. | Vista previa frontal integrada y una sola foto automática en un segundo elegido al azar durante cada rutina. El reloj y la animación siguen durante la captura. Al guardar, verifica el JPEG en Storage y su referencia en Firestore. | Pendiente en dispositivo |
| P-08 | Desde permisos de Android revoca cámara. Autoriza foto en app y deniega en el sistema. | La sesión se guarda y el historial indica «Permiso denegado». | Pendiente en dispositivo |
| P-09 | Completa una rutina y toca Guardar dos veces rápidamente. | Un registro con fecha, 120 s, estado completada y perfil correcto. | Pendiente en dispositivo |
| P-10 | Ingresa con B y usa simuladores de reglas o clientes de prueba tal como se indica debajo. | A accede a su perfil, sesión y foto. B tiene panel propio y se deniega acceso cruzado. | Pendiente en proyecto Firebase |
| P-11 | Guarda dos sesiones. Abre panel y toca la fila que contiene foto. | Orden reciente primero, conteos y foto autenticada si existe. | Pendiente en dispositivo |
| P-12 | Genera, verifica e instala el APK release en Android. Repite P-02, P-04 y P-07. | Instalación correcta, apertura y flujos críticos funcionales. | Pendiente con firma y dispositivo |
| P-13 | Pulsa el ícono de salir e intenta volver al panel. | Se muestra bienvenida y se solicita autenticación para acceder. | Pendiente en dispositivo |
| P-14 | Inicia y elige Terminar antes cerca de 15 s. Guarda. | Registro interrumpido y duración real menor a 120 s. | Pendiente en dispositivo |
| P-15 | Al llegar a guardar corta Internet, espera el error y vuelve a activar red. Pulsa Guardar de nuevo. | Mismo ID de sesión y una sola fila después de sincronizar. | Pendiente en dispositivo |
| P-16 | Autoriza la cámara y pulsa **Desactivar cámara** antes de la captura. Repite tras la captura y, en otra rutina, sin autorizarla. | La vista previa se cierra al desactivar la cámara. Se cancela o descarta la foto según el momento de desactivación. Cada rutina se guarda con el estado de evidencia correcto. | Pendiente en dispositivo |
| P-17 | Prueba la vista con tamaño de letra aumentado y en pantalla de tamaño distinto. | Etiquetas legibles, desplazamiento y controles alcanzables. | Pendiente en dispositivo |
| P-18 | Firma el AAB y ejecuta la verificación mostrada en la guía. | El AAB se genera y Jarsigner verifica la firma. | Pendiente con firma propia |

## Cómo comprobar autorización P-10

1. Crea los apoderados A y B en la app. Copia UID A y UID B desde Authentication. Con A guarda al menos una sesión con foto y anota su ID.
2. En Firestore, abre **Reglas → Simulador de reglas**. Simula **get** autenticado con UID A en `/users/UID_A/children/principal` y en `/users/UID_A/children/principal/brushing_sessions/ID_SESION`. Repite con UID B. Debe permitir a A y denegar a B. Repite una actualización del perfil con datos válidos usando B y verifica denegación.
3. En Storage, simula **get** a `/evidence/UID_A/ID_SESION.jpg` con UID A, con UID B y sin autenticación. Espera acceso solo para A. Si tu consola carece de simulador para ese servicio, ejecuta la lectura de esa ruta desde un cliente autenticado con cada cuenta y registra los resultados.
4. Los archivos visibles en modo administrador en Firebase Console son evidencia de persistencia. Para demostrar seguridad se necesita la identidad concreta de A o B.

## Registro de resultado

| Versión y dispositivo | Fecha y responsable | Ejecutadas | Aprobadas | Fallidas | Evidencias |
| --- | --- | --- | --- | --- | --- |
| Completar tras ejecutar | | | | | |

Usa estado aprobado, fallido o bloqueado cuando hayas ejecutado el escenario. Agrega una captura, video, resultado de consola o vínculo por escenario. Describe cualquier diferencia y su corrección.
