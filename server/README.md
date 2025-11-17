# 🖥️ Certificados del Servidor

Esta carpeta contiene los certificados y claves para el **servidor de chat**.

## 📁 Estructura

```
server/
├── certs/                    # Certificados públicos
│   ├── server-cert.pem      # Certificado del servidor (compartir)
│   └── server-csr.pem       # CSR - Certificate Signing Request (temporal)
└── private/                  # Claves privadas
    └── server-key.pem       # Clave privada del servidor (PROTEGER)
```

## 🔐 Archivos

### ✅ `certs/server-cert.pem` - Certificado del Servidor (Público)

**Propósito**: Identificar y autenticar el servidor ante los clientes.

**Características**:
- Tipo: Certificado X.509
- Algoritmo: RSA 2048 bits
- Hash: SHA-256
- Validez: 2 años
- Firmado por: CA Raíz UFF
- Extensiones: 
  - `keyUsage`: digitalSignature, keyEncipherment
  - `extendedKeyUsage`: serverAuth
  - `subjectAltName`: DNS:localhost, IP:127.0.0.1

**Uso en el Backend**:
```javascript
// Node.js
const options = {
    cert: fs.readFileSync('certificates/server/certs/server-cert.pem'),
    key: fs.readFileSync('certificates/server/private/server-key.pem'),
    // ...
};
```

```python
# Python
context.load_cert_chain(
    certfile='certificates/server/certs/server-cert.pem',
    keyfile='certificates/server/private/server-key.pem'
)
```

### 🔒 `private/server-key.pem` - Clave Privada (SECRETA)

**Propósito**: Clave privada del servidor para TLS/SSL.

**Características**:
- Tipo: Clave privada RSA
- Tamaño: 2048 bits
- Sin cifrado (para facilitar inicio automático del servidor)

**⚠️ SEGURIDAD IMPORTANTE**:
- ❌ NUNCA compartir esta clave
- ❌ NUNCA commitear a Git (está en .gitignore)
- ❌ NUNCA copiar a repositorios públicos
- ✅ Mantener en servidor seguro
- ✅ Usar permisos restrictivos (chmod 600)
- ✅ Hacer backup cifrado

**Uso**:
Solo el servidor necesita esta clave para:
- Establecer conexiones TLS/SSL
- Descifrar mensajes de clientes
- Firmar datos durante handshake TLS

### 📄 `certs/server-csr.pem` - CSR (Temporal)

**Propósito**: Solicitud de firma de certificado.

**Características**:
- Archivo temporal usado durante generación
- Contiene información del servidor y clave pública
- Se envía a la CA para firma

**Estado**: 
- ✅ Puede ser eliminado después de generar certificado
- ⚠️ Guardar si necesitas regenerar certificado con misma clave

## 🔑 Información del Servidor

**Distinguished Name (DN)**:
```
Country (C):             BR
State (ST):              Rio de Janeiro
Locality (L):            Niteroi
Organization (O):        Universidade Federal Fluminense
Organizational Unit:     Servidor Chat Seguro - Projeto Seguranca em Redes
Common Name (CN):        localhost (configurable)
Email:                   servidor@seguranca-redes.uff.br
```

**Subject Alternative Names (SANs)**:
```
DNS.1:  localhost
DNS.2:  [nombre configurado]
IP.1:   127.0.0.1
IP.2:   ::1
```

## 📊 Verificar Certificado del Servidor

```powershell
# Ver información completa
openssl x509 -in certs/server-cert.pem -text -noout

# Ver solo DN
openssl x509 -in certs/server-cert.pem -noout -subject -issuer

# Ver SANs (nombres alternativos)
openssl x509 -in certs/server-cert.pem -noout -ext subjectAltName

# Ver fechas de validez
openssl x509 -in certs/server-cert.pem -noout -dates

# Verificar firma de la CA
openssl verify -CAfile ../ca/certs/ca-cert.pem certs/server-cert.pem

# Ver propósito del certificado
openssl x509 -in certs/server-cert.pem -noout -purpose
```

## 🔄 Regenerar Certificado

### Mantener la misma clave

```powershell
cd scripts
.\generate-server-cert.ps1 -ServerName "localhost"
```

### Generar nueva clave

```powershell
# Eliminar certificado y clave antiguos
Remove-Item server/certs/server-cert.pem
Remove-Item server/private/server-key.pem

# Generar nuevos
cd scripts
.\generate-server-cert.ps1 -ServerName "localhost"
```

## 🌐 Cambiar Nombre del Servidor

Si tu servidor tiene un nombre de dominio diferente:

```powershell
cd scripts
.\generate-server-cert.ps1 -ServerName "chat.example.com"
```

Esto generará un certificado con:
- CN: chat.example.com
- SAN: DNS:chat.example.com, DNS:localhost, IP:127.0.0.1

## 🎓 Conceptos

### ¿Para qué sirve el certificado del servidor?

1. **Autenticación**: Prueba que el servidor es quien dice ser
2. **Cifrado**: Permite establecer canal TLS cifrado
3. **Integridad**: Los clientes verifican que no es un impostor

### Flujo de autenticación del servidor

```
1. Cliente conecta al servidor
2. Servidor envía certificado (server-cert.pem)
3. Cliente verifica:
   - ¿Está firmado por CA confiable? ✓
   - ¿El nombre coincide con el servidor? ✓
   - ¿Está dentro del período de validez? ✓
4. Si todo OK → Conexión TLS establecida
```

### Extended Key Usage: serverAuth

Este certificado está marcado específicamente para:
- ✅ Autenticación de servidor TLS/SSL
- ❌ NO puede ser usado para autenticación de cliente
- ❌ NO puede firmar otros certificados

## 🚀 Uso en el Backend

### Archivo de configuración recomendado

Crea `config/tls.js` en tu backend:

```javascript
const fs = require('fs');
const path = require('path');

module.exports = {
    key: fs.readFileSync(path.join(__dirname, '../certificates/server/private/server-key.pem')),
    cert: fs.readFileSync(path.join(__dirname, '../certificates/server/certs/server-cert.pem')),
    ca: fs.readFileSync(path.join(__dirname, '../certificates/ca/certs/ca-cert.pem')),
    requestCert: true,
    rejectUnauthorized: true
};
```

## 📚 Referencias

- [TLS Server Configuration](https://nodejs.org/api/tls.html#tls_tls_createserver_options_secureconnectionlistener)
- [Server Certificate Best Practices](https://www.ssl.com/guide/ssl-best-practices/)
- [Subject Alternative Names](https://tools.ietf.org/html/rfc5280#section-4.2.1.6)

---

**Universidade Federal Fluminense (UFF)**  
Projeto de Segurança em Redes - Niterói, RJ
