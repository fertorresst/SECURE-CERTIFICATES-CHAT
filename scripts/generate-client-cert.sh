#!/bin/bash

if [ -z "$1" ]; then
    echo "Uso: ./generate-client-cert.sh <nombre_usuario>"
    echo "Ejemplo: ./generate-client-cert.sh fer"
    exit 1
fi

USER=$1

echo "=== Generando Certificado del Cliente: $USER ==="

# Verificar que existe la CA
if [ ! -f ../ca/ca.crt ] || [ ! -f ../ca/ca.key ]; then
    echo "ERROR: No se encontró la CA. Ejecuta primero: ./create_CA.sh"
    exit 1
fi

# Crear directorio del cliente
mkdir -p ../client/$USER

echo "[1/3] Generando clave privada del cliente..."
openssl genrsa -out ../client/$USER/$USER.key 2048

echo "[2/3] Generando CSR..."
openssl req -new \
  -key ../client/$USER/$USER.key \
  -out ../client/$USER/$USER.csr \
  -subj "/C=BR/ST=Rio de Janeiro/L=Niteroi/O=UFF/OU=Chat Client/CN=$USER"

echo "[3/3] Firmando certificado con la CA..."
openssl x509 -req \
  -in ../client/$USER/$USER.csr \
  -CA ../ca/ca.crt -CAkey ../ca/ca.key \
  -CAcreateserial \
  -out ../client/$USER/$USER.crt \
  -days 365 -sha256

if [ ! -f ../client/$USER/$USER.crt ]; then
    echo "ERROR: No se pudo generar $USER.crt"
    exit 1
fi

echo ""
echo "✓ Certificado del cliente generado en ../client/$USER/"
echo "  - $USER.key (clave privada)"
echo "  - $USER.crt (certificado)"
echo "  - $USER.csr (CSR - puede eliminarse)"
