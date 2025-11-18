# Script PowerShell para generar la Autoridad Certificadora (CA)

Write-Host "=== Generando Autoridad Certificadora (CA) ===" -ForegroundColor Green

# Ruta de OpenSSL
$opensslPath = "C:\Program Files\OpenSSL-Win64\bin\openssl.exe"

if (-not (Test-Path $opensslPath)) {
    Write-Host "ERROR: OpenSSL no encontrado en $opensslPath" -ForegroundColor Red
    Write-Host "Instala OpenSSL desde: https://slproweb.com/products/Win32OpenSSL.html" -ForegroundColor Yellow
    exit 1
}

# Crear directorios
New-Item -ItemType Directory -Force -Path ..\ca, ..\server, ..\client | Out-Null

Write-Host "[1/2] Generando clave privada de la CA (4096 bits)..." -ForegroundColor Yellow
& $opensslPath genrsa -out ..\ca\ca.key 4096

if (-not (Test-Path ..\ca\ca.key)) {
    Write-Host "ERROR: No se pudo generar ca.key" -ForegroundColor Red
    exit 1
}

Write-Host "[2/2] Generando certificado autofirmado de la CA..." -ForegroundColor Yellow
& $opensslPath req -x509 -new -nodes -key ..\ca\ca.key `
    -sha256 -days 3650 -out ..\ca\ca.crt `
    -subj "/C=BR/ST=Rio de Janeiro/L=Niteroi/O=Universidade Federal Fluminense/OU=CA Seguranca/CN=CA UFF"

if (-not (Test-Path ..\ca\ca.crt)) {
    Write-Host "ERROR: No se pudo generar ca.crt" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "✓ CA creada exitosamente en ..\ca\" -ForegroundColor Green
Write-Host "  - ca.key (clave privada - PROTEGER)" -ForegroundColor White
Write-Host "  - ca.crt (certificado público)" -ForegroundColor White
