# Modelo de datos

| Ruta | Campos | Motivo |
| --- | --- | --- |
| `users/{uid}` | `nombre`: texto, `email`: texto, `rol`: `apoderado` | UID coincide con la cuenta Firebase. |
| `users/{uid}/children/principal` | `nombre`: alias, `edad`: entero 7–12, `avatar`: `bee`, `star` o `flower` | ID fijo para garantizar un perfil por cuenta. |
| `users/{uid}/children/principal/brushing_sessions/{id}` | `fecha`: timestamp, `duracion`: segundos, `estado`: `completada` o `interrumpida`, `evidenciaRuta`: ruta o null, `estadoEvidencia`: enumeración | UID y relación con el perfil se deducen de la ruta. El historial usa un índice simple por fecha. |
| Storage `evidence/{uid}/{id}.jpg` | JPEG de hasta 5 MiB | Vinculación por ID estable de sesión. |

Estados de evidencia: `guardada`, `sin_consentimiento`, `omitida`, `permiso_denegado`, `camara_no_disponible` y `error_subida`. Solo `guardada` lleva ruta.

Firestore devuelve mapas `Map<String, dynamic>` con tipos nativos, incluido `Timestamp`. `ChildProfile.fromMap` y `BrushingSession.fromMap` los convierten a objetos Dart. La lectura admite campos opcionales antiguos `evidenciaUrl` cuando contienen una ruta y usa valores seguros para estados desconocidos. Las escrituras usan el esquema vigente. El SDK representa la fecha con `Timestamp.fromDate` y se muestra en la hora local del dispositivo.

Reglas en `firestore.rules` y `storage.rules`. La lectura del historial y las fotos exige autenticación y coincidencia de UID.
