#!/bin/bash
set -e

echo "=== Generando Autoridad Certificadora (CA) ==="

# Crear directorios
mkdir -p ../ca ../server ../client

echo "[1/2] Generando clave privada de la CA (4096 bits)..."
openssl genrsa -out ../ca/ca.key 4096

if [ ! -f ../ca/ca.key ]; then
    echo "ERROR: No se pudo generar ca.key"
    exit 1
fi

echo "[2/2] Generando certificado autofirmado de la CA..."
openssl req -x509 -new -nodes -key ../ca/ca.key \
  -sha256 -days 3650 -out ../ca/ca.crt \
  -subj "/C=BR/ST=RJ/L=Niteroi/O=UFF/OU=Seguranca/CN=localhost"

if [ ! -f ../ca/ca.crt ]; then
    echo "ERROR: No se pudo generar ca.crt"
    read -p "¿Estás seguro? (escribe 'SI' para confirmar): " CONFIRM
    exit 1
fi

echo ""
echo "✓ CA creada exitosamente en ../ca/"
echo "  - ca.key (clave privada - PROTEGER)"
echo "  - ca.crt (certificado público)"