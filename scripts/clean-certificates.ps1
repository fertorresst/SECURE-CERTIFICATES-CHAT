# Script para limpiar todos los certificados generados
# CUIDADO: Este script eliminará TODOS los certificados y claves

Write-Host "=== Limpieza de Certificados ===" -ForegroundColor Red
Write-Host "ADVERTENCIA: Este script eliminará TODOS los certificados generados" -ForegroundColor Yellow
$confirm = Read-Host "¿Estás seguro? (escribe 'SI' para confirmar)"

if ($confirm -ne "SI") {
    Write-Host "Operación cancelada" -ForegroundColor Green
    exit 0
}

Write-Host "`nEliminando certificados..." -ForegroundColor Yellow

# Limpiar CA
if (Test-Path "..\ca\certs") {
    Remove-Item -Path "..\ca\certs\*" -Force -ErrorAction SilentlyContinue
    Write-Host "✓ Certificados de CA eliminados" -ForegroundColor Green
}
if (Test-Path "..\ca\private") {
    Remove-Item -Path "..\ca\private\*" -Force -ErrorAction SilentlyContinue
    Write-Host "✓ Claves privadas de CA eliminadas" -ForegroundColor Green
}

# Limpiar Server
if (Test-Path "..\server\certs") {
    Remove-Item -Path "..\server\certs\*" -Force -ErrorAction SilentlyContinue
    Write-Host "✓ Certificados del servidor eliminados" -ForegroundColor Green
}
if (Test-Path "..\server\private") {
    Remove-Item -Path "..\server\private\*" -Force -ErrorAction SilentlyContinue
    Write-Host "✓ Claves privadas del servidor eliminadas" -ForegroundColor Green
}

# Limpiar Client
if (Test-Path "..\client\certs") {
    Remove-Item -Path "..\client\certs\*" -Force -ErrorAction SilentlyContinue
    Write-Host "✓ Certificados de clientes eliminados" -ForegroundColor Green
}
if (Test-Path "..\client\private") {
    Remove-Item -Path "..\client\private\*" -Force -ErrorAction SilentlyContinue
    Write-Host "✓ Claves privadas de clientes eliminadas" -ForegroundColor Green
}

Write-Host "`n=== Limpieza completada ===" -ForegroundColor Green
Write-Host "Ahora puedes regenerar los certificados ejecutando generate-all.ps1" -ForegroundColor Cyan
