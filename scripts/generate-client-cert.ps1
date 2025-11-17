# Script para generar certificado del cliente
# Este certificado será firmado por nuestra CA

param(
    [string]$ClientName = "client1"
)

Write-Host "=== Generando Certificado del Cliente ===" -ForegroundColor Green
Write-Host "Nombre del cliente: $ClientName" -ForegroundColor Cyan

# Crear directorios necesarios
$clientDir = "..\client"
$certsDir = "$clientDir\certs"
$privateDir = "$clientDir\private"

New-Item -ItemType Directory -Force -Path $certsDir | Out-Null
New-Item -ItemType Directory -Force -Path $privateDir | Out-Null

# Cambiar al directorio client
Push-Location $clientDir

Write-Host "`n[1/4] Generando clave privada del cliente..." -ForegroundColor Yellow
# Generar clave privada del cliente (2048 bits)
openssl genrsa -out "private\$ClientName-key.pem" 2048

if ($LASTEXITCODE -ne 0) {
    Write-Host "Error al generar la clave privada del cliente" -ForegroundColor Red
    Pop-Location
    exit 1
}

Write-Host "`n[2/4] Generando solicitud de firma de certificado (CSR)..." -ForegroundColor Yellow
# Generar CSR
$env:CLIENT_NAME = $ClientName
openssl req -new -key "private\$ClientName-key.pem" -out "certs\$ClientName-csr.pem" -config ..\scripts\openssl-client.cnf

if ($LASTEXITCODE -ne 0) {
    Write-Host "Error al generar el CSR del cliente" -ForegroundColor Red
    Pop-Location
    exit 1
}

Write-Host "`n[3/4] Firmando certificado del cliente con la CA..." -ForegroundColor Yellow
# Firmar el certificado con la CA (válido por 1 año)
openssl x509 -req -in "certs\$ClientName-csr.pem" -CA ..\ca\certs\ca-cert.pem -CAkey ..\ca\private\ca-key.pem -CAcreateserial -out "certs\$ClientName-cert.pem" -days 365 -sha256 -extensions v3_req -extfile ..\scripts\openssl-client.cnf

if ($LASTEXITCODE -ne 0) {
    Write-Host "Error al firmar el certificado del cliente" -ForegroundColor Red
    Pop-Location
    exit 1
}

Write-Host "`n[4/4] Verificando certificado del cliente..." -ForegroundColor Yellow
# Verificar el certificado generado
openssl x509 -in "certs\$ClientName-cert.pem" -text -noout

# Verificar cadena de confianza
Write-Host "`nVerificando cadena de confianza..." -ForegroundColor Yellow
openssl verify -CAfile ..\ca\certs\ca-cert.pem "certs\$ClientName-cert.pem"

Pop-Location

Write-Host "`n=== Certificado del cliente generado exitosamente ===" -ForegroundColor Green
Write-Host "Archivos creados:" -ForegroundColor Cyan
Write-Host "  - client\private\$ClientName-key.pem (Clave privada del cliente)" -ForegroundColor White
Write-Host "  - client\certs\$ClientName-cert.pem (Certificado del cliente)" -ForegroundColor White
Write-Host "  - client\certs\$ClientName-csr.pem (CSR - puede eliminarse)" -ForegroundColor White
