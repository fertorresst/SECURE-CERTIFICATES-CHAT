# Quick Start - Sistema de Certificados TLS/SSL

> **Gerenciamento de Certificados PKI**  
> Universidade Federal Fluminense (UFF) - Niterói, RJ

Guía rápida para generar y gestionar certificados TLS/SSL.

## 🚀 Inicio Rápido

### 1. Verificar OpenSSL

```powershell
# Verificar que OpenSSL está instalado
openssl version

# Debería mostrar algo como: OpenSSL 3.x.x
```

Si no está instalado:
- Descargar desde: https://slproweb.com/products/Win32OpenSSL.html
- Instalar Win64 OpenSSL v3.x.x
- Añadir al PATH durante instalación

### 2. Generar Certificados

```powershell
# Navegar a scripts
cd scripts

# Generar todos los certificados (interactivo)
.\generate-all.ps1

# O paso a paso:
.\generate-ca.ps1
.\generate-server-cert.ps1 -ServerName "localhost"
.\generate-client-cert.ps1 -ClientName "alice"
.\generate-client-cert.ps1 -ClientName "bob"
```

### 3. Verificar Certificados Generados

```powershell
# Verificar todos los certificados
.\verify-certificates.ps1
```

Deberías ver:
```
=== Verificación de Certificados ===

[1] Verificando Autoridad Certificadora...
✓ CA encontrada

[2] Verificando certificado del Servidor...
✓ Certificado del servidor válido y firmado por la CA

[3] Verificando certificados de Clientes...
✓ Certificado válido
```

## 📁 Estructura de Certificados Generados

```
SECURE-CERTIFICATES-CHAT/
├── ca/
│   ├── certs/
│   │   └── ca-cert.pem          ✓ Generado
│   └── private/
│       └── ca-key.pem           ✓ Generado (PROTEGER)
├── server/
│   ├── certs/
│   │   ├── server-cert.pem      ✓ Generado
│   │   └── server-csr.pem       ✓ Generado (temporal)
│   └── private/
│       └── server-key.pem       ✓ Generado (PROTEGER)
└── client/
    ├── certs/
    │   ├── alice-cert.pem       ✓ Generado
    │   └── bob-cert.pem         ✓ Generado
    └── private/
        ├── alice-key.pem        ✓ Generado (PROTEGER)
        └── bob-key.pem          ✓ Generado (PROTEGER)
```

## 📤 Exportar Certificados

### Para el Backend (Servidor)

```powershell
# Copiar certificados necesarios
cp ca/certs/ca-cert.pem ../chat-backend/certs/
cp server/certs/server-cert.pem ../chat-backend/certs/
cp server/private/server-key.pem ../chat-backend/certs/
```

### Para el Frontend (Cliente)

```powershell
# Copiar certificados necesarios
cp ca/certs/ca-cert.pem ../chat-frontend/certs/
cp client/certs/alice-cert.pem ../chat-frontend/certs/
cp client/private/alice-key.pem ../chat-frontend/certs/
```

### ⚠️ IMPORTANTE: Seguridad de Claves Privadas

**NUNCA** copies claves privadas (`*-key.pem`) a:
- Repositorios públicos de Git
- Servicios en la nube sin cifrar
- Directorios compartidos
- Correos electrónicos

Las claves privadas deben:
- ✅ Permanecer en tu máquina local
- ✅ Tener permisos restrictivos
- ✅ Estar respaldadas de forma cifrada
- ✅ Estar en `.gitignore`

## 🧪 Pruebas de Certificados

### Ver información de un certificado

```powershell
# Ver certificado CA
openssl x509 -in ca/certs/ca-cert.pem -text -noout

# Ver certificado del servidor
openssl x509 -in server/certs/server-cert.pem -text -noout

# Ver certificado de cliente
openssl x509 -in client/certs/alice-cert.pem -text -noout
```

### Verificar cadena de confianza

```powershell
# Verificar que el servidor está firmado por la CA
openssl verify -CAfile ca/certs/ca-cert.pem server/certs/server-cert.pem

# Verificar que el cliente está firmado por la CA
openssl verify -CAfile ca/certs/ca-cert.pem client/certs/alice-cert.pem
```

### Ver fechas de expiración

```powershell
# Ver cuándo expira el certificado
openssl x509 -in server/certs/server-cert.pem -noout -dates
```

## 🔧 Solución de Problemas

### Error: "openssl no se reconoce como comando"
**Causa**: OpenSSL no está instalado o no está en el PATH

**Solución**:
1. Descargar desde: https://slproweb.com/products/Win32OpenSSL.html
2. Instalar Win64 OpenSSL v3.x.x
3. Durante instalación, seleccionar "Add to PATH"
4. Reiniciar PowerShell
5. Verificar: `openssl version`

### Error: "No se encontró el certificado de la CA"
**Causa**: CA no ha sido generada

**Solución**:
```powershell
cd scripts
.\generate-ca.ps1
```

### Error al firmar certificados
**Causa**: Contraseña de la CA incorrecta o CA corrupta

**Solución**:
```powershell
# Limpiar y regenerar todo
cd scripts
.\clean-certificates.ps1
.\generate-all.ps1
```

### Quiero regenerar solo un certificado de cliente
```powershell
cd scripts
# Eliminar certificado antiguo
Remove-Item ..\client\certs\alice-cert.pem
Remove-Item ..\client\private\alice-key.pem

# Generar nuevo
.\generate-client-cert.ps1 -ClientName "alice"
```

### Los certificados expiraron
```powershell
# Regenerar todos los certificados
cd scripts
.\clean-certificates.ps1
.\generate-all.ps1
```

## 📚 Próximos Pasos

### En este repositorio:
1. ✅ Generar certificados
2. ✅ Verificar certificados
3. ✅ Entender la estructura PKI

### En el repositorio de Backend:
1. 🔨 Implementar servidor de chat con TLS
2. � Configurar autenticación mutua (mTLS)
3. 🔨 Validar certificados de clientes

### En el repositorio de Frontend:
1. � Implementar cliente de chat
2. 🔨 Conectar usando TLS
3. 🔨 Presentar certificado de cliente

### Para la demostración:
1. 📝 Leer [CHECKLIST_DEMONSTRACAO.md](CHECKLIST_DEMONSTRACAO.md)
2. 🎓 Estudiar conceptos de PKI y TLS
3. 🧪 Preparar escenarios de prueba

## 🎓 Conceptos Importantes

### Autoridad Certificadora (CA)
- Entidad que firma y valida certificados
- En este proyecto: CA propia (autofirmada)
- En producción: Let's Encrypt, DigiCert, etc.

### Certificado X.509
- Contiene: clave pública, identidad, firma de la CA
- Formato: PEM (Base64 encoded)
- Válido por un período específico

### Autenticación Mutua (mTLS)
- Servidor verifica certificado del cliente
- Cliente verifica certificado del servidor
- Ambos confían en la misma CA

### Cadena de Confianza
```
CA Raíz (autofirmada)
    ├── firma → Certificado Servidor
    └── firma → Certificado Cliente
```

## 📖 Documentación Adicional

- **Guía completa**: [README.md](README.md)
- **Scripts detallados**: [scripts/README.md](scripts/README.md)
- **Ejemplos de código**: [scripts/EXAMPLES.md](scripts/EXAMPLES.md)
- **Checklist demostración**: [CHECKLIST_DEMONSTRACAO.md](CHECKLIST_DEMONSTRACAO.md)

---

¡Certificados listos para usar! 🔒✨

**Universidade Federal Fluminense (UFF) - Niterói, RJ**
