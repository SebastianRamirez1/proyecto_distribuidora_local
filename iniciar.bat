@echo off
chcp 65001 >nul
echo Iniciando Distribuidora de Huevos...

if not exist target\huevos-1.0.0.jar (
    echo Compilando por primera vez, espera unos minutos...
    call mvn clean package -DskipTests -q
    if errorlevel 1 (
        echo Error en la compilacion. Contacta al administrador.
        pause
        exit /b 1
    )
)

echo El sistema se abrira en tu navegador automaticamente.
echo Para cerrar el sistema, cierra esta ventana.
echo.

java -jar target\huevos-1.0.0.jar
