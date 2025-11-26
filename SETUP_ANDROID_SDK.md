# Configuración del Android SDK

Para poder compilar el APK, necesitas configurar el Android SDK. Sigue estos pasos:

## Opción 1: Instalar Android Studio (Recomendado)

1. Descarga e instala Android Studio desde: https://developer.android.com/studio
2. Durante la instalación, asegúrate de instalar:
   - Android SDK
   - Android SDK Platform
   - Android Virtual Device (opcional, solo para emuladores)
3. Una vez instalado, abre Android Studio
4. Ve a **File > Settings > Appearance & Behavior > System Settings > Android SDK**
5. Copia la ruta del SDK (generalmente `C:\Users\TuUsuario\AppData\Local\Android\Sdk`)

## Opción 2: Instalar solo el SDK de Android (Command Line Tools)

1. Descarga Android Command Line Tools desde: https://developer.android.com/studio#command-tools
2. Extrae el archivo en una carpeta (ej: `C:\Android\Sdk`)
3. Configura la variable de entorno `ANDROID_HOME`:
   - Abre **Configuración del Sistema > Variables de Entorno**
   - Crea una nueva variable de sistema llamada `ANDROID_HOME`
   - Establece el valor como la ruta del SDK (ej: `C:\Android\Sdk`)

## Configurar el proyecto

Una vez que tengas el SDK instalado:

1. Abre el archivo `app/android/local.properties`
2. Agrega o descomenta la línea `sdk.dir` con la ruta correcta:
   ```
   sdk.dir=C\:\\Users\\renny\\AppData\\Local\\Android\\Sdk
   ```
   (Reemplaza la ruta con tu ubicación real del SDK)

## Verificar la instalación

Ejecuta:
```bash
flutter doctor
```

Esto mostrará el estado de tu instalación de Flutter y Android SDK.

## Construir el APK

Una vez configurado, ejecuta:
```bash
cd app
flutter build apk --release
```

