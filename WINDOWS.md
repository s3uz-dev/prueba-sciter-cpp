# Distribución Standalone para Windows

Estos pasos no tocan el flujo actual de Linux y permiten construir un `.exe`
que ya incluye tu HTML/CSS/JS embebidos junto a `sciter.dll`.

## Requisitos

- Windows 7 SP1 o superior (x64).
- Visual Studio 2019/2022 (o Build Tools) para disponer de `cl.exe`.
- PowerShell 3+ con .NET 4.5 (para comprimir el paquete vía `package-windows.ps1`).

## 1. Compilar `mi-app.exe`

1. Abre una consola **“x64 Native Tools Command Prompt for VS”** en esta
   carpeta del proyecto (la misma que contiene `build-windows.bat`).
2. Ejecuta:

   ```
   build-windows.bat
   ```

   Esto genera:

   - `build-windows\mi-app.exe`
   - `build-windows\sciter.dll`

El ejecutable ya carga `this://app/main.htm` desde los recursos
generados con `packfolder`.

## 2. Crear el paquete distribuible

### Solo BAT (sin PowerShell)

```bat
package-windows.bat
```

Esto genera la carpeta `dist-windows\mi-app-1.0.0-win64\` lista para
copiar o comprimir manualmente (clic derecho → Enviar a → Carpeta
comprimida).

### Con PowerShell (crea ZIP automáticamente)

```powershell
powershell -ExecutionPolicy Bypass -File .\package-windows.ps1
```

Obtendrás:

- Carpeta: `dist-windows\mi-app-1.0.0-win64\`
- ZIP:     `dist-windows\mi-app-1.0.0-win64.zip`

Tanto el BAT como el script PowerShell incluyen:

- `mi-app.exe`
- `sciter.dll`
- `README.txt` con instrucciones de uso

Tus usuarios solo necesitan mantener `sciter.dll` junto al `.exe`.

