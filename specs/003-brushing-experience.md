# 003 – Guía y registro de cepillado

Versión 1.0 · Implementada · RF-05, RF-06 y RF-07 · T04

**Objetivo y actor.** El niño sigue una guía visual que el apoderado inicia desde su perfil.

**Precondiciones.** Perfil persistido y sesión autenticada.

**Flujo principal.** Al comenzar se reserva un ID de documento. El reloj muestra dos minutos y permite pasar por cuatro cuadrantes, 30 s por zona. Se observa un gráfico de zonas y una animación de barrido de la encía al borde. Al completar el tiempo se solicita guardar. Se registran inicio, duración en segundos, estado y metadatos de evidencia.

**Alternativas.** «Terminar antes» pide confirmación y guarda como interrumpida con el tiempo real. Al pasar a segundo plano se pausa el reloj. En primer plano, el reloj y la animación de barrido continúan durante la vista previa y la captura. Si falla Firestore, se puede reintentar con el mismo ID.

**Reglas.** El reloj usa tiempo transcurrido, con actualización periódica de pantalla. Se bloquean toques simultáneos durante el guardado. Firestore permite repetir exactamente el mismo contenido en el mismo documento.

| Aceptación | Verificación |
| --- | --- |
| A3.1 La zona y guía cambian cada 30 s. La cámara integrada mantiene visible la guía y el reloj, que termina en 120 s. | P-06, P-07, P-14 |
| A3.2 El registro mantiene fecha, estado, duración y asociación y no se duplica. | P-09, P-15 |
