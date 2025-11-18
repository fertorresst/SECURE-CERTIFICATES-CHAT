# 🔐 Generación de Certificados TLS/SSL

## ✅ Solución Funcionando - Scripts PowerShell

### 📋 Orden de Ejecución (en PowerShell)

```powershell
# Navegar a la carpeta scripts
cd scripts

# 1. Generar CA (PRIMERO - OBLIGATORIO)
.\create_CA.ps1

# 2. Generar certificado del servidor
.\create_server_cert.ps1

# 3. Generar certificados de clientes
.\generate_client_cert.ps1 -ClientName fer
.\generate_client_cert.ps1 -ClientName alice
.\generate_client_cert.ps1 -ClientName bob

# 4. Verificar todo
.\verify.ps1
```

---

## 📁 Archivos Generados

Después de ejecutar los scripts, tendrás:

```
SECURE-CERTIFICATES-CHAT/
├── ca/
│   ├── ca.key         ✓ Clave privada CA (4096 bits)
│   └── ca.crt         ✓ Certificado CA (válido 10 años)
│
├── server/
│   ├── server.key     ✓ Clave privada servidor (2048 bits)
│   ├── server.crt     ✓ Certificado servidor (válido 1 año)
│   └── server.csr     (CSR - puede eliminarse)
│
└── client/
    ├── fer/
    │   ├── fer.key    ✓ Clave privada cliente
    │   ├── fer.crt    ✓ Certificado cliente (válido 1 año)
    │   └── fer.csr    (CSR - puede eliminarse)
    ├── alice/
    └── bob/
```

---

## 🎯 Scripts Disponibles

| Script | Descripción |
|--------|-------------|
| `create_CA.ps1` | Genera la Autoridad Certificadora (CA) |
| `create_server_cert.ps1` | Genera certificado del servidor |
| `generate_client_cert.ps1` | Genera certificado de un cliente |
| `verify.ps1` | Verifica todos los certificados |

---

## 🔍 Ejemplo de Verificación Exitosa

```
=== Verificación de Certificados ===

[1] Verificando CA...
✓ ca.crt encontrado
subject=C=BR, ST=RJ, L=Niteroi, O=UFF...

[2] Verificando Servidor...
✓ server.crt encontrado
Verificando firma:
..\server\server.crt: OK

[3] Verificando Clientes...
✓ fer.crt encontrado
..\client\fer\fer.crt: OK

=== Verificación completada ===
```

---

## ⚠️ Problema Resuelto

**Problema anterior:** Los archivos `.crt` no se generaban porque:
- Git Bash no tiene OpenSSL en su PATH
- Los scripts `.sh` fallaban silenciosamente

**Solución:** Scripts PowerShell que usan la ruta completa de OpenSSL:
```
C:\Program Files\OpenSSL-Win64\bin\openssl.exe
```

---

## 🔒 Seguridad

### ❌ NUNCA compartir:
- `ca/ca.key` - Clave privada de la CA
- `server/server.key` - Clave privada del servidor  
- `client/*/*.key` - Claves privadas de clientes

### ✅ OK para compartir:
- `ca/ca.crt` - Certificado público de la CA
- `server/server.crt` - Certificado del servidor
- `client/*/*.crt` - Certificados de clientes

---

## 🚀 Uso en tu Aplicación

### Backend (Node.js):
```javascript
const tls = require('tls');
const fs = require('fs');

const options = {
    key: fs.readFileSync('../server/server.key'),
    cert: fs.readFileSync('../server/server.crt'),
    ca: fs.readFileSync('../ca/ca.crt'),
    requestCert: true,
    rejectUnauthorized: true
};

const server = tls.createServer(options, (socket) => {
    console.log('Cliente conectado de forma segura');
});
```

### Cliente (Node.js):
```javascript
const options = {
    key: fs.readFileSync('../client/fer/fer.key'),
    cert: fs.readFileSync('../client/fer/fer.crt'),
    ca: fs.readFileSync('../ca/ca.crt'),
    rejectUnauthorized: true
};

const socket = tls.connect(8443, 'localhost', options);
```

---

**Universidade Federal Fluminense (UFF)**  
Projeto de Segurança em Redes - Niterói, RJ
