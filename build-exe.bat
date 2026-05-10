@echo off
chcp 65001 >nul
echo =====================================================
echo   Distribuidora de Huevos — Generador de Instalador
echo =====================================================
echo.

REM ── Verificar que existe JDK (no solo JRE) ──────────────
where jpackage >nul 2>&1
if errorlevel 1 (
    echo [ERROR] jpackage no encontrado. Instala JDK 21 o superior.
    echo         Descarga en: https://adoptium.net/
    pause
    exit /b 1
)

REM ── Verificar que existe Maven ───────────────────────────
where mvn >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Maven no encontrado. Instala Maven 3.9+
    echo         Descarga en: https://maven.apache.org/download.cgi
    pause
    exit /b 1
)

echo [1/3] Compilando backend + frontend React...
call mvn clean package -DskipTests
if errorlevel 1 (
    echo [ERROR] Fallo la compilacion Maven.
    pause
    exit /b 1
)
echo       OK

echo.
echo [2/3] Creando carpeta de distribucion...
if exist dist rmdir /s /q dist
mkdir dist\input
copy target\huevos-1.0.0.jar dist\input\
echo       OK

echo.
echo [3/3] Generando instalador .exe con jpackage...
jpackage ^
    --type exe ^
    --name "Distribuidora" ^
    --app-version "1.0.0" ^
    --description "Sistema de gestion para distribuidora de huevos" ^
    --vendor "Distribuidora" ^
    --input dist\input ^
    --main-jar huevos-1.0.0.jar ^
    --main-class org.springframework.boot.loader.launch.JarLauncher ^
    --dest dist ^
    --java-options "-Xmx256m" ^
    --win-shortcut ^
    --win-menu ^
    --win-dir-chooser ^
    --win-console

if errorlevel 1 (
    echo [ERROR] Fallo jpackage. Asegurate de tener WiX Toolset instalado.
    echo         Descarga WiX en: https://wixtoolset.org/
    pause
    exit /b 1
)

echo.
echo =====================================================
echo   Instalador generado en: dist\Distribuidora-1.0.0.exe
echo =====================================================
echo.
pause
