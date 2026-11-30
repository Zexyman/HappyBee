# Arquitectura

La interfaz Flutter usa widgets sin estado para componentes visuales y widgets con estado para formularios, streams, navegación y temporizador. Se usa Material 3. Las pantallas permiten desplazamiento y limitan el ancho de formularios y listas para mantener legibilidad. La navegación a la sesión recibe el objeto `ChildProfile` y su repositorio para mantener la asociación durante todo el flujo.

```mermaid
flowchart LR
  A[Bienvenida y autenticación] --> F[Firebase Authentication]
  F --> P[Panel y perfil]
  P --> C[Guía de cepillado]
  C --> M[Cámara Android]
  C --> R[Repositorio del apoderado]
  P --> R
  R --> D[Cloud Firestore]
  R --> S[Firebase Storage]
```

## Estado y concurrencia

El reloj usa `Stopwatch`, la interfaz lo consulta con `Timer.periodic` y la zona se deriva del tiempo. El tiempo se pausa cuando la app sale del primer plano o abre la ruta de cámara. `CameraController` se libera al cerrar la ruta y se usa una cámara trasera cuando está disponible. Las fotografías se conservan en memoria antes de guardar.

El repositorio usa el mismo ID de sesión para la ruta de Storage y el documento. Primero sube la evidencia y luego sincroniza Firestore. Si falla Firestore, conserva en memoria el mismo registro y permite reintentar. Un cierre forzoso entre esos pasos puede dejar un objeto huérfano en el bucket, que el titular del proyecto puede eliminar desde la consola tras verificar que no existe un registro. Un fallo confirmado de subida permite guardar la sesión con el estado correspondiente. Son operaciones en servicios distintos y tienen confirmaciones independientes.

## Seguridad y datos

Authentication determina el UID. Firestore valida propiedad, campos y tipos. Storage valida propiedad, ruta y tamaño de JPEG. Se guarda una ruta de objeto, sin publicar enlaces de descarga. La app recupera imágenes con una solicitud autenticada. Los errores de datos aparecen en pantalla y el panel se alimenta de actualizaciones reales de Firestore.
