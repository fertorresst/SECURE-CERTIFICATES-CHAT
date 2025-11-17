# 👥 Certificados de Clientes

Esta carpeta contiene los certificados y claves para los **clientes del chat**.

## 📁 Estructura

```
client/
├── certs/                      # Certificados públicos
│   ├── alice-cert.pem         # Certificado del cliente Alice
│   ├── bob-cert.pem           # Certificado del cliente Bob
│   ├── charlie-cert.pem       # Certificado del cliente Charlie
│   └── ...
└── private/                    # Claves privadas
    ├── alice-key.pem          # Clave privada de Alice (PROTEGER)
    ├── bob-key.pem            # Clave privada de Bob (PROTEGER)
    ├── charlie-key.pem        # Clave privada de Charlie (PROTEGER)
    └── ...
```

## 🔐 Archivos

### ✅ `certs/<nombre>-cert.pem` - Certificado del Cliente (Público)

**Propósito**: Identificar y autenticar el cliente ante el servidor.

**Características**:
- Tipo: Certificado X.509
- Algoritmo: RSA 2048 bits
- Hash: SHA-256
- Validez: 1 año
- Firmado por: CA Raíz UFF
- Extensiones:
  - `keyUsage`: digitalSignature, keyEncipherment
  - `extendedKeyUsage`: clientAuth

**Uso en el Frontend**:
```javascript
// Node.js
const options = {
    cert: fs.readFileSync('certificates/client/certs/alice-cert.pem'),
    key: fs.readFileSync('certificates/client/private/alice-key.pem'),
    ca: fs.readFileSync('certificates/ca/certs/ca-cert.pem'),
    // ...
};
```

```python
# Python
context.load_cert_chain(
    certfile='certificates/client/certs/alice-cert.pem',
    keyfile='certificates/client/private/alice-key.pem'
)
```

### 🔒 `private/<nombre>-key.pem` - Clave Privada (SECRETA)

**Propósito**: Clave privada del cliente para autenticación mutua.

**Características**:
- Tipo: Clave privada RSA
- Tamaño: 2048 bits
- Sin cifrado (para facilitar uso en aplicaciones)

**⚠️ SEGURIDAD IMPORTANTE**:
- ❌ NUNCA compartir esta clave
- ❌ NUNCA commitear a Git (está en .gitignore)
- ❌ NUNCA copiar a repositorios públicos
- ❌ NUNCA enviar por canales inseguros
- ✅ Mantener en dispositivo del usuario
- ✅ Distribuir de forma segura (USB, email cifrado, etc.)
- ✅ Hacer backup cifrado

**Uso**:
Solo el cliente específico necesita esta clave para:
- Autenticarse ante el servidor
- Establecer conexión TLS/SSL mutua
- Probar su identidad

## 🔑 Información del Cliente

**Distinguished Name (DN)**:
```
Country (C):             BR
State (ST):              Rio de Janeiro
Locality (L):            Niteroi
Organization (O):        Universidade Federal Fluminense
Organizational Unit:     Cliente Chat Seguro - Projeto Seguranca em Redes
Common Name (CN):        [nombre del cliente]
Email:                   [nombre]@seguranca-redes.uff.br
```

## 📊 Verificar Certificado de Cliente

```powershell
# Ver información completa
openssl x509 -in certs/alice-cert.pem -text -noout

# Ver solo DN
openssl x509 -in certs/alice-cert.pem -noout -subject -issuer

# Ver fechas de validez
openssl x509 -in certs/alice-cert.pem -noout -dates

# Verificar firma de la CA
openssl verify -CAfile ../ca/certs/ca-cert.pem certs/alice-cert.pem

# Ver propósito del certificado
openssl x509 -in certs/alice-cert.pem -noout -purpose
```

## ➕ Generar Nuevo Cliente

```powershell
cd scripts
.\generate-client-cert.ps1 -ClientName "nuevo_usuario"
```

Esto creará:
- `client/certs/nuevo_usuario-cert.pem`
- `client/private/nuevo_usuario-key.pem`

## 🔄 Regenerar Certificado de Cliente

### Mantener la misma clave

```powershell
cd scripts
.\generate-client-cert.ps1 -ClientName "alice"
# Esto sobrescribirá el certificado existente
```

### Generar nueva clave

```powershell
# Eliminar certificado y clave antiguos
Remove-Item client/certs/alice-cert.pem
Remove-Item client/private/alice-key.pem

# Generar nuevos
cd scripts
.\generate-client-cert.ps1 -ClientName "alice"
```

## 🗑️ Eliminar Cliente

```powershell
# Eliminar certificado y clave de un cliente
Remove-Item client/certs/alice-cert.pem
Remove-Item client/private/alice-key.pem
```

⚠️ **Nota**: El servidor seguirá aceptando el certificado hasta que expire o se revoque.

## 🎓 Conceptos

### ¿Para qué sirve el certificado del cliente?

En **autenticación mutua (mTLS)**:

1. **Autenticación**: El cliente prueba su identidad al servidor
2. **Autorización**: Solo clientes con certificados válidos pueden conectar
3. **No-repudio**: El servidor sabe exactamente quién es cada cliente

### Flujo de autenticación mutua

```
1. Cliente conecta al servidor
2. Servidor envía su certificado
3. Cliente verifica certificado del servidor ✓
4. Servidor solicita certificado del cliente
5. Cliente envía su certificado (alice-cert.pem)
6. Servidor verifica:
   - ¿Está firmado por CA confiable? ✓
   - ¿Está dentro del período de validez? ✓
   - ¿El cliente está autorizado? ✓
7. Si todo OK → Conexión TLS mutua establecida
```

### Extended Key Usage: clientAuth

Estos certificados están marcados específicamente para:
- ✅ Autenticación de cliente TLS/SSL
- ❌ NO pueden ser usados para autenticación de servidor
- ❌ NO pueden firmar otros certificados

### Diferencia con certificados de servidor

| Característica | Servidor | Cliente |
|---------------|----------|---------|
| Propósito | serverAuth | clientAuth |
| Validez | 2 años | 1 año |
| Common Name | Hostname/IP | Nombre usuario |
| SANs | Sí (DNS, IPs) | No |
| Cantidad | 1 | Múltiples |

## 📤 Distribuir Certificados a Usuarios

### Opción 1: Empaquetado PKCS#12 (Recomendado para usuarios finales)

```powershell
# Convertir a formato .p12 (incluye certificado + clave)
openssl pkcs12 -export -out alice.p12 `
    -inkey private/alice-key.pem `
    -in certs/alice-cert.pem `
    -certfile ../ca/certs/ca-cert.pem

# Proteger con contraseña
# Enviar alice.p12 al usuario Alice
```

El usuario puede importar `alice.p12` en:
- Navegadores web
- Aplicaciones
- Sistemas operativos

### Opción 2: Archivos PEM separados

```powershell
# Crear paquete para Alice
$AliceDir = "alice_certs"
New-Item -ItemType Directory -Path $AliceDir
Copy-Item certs/alice-cert.pem $AliceDir/
Copy-Item private/alice-key.pem $AliceDir/
Copy-Item ../ca/certs/ca-cert.pem $AliceDir/

# Comprimir
Compress-Archive -Path $AliceDir -DestinationPath alice_certs.zip

# Enviar alice_certs.zip de forma segura
```

### ⚠️ Distribución Segura

**Canales seguros**:
- ✅ USB cifrado
- ✅ Email cifrado (PGP/S/MIME)
- ✅ Mensajería cifrada (Signal, WhatsApp)
- ✅ Portal seguro con autenticación

**Canales inseguros**:
- ❌ Email sin cifrar
- ❌ Chat sin cifrar
- ❌ Repositorios públicos
- ❌ Servicios en la nube sin cifrar

## 🚀 Uso en el Frontend

### Archivo de configuración recomendado

Crea `config/tls.js` en tu frontend:

```javascript
const fs = require('fs');
const path = require('path');

// Obtener nombre del usuario
const username = process.env.CLIENT_NAME || 'alice';

module.exports = {
    key: fs.readFileSync(path.join(__dirname, `../certificates/client/private/${username}-key.pem`)),
    cert: fs.readFileSync(path.join(__dirname, `../certificates/client/certs/${username}-cert.pem`)),
    ca: fs.readFileSync(path.join(__dirname, '../certificates/ca/certs/ca-cert.pem')),
    rejectUnauthorized: true
};
```

### Uso dinámico

```javascript
function loadClientCertificate(username) {
    return {
        key: fs.readFileSync(`certificates/client/private/${username}-key.pem`),
        cert: fs.readFileSync(`certificates/client/certs/${username}-cert.pem`),
        ca: fs.readFileSync('certificates/ca/certs/ca-cert.pem')
    };
}

// Uso
const tlsOptions = loadClientCertificate('alice');
```

## 🧪 Probar Autenticación del Cliente

### Con OpenSSL

```powershell
# Conectar como cliente Alice
openssl s_client `
    -connect localhost:8443 `
    -cert certs/alice-cert.pem `
    -key private/alice-key.pem `
    -CAfile ../ca/certs/ca-cert.pem
```

## 📚 Referencias

- [mTLS Mutual Authentication](https://www.cloudflare.com/learning/access-management/what-is-mutual-tls/)
- [Client Certificates](https://tools.ietf.org/html/rfc5246#section-7.4.6)
- [PKCS#12 Format](https://tools.ietf.org/html/rfc7292)

---

**Universidade Federal Fluminense (UFF)**  
Projeto de Segurança em Redes - Niterói, RJ
