# 005 – Panel e historial

Versión 1.0 · Implementada · RF-26 · T06

**Objetivo y actor.** El apoderado revisa el perfil y sus cepillados.

**Precondiciones.** Cuenta autenticada. Las sesiones se asocian al perfil principal.

**Flujo principal.** El panel muestra el alias, edad y avatar. El historial ordena de más reciente a más antiguo y muestra fecha local, duración, estado y evidencia. El resumen muestra sesiones y rutinas completas en los últimos 30 registros. Si hay foto, al tocar la sesión se solicita la imagen a Storage con la sesión autenticada.

**Alternativas.** Se muestran estados de espera, lista vacía y error. Si la foto no se puede recuperar, se conserva la información del registro.

**Reglas.** La consulta usa la ruta privada de UID y perfil. La app lee hasta 30 registros recientes.

| Aceptación | Verificación |
| --- | --- |
| A5.1 El historial se actualiza después de guardar y persiste al volver a entrar. | P-05, P-11 |
| A5.2 Una segunda cuenta ve solamente sus propios datos. | P-10 |
