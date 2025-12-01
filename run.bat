@echo off
REM 🚀 SCRIPT PARA EJECUTAR FIESTAKIDS EN WINDOWS

cls
echo.
echo ╔════════════════════════════════════════╗
echo ║         FIESTAKIDS - LAUNCHER          ║
echo ║   Alquiler de Locales para Fiestas    ║
echo ╚════════════════════════════════════════╝
echo.

REM Verificar que estamos en el directorio correcto
if not exist "pubspec.yaml" (
    echo ❌ Error: pubspec.yaml no encontrado
    echo Por favor, ejecuta este script desde la carpeta raíz del proyecto
    pause
    exit /b 1
)

echo ✅ Ubicación correcta del proyecto
echo.

REM Limpiar compilaciones anteriores
echo 🧹 Limpiando compilaciones anteriores...
call flutter clean

REM Obtener dependencias
echo.
echo 📦 Descargando dependencias...
call flutter pub get

REM Verificar plataformas disponibles
echo.
echo 🔍 Plataformas disponibles:
call flutter devices

REM Ejecutar la aplicación
echo.
echo 🚀 Iniciando FiestaKids...
echo.
echo 🎯 Login Demo:
echo    Cliente:  usuario@example.com
echo    Admin:    admin@example.com
echo    Staff:    staff@example.com
echo    Gestor:   manager@example.com
echo    Password: cualquiera
echo.

call flutter run

echo.
echo ✨ ¡Gracias por usar FiestaKids!
pause
