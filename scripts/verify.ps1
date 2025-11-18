# Script PowerShell para verificar certificados

Write-Host "=== Verificación de Certificados ===" -ForegroundColor Green
Write-Host ""

$opensslPath = "C:\Program Files\OpenSSL-Win64\bin\openssl.exe"

# Verificar CA
Write-Host "[1] Verificando CA..." -ForegroundColor Yellow
if (Test-Path ..\ca\ca.crt) {
    Write-Host "✓ ca.crt encontrado" -ForegroundColor Green
    & $opensslPath x509 -in ..\ca\ca.crt -noout -subject -issuer -dates
} else {
    Write-Host "✗ ERROR: ca.crt NO encontrado" -ForegroundColor Red
    Write-Host "  Ejecuta: .\create_CA.ps1" -ForegroundColor Yellow
}

Write-Host ""

# Verificar servidor
Write-Host "[2] Verificando Servidor..." -ForegroundColor Yellow
if (Test-Path ..\server\server.crt) {
    Write-Host "✓ server.crt encontrado" -ForegroundColor Green
    & $opensslPath x509 -in ..\server\server.crt -noout -subject -issuer -dates
    
    if (Test-Path ..\ca\ca.crt) {
        Write-Host "Verificando firma:" -ForegroundColor Cyan
        & $opensslPath verify -CAfile ..\ca\ca.crt ..\server\server.crt
    }
} else {
    Write-Host "✗ ERROR: server.crt NO encontrado" -ForegroundColor Red
    Write-Host "  Ejecuta: .\create_server_cert.ps1" -ForegroundColor Yellow
}

Write-Host ""

# Verificar clientes
Write-Host "[3] Verificando Clientes..." -ForegroundColor Yellow
$clientCount = 0
if (Test-Path ..\client) {
    Get-ChildItem -Path ..\client -Directory | ForEach-Object {
        $clientName = $_.Name
        $certPath = "..\client\$clientName\$clientName.crt"
        
        if (Test-Path $certPath) {
            Write-Host "✓ $clientName.crt encontrado" -ForegroundColor Green
            & $opensslPath x509 -in $certPath -noout -subject -issuer
            
            if (Test-Path ..\ca\ca.crt) {
                & $opensslPath verify -CAfile ..\ca\ca.crt $certPath
            }
            $clientCount++
            Write-Host ""
        } else {
            Write-Host "✗ $clientName.crt NO encontrado (solo tiene .key)" -ForegroundColor Red
        }
    }
}

if ($clientCount -eq 0) {
    Write-Host "No se encontraron certificados de cliente" -ForegroundColor Yellow
    Write-Host "  Ejecuta: .\generate_client_cert.ps1 -ClientName <nombre>" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "=== Verificación completada ===" -ForegroundColor Green
