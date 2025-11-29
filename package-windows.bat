@echo off
REM Empaqueta mi-app para Windows sin PowerShell.
setlocal

set "ROOT=%~dp0"
set "ROOT=%ROOT:~0,-1%"
set "APP_NAME=mi-app"
set "VERSION=1.0.0"
set "BUILD_DIR=%ROOT%\build-windows"
set "DIST_ROOT=%ROOT%\dist-windows"
set "PACKAGE_DIR=%DIST_ROOT%\%APP_NAME%-%VERSION%-win64"

call "%ROOT%\build-windows.bat"
if errorlevel 1 exit /b 1

if exist "%PACKAGE_DIR%" rd /s /q "%PACKAGE_DIR%"
mkdir "%PACKAGE_DIR%"

copy /Y "%BUILD_DIR%\%APP_NAME%.exe" "%PACKAGE_DIR%\"
copy /Y "%BUILD_DIR%\sciter.dll" "%PACKAGE_DIR%\"

echo Mi App Sciter (Standalone Windows)>"%PACKAGE_DIR%\README.txt"
echo ===============================>>"%PACKAGE_DIR%\README.txt"
echo.>>"%PACKAGE_DIR%\README.txt"
echo Contenido:>>"%PACKAGE_DIR%\README.txt"
echo - %APP_NAME%.exe (recursos embebidos)>>"%PACKAGE_DIR%\README.txt"
echo - sciter.dll (motor Sciter)>>"%PACKAGE_DIR%\README.txt"
echo.>>"%PACKAGE_DIR%\README.txt"
echo Uso:>>"%PACKAGE_DIR%\README.txt"
echo 1. Copia esta carpeta a cualquier lugar.>>"%PACKAGE_DIR%\README.txt"
echo 2. Mantén sciter.dll junto al exe.>>"%PACKAGE_DIR%\README.txt"
echo 3. Ejecuta %APP_NAME%.exe>>"%PACKAGE_DIR%\README.txt"

echo.
echo Carpeta lista en "%PACKAGE_DIR%".
echo Comprímela manualmente si necesitas un ZIP.
exit /b 0

