# 004 – Evidencia mediante cámara

Versión 1.0 · Implementada · RF-08 · T05

**Objetivo y actor.** El apoderado puede autorizar una fotografía opcional en una sesión activa.

**Precondiciones.** Android físico, perfil autenticado, Cloud Storage habilitado y reglas desplegadas para subir la foto.

**Flujo principal.** Antes de empezar, el apoderado activa la opción de captura tras leer la explicación. En un segundo aleatorio de la rutina se abre la pantalla de cámara y se solicita permiso del sistema si es necesario. Una vista previa anuncia una única captura tras una cuenta de cinco segundos. Se puede omitir. Al guardar, se sube el JPEG y se registra su ruta protegida en Firestore.

**Alternativas.** Sin autorización, con permiso denegado, captura omitida, cámara no disponible o error de subida, se permite guardar indicando el estado de la evidencia. Si la cámara está activa cuando la app pasa al fondo, se cancela la captura.

**Reglas.** Sin audio. Para la demostración se apunta a un objeto. El archivo se limita a 5 MiB y se carga en una ruta privada del UID. El historial recupera bytes autenticados bajo demanda.

| Aceptación | Verificación |
| --- | --- |
| A4.1 La cámara real se abre durante la guía con permiso y genera un JPEG. | P-07 |
| A4.2 Denegar u omitir permite guardar y ver el motivo. | P-08, P-16 |
| A4.3 Otra cuenta recibe denegación al acceder al archivo. | P-10 |
