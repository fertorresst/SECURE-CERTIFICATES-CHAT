# Script PowerShell para generar certificado del servidor

Write-Host "=== Generando Certificado del Servidor ===" -ForegroundColor Green

# Ruta de OpenSSL
$opensslPath = "C:\Program Files\OpenSSL-Win64\bin\openssl.exe"

# Verificar que existe la CA
if (-not (Test-Path ..\ca\ca.crt) -or -not (Test-Path ..\ca\ca.key)) {
    Write-Host "ERROR: No se encontró la CA. Ejecuta primero: .\create_CA.ps1" -ForegroundColor Red
    exit 1
}

# Crear directorio
New-Item -ItemType Directory -Force -Path ..\server | Out-Null

Write-Host "[1/3] Generando clave privada del servidor (2048 bits)..." -ForegroundColor Yellow
& $opensslPath genrsa -out ..\server\server.key 2048

Write-Host "[2/3] Generando CSR (Certificate Signing Request)..." -ForegroundColor Yellow
& $opensslPath req -new -key ..\server\server.key -out ..\server\server.csr `
    -subj "/C=BR/ST=Rio de Janeiro/L=Niteroi/O=UFF/OU=Chat Server/CN=localhost"

Write-Host "[3/3] Firmando certificado con la CA..." -ForegroundColor Yellow
& $opensslPath x509 -req -in ..\server\server.csr `
    -CA ..\ca\ca.crt -CAkey ..\ca\ca.key `
    -CAcreateserial -out ..\server\server.crt `
    -days 365 -sha256

if (-not (Test-Path ..\server\server.crt)) {
    Write-Host "ERROR: No se pudo generar server.crt" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "✓ Certificado del servidor generado en ..\server\" -ForegroundColor Green
Write-Host "  - server.key (clave privada)" -ForegroundColor White
Write-Host "  - server.crt (certificado)" -ForegroundColor White
Write-Host "  - server.csr (CSR - puede eliminarse)" -ForegroundColor White
