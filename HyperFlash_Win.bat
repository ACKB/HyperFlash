@echo off
setlocal enabledelayedexpansion
title HyperFlash - Xiaomi A/B Firmware Updater

:: ==========================================
:: CONFIGURACION DE ENTORNO
:: ==========================================
set "FASTBOOT=%~dp0bin\windows\fastboot.exe"
set "FW_DIR=%~dp0firmware"

echo ===================================================
echo    HYPERFLASH: Xiaomi Dual-Slot Protection
echo    Designed for HyperOS / MIUI A/B Devices
echo ===================================================

:: 1. Verificacion de Seguridad: Carpeta
if not exist "%FW_DIR%\*.img" (
    echo [!] Error: No se encontraron archivos .img en la carpeta 'firmware'.
    echo     Por favor, coloca tus imagenes y vuelve a ejecutar.
    pause
    exit /b
)

:: 2. Verificacion de Seguridad: Dispositivo
echo [*] Buscando dispositivo en modo Fastboot...
"%FASTBOOT%" devices | findstr "fastboot" >nul
if errorlevel 1 (
    echo [!] Dispositivo no detectado. Conectalo en modo Fastboot y reintenta.
    pause
    exit /b
)

:: ==========================================
:: BUCLE DE FLASHEO INTELIGENTE
:: ==========================================
for %%f in ("%FW_DIR%\*.img") do (
    set "filepath=%%f"
    set "filename=%%~nxf"
    set "partition=%%~nf"

    :: Logica de limpieza:
    :: Si el usuario extrajo "boot_a.img", limpiamos "_a" para obtener la base "boot".
    set "base_part=!partition:_a=!"
    set "base_part=!base_part:_b=!"

    echo.
    echo ---------------------------------------------------
    echo [Procesando] !filename!
    echo [Objetivo]   Sincronizar Slots A y B para: !base_part!
    echo ---------------------------------------------------
    
    :: Slot A
    echo   ^> Escribiendo en Slot A (!base_part!_a)...
    "%FASTBOOT%" flash !base_part!_a "!filepath!"
    if errorlevel 1 goto error

    :: Slot B
    echo   ^> Escribiendo en Slot B (!base_part!_b)...
    "%FASTBOOT%" flash !base_part!_b "!filepath!"
    if errorlevel 1 goto error
)

echo.
echo ===================================================
echo    EXITO: Ambos slots han sido actualizados.
echo    El dispositivo es seguro para reiniciar.
echo ===================================================
echo.
set /p reboot="¿Reiniciar ahora? (S/N): "
if /i "%reboot%"=="S" "%FASTBOOT%" reboot
exit /b

:error
color 4f
echo.
echo [!!!!] ERROR CRITICO EN EL PROCESO [!!!!]
echo El flasheo se detuvo. NO REINICIES MANUALMENTE.
echo Revisa el cable USB o el estado del archivo.
pause