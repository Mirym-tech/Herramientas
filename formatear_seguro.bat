@echo off
setlocal enabledelayedexpansion

echo.
echo ================================================
echo         FORMATEO DE USB A NTFS
echo ================================================
echo.

REM Verificar privilegios de administrador
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Este script debe ejecutarse como Administrador
    echo.
    echo Click derecho sobre el archivo y selecciona
    echo "Ejecutar como administrador"
    echo.
    pause
    exit /b 1
)

echo Listando discos disponibles...
echo.
echo ================================================
echo           DISCOS DISPONIBLES
echo ================================================
echo.

REM Crear archivo temporal para listar discos
echo list disk > "%temp%\listdisks.txt"
diskpart /s "%temp%\listdisks.txt"
del "%temp%\listdisks.txt" >nul 2>&1

echo.
echo ================================================
echo.
echo ADVERTENCIA: Este proceso eliminara TODOS los datos
echo del disco seleccionado de forma PERMANENTE.
echo.
echo Identifica tu USB por su tamano en la lista anterior.
echo.
echo IMPORTANTE: NO selecciones el Disco 0 (generalmente
echo es tu disco principal del sistema)
echo.
echo ================================================
echo.

set /p diskonumber="Ingresa el numero del disco USB (ejemplo: 1): "

REM Validar que se ingresó un número
if "%diskonumber%"=="" (
    echo.
    echo ERROR: No ingresaste ningun numero
    pause
    exit /b 1
)

REM Validar que no sea disco 0
if "%diskonumber%"=="0" (
    echo.
    echo ADVERTENCIA: El Disco 0 suele ser el almacena el sistema operativo WINDOWS.
    echo Estas SEGURO de que quieres formatear el Disco 0?
    echo.
    set /p confirm="Escribe SI en mayusculas para continuar: "
    if not "!confirm!"=="SI" (
        echo Operacion cancelada.
        pause
        exit /b 1
    )
)

echo.
set /p letra="Ingresa la letra de unidad a asignar (ejemplo: W): "

REM Validar que se ingresó una letra
if "%letra%"=="" (
    echo.
    echo ERROR: No ingresaste ninguna letra
    pause
    exit /b 1
)

echo.
echo ================================================
echo   CONFIRMAR FORMATEO
echo ================================================
echo.
echo Disco a formatear: Disco %diskonumber%
echo Sistema de archivos: NTFS
echo Letra de unidad: %letra%:
echo.
echo ULTIMA ADVERTENCIA: Todos los datos seran eliminados
echo.
set /p finalconfirm="Deseas continuar? (SI/NO): "

if /i not "%finalconfirm%"=="SI" (
    echo.
    echo Operacion cancelada por el usuario.
    pause
    exit /b 0
)

REM Crear archivo temporal con comandos de diskpart
echo select disk %diskonumber% > "%temp%\formateo_temp.txt"
echo clean >> "%temp%\formateo_temp.txt"
echo create partition primary >> "%temp%\formateo_temp.txt"
echo select partition 1 >> "%temp%\formateo_temp.txt"
echo format fs=ntfs quick label="USB" >> "%temp%\formateo_temp.txt"
echo assign letter=%letra% >> "%temp%\formateo_temp.txt"
echo exit >> "%temp%\formateo_temp.txt"

echo.
echo Iniciando proceso de formateo...
echo.

diskpart /s "%temp%\formateo_temp.txt"

REM Guardar código de error
set errorcode=%errorlevel%

REM Eliminar archivo temporal
del "%temp%\formateo_temp.txt" >nul 2>&1

if %errorcode% equ 0 (
    echo.
    echo ================================================
    echo   FORMATEO COMPLETADO EXITOSAMENTE
    echo ================================================
    echo.
    echo La unidad ha sido formateada en NTFS
    echo y asignada a la letra %letra%:
    echo.
) else (
    echo.
    echo ================================================
    echo   ERROR: El formateo no se completo
    echo ================================================
    echo.
    echo Posibles causas:
    echo - El disco esta en uso por otra aplicacion
    echo - El disco esta protegido contra escritura
    echo - Numero de disco incorrecto
    echo - La letra de unidad ya esta en uso
    echo - El disco tiene problemas fisicos
    echo.
)

echo.
pause
endlocal