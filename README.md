# KinemAI

Entrenador personal de básquetbol que funciona **100 % offline** (Android, minSdk 24).
Analiza el salto con la cámara (ML Kit Pose Detection en el dispositivo), arma tu rutina
diaria y semanal y guía la sesión con un coach animado. Sin cuentas, sin backend, sin telemetría:
todo se guarda en SQLite dentro del teléfono. Solo declara el permiso de cámara; la app no usa la red (el APK *debug* puede traer el permiso `INTERNET` por las herramientas de Flutter; el de lanzamiento no).

## Requisitos
- Flutter 3.27 o superior (Dart 3.3+), Android SDK y JDK 17.
- Un teléfono Android (cámara frontal o trasera) o emulador con cámara virtual.

## Instalación
```bash
unzip kinemai.zip -d kinemai && cd kinemai
flutter create --platforms=android --org com.kinemai --project-name kinemai .   # completa gradle wrapper e íconos; no pisa lo existente
flutter pub get          # descarga dependencias y genera las localizaciones (l10n)
flutter analyze
flutter test
flutter run              # con el teléfono conectado
flutter build apk --debug
```
El APK queda en `build/app/outputs/flutter-apk/app-debug.apk`.

## Permisos
Solo **CÁMARA** (`android.permission.CAMERA`), que se pide al abrir el modo cámara de la pantalla de salto.
Si la rechazas, la app sigue funcionando con la entrada manual (cm y tiempo de contacto).

## Cómo usar la cámara para medir
1. Apoya el teléfono vertical, a 2–3 m, con el cuerpo completo en cuadro y buena luz.
2. Quédate quieto 2 s para calibrar y salta en series.
3. La app estima altura por tiempo de vuelo y calcula valgo de rodilla, simetría y caída entre series.

## Compilar con GitHub Actions (sin instalar nada)
Sube el proyecto a un repositorio. El flujo `.github/workflows/build-apk.yml` regenera la carpeta `android/` con la plantilla actual de Flutter, aplica el permiso de cámara, minSdk 24 y el ícono (`tools/android_overlay`), corre `analyze` y `test`, y deja `kinemai-debug-apk` en *Artifacts*. Para fijar la versión de Flutter crea una variable `FLUTTER_VERSION` en Settings → Secrets and variables → Actions → Variables (vacía = última estable).

## Documentación
- `docs/GUIA_PRUEBAS_APK.md`: cómo instalar y probar el APK, con valores esperados.
- `docs/ASO_GooglePlay.md`: ficha de Google Play (ES/EN), palabras clave, capturas y lista previa a publicar.
- `store/`: ícono 512 y gráficos destacados 1024×500.

## Estructura
- `lib/core`: reglas puras (readiness, bandas, plan, sesión, progresión), modelos, SQLite y análisis de pose.
- `lib/state`: estado con Riverpod.
- `lib/ui`: pantallas Hoy, Semana, Entrenar, Progreso, perfil y sesión, coach animado.
- `lib/l10n`: textos ES/EN (ARB). Español por defecto; selector de idioma en Ajustes.
- `assets/fonts`: Sora e Inter empaquetadas (sin descargas en ejecución).
- `test/`: pruebas de las reglas de entrenamiento.
