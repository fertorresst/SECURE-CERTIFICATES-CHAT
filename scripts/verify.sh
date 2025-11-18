#!/bin/bash
set -e
#!/bin/bash

echo "=== Verificación de Certificados ==="
echo ""

# Verificar CA
echo "[1] Verificando CA..."
if [ -f ../ca/ca.crt ]; then
    echo "✓ ca.crt encontrado"
    openssl x509 -in ../ca/ca.crt -noout -subject -issuer -dates
else
    echo "✗ ERROR: ca.crt NO encontrado"
    echo "  Ejecuta: ./create_CA.sh"
fi

echo ""

# Verificar servidor
echo "[2] Verificando Servidor..."
if [ -f ../server/server.crt ]; then
    echo "✓ server.crt encontrado"
    openssl x509 -in ../server/server.crt -noout -subject -issuer -dates
    
    if [ -f ../ca/ca.crt ]; then
        echo "Verificando firma:"
        openssl verify -CAfile ../ca/ca.crt ../server/server.crt
    fi
else
    echo "✗ ERROR: server.crt NO encontrado"
    echo "  Ejecuta: ./create_server_cert.sh"
fi

echo ""

# Verificar clientes
echo "[3] Verificando Clientes..."
CLIENT_COUNT=0
if [ -d ../client ]; then
    for CLIENT_DIR in ../client/*/; do
        if [ -d "$CLIENT_DIR" ]; then
            CLIENT_NAME=$(basename "$CLIENT_DIR")
            if [ -f "$CLIENT_DIR/$CLIENT_NAME.crt" ]; then
                echo "✓ $CLIENT_NAME.crt encontrado"
                openssl x509 -in "$CLIENT_DIR/$CLIENT_NAME.crt" -noout -subject -issuer
                
                if [ -f ../ca/ca.crt ]; then
                    openssl verify -CAfile ../ca/ca.crt "$CLIENT_DIR/$CLIENT_NAME.crt"
                fi
                CLIENT_COUNT=$((CLIENT_COUNT + 1))
                echo ""
            else
                echo "✗ $CLIENT_NAME.crt NO encontrado (solo tiene .key)"
            fi
        fi
    done
fi

if [ $CLIENT_COUNT -eq 0 ]; then
    echo "No se encontraron certificados de cliente"
    echo "  Ejecuta: ./generate-client-cert.sh <nombre>"
fi

echo ""
echo "=== Verificación completada ===" 
