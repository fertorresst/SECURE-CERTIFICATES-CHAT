# Script para generar certificado del servidor
# Este certificado será firmado por nuestra CA

param(
    [string]$ServerName = "localhost"
)

Write-Host "=== Generando Certificado del Servidor ===" -ForegroundColor Green
Write-Host "Nombre del servidor: $ServerName" -ForegroundColor Cyan

# Crear directorios necesarios
$serverDir = "..\server"
$certsDir = "$serverDir\certs"
$privateDir = "$serverDir\private"

New-Item -ItemType Directory -Force -Path $certsDir | Out-Null
New-Item -ItemType Directory -Force -Path $privateDir | Out-Null

# Cambiar al directorio server
Push-Location $serverDir

Write-Host "`n[1/4] Generando clave privada del servidor..." -ForegroundColor Yellow
# Generar clave privada del servidor (2048 bits)
openssl genrsa -out private\server-key.pem 2048

if ($LASTEXITCODE -ne 0) {
    Write-Host "Error al generar la clave privada del servidor" -ForegroundColor Red
    Pop-Location
    exit 1
}

Write-Host "`n[2/4] Generando solicitud de firma de certificado (CSR)..." -ForegroundColor Yellow
# Generar CSR (Certificate Signing Request)
$env:SERVER_NAME = $ServerName
openssl req -new -key private\server-key.pem -out certs\server-csr.pem -config ..\scripts\openssl-server.cnf

if ($LASTEXITCODE -ne 0) {
    Write-Host "Error al generar el CSR del servidor" -ForegroundColor Red
    Pop-Location
    exit 1
}

Write-Host "`n[3/4] Firmando certificado del servidor con la CA..." -ForegroundColor Yellow
# Firmar el certificado con la CA (válido por 2 años)
openssl x509 -req -in certs\server-csr.pem -CA ..\ca\certs\ca-cert.pem -CAkey ..\ca\private\ca-key.pem -CAcreateserial -out certs\server-cert.pem -days 730 -sha256 -extensions v3_req -extfile ..\scripts\openssl-server.cnf

if ($LASTEXITCODE -ne 0) {
    Write-Host "Error al firmar el certificado del servidor" -ForegroundColor Red
    Pop-Location
    exit 1
}

Write-Host "`n[4/4] Verificando certificado del servidor..." -ForegroundColor Yellow
# Verificar el certificado generado
openssl x509 -in certs\server-cert.pem -text -noout

# Verificar cadena de confianza
Write-Host "`nVerificando cadena de confianza..." -ForegroundColor Yellow
openssl verify -CAfile ..\ca\certs\ca-cert.pem certs\server-cert.pem

Pop-Location

Write-Host "`n=== Certificado del servidor generado exitosamente ===" -ForegroundColor Green
Write-Host "Archivos creados:" -ForegroundColor Cyan
Write-Host "  - server\private\server-key.pem (Clave privada del servidor)" -ForegroundColor White
Write-Host "  - server\certs\server-cert.pem (Certificado del servidor)" -ForegroundColor White
Write-Host "  - server\certs\server-csr.pem (CSR - puede eliminarse)" -ForegroundColor White
