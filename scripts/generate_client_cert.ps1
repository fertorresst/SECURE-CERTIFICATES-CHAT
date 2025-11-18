# Script PowerShell para generar certificado de cliente
param(
    [Parameter(Mandatory=$true)]
    [string]$ClientName
)

Write-Host "=== Generando Certificado del Cliente: $ClientName ===" -ForegroundColor Green

# Ruta de OpenSSL
$opensslPath = "C:\Program Files\OpenSSL-Win64\bin\openssl.exe"

# Verificar que existe la CA
if (-not (Test-Path ..\ca\ca.crt) -or -not (Test-Path ..\ca\ca.key)) {
    Write-Host "ERROR: No se encontró la CA. Ejecuta primero: .\create_CA.ps1" -ForegroundColor Red
    exit 1
}

# Crear directorio del cliente
$clientDir = "..\client\$ClientName"
New-Item -ItemType Directory -Force -Path $clientDir | Out-Null

Write-Host "[1/3] Generando clave privada del cliente..." -ForegroundColor Yellow
& $opensslPath genrsa -out "$clientDir\$ClientName.key" 2048

Write-Host "[2/3] Generando CSR..." -ForegroundColor Yellow
& $opensslPath req -new `
    -key "$clientDir\$ClientName.key" `
    -out "$clientDir\$ClientName.csr" `
    -subj "/C=BR/ST=Rio de Janeiro/L=Niteroi/O=UFF/OU=Chat Client/CN=$ClientName"

Write-Host "[3/3] Firmando certificado con la CA..." -ForegroundColor Yellow
& $opensslPath x509 -req `
    -in "$clientDir\$ClientName.csr" `
    -CA ..\ca\ca.crt -CAkey ..\ca\ca.key `
    -CAcreateserial `
    -out "$clientDir\$ClientName.crt" `
    -days 365 -sha256

if (-not (Test-Path "$clientDir\$ClientName.crt")) {
    Write-Host "ERROR: No se pudo generar $ClientName.crt" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "✓ Certificado del cliente generado en $clientDir\" -ForegroundColor Green
Write-Host "  - $ClientName.key (clave privada)" -ForegroundColor White
Write-Host "  - $ClientName.crt (certificado)" -ForegroundColor White
Write-Host "  - $ClientName.csr (CSR - puede eliminarse)" -ForegroundColor White
