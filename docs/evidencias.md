# Evidencias y defensa de Happy Bee

Completa los campos con enlaces y resultados que puedas mostrar. La documentación inicial y el historial están incluidos en el proyecto. Las evidencias de cuentas, dispositivos y publicación se producen durante tu ejecución real.

**Nombre** ________

**Fecha** ________

**Repositorio** ________

**Dispositivo y versión Android** ________

## H1 · Análisis y diseño, días 1–2

- Requerimientos y justificación del alcance en [requirements.md](../requirements.md).
- Especificaciones en [specs](../specs), [arquitectura](architecture.md) y [modelo](database-model.md).
- [Plan de tareas](../tasks/implementation-plan.md), [plan de pruebas](../tasks/test-plan.md) y [propuesta de marca](../assets/brand/brand-guidelines.md).
- Riesgos y mitigaciones. Cámara no disponible → continuar sin foto. Fallo de guardado → reintentar con ID estable. Acceso cruzado → reglas por UID. Clave de firma → almacenamiento privado.
- URL de commit o repositorio ________.

## H2 · Base y autenticación, días 3–5

- URL de commit ________.
- Método elegido: Firebase Authentication por correo y contraseña.
- Evidencia de registro, ingreso, cierre y usuario creado en Authentication ________.
- Resultado de credenciales válidas e inválidas ________.
- Dificultad observada y solución ________.

## H3 · Perfil y datos, días 6–8

- URL de commit ________.
- Campos: alias, edad entre 7 y 12, avatar.
- Evidencia del perfil creado y editado, y documento Firestore ________.
- Restauración al reiniciar y prueba con otra cuenta ________.
- Reglas publicadas y vínculo a `firestore.rules` ________.

## H4 · Experiencia y cámara, días 9–11

- URL de commit ________.
- Guía de 120 s y cuatro cuadrantes de 30 s con dirección de barrido.
- Video de rutina completa en Android físico ________.
- Solicitud de permiso y captura real de un objeto ________.
- Foto en Storage y vínculo al registro en Firestore ________.
- Evidencia de sesión guardada al denegar permiso o ante fallo ________.

## H5 · Integración y pruebas, días 12–13

- URL de commit / versión candidata ________.
- Captura de panel e historial ________.
- Ejecutadas ________ · Aprobadas ________ · Fallidas ________.
- Resultado de persistencia y autorización ________.
- Defectos corregidos y pendientes ________.
- Enlaces al README y manual ________.

## H6 · Distribución, días 14–15

- URL del repositorio, tag y GitHub Release ________.
- Nombre, tamaño y SHA-256 del APK ________.
- Evidencia de instalación y ejecución release ________.
- Nombre del AAB, verificación de firma y SHA-256 ________.
- Registro de que el keystore se resguarda privadamente ________.
- Manual de marca, ícono, feature graphic y seis capturas ________.
- Ficha comercial y política de privacidad ________.
- Enlace al video de defensa, si corresponde ________.

## Bitácora para Moodle

| Indicador de la pauta | Qué mostrar | Registro verificable |
| --- | --- | --- |
| Requisitos a partir de un caso y entorno Flutter configurado | Specs, `flutter doctor -v`, ejecución inicial de bienvenida | |
| Widgets, diseño y navegación con argumentos | Formularios, tarjetas, diseño a dos tamaños, `RoutinePage(child: ...)` y capturas | |
| Estado, control y formularios | Validación de edad y correo, `Stopwatch`, estados de rutina, filtros | |
| Servicio web y persistencia | Authentication, Firestore y Storage, reinicio y recorrido | |
| Parseo y adaptación del modelo | `fromMap`, timestamp, `evidenciaRuta`, lectura de `evidenciaUrl` antigua, pruebas de modelo | |
| App Android, APK y funcionamiento | Compilación, instalación, prueba del release y firma AAB | |
| Pruebas, IA y orden | Matriz completada, cambios personales, recursos y declaración revisada | |

## Defensa individual de 12 minutos

| Minutos | Demostración |
| --- | --- |
| 0–2 | Describe usuarios, propósito y alcance. Muestra `requirements.md` y el panel. |
| 2–5 | Registra o ingresa, muestra el perfil y edítalo. Abre Firestore y comprueba el documento. |
| 5–8 | Inicia una rutina en Android físico, muestra la zona, el reloj y la cámara con un objeto. Guarda y revisa el historial. Ten una sesión sin evidencia preparada para mostrar la salida de permiso. |
| 8–10 | Relaciona RF-08 → especificación 004 → T05 → P-07/P-08. Explica reglas por UID, ID estable del registro y la responsabilidad de cada clase. Muestra commits. |
| 10–12 | Abre GitHub Release, muestra instalación APK, verificación del AAB y material de marca. |

Si el docente solicita ajustar la duración, revisa `secondsPerZone` y `routineSeconds` en `lib/src/brushing_plan.dart`. Una modificación persistida requiere alinear el límite de `firestore.rules`, especificaciones y pruebas. Si solicita un campo de perfil, rastrea el formulario, `ChildProfile`, el repositorio y las reglas. Prepárate para explicar qué cambiaste y qué resultado verificaste.

## Lista de entrega

- [ ] Repositorio accesible con especificaciones, README, planes, arquitectura y modelo.
- [ ] Matriz, bitácora y evidencias reales de los seis hitos.
- [ ] APK release instalado y adjunto al GitHub Release etiquetado.
- [ ] AAB firmado y verificación.
- [ ] Logo, manual de marca, ícono, feature graphic, ficha, política y seis capturas.
- [ ] Archivo comprimido de `lib` y demás archivos solicitados en Moodle.
- [ ] Declaración de autoría y uso de herramientas revisada con tus datos y firma.
