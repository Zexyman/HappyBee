# 004 – Evidencia mediante cámara

Versión 1.0 · Implementada · RF-08 · T05

**Objetivo y actor.** El apoderado puede autorizar una fotografía opcional en una sesión activa.

**Precondiciones.** Android físico, perfil autenticado, Cloud Storage habilitado y reglas desplegadas para subir la foto.

**Flujo principal.** Antes de empezar, el apoderado activa la opción de captura tras leer la explicación. Al comenzar la rutina se solicita permiso de Android si corresponde y se muestra la vista previa de la cámara frontal dentro de la guía. La cámara permanece activa durante la rutina en primer plano. Toma una foto automáticamente en un segundo aleatorio mientras el reloj y la animación siguen en pantalla. La foto se conserva temporalmente hasta guardar la sesión. Al guardar, se sube el JPEG y se registra su ruta protegida en Firestore.

**Alternativas.** El apoderado puede desactivar la cámara durante la guía. Esta acción detiene la vista previa y descarta cualquier foto tomada para esa sesión. La rutina continúa si falta autorización, se deniega el permiso o la cámara frontal no está disponible. Ante esas situaciones, una captura omitida o un error de subida, se permite guardar con el estado de la evidencia. Al pasar a segundo plano se libera la cámara. Al volver, se reanuda si la rutina sigue activa y la cámara sigue habilitada.

**Reglas.** Sin audio. Para la demostración se apunta a un objeto. El archivo se limita a 5 MiB y se carga en una ruta privada del UID. El historial recupera bytes autenticados bajo demanda.

| Aceptación | Verificación |
| --- | --- |
| A4.1 Con permiso, la vista previa frontal permanece integrada en la guía y se toma un único JPEG en un momento aleatorio mientras avanzan el reloj y la animación. | P-06, P-07 |
| A4.2 Denegar el permiso o desactivar la cámara permite guardar la rutina y ver el estado de la evidencia. | P-08, P-16 |
| A4.3 Otra cuenta recibe denegación al acceder al archivo. | P-10 |
