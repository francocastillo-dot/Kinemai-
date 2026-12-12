# KinemAI — Guía para probar el APK

Esta guía sirve para el APK de pruebas (`app-debug.apk`) que genera GitHub Actions. Los valores esperados salen de las reglas de la app, para que sepas si algo está bien o mal.

## 1. Conseguir el APK
1. En GitHub: repo → **Actions** → la última ejecución en verde.
2. Abajo, en **Artifacts**, descarga `kinemai-debug-apk` (es un ZIP).
3. Descomprímelo: dentro está `app-debug.apk`.

## 2. Instalarlo en tu teléfono Android (Android 7 o superior)
**Opción A, directa:** pasa el APK al teléfono (cable, Drive o WhatsApp a ti mismo), ábrelo y acepta "Instalar apps de esta fuente". Si Play Protect avisa, elige *Instalar de todos modos*.

**Opción B, por cable (conserva tus datos al actualizar):**
1. En el teléfono: Ajustes → Acerca del teléfono → toca 7 veces "Número de compilación" → Opciones de desarrollador → activa **Depuración USB**.
2. Instala las *platform-tools* de Android en tu computador (developer.android.com/tools/releases/platform-tools) y abre PowerShell en esa carpeta.
3. Comprueba que ve el teléfono y acepta el aviso en la pantalla:
   ```
   .\adb devices
   ```
4. Instala o actualiza (`-r` conserva los datos):
   ```
   .\adb install -r "C:\ruta\app-debug.apk"
   ```

## 3. Lista de pruebas (marca ✔ o ✖ y anota qué pasó)

### Perfil y objetivos
- [ ] Al abrir por primera vez aparece la pantalla de inicio con nombre, posición, nivel, objetivos y sesiones por semana.
- [ ] Con el nombre vacío, al pulsar el botón avisa que falta el nombre.
- [ ] Puedes marcar **hasta dos objetivos**. Al intentar marcar un tercero, avisa que el máximo es dos. El último que queda marcado no se puede desmarcar.
- [ ] Cierra la app del todo (sácala de recientes) y vuelve a abrirla: tu perfil y los objetivos siguen ahí.

### Readiness y banda del día
Fórmula: `46 + energía×9 − sesiones(últimos 3 días)×5 − redondeo(RPE última sesión×1,6)`, limitada entre 20 y 98.
- [ ] Sin sesiones previas, energía 5 → readiness **91** (banda elasticidad; con Prevención marcado sale potencia).
- [ ] Energía 3 → **73** (potencia). Energía 1 → **55** (base reactiva).
- [ ] Tras varias sesiones seguidas con esfuerzo alto, el readiness baja y puede caer a recuperación (menos de 45).
- [ ] La nota del coach tiene 3 frases y cambia al cambiar de idioma.

### Plan semanal
- [ ] En la pestaña **Semana**, con 3 sesiones por semana: lunes explosivo, miércoles tren superior, viernes explosivo; el resto, descanso.
- [ ] Con 1 sesión hay un solo día de entrenamiento; con 7, todos los días entrenan.

### Sesión guiada
- [ ] Empieza con una cuenta de preparación y luego trabajo y descanso.
- [ ] El coach animado se mueve en el trabajo y se detiene en los descansos.
- [ ] **Pausa** detiene el tiempo y **continuar** lo retoma; **saltar paso** avanza; **terminar antes** pide confirmación.
- [ ] Hay bloques de calentamiento, activación, explosivo, tren superior, core y vuelta a la calma.
- [ ] En tren superior se ven series, repeticiones y kilos (o "peso corporal").
- [ ] Al terminar pide esfuerzo (RPE) y cómo se sintió la carga (fácil, justa o muy dura) y lo guarda.

### Progresión de cargas
- [ ] Marca **"fácil, puedo más"** en una sesión: la próxima vez ese ejercicio sube **2,5 kg**.
- [ ] Marca "justa" o "muy dura": el peso **se mantiene**.

### Salto manual y RSI
Fórmula: `RSI = (salto en cm / 100) / tiempo de contacto en s`.
- [ ] Salto **40 cm** y contacto **0,20 s** → RSI **2,00**.
- [ ] Salto 50 cm y contacto 0,25 s → RSI 2,00; salto 45 cm y contacto 0,30 s → 1,50.
- [ ] Al guardar, aparece en la pestaña **Progreso** (mejor salto y gráfico de RSI).

### Cámara (pruébala en tu teléfono, no en BrowserStack)
- [ ] Pide el permiso de cámara; si lo niegas, muestra "No pudimos abrir la cámara..." y el modo manual sigue funcionando.
- [ ] Coloca el teléfono vertical y apoyado a 2 o 3 m, con el cuerpo completo en cuadro, buena luz y ropa que contraste con el fondo.
- [ ] Pulsa **Iniciar**, quédate quieto un par de segundos y haz una serie de 5 saltos; pulsa **Detener**. Debe contar los saltos y estimar la altura (si no detecta ninguno, avisa que pruebes con más luz).
- [ ] Compara con una medida real (por ejemplo, una marca en la pared) y anota la diferencia. Es una estimación: si la diferencia es muy grande, avísame para calibrar.
- [ ] Aterriza a propósito con las rodillas hacia adentro: el valgo debe subir frente a un aterrizaje correcto.
- [ ] Haz 8 saltos máximos seguidos: el último debería quedar por debajo del primero (fatiga).
- [ ] Al guardar, el resultado aparece en el historial.

### Idioma
- [ ] Pestaña **Perfil** → idioma Automático, Español e Inglés: cambian botones, pantallas y nombres de ejercicios sin reiniciar.

### Sin internet y datos
- [ ] Activa el **modo avión** y repite una sesión completa y una medición: todo funciona.
- [ ] En Ajustes del teléfono → Apps → KinemAI → Permisos, solo se pide **Cámara**.
- [ ] Instala encima una versión nueva con `adb install -r`: tus datos se conservan.

### Uso real
- [ ] Minimiza la app durante una sesión, bloquea la pantalla y vuelve: la sesión sigue en un estado coherente.
- [ ] Gira el teléfono, cambia el tamaño de letra del sistema y usa el modo oscuro del teléfono: no se rompe el diseño.
- [ ] Mira que ninguna pantalla muestre texto técnico o en el idioma equivocado.

## 4. Probarlo en BrowserStack
1. Entra a **App Live** (app-live.browserstack.com) con tu cuenta.
2. Pulsa **Upload** y sube `app-debug.apk` (o usa el que subió GitHub si guardaste las credenciales).
3. Elige un teléfono Android real con Android 7 o superior (prueba uno viejo y uno reciente).
4. Prueba perfil, objetivos, readiness, plan semanal, sesión, salto manual, progreso e idioma.
5. La cámara no sirve para validar el análisis de salto, porque nadie salta frente a esos teléfonos. Esa parte pruébala en el tuyo.
6. Usa el panel de depuración de la sesión para ver los registros (logs) y copia los errores si algo falla.

## 5. Si algo falla: cómo reportarlo
Mándame siempre:
1. Modelo del teléfono y versión de Android.
2. Pantalla y pasos exactos para repetirlo.
3. Qué esperabas y qué pasó (y una captura).
4. El registro del error. Con el teléfono por USB y la depuración activada:
   ```
   .\adb logcat -d > registro.txt
   ```
   o, mejor, deja `.\adb logcat` corriendo mientras repites el fallo y busca líneas con `Exception` o `Error`.

## 6. Para pasar a la tienda
Esto es solo para pruebas. Para Google Play necesitas un **App Bundle de lanzamiento firmado**: mira `docs/ASO_GooglePlay.md`.
