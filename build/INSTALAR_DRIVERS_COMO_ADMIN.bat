@echo off
chcp 65001 >nul
setlocal EnableExtensions EnableDelayedExpansion

net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Solicitando permisos de Administrador ^(UAC^)...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

set "BASE_DIR=%~dp0"
set "PNPUTIL=%SystemRoot%\System32\pnputil.exe"
if not exist "%PNPUTIL%" set "PNPUTIL=pnputil.exe"

echo ======================================================================
echo   OpenMocap Studio - Instalador de Drivers Xsens Awinda + FTDI Serial
echo ======================================================================
echo.

set "XSENS_OK=0"
set "FTDI_OK=0"
set "NEEDS_REBOOT=0"

echo [Paso 1/2] Instalando Driver USB Xsens ^(VID_2639^)...
"%PNPUTIL%" /add-driver "%BASE_DIR%xsens\*.inf" /subdirs /install
set "RC=%errorlevel%"
if "%RC%"=="0" set "XSENS_OK=1"
if "%RC%"=="259" set "XSENS_OK=1"
if "%RC%"=="3010" (
    set "XSENS_OK=1"
    set "NEEDS_REBOOT=1"
)
if "!XSENS_OK!"=="0" (
    echo [AVISO] Reintentando instalacion individual de paquetes Xsens...
    for /r "%BASE_DIR%xsens" %%F in (*.inf) do (
        "%PNPUTIL%" /add-driver "%%~fF" /install
        set "SUBRC=!errorlevel!"
        if "!SUBRC!"=="0" set "XSENS_OK=1"
        if "!SUBRC!"=="259" set "XSENS_OK=1"
        if "!SUBRC!"=="3010" (
            set "XSENS_OK=1"
            set "NEEDS_REBOOT=1"
        )
    )
)

echo.
echo [Paso 2/2] Instalando Driver Serie Virtual FTDI ^(COMx^)...
"%PNPUTIL%" /add-driver "%BASE_DIR%ftdi\*.inf" /subdirs /install
set "RC=%errorlevel%"
if "%RC%"=="0" set "FTDI_OK=1"
if "%RC%"=="259" set "FTDI_OK=1"
if "%RC%"=="3010" (
    set "FTDI_OK=1"
    set "NEEDS_REBOOT=1"
)
if "!FTDI_OK!"=="0" (
    echo [AVISO] Reintentando instalacion individual de paquetes FTDI...
    for /r "%BASE_DIR%ftdi" %%F in (*.inf) do (
        "%PNPUTIL%" /add-driver "%%~fF" /install
        set "SUBRC=!errorlevel!"
        if "!SUBRC!"=="0" set "FTDI_OK=1"
        if "!SUBRC!"=="259" set "FTDI_OK=1"
        if "!SUBRC!"=="3010" (
            set "FTDI_OK=1"
            set "NEEDS_REBOOT=1"
        )
    )
)

if exist "%BASE_DIR%ftdi\CDM212364_Setup.exe" (
    echo Ejecutando respaldo oficial FTDI WHQL ^(CDM212364_Setup.exe /S^)...
    "%BASE_DIR%ftdi\CDM212364_Setup.exe" /S
    if !errorlevel! equ 0 set "FTDI_OK=1"
)

echo.
echo ======================================================================
echo   RESUMEN DE INSTALACION DE CONTROLADORES
echo ======================================================================
if "!XSENS_OK!"=="1" (
    echo   [OK] Driver USB Xsens ^(VID_2639^) instalado/registrado.
) else (
    echo   [ERROR] No se pudo registrar el Driver USB Xsens ^(VID_2639^).
)
if "!FTDI_OK!"=="1" (
    echo   [OK] Driver Serie Virtual FTDI ^(COMx^) instalado/registrado.
) else (
    echo   [ERROR] No se pudo registrar el Driver Serie Virtual FTDI ^(COMx^).
)
if "!NEEDS_REBOOT!"=="1" (
    echo.
    echo [IMPORTANTE] Windows recomendo reiniciar el equipo para completar la activacion.
)
echo.
if "!XSENS_OK!"=="1" if "!FTDI_OK!"=="1" (
    echo Listo. Ya puedes conectar la estacion/dongle USB Xsens Awinda y abrir OpenMocap Studio.
) else (
    echo [ATENCION] Algunos controladores reportaron errores. Verifica ejecutar como Administrador.
)
echo.
pause
