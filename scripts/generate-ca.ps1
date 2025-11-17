# Script para generar la Autoridad Certificadora (CA)
# Este script crea la CA que firmará los certificados del servidor y cliente

Write-Host "=== Generando Autoridad Certificadora (CA) ===" -ForegroundColor Green

# Crear directorios necesarios
$caDir = "..\ca"
$certsDir = "$caDir\certs"
$privateDir = "$caDir\private"

New-Item -ItemType Directory -Force -Path $certsDir | Out-Null
New-Item -ItemType Directory -Force -Path $privateDir | Out-Null

# Cambiar al directorio ca
Push-Location $caDir

Write-Host "`n[1/3] Generando clave privada de la CA..." -ForegroundColor Yellow
# Generar clave privada de la CA (4096 bits para mayor seguridad)
openssl genrsa -aes256 -out private\ca-key.pem 4096

if ($LASTEXITCODE -ne 0) {
    Write-Host "Error al generar la clave privada de la CA" -ForegroundColor Red
    Pop-Location
    exit 1
}

Write-Host "`n[2/3] Generando certificado raíz de la CA..." -ForegroundColor Yellow
# Generar certificado autofirmado de la CA (válido por 10 años)
openssl req -new -x509 -days 3650 -key private\ca-key.pem -sha256 -out certs\ca-cert.pem -config ..\scripts\openssl-ca.cnf

if ($LASTEXITCODE -ne 0) {
    Write-Host "Error al generar el certificado de la CA" -ForegroundColor Red
    Pop-Location
    exit 1
}

Write-Host "`n[3/3] Verificando certificado de la CA..." -ForegroundColor Yellow
# Verificar el certificado generado
openssl x509 -in certs\ca-cert.pem -text -noout

Pop-Location

Write-Host "`n=== CA generada exitosamente ===" -ForegroundColor Green
Write-Host "Archivos creados:" -ForegroundColor Cyan
Write-Host "  - ca\private\ca-key.pem (Clave privada de la CA - ¡MANTENER SEGURA!)" -ForegroundColor White
Write-Host "  - ca\certs\ca-cert.pem (Certificado raíz de la CA)" -ForegroundColor White
Write-Host "`nNOTA: Guarda la contraseña de la CA en un lugar seguro. La necesitarás para firmar certificados." -ForegroundColor Yellow
