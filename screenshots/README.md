# Capturas en Android

Registra seis pantallas reales en PNG o JPEG. Usa el mismo APK release y una cuenta de prueba. Evita datos reales, contraseñas, nombres de menores y fotos de personas.

| Archivo | Pantalla y momento |
| --- | --- |
| `01-bienvenida.png` | Pantalla inicial de Happy Bee, con la marca y las dos opciones de cuenta. |
| `02-autenticacion.png` | Formulario de ingreso o registro. Deja oculta o vacía la contraseña. |
| `03-perfil.png` | Edición del perfil ficticio con alias, edad y avatar. |
| `04-cepillado.png` | Rutina activa con reloj, instrucción y zona resaltada. |
| `05-camara.png` | Guía activa con la vista previa frontal integrada, un cepillo u objeto en cuadro y el reloj visible. |
| `06-panel-historial.png` | Panel con perfil y al menos un registro visible. |

La forma más rápida es usar la combinación **encendido + bajar volumen** del teléfono durante la pantalla. Para copiar desde PowerShell usa cable USB o adb. Con una sola unidad conectada, este ejemplo guarda la pantalla actual y la copia al proyecto:

```powershell
$adb = "$env:ANDROID_HOME\platform-tools\adb.exe"
& $adb shell screencap -p /sdcard/Download/happybee-captura.png
& $adb pull /sdcard/Download/happybee-captura.png .\screenshots\01-bienvenida.png
```

Repite con cada nombre de archivo. Para la cámara, inicia también la grabación de pantalla antes de comenzar la sesión completa si tu dispositivo permite grabar la vista previa. Guarda por separado el permiso de Android, la evidencia en Storage y el documento de Firestore.
