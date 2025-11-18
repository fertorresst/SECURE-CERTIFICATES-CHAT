#!/bin/bash
set -e

echo "=== Generando Certificado del Servidor ==="

# Verificar que existe la CA
if [ ! -f ../ca/ca.crt ] || [ ! -f ../ca/ca.key ]; then
    echo "ERROR: No se encontró la CA. Ejecuta primero: ./create_CA.sh"
    exit 1
fi

# Crear directorio
mkdir -p ../server

echo "[1/3] Generando clave privada del servidor (2048 bits)..."
openssl genrsa -out ../server/server.key 2048

echo "[2/3] Generando CSR (Certificate Signing Request)..."
openssl req -new -key ../server/server.key -out ../server/server.csr \
  -subj "/C=BR/ST=Rio de Janeiro/L=Niteroi/O=UFF/OU=Chat Server/CN=localhost"

echo "[3/3] Firmando certificado con la CA..."
openssl x509 -req -in ../server/server.csr -CA ../ca/ca.crt -CAkey ../ca/ca.key \
  -CAcreateserial -out ../server/server.crt -days 365 -sha256

if [ ! -f ../server/server.crt ]; then
    echo "ERROR: No se pudo generar server.crt"
    exit 1
fi

echo ""
echo "✓ Certificado del servidor generado en ../server/"
echo "  - server.key (clave privada)"
echo "  - server.crt (certificado)"
echo "  - server.csr (CSR - puede eliminarse)"
