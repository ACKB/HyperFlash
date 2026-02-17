#!/bin/bash
# HyperFlash - Xiaomi A/B Firmware Updater

# Forzar el directorio de trabajo al del script
cd "$(dirname "$0")"

# Detectar sistema operativo
if [[ "$OSTYPE" == "darwin"* ]]; then
    FASTBOOT="./bin/mac/fastboot"
    SYS_NAME="macOS"
else
    FASTBOOT="./bin/linux/fastboot"
    SYS_NAME="Linux"
fi

FW_DIR="./firmware"

# Dar permisos de ejecución al binario (silenciosamente)
chmod +x "$FASTBOOT" 2>/dev/null

echo "==================================================="
echo "   HYPERFLASH: Xiaomi Dual-Slot Protection"
echo "   Running on: $SYS_NAME"
echo "==================================================="

# Verificar imágenes
shopt -s nullglob
files=("$FW_DIR"/*.img)
if [ ${#files[@]} -eq 0 ]; then
    echo "[!] Error: Carpeta 'firmware' vacía o no existe."
    exit 1
fi

# Verificar dispositivo
if ! "$FASTBOOT" devices | grep -q "fastboot"; then
    echo "[!] Dispositivo no detectado. Conéctalo y reintenta."
    exit 1
fi

# Bucle principal
for image_file in "${files[@]}"; do
    filename=$(basename "$image_file")
    partition="${filename%.*}"

    # Lógica de limpieza (Quitar _a / _b)
    base_part=${partition%_a}
    base_part=${base_part%_b}

    echo ""
    echo "---------------------------------------------------"
    echo "[Procesando] $filename -> Base: $base_part"
    echo "---------------------------------------------------"

    # Flasheo Slot A
    echo "   [1/2] Syncing Slot A..."
    "$FASTBOOT" flash "${base_part}_a" "$image_file"
    if [ $? -ne 0 ]; then echo "[!] Fallo en Slot A. Abortando."; exit 1; fi

    # Flasheo Slot B
    echo "   [2/2] Syncing Slot B..."
    "$FASTBOOT" flash "${base_part}_b" "$image_file"
    if [ $? -ne 0 ]; then echo "[!] Fallo en Slot B. Abortando."; exit 1; fi
done

echo ""
echo "==================================================="
echo "   ÉXITO: Sistema sincronizado."
echo "==================================================="
read -p "¿Reiniciar dispositivo? (s/n): " confirm
if [[ $confirm == [sS] || $confirm == [sS][iI] ]]; then
    "$FASTBOOT" reboot
fi