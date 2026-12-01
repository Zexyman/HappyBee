# Happy Bee en Windows, paso a paso

## 1. Abrir el proyecto y revisar el entorno

Extrae el ZIP en una ruta simple, por ejemplo `J:\Proyectos\EntregaHappyBee`. Abre PowerShell en la carpeta extraída. Si quieres conservar los commits de implementación, clona el historial incluido y entra a la carpeta del repositorio.

```powershell
git clone .\happybee-historial.bundle .\happybee
Set-Location .\happybee
git log --oneline
```

La carpeta `happybee-fuentes` contiene el mismo árbol para abrir directamente. Para publicar conservando la trazabilidad, trabaja en `happybee`. Abre esa carpeta en VS Code con **Archivo → Abrir carpeta**. Si la orden está en tu PATH, puedes usar `code .`.

En este computador se detectaron Flutter 3.44.6, Dart 3.12.2, Android Studio y el SDK de Android. En la terminal de VS Code revisa:

```powershell
flutter --version
flutter doctor -v
git --version
```

Si Flutter detecta otro SDK o usa Java 8, aplica estas rutas en la terminal del proyecto. Las rutas corresponden a la instalación detectada en este equipo.

```powershell
$env:ANDROID_HOME = 'J:\Users\Felipe\Downloads\Sdk'
$env:JAVA_HOME = 'J:\Program Files\Android\Android Studio\jbr'
$env:Path = "J:\src\flutter\flutter\bin;$env:ANDROID_HOME\platform-tools;$env:JAVA_HOME\bin;$env:Path"
flutter doctor -v
```

Si faltan licencias, ejecuta `flutter doctor --android-licenses` y lee y acepta las que correspondan. En otro equipo instala Flutter estable, Git y Android Studio. En SDK Manager instala una plataforma compatible con la versión de Flutter, Android SDK Platform-Tools y Command-line Tools. La comprobación relevante en `flutter doctor -v` es **Android toolchain**. [Instalación de Flutter](https://docs.flutter.dev/install) y [configuración Android](https://docs.flutter.dev/platform-integration/android/setup).

## 2. Crear y vincular Firebase

1. En [Firebase Console](https://console.firebase.google.com/) crea un proyecto de demostración y anota su **ID del proyecto**. Puedes omitir Analytics.
2. En **Authentication → Sign-in method**, habilita **Correo electrónico/contraseña**.
3. En **Firestore Database → Crear base de datos**, selecciona la base predeterminada y modo producción. Registra la región en la bitácora.
4. En **Storage → Comenzar**, crea el bucket predeterminado. Firebase exige el plan **Blaze** para Cloud Storage. Actívalo solo si tienes autorización para asociar una cuenta de facturación o usa un proyecto docente habilitado. Completa el paso del bucket antes de descargar el JSON. [Requisito de Cloud Storage](https://firebase.google.com/docs/storage/flutter/start).
5. En **Configuración del proyecto → Tus apps → Android**, registra el paquete exacto `cl.happybee.happybee`. Descarga `google-services.json` y pégalo en `android\app\google-services.json`. No lo renombres a `google-services (1).json`. Si lo descargaste antes de crear Storage, vuelve a descargarlo. Este proyecto usa la inicialización nativa de Firebase Android mediante Google Services. [Registro de una app Android](https://firebase.google.com/docs/android/setup).
6. En la raíz de Happy Bee, usa Firebase CLI para publicar las reglas. En este equipo se detectó la CLI en `J:\Desarrollo\Firebase\firebase.cmd`. Si `firebase --version` funciona puedes usar `firebase` directamente. Si la CLI no está instalada, usa `npm.cmd install -g firebase-tools` con Node habilitado.

```powershell
$projectId = 'REEMPLAZA-POR-TU-ID-DE-FIREBASE'
$firebase = 'J:\Desarrollo\Firebase\firebase.cmd'
& $firebase login
& $firebase deploy --only 'firestore:rules,storage' --project $projectId
```

Comprueba que el despliegue incluye Firestore y Storage. Si lo prefieres, puedes publicar manualmente desde la pestaña **Reglas** de cada servicio, pegando el archivo correspondiente. Usa el mismo proyecto del JSON y las reglas. [Despliegue de reglas](https://firebase.google.com/docs/rules/manage-deploy).

## 3. Ejecutar y probar en Android

1. Activa **Opciones de desarrollador → Depuración USB** en el teléfono, conecta un cable de datos y acepta la huella de depuración.
2. En la terminal de la carpeta del proyecto ejecuta:

```powershell
flutter devices
flutter pub get
flutter analyze
flutter test
flutter run -d ID_DEL_DISPOSITIVO
```

3. Si hay un solo dispositivo conectado, basta `flutter run`. Para la cámara y el video de la pauta usa el teléfono físico. Un emulador sirve para revisar pantallas.
4. Registra un apoderado ficticio, crea un perfil con alias y edad, reinicia la app, completa una rutina y verifica Authentication, Firestore y Storage en la consola. Para la foto usa un cepillo o un objeto. Realiza otra rutina negando el permiso y comprueba que se guarda. Usa [la matriz](../tasks/test-plan.md) para registrar todos los resultados.
5. Para comparar cuentas y comprobar las reglas, usa dos cuentas distintas y el simulador de reglas como indica P-10. Guarda [las seis capturas](../screenshots/README.md) y el video.

## 4. Preparar la firma Android

Crea el almacén de claves fuera del repositorio. Ejecuta el siguiente comando en PowerShell. `keytool` pedirá contraseña y datos del certificado. Usa una contraseña fuerte y conserva un respaldo privado. Si `JAVA_HOME` no está definido, asígnalo como en el paso 1.

```powershell
$keystore = 'J:\Proyectos\happybee-release.p12'
& "$env:JAVA_HOME\bin\keytool.exe" -genkeypair -v -keystore $keystore -storetype PKCS12 -keyalg RSA -keysize 2048 -validity 10000 -alias happybee
```

En la carpeta `android`, crea `key.properties` como archivo de texto UTF-8 sin BOM. Reemplaza los ejemplos por tus datos. Usa barras `/` en la ruta y la misma contraseña en ambas entradas porque el almacén es PKCS12.

```properties
storeFile=J:/Proyectos/happybee-release.p12
storePassword=REEMPLAZA_CON_TU_CONTRASEÑA
keyAlias=happybee
keyPassword=REEMPLAZA_CON_TU_CONTRASEÑA
```

En archivos Java Properties, una barra inversa escrita como valor requiere escaparse con otra barra inversa. Al inicio de una contraseña, los espacios se deben escapar si quieres conservarlos. Guarda `key.properties` y el almacén localmente. Verifica el filtro con `git check-ignore android/key.properties android/app/google-services.json`. [Firma Android en Flutter](https://docs.flutter.dev/deployment/android#sign-the-app).

## 5. Compilar, instalar y verificar

```powershell
flutter clean
flutter pub get
flutter build apk --release
flutter build appbundle --release
$apk = (Resolve-Path '.\build\app\outputs\flutter-apk\app-release.apk').Path
$aab = (Get-ChildItem '.\build\app\outputs\bundle\release' -Filter *.aab | Select-Object -First 1).FullName
& "$env:JAVA_HOME\bin\jarsigner.exe" -verify -verbose -certs $aab
& "$env:ANDROID_HOME\build-tools\36.1.0\apksigner.bat" verify --print-certs $apk
Get-FileHash -Algorithm SHA256 $apk,$aab
```

El APK se genera en `build\app\outputs\flutter-apk\app-release.apk`. El AAB se genera en `build\app\outputs\bundle\release\`, normalmente como `app-release.aab` o `app.aab`. La verificación AAB debe indicar `jar verified` o su equivalente. Si usas otro SDK, reemplaza `36.1.0` por la versión de Build-Tools instalada. Guarda evidencia de generación, resultado de firma y SHA-256.

Conecta el teléfono y ejecuta:

```powershell
& "$env:ANDROID_HOME\platform-tools\adb.exe" install -r $apk
```

Si aparece `INSTALL_FAILED_UPDATE_INCOMPATIBLE`, la versión debug instalada usa otra firma. Guarda primero tus evidencias y desinstala desde Android esa instalación antes de instalar release. Esto elimina la sesión y la caché locales. Vuelve a iniciar sesión y repite los recorridos críticos con el APK release. Conserva una captura de la instalación y la prueba. [Compilación y distribución de Flutter](https://docs.flutter.dev/deployment/android).

## 6. Publicar GitHub Release y entregar Moodle

1. En GitHub crea un repositorio individual vacío, sin README inicial. Usa la visibilidad que indique el docente y confirma que pueda acceder.
2. Configura tu nombre y correo **en el repositorio local**. Conserva los commits de asistencia con su autor original. Haz tus propios commits con los cambios, resultados reales y documentación que verifiques.
3. Apunta el repositorio clonado a tu GitHub. Sustituye `TU_USUARIO` por tu usuario real.

```powershell
git config user.name 'Tu nombre'
git config user.email 'Tu correo o correo privado de GitHub'
git remote set-url origin https://github.com/TU_USUARIO/happybee.git
git remote -v
git push -u origin main
```

Si partiste desde las fuentes sin clonar, usa `git remote add origin URL` después de inicializar y crear un historial local. En el clon, `origin` ya existe y apunta al bundle incluido.

4. Añade en `README.md` el enlace esperado `https://github.com/TU_USUARIO/happybee/releases/tag/v1.0.0` y confirma los cambios de documentación y evidencias revisadas. Luego usa `git push`, `git tag -a v1.0.0 -m "Happy Bee 1.0.0"` y `git push origin v1.0.0`.
5. En **Releases → Draft a new release**, elige la etiqueta `v1.0.0`, adjunta `app-release.apk`, publica y comprueba que el enlace abre. Entrega el AAB firmado por el canal indicado en Moodle junto con la evidencia de firma. [Crear un Release en GitHub](https://docs.github.com/en/repositories/releasing-projects-on-github/managing-releases-in-a-repository).
6. Comprime la carpeta `lib` desde la raíz con `Compress-Archive -LiteralPath .\lib -DestinationPath .\HappyBee-lib.zip`. Sube el archivo, los enlaces accesibles, capturas, bitácora y evidencias de pruebas a Moodle según la pauta. [Lista de entrega y defensa](evidencias.md).
