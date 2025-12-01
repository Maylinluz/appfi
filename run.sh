#!/bin/bash

# 🚀 SCRIPT PARA EJECUTAR FIESTAKIDS

echo "╔════════════════════════════════════════╗"
echo "║         FIESTAKIDS - LAUNCHER          ║"
echo "║   Alquiler de Locales para Fiestas    ║"
echo "╚════════════════════════════════════════╝"
echo ""

# Verificar que estamos en el directorio correcto
if [ ! -f "pubspec.yaml" ]; then
    echo "❌ Error: pubspec.yaml no encontrado"
    echo "Por favor, ejecuta este script desde la carpeta raíz del proyecto"
    exit 1
fi

echo "✅ Ubicación correcta del proyecto"
echo ""

# Limpiar compilaciones anteriores
echo "🧹 Limpiando compilaciones anteriores..."
flutter clean

# Obtener dependencias
echo ""
echo "📦 Descargando dependencias..."
flutter pub get

# Verificar plataformas disponibles
echo ""
echo "🔍 Plataformas disponibles:"
flutter devices

# Ejecutar la aplicación
echo ""
echo "🚀 Iniciando FiestaKids..."
echo ""
echo "🎯 Login Demo:"
echo "   Cliente:  usuario@example.com"
echo "   Admin:    admin@example.com"
echo "   Staff:    staff@example.com"
echo "   Gestor:   manager@example.com"
echo "   Password: cualquiera"
echo ""

flutter run

echo ""
echo "✨ ¡Gracias por usar FiestaKids!"
