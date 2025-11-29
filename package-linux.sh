#!/bin/bash
# Script para empaquetar la aplicación Sciter para distribución

APP_NAME="mi-app"
VERSION="1.0.0"
DIST_DIR="dist"
PACKAGE_DIR="${APP_NAME}-${VERSION}"

echo "📦 Empaquetando ${APP_NAME} v${VERSION}..."

# Construir el binario con recursos embebidos
./build.sh

# Limpiar directorio de distribución anterior
rm -rf "$DIST_DIR"
mkdir -p "$DIST_DIR/$PACKAGE_DIR"

# Copiar el ejecutable generado
echo "  ✓ Copiando ejecutable..."
cp build/$APP_NAME "$DIST_DIR/$PACKAGE_DIR/$APP_NAME"
chmod +x "$DIST_DIR/$PACKAGE_DIR/$APP_NAME"

# Copiar la librería de Sciter
echo "  ✓ Copiando librería Sciter..."
cp sciter-js-sdk-main/bin/linux/x64/libsciter.so "$DIST_DIR/$PACKAGE_DIR/"

# Crear script de ejecución
echo "  ✓ Creando script de ejecución..."
cat > "$DIST_DIR/$PACKAGE_DIR/run.sh" << 'EOF'
#!/bin/bash
# Script de ejecución
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export LD_LIBRARY_PATH="$DIR:$LD_LIBRARY_PATH"
"$DIR/mi-app" "$@"
EOF
chmod +x "$DIST_DIR/$PACKAGE_DIR/run.sh"

# Crear README
echo "  ✓ Creando README..."
cat > "$DIST_DIR/$PACKAGE_DIR/README.txt" << 'EOF'
Mi Aplicación Sciter
====================

Instalación:
1. Extrae este archivo en cualquier carpeta
2. Ejecuta: ./run.sh

Requisitos:
- Linux con GTK3
- Librerías estándar del sistema

Para más información sobre Sciter: https://sciter.com
EOF

# Crear archivo .desktop para integración con el sistema
echo "  ✓ Creando archivo .desktop..."
cat > "$DIST_DIR/$PACKAGE_DIR/${APP_NAME}.desktop" << EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=Mi App Sciter
Comment=Aplicación de ejemplo con Sciter
Exec=\$PWD/run.sh
Icon=application-x-executable
Terminal=false
Categories=Utility;Application;
EOF

# Crear tarball
echo "  ✓ Creando archivo comprimido..."
cd "$DIST_DIR"
tar -czf "${PACKAGE_DIR}.tar.gz" "$PACKAGE_DIR"
cd ..

echo ""
echo "✅ ¡Empaquetado completado!"
echo "📁 Paquete creado: $DIST_DIR/${PACKAGE_DIR}.tar.gz"
echo "📊 Tamaño del paquete:"
du -h "$DIST_DIR/${PACKAGE_DIR}.tar.gz"
echo ""
echo "Para distribuir, envía el archivo: ${PACKAGE_DIR}.tar.gz"
echo "Los usuarios solo necesitan extraerlo y ejecutar: ./run.sh"
