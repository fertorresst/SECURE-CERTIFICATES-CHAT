# 🔗 Guía de Integración de Certificados

> Cómo integrar este repositorio de certificados en tus proyectos de backend y frontend

## 📦 Opción 1: Git Submodule (Recomendado)

### Para el Backend

```bash
# En tu repositorio de backend
cd chat-backend

# Añadir este repo como submódulo
git submodule add https://github.com/fertorresst/SECURE-CERTIFICATES-CHAT certificates

# Generar certificados
cd certificates/scripts
./generate-all.ps1

# Volver al backend
cd ../..
```

**Estructura resultante**:
```
chat-backend/
├── src/
├── package.json
└── certificates/          # ← Submódulo
    ├── ca/
    ├── server/
    ├── client/
    └── scripts/
```

**Uso en el código**:
```javascript
// Node.js
const tlsOptions = {
    key: fs.readFileSync('certificates/server/private/server-key.pem'),
    cert: fs.readFileSync('certificates/server/certs/server-cert.pem'),
    ca: fs.readFileSync('certificates/ca/certs/ca-cert.pem'),
    requestCert: true,
    rejectUnauthorized: true
};
```

### Para el Frontend

```bash
# En tu repositorio de frontend
cd chat-frontend

# Añadir este repo como submódulo
git submodule add https://github.com/fertorresst/SECURE-CERTIFICATES-CHAT certificates

# Los certificados ya deberían estar generados
# (si los generaste en el backend usando el mismo repo)
```

**Estructura resultante**:
```
chat-frontend/
├── src/
├── package.json
└── certificates/          # ← Submódulo (mismo que backend)
    ├── ca/
    ├── server/
    ├── client/
    └── scripts/
```

**Uso en el código**:
```javascript
// Node.js
const tlsOptions = {
    key: fs.readFileSync('certificates/client/certs/alice-cert.pem'),
    cert: fs.readFileSync('certificates/client/private/alice-key.pem'),
    ca: fs.readFileSync('certificates/ca/certs/ca-cert.pem'),
    rejectUnauthorized: true
};
```

### Clonar Proyecto con Submódulos

Si alguien clona tu backend/frontend:

```bash
# Opción 1: Clonar con submódulos
git clone --recursive https://github.com/fertorresst/chat-backend.git

# Opción 2: Inicializar submódulos después
git clone https://github.com/fertorresst/chat-backend.git
cd chat-backend
git submodule init
git submodule update
```

### Actualizar Submódulo

```bash
# En backend o frontend
cd certificates
git pull origin main
cd ..
git add certificates
git commit -m "Actualizar certificados"
```

---

## 📁 Opción 2: Repositorio Paralelo

### Estructura de carpetas

```
proyectos/
├── SECURE-CERTIFICATES-CHAT/    # Repo de certificados
│   ├── ca/
│   ├── server/
│   ├── client/
│   └── scripts/
├── chat-backend/                 # Repo de backend
│   └── src/
└── chat-frontend/                # Repo de frontend
    └── src/
```

### Setup

```bash
# Crear estructura
mkdir proyectos
cd proyectos

# Clonar repos
git clone https://github.com/fertorresst/SECURE-CERTIFICATES-CHAT.git
git clone https://github.com/fertorresst/chat-backend.git
git clone https://github.com/fertorresst/chat-frontend.git

# Generar certificados
cd SECURE-CERTIFICATES-CHAT/scripts
./generate-all.ps1
cd ../..
```

### Uso en el código (rutas relativas)

**Backend**:
```javascript
// chat-backend/src/config/tls.js
const path = require('path');

const certPath = path.join(__dirname, '../../SECURE-CERTIFICATES-CHAT');

module.exports = {
    key: fs.readFileSync(path.join(certPath, 'server/private/server-key.pem')),
    cert: fs.readFileSync(path.join(certPath, 'server/certs/server-cert.pem')),
    ca: fs.readFileSync(path.join(certPath, 'ca/certs/ca-cert.pem')),
};
```

**Frontend**:
```javascript
// chat-frontend/src/config/tls.js
const path = require('path');

const certPath = path.join(__dirname, '../../SECURE-CERTIFICATES-CHAT');

module.exports = {
    key: fs.readFileSync(path.join(certPath, 'client/private/alice-key.pem')),
    cert: fs.readFileSync(path.join(certPath, 'client/certs/alice-cert.pem')),
    ca: fs.readFileSync(path.join(certPath, 'ca/certs/ca-cert.pem')),
};
```

---

## 📋 Opción 3: Copiar Certificados

### Solo para desarrollo/testing

```powershell
# En backend
mkdir certs
cp ../SECURE-CERTIFICATES-CHAT/ca/certs/ca-cert.pem certs/
cp ../SECURE-CERTIFICATES-CHAT/server/certs/server-cert.pem certs/
cp ../SECURE-CERTIFICATES-CHAT/server/private/server-key.pem certs/

# En frontend
mkdir certs
cp ../SECURE-CERTIFICATES-CHAT/ca/certs/ca-cert.pem certs/
cp ../SECURE-CERTIFICATES-CHAT/client/certs/alice-cert.pem certs/
cp ../SECURE-CERTIFICATES-CHAT/client/private/alice-key.pem certs/
```

**⚠️ Advertencias**:
- No ideal para producción
- Dificulta actualización de certificados
- Duplicación de archivos
- Asegúrate de añadir `certs/` a `.gitignore`

---

## 🔐 Configuración de Seguridad

### .gitignore en Backend/Frontend

```gitignore
# Certificados (si están copiados localmente)
certs/
certificates/

# NUNCA ignorar si usas submódulos
# Los submódulos se manejan automáticamente por Git
```

### Permisos de Archivos (Linux/Mac)

```bash
# Proteger claves privadas
chmod 600 certificates/server/private/server-key.pem
chmod 600 certificates/client/private/*-key.pem
chmod 600 certificates/ca/private/ca-key.pem

# Certificados públicos pueden ser legibles
chmod 644 certificates/ca/certs/ca-cert.pem
chmod 644 certificates/server/certs/server-cert.pem
chmod 644 certificates/client/certs/*.pem
```

---

## 🎯 Mejores Prácticas

### Durante Desarrollo

1. **Usa submódulos Git**: Mantiene certificados sincronizados
2. **Un solo lugar para certificados**: Evita duplicación
3. **Genera una vez**: Usa los mismos certificados en todos los repos
4. **Documenta rutas**: Deja claro dónde están los certificados

### Durante Producción

1. **Usa CAs públicas**: Let's Encrypt, DigiCert, etc.
2. **Gestión de secretos**: Vault, AWS Secrets Manager, etc.
3. **Rotación automática**: Renueva certificados antes de expirar
4. **Monitoreo**: Alertas de certificados próximos a expirar

---

## 📚 Ejemplos de Integración

### Backend Node.js (Express)

```javascript
// server.js
const https = require('https');
const express = require('express');
const fs = require('fs');
const path = require('path');

const app = express();

// Cargar certificados
const tlsOptions = {
    key: fs.readFileSync('certificates/server/private/server-key.pem'),
    cert: fs.readFileSync('certificates/server/certs/server-cert.pem'),
    ca: fs.readFileSync('certificates/ca/certs/ca-cert.pem'),
    requestCert: true,        // Requerir certificado del cliente
    rejectUnauthorized: true  // Rechazar clientes sin cert válido
};

// Crear servidor HTTPS
const server = https.createServer(tlsOptions, app);

// Middleware para verificar certificado del cliente
app.use((req, res, next) => {
    const cert = req.socket.getPeerCertificate();
    
    if (req.client.authorized) {
        console.log(`Cliente autenticado: ${cert.subject.CN}`);
        req.clientName = cert.subject.CN;
        next();
    } else {
        res.status(401).send('Certificado inválido');
    }
});

// Rutas
app.get('/', (req, res) => {
    res.send(`Hola, ${req.clientName}!`);
});

server.listen(8443, () => {
    console.log('Servidor HTTPS escuchando en puerto 8443');
});
```

### Frontend Node.js (Cliente)

```javascript
// client.js
const https = require('https');
const fs = require('fs');

const options = {
    hostname: 'localhost',
    port: 8443,
    path: '/',
    method: 'GET',
    
    // Certificados del cliente
    key: fs.readFileSync('certificates/client/private/alice-key.pem'),
    cert: fs.readFileSync('certificates/client/certs/alice-cert.pem'),
    
    // CA para verificar servidor
    ca: fs.readFileSync('certificates/ca/certs/ca-cert.pem'),
    
    // Verificar certificado del servidor
    rejectUnauthorized: true
};

const req = https.request(options, (res) => {
    console.log('Conectado al servidor');
    console.log(`Status: ${res.statusCode}`);
    
    res.on('data', (d) => {
        process.stdout.write(d);
    });
});

req.on('error', (e) => {
    console.error(`Error: ${e.message}`);
});

req.end();
```

### Backend Python (Flask)

```python
# server.py
from flask import Flask, request
import ssl

app = Flask(__name__)

@app.route('/')
def index():
    # Obtener certificado del cliente
    cert = request.environ.get('SSL_CLIENT_CERT')
    cn = request.environ.get('SSL_CLIENT_S_DN_CN', 'Desconocido')
    return f'Hola, {cn}!'

if __name__ == '__main__':
    context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    
    # Cargar certificados del servidor
    context.load_cert_chain(
        certfile='certificates/server/certs/server-cert.pem',
        keyfile='certificates/server/private/server-key.pem'
    )
    
    # Cargar CA y requerir certificados de clientes
    context.load_verify_locations(cafile='certificates/ca/certs/ca-cert.pem')
    context.verify_mode = ssl.CERT_REQUIRED
    
    app.run(host='0.0.0.0', port=8443, ssl_context=context)
```

---

## 🧪 Testing

### Test de Conexión

```bash
# Probar servidor desde línea de comandos
openssl s_client \
    -connect localhost:8443 \
    -cert certificates/client/certs/alice-cert.pem \
    -key certificates/client/private/alice-key.pem \
    -CAfile certificates/ca/certs/ca-cert.pem
```

### Variables de Entorno

```bash
# .env para backend
CERT_PATH=./certificates
CA_CERT=${CERT_PATH}/ca/certs/ca-cert.pem
SERVER_CERT=${CERT_PATH}/server/certs/server-cert.pem
SERVER_KEY=${CERT_PATH}/server/private/server-key.pem

# .env para frontend
CERT_PATH=./certificates
CA_CERT=${CERT_PATH}/ca/certs/ca-cert.pem
CLIENT_NAME=alice
CLIENT_CERT=${CERT_PATH}/client/certs/${CLIENT_NAME}-cert.pem
CLIENT_KEY=${CERT_PATH}/client/private/${CLIENT_NAME}-key.pem
```

---

## ❓ FAQ

**P: ¿Debo incluir los certificados en Git?**
R: 
- ✅ SÍ: Certificados públicos (*.pem en `/certs`)
- ✅ SÍ: CA pública (ca-cert.pem)
- ❌ NO: Claves privadas (*.pem en `/private`)
- ✅ El `.gitignore` ya protege las claves privadas

**P: ¿Cómo sincronizo certificados entre backend y frontend?**
R: Usa submódulos Git. Ambos repos apuntan al mismo submódulo.

**P: ¿Qué pasa si regenero certificados?**
R: Commit y push en el repo de certificados, luego actualiza submódulos en backend/frontend.

**P: ¿Puedo usar diferentes CAs para backend y frontend?**
R: No es recomendable. Usa una sola CA para todo el proyecto.

---

**Universidade Federal Fluminense (UFF)**  
Projeto de Segurança em Redes - Niterói, RJ
