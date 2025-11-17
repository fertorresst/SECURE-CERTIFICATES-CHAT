# Script principal para generar todos los certificados
# Ejecuta todo el proceso de generación de certificados en orden

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  GENERADOR DE CERTIFICADOS TLS/SSL" -ForegroundColor Cyan
Write-Host "  Projeto de Seguranca em Redes" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Verificar si OpenSSL está instalado
Write-Host "`nVerificando OpenSSL..." -ForegroundColor Yellow
$opensslVersion = openssl version 2>$null

if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: OpenSSL no está instalado o no está en el PATH" -ForegroundColor Red
    Write-Host "Por favor, instala OpenSSL desde: https://slproweb.com/products/Win32OpenSSL.html" -ForegroundColor Yellow
    exit 1
}

Write-Host "OpenSSL encontrado: $opensslVersion" -ForegroundColor Green

# Paso 1: Generar CA
Write-Host "`n" -NoNewline
Read-Host "Presiona ENTER para generar la Autoridad Certificadora (CA)"
.\generate-ca.ps1

if ($LASTEXITCODE -ne 0) {
    Write-Host "`nError al generar la CA. Abortando..." -ForegroundColor Red
    exit 1
}

# Paso 2: Generar certificado del servidor
Write-Host "`n" -NoNewline
$serverName = Read-Host "Ingresa el nombre del servidor (default: localhost)"
if ([string]::IsNullOrWhiteSpace($serverName)) {
    $serverName = "localhost"
}

.\generate-server-cert.ps1 -ServerName $serverName

if ($LASTEXITCODE -ne 0) {
    Write-Host "`nError al generar el certificado del servidor. Abortando..." -ForegroundColor Red
    exit 1
}

# Paso 3: Generar certificados de clientes
Write-Host "`n" -NoNewline
$generateClient = Read-Host "¿Deseas generar certificados de cliente? (s/n) [s]"
if ([string]::IsNullOrWhiteSpace($generateClient) -or $generateClient -eq "s" -or $generateClient -eq "S") {
    $numClients = Read-Host "¿Cuántos clientes? (default: 2)"
    if ([string]::IsNullOrWhiteSpace($numClients)) {
        $numClients = 2
    }
    
    for ($i = 1; $i -le [int]$numClients; $i++) {
        Write-Host "`n" -NoNewline
        $clientName = Read-Host "Nombre del cliente $i (default: client$i)"
        if ([string]::IsNullOrWhiteSpace($clientName)) {
            $clientName = "client$i"
        }
        
        .\generate-client-cert.ps1 -ClientName $clientName
        
        if ($LASTEXITCODE -ne 0) {
            Write-Host "`nError al generar el certificado del cliente $clientName" -ForegroundColor Red
        }
    }
}

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "  GENERACIÓN COMPLETADA" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green

Write-Host "`nResumen de archivos generados:" -ForegroundColor Cyan
Write-Host "`nAutoridad Certificadora (CA):" -ForegroundColor Yellow
Write-Host "  - ca\certs\ca-cert.pem" -ForegroundColor White
Write-Host "  - ca\private\ca-key.pem" -ForegroundColor White

Write-Host "`nServidor:" -ForegroundColor Yellow
Write-Host "  - server\certs\server-cert.pem" -ForegroundColor White
Write-Host "  - server\private\server-key.pem" -ForegroundColor White

Write-Host "`nClientes:" -ForegroundColor Yellow
Get-ChildItem -Path "..\client\certs\*-cert.pem" -ErrorAction SilentlyContinue | ForEach-Object {
    Write-Host "  - client\certs\$($_.Name)" -ForegroundColor White
}

Write-Host "`nPróximos pasos:" -ForegroundColor Cyan
Write-Host "1. Implementa el servidor de chat usando los certificados en server/" -ForegroundColor White
Write-Host "2. Implementa el cliente de chat usando los certificados en client/" -ForegroundColor White
Write-Host "3. Ambos deben confiar en ca/certs/ca-cert.pem" -ForegroundColor White
Write-Host "`n¡Buena suerte con tu proyecto! 🔒" -ForegroundColor Green
