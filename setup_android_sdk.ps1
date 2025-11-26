# Script para configurar Android SDK en local.properties
# Ejecuta este script como administrador o ajusta manualmente

Write-Host "Configurando Android SDK..." -ForegroundColor Green

$sdkPath = $null

# Buscar SDK en ubicaciones comunes
$possiblePaths = @(
    "$env:LOCALAPPDATA\Android\Sdk",
    "$env:USERPROFILE\AppData\Local\Android\Sdk",
    "C:\Android\Sdk",
    "$env:ANDROID_HOME"
)

Write-Host "`nBuscando Android SDK en ubicaciones comunes..." -ForegroundColor Yellow

foreach ($path in $possiblePaths) {
    if ($path -and (Test-Path $path)) {
        Write-Host "✓ Encontrado: $path" -ForegroundColor Green
        $sdkPath = $path
        break
    }
}

if (-not $sdkPath) {
    Write-Host "`n❌ No se encontró el Android SDK automáticamente." -ForegroundColor Red
    Write-Host "`nPor favor, sigue estos pasos:" -ForegroundColor Yellow
    Write-Host "1. Instala Android Studio desde: https://developer.android.com/studio" -ForegroundColor Cyan
    Write-Host "2. O descarga solo el SDK desde: https://developer.android.com/studio#command-tools" -ForegroundColor Cyan
    Write-Host "3. Una vez instalado, ejecuta este script nuevamente o edita manualmente:" -ForegroundColor Cyan
    Write-Host "   app\android\local.properties" -ForegroundColor White
    Write-Host "`nAgrega la línea:" -ForegroundColor Yellow
    Write-Host "   sdk.dir=C\:\\ruta\\a\\tu\\Android\\Sdk" -ForegroundColor White
    exit 1
}

# Convertir la ruta a formato de Java/Gradle (con doble backslash)
$sdkPathFormatted = $sdkPath -replace '\\', '\\'

# Leer el archivo local.properties actual
$localPropertiesPath = "android\local.properties"
$content = Get-Content $localPropertiesPath -ErrorAction SilentlyContinue

if (-not $content) {
    $content = @()
}

# Actualizar o agregar sdk.dir
$sdkDirLine = "sdk.dir=$sdkPathFormatted"
$updated = $false
$newContent = @()

foreach ($line in $content) {
    if ($line -match '^sdk\.dir=') {
        $newContent += $sdkDirLine
        $updated = $true
    } else {
        $newContent += $line
    }
}

if (-not $updated) {
    $newContent += ""
    $newContent += "# Android SDK location"
    $newContent += $sdkDirLine
}

# Guardar el archivo
$newContent | Set-Content $localPropertiesPath

Write-Host "`n✓ Configuración completada!" -ForegroundColor Green
Write-Host "`nAndroid SDK configurado en: $sdkPath" -ForegroundColor Cyan
Write-Host "Archivo actualizado: $localPropertiesPath" -ForegroundColor Cyan
Write-Host "`nAhora puedes ejecutar: flutter build apk --release" -ForegroundColor Yellow

