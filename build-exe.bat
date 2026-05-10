@echo off
chcp 65001 >nul
echo.
echo =====================================================
echo   Distribuidora de Huevos  -  Generador de .EXE
echo =====================================================
echo.

REM ── Verificar JDK (necesita jpackage, incluido en JDK 17+) ──
where jpackage >nul 2>&1
if errorlevel 1 (
    echo [ERROR] jpackage no encontrado.
    echo         Asegurate de que el JDK este en el PATH.
    echo         Si instalaste JDK 17: C:\Program Files\Eclipse Adoptium\jdk-17\bin
    echo         Agrega esa carpeta a las variables de entorno PATH.
    pause
    exit /b 1
)

REM ── Verificar Maven ──────────────────────────────────────────
where mvn >nul 2>&1
if errorlevel 1 (
    echo [ERROR] mvn no encontrado en el PATH.
    pause
    exit /b 1
)

echo [1/4] Compilando backend + React (puede tardar 1-2 min la primera vez)...
call mvn clean package -DskipTests -q
if errorlevel 1 (
    echo [ERROR] Fallo la compilacion Maven. Revisa los errores arriba.
    pause
    exit /b 1
)
echo       OK

echo.
echo [2/4] Preparando archivos...
if exist dist rmdir /s /q dist
mkdir dist\input
copy /Y target\huevos-1.0.0.jar dist\input\ >nul
echo       OK

echo.
echo [3/4] Generando aplicacion con JRE incluida (jpackage)...
jpackage ^
    --type app-image ^
    --name "Distribuidora" ^
    --app-version "1.0.0" ^
    --input dist\input ^
    --main-jar huevos-1.0.0.jar ^
    --dest dist ^
    --java-options "-Xmx256m" ^
    --java-options "-Dfile.encoding=UTF-8" ^
    --java-options "-Djava.awt.headless=false"

if errorlevel 1 (
    echo [ERROR] Fallo jpackage.
    pause
    exit /b 1
)
echo       OK

echo.
echo [4/4] Creando ZIP distribuible...
where powershell >nul 2>&1
if not errorlevel 1 (
    powershell -Command "Compress-Archive -Path 'dist\Distribuidora' -DestinationPath 'dist\Distribuidora-v1.0.0-Windows.zip' -Force"
    echo       ZIP creado: dist\Distribuidora-v1.0.0-Windows.zip
) else (
    echo       ZIP omitido (PowerShell no disponible). Comprime manualmente la carpeta dist\Distribuidora
)

echo.
echo =====================================================
echo   LISTO
echo.
echo   Carpeta ejecutable: dist\Distribuidora\
echo   Para instalar en otro PC:
echo     1. Copia la carpeta dist\Distribuidora\ al PC destino
echo     2. Ejecuta Distribuidora\Distribuidora.exe
echo     (No requiere instalar Java ni ningun programa extra)
echo.
echo   O comparte el ZIP: dist\Distribuidora-v1.0.0-Windows.zip
echo =====================================================
echo.
pause
