# Script para verificar todos los certificados generados
# Útil para verificar que los certificados son válidos y están correctamente firmados

Write-Host "=== Verificación de Certificados ===" -ForegroundColor Green

# Verificar CA
Write-Host "`n[1] Verificando Autoridad Certificadora..." -ForegroundColor Yellow
if (Test-Path "..\ca\certs\ca-cert.pem") {
    Write-Host "Información del certificado CA:" -ForegroundColor Cyan
    openssl x509 -in ..\ca\certs\ca-cert.pem -text -noout | Select-String "Subject:|Issuer:|Not Before|Not After|CA:"
    Write-Host "✓ CA encontrada" -ForegroundColor Green
} else {
    Write-Host "✗ Certificado CA no encontrado" -ForegroundColor Red
}

# Verificar Servidor
Write-Host "`n[2] Verificando certificado del Servidor..." -ForegroundColor Yellow
if (Test-Path "..\server\certs\server-cert.pem") {
    Write-Host "Información del certificado del servidor:" -ForegroundColor Cyan
    openssl x509 -in ..\server\certs\server-cert.pem -text -noout | Select-String "Subject:|Issuer:|Not Before|Not After|DNS:"
    
    Write-Host "`nVerificando cadena de confianza del servidor:" -ForegroundColor Cyan
    openssl verify -CAfile ..\ca\certs\ca-cert.pem ..\server\certs\server-cert.pem
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Certificado del servidor válido y firmado por la CA" -ForegroundColor Green
    } else {
        Write-Host "✗ Error en la verificación del certificado del servidor" -ForegroundColor Red
    }
} else {
    Write-Host "✗ Certificado del servidor no encontrado" -ForegroundColor Red
}

# Verificar Clientes
Write-Host "`n[3] Verificando certificados de Clientes..." -ForegroundColor Yellow
$clientCerts = Get-ChildItem -Path "..\client\certs\*-cert.pem" -ErrorAction SilentlyContinue

if ($clientCerts.Count -eq 0) {
    Write-Host "✗ No se encontraron certificados de cliente" -ForegroundColor Red
} else {
    foreach ($cert in $clientCerts) {
        Write-Host "`nVerificando: $($cert.Name)" -ForegroundColor Cyan
        openssl x509 -in $cert.FullName -text -noout | Select-String "Subject:|Issuer:|Not Before|Not After"
        
        Write-Host "Cadena de confianza:" -ForegroundColor Cyan
        openssl verify -CAfile ..\ca\certs\ca-cert.pem $cert.FullName
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✓ Certificado válido" -ForegroundColor Green
        } else {
            Write-Host "✗ Error en la verificación" -ForegroundColor Red
        }
    }
}

# Prueba de conexión TLS simulada
Write-Host "`n[4] Prueba de configuración TLS..." -ForegroundColor Yellow
if ((Test-Path "..\ca\certs\ca-cert.pem") -and (Test-Path "..\server\certs\server-cert.pem") -and (Test-Path "..\server\private\server-key.pem")) {
    Write-Host "✓ Todos los archivos necesarios para TLS están presentes" -ForegroundColor Green
    Write-Host "`nArchivos para el servidor:" -ForegroundColor Cyan
    Write-Host "  - Certificado CA: ca\certs\ca-cert.pem" -ForegroundColor White
    Write-Host "  - Certificado servidor: server\certs\server-cert.pem" -ForegroundColor White
    Write-Host "  - Clave privada servidor: server\private\server-key.pem" -ForegroundColor White
    
    if ($clientCerts.Count -gt 0) {
        Write-Host "`nArchivos para el cliente:" -ForegroundColor Cyan
        Write-Host "  - Certificado CA: ca\certs\ca-cert.pem" -ForegroundColor White
        foreach ($cert in $clientCerts) {
            $clientName = $cert.Name -replace "-cert.pem", ""
            Write-Host "  - Certificado cliente: client\certs\$($cert.Name)" -ForegroundColor White
            Write-Host "  - Clave privada cliente: client\private\$clientName-key.pem" -ForegroundColor White
        }
    }
} else {
    Write-Host "✗ Faltan archivos necesarios para TLS" -ForegroundColor Red
}

Write-Host "`n=== Verificación completada ===" -ForegroundColor Green
