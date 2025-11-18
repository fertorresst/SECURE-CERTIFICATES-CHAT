#!/bin/bash

echo "⚠️  ADVERTENCIA: Este script eliminará TODOS los certificados generados"
echo ""
read -p "¿Estás seguro? (escribe 'SI' para confirmar): " CONFIRM

if [ "$CONFIRM" != "SI" ]; then
    echo "Operación cancelada"
    exit 0
fi

echo ""
echo "Limpiando certificados..."

# Limpiar CA
if [ -d ../ca ]; then
    rm -rf ../ca/*
    echo "✓ CA limpiada"
fi

# Limpiar servidor
if [ -d ../server ]; then
    rm -rf ../server/*
    echo "✓ Servidor limpiado"
fi

# Limpiar clientes
if [ -d ../client ]; then
    rm -rf ../client/*
    echo "✓ Clientes limpiados"
fi

echo ""
echo "✓ Limpieza completada"
echo ""
echo "Ahora puedes generar nuevos certificados:"
echo "  1. ./create_CA.sh"
echo "  2. ./create_server_cert.sh"
echo "  3. ./generate-client-cert.sh <nombre>"
