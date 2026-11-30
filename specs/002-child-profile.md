# 002 – Perfil infantil

Versión 1.0 · Implementada · RF-03 · T03

**Objetivo y actor.** El apoderado administra su perfil infantil principal.

**Precondiciones.** Sesión autenticada y reglas de Firestore desplegadas.

**Flujo principal.** Desde el panel, abre el formulario, ingresa un alias entre 2 y 40 caracteres, edad entera de 7 a 12 y un avatar predeterminado. Guarda y ve el perfil actualizado. Puede editarlo y volver al panel.

**Alternativas.** Datos fuera de rango se rechazan. Si falla el guardado, se conserva el formulario y se permite reintentar.

**Reglas.** Un documento fijo por UID. El perfil nunca se consulta fuera de la ruta privada del usuario.

| Aceptación | Verificación |
| --- | --- |
| A2.1 Se muestran los datos creados y editados tras reiniciar. | P-04, P-05 |
| A2.2 Otra cuenta recibe denegación al consultar o modificar el documento. | P-10 |
