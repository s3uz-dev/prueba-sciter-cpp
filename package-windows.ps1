$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$buildScript = Join-Path $root "build-windows.bat"
$appName = "mi-app"
$version = "1.0.0"
$buildDir = Join-Path $root "build-windows"
$distRoot = Join-Path $root "dist-windows"
$packageDir = Join-Path $distRoot "$appName-$version-win64"
$zipPath = Join-Path $distRoot "$appName-$version-win64.zip"

Write-Host "📦 Preparando paquete Windows para $appName v$version..."

if (-not (Test-Path $buildScript)) {
  throw "No se encontró build-windows.bat en $root"
}

& cmd /c `"$buildScript`"

if (-not (Test-Path "$buildDir\$appName.exe")) {
  throw "No se generó $appName.exe. Revisa el log de compilación."
}
if (-not (Test-Path "$buildDir\sciter.dll")) {
  throw "No se copió sciter.dll al directorio de build."
}

if (Test-Path $packageDir) {
  Remove-Item $packageDir -Recurse -Force
}
New-Item -ItemType Directory -Path $packageDir | Out-Null

Copy-Item "$buildDir\$appName.exe" $packageDir
Copy-Item "$buildDir\sciter.dll" $packageDir

$readme = @"
Mi App Sciter (Windows)
=======================

Contenido:
- mi-app.exe       -> ejecutable con recursos embebidos
- sciter.dll       -> motor Sciter requerido en tiempo de ejecución

Uso:
1. Descomprime el ZIP en cualquier carpeta.
2. Asegúrate de mantener sciter.dll junto a mi-app.exe.
3. Ejecuta mi-app.exe (doble clic o desde CMD).

Requisitos:
- Windows 7 SP1 o superior (x64).
- .NET 4.5+ para descomprimir con PowerShell (solo si usas este script).

Más información: https://sciter.com
"@
Set-Content -Path (Join-Path $packageDir "README.txt") -Value $readme -Encoding UTF8

if (-not (Test-Path $distRoot)) {
  New-Item -ItemType Directory -Path $distRoot | Out-Null
}

if (Test-Path $zipPath) {
  Remove-Item $zipPath -Force
}

Add-Type -AssemblyName System.IO.Compression.FileSystem
[IO.Compression.ZipFile]::CreateFromDirectory($packageDir, $zipPath)

Write-Host ""
Write-Host "✅ ¡Paquete listo!"
Write-Host "📁 Carpeta: $packageDir"
Write-Host "🗜️ ZIP:     $zipPath"

