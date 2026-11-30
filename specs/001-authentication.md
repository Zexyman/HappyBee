# 001 – Autenticación del apoderado

Versión 1.0 · Implementada · RF-01 y RF-02 · T02

**Objetivo y actor.** El apoderado crea una cuenta y accede al panel de forma privada.

**Precondiciones.** Firebase inicializado, método correo/contraseña activado e Internet para autenticar.

**Flujo principal.** Desde bienvenida, el apoderado elige crear cuenta, escribe nombre, correo y contraseña de al menos seis caracteres. Authentication crea la cuenta y la app habilita el panel. Un usuario existente ingresa con correo y contraseña. Cerrar sesión devuelve a la bienvenida.

**Alternativas.** Formato inválido se valida en pantalla. Credenciales incorrectas o correo ya registrado generan mensajes claros. Mientras se procesa una solicitud se deshabilita el envío. Al reiniciar, Firebase restaura la sesión existente.

**Reglas.** Único rol apoderado y acceso por UID. La contraseña se envía a Authentication y se omite del documento de usuario.

| Aceptación | Verificación |
| --- | --- |
| A1.1 La cuenta figura en Authentication. | P-01 |
| A1.2 Las credenciales válidas muestran el panel y las inválidas dejan al usuario fuera. | P-02, P-03 |
| A1.3 El estado se restaura al reiniciar y se limpia al cerrar sesión. | P-05, P-13 |
