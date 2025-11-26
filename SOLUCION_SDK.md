# Solución: No Android SDK found

## Problema
Flutter no puede encontrar el Android SDK y muestra el error:
```
No Android SDK found. Try setting the ANDROID_HOME environment variable
```

## Solución Rápida

### Paso 1: Encontrar tu Android SDK

Si ya tienes Android Studio instalado:

1. Abre Android Studio
2. Ve a **File > Settings** (o **Configure > Settings** en la pantalla de bienvenida)
3. Navega a **Appearance & Behavior > System Settings > Android SDK**
4. Copia la ruta que aparece en **"Android SDK Location"** (generalmente algo como `C:\Users\renny\AppData\Local\Android\Sdk`)

Si NO tienes Android Studio instalado:

1. Descarga Android Studio desde: https://developer.android.com/studio
2. Durante la instalación, asegúrate de marcar **"Android SDK"** y **"Android SDK Platform"**
3. Una vez instalado, sigue los pasos anteriores para encontrar la ruta del SDK

### Paso 2: Configurar el proyecto

1. Abre el archivo: `app\android\local.properties`

2. Descomenta la línea `sdk.dir=` y agrega tu ruta. Por ejemplo:
   ```
   sdk.dir=C\:\\Users\\renny\\AppData\\Local\\Android\\Sdk
   ```
   **IMPORTANTE:** Usa doble backslash (`\\`) en la ruta

3. Guarda el archivo

### Paso 3: Verificar

Ejecuta:
```bash
cd app
flutter doctor
```

Deberías ver que Flutter detecta el Android SDK.

### Paso 4: Construir el APK

Ahora puedes ejecutar:
```bash
flutter build apk --release
```

## Alternativa: Usar variable de entorno ANDROID_HOME

Si prefieres usar una variable de entorno:

1. Abre **Configuración del Sistema** > **Variables de Entorno**
2. Crea una nueva variable de sistema llamada `ANDROID_HOME`
3. Establece el valor como la ruta de tu Android SDK (ej: `C:\Users\renny\AppData\Local\Android\Sdk`)
4. En `local.properties`, usa:
   ```
   sdk.dir=${ANDROID_HOME}
   ```

## Ejemplo de local.properties configurado

```properties
flutter.sdk=C:\\Users\\renny\\flutter
sdk.dir=C\:\\Users\\renny\\AppData\\Local\\Android\\Sdk
```

## Script Automático

También puedes ejecutar el script PowerShell incluido:
```powershell
cd app
.\setup_android_sdk.ps1
```

Este script intentará encontrar automáticamente el SDK y configurarlo.

