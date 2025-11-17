# 🔐 Secure Certificates - Chat Seguro TLS/SSL

> **Projeto de Segurança em Redes**  
> Universidade Federal Fluminense (UFF) - Niterói, RJ  
> Sistema de Gerenciamento de Certificados TLS/SSL

Este repositorio contiene **exclusivamente** el sistema de generación y gestión de certificados para un chat seguro utilizando TLS/SSL con una Autoridad Certificadora (CA) propia.

## 📋 Descripción

Sistema completo de **Infraestrutura de Chave Pública (PKI)** que proporciona:

- ✅ **Autoridad Certificadora (CA) propia** - CA raíz autofirmada para firmar certificados
- ✅ **Certificados de Servidor** - Para autenticar y cifrar comunicaciones del servidor
- ✅ **Certificados de Cliente** - Para autenticación mutua (mTLS)
- ✅ **Scripts automatizados** - Generación, verificación y gestión de certificados
- ✅ **Documentación completa** - Guías, ejemplos y mejores prácticas

## 🏗️ Arquitectura del Proyecto

Este repositorio es parte de un sistema de 3 componentes:

```
┌─────────────────────────────────────────────────────────────┐
│                    ARQUITECTURA COMPLETA                     │
└─────────────────────────────────────────────────────────────┘

    📦 SECURE-CERTIFICATES-CHAT (este repositorio)
    │   ├── 🔑 Autoridad Certificadora (CA)
    │   ├── 📜 Certificados de Servidor
    │   └── 👥 Certificados de Clientes
    │
    ↓ (Git Submodule o referencia)
    │
    ├─→ 📦 CHAT-BACKEND (repositorio separado)
    │   │   ├── 🖥️  Servidor de chat
    │   │   ├── 🔒 Implementación TLS/SSL
    │   │   ├── 🔐 Autenticación mutua (mTLS)
    │   │   └── 💬 Lógica de chat/mensajería
    │   │
    │   └── Usa certificados:
    │       ├── ca/certs/ca-cert.pem
    │       ├── server/certs/server-cert.pem
    │       └── server/private/server-key.pem
    │
    └─→ 📦 CHAT-FRONTEND (repositorio separado)
        │   ├── 👤 Interfaz de usuario
        │   ├── 🔌 Conexión TLS al servidor
        │   └── 🎨 UI/UX del chat
        │
        └── Usa certificados:
            ├── ca/certs/ca-cert.pem
            ├── client/certs/<usuario>-cert.pem
            └── client/private/<usuario>-key.pem
```

### Flujo de Trabajo

```
1️⃣  Generar certificados (este repo)
     ↓
2️⃣  Integrar en backend (Git submodule)
     ↓
3️⃣  Implementar servidor TLS
     ↓
4️⃣  Integrar en frontend (Git submodule)
     ↓
5️⃣  Implementar cliente TLS
     ↓
6️⃣  ✨ Chat seguro funcionando!
```

### Requisitos del Trabajo (10 puntos)
1. ✅ **Creação de uma Autoridade Certificadora** → 2pt
2. ✅ **Geração de Certificados/Chaves Seguros** → 2pt
3. 🔨 **Usabilidade da Aplicação** → 2pt (backend/frontend)
4. 🔨 **Implementação do mecanismo de segurança** → 2pt (backend/frontend)
5. 🔨 **Demonstração e explicação do funcionamento** → 2pt

## 🏗️ Estructura del Proyecto

```
SECURE-CERTIFICATES-CHAT/
├── scripts/                    # Scripts PowerShell para certificados
│   ├── generate-all.ps1       # Script maestro interactivo
│   ├── generate-ca.ps1        # Genera CA raíz
│   ├── generate-server-cert.ps1  # Genera cert del servidor
│   ├── generate-client-cert.ps1  # Genera cert de clientes
│   ├── verify-certificates.ps1   # Verifica certificados
│   ├── clean-certificates.ps1    # Limpia certificados
│   ├── openssl-ca.cnf         # Config OpenSSL para CA
│   ├── openssl-server.cnf     # Config OpenSSL para servidor
│   ├── openssl-client.cnf     # Config OpenSSL para clientes
│   ├── README.md              # Guía detallada
│   └── EXAMPLES.md            # Ejemplos de uso en código
├── ca/                         # Autoridad Certificadora
│   ├── certs/                 # ✓ Certificados públicos (compartir)
│   │   └── ca-cert.pem
│   └── private/               # ✗ Claves privadas (NUNCA compartir)
│       └── ca-key.pem
├── server/                     # Certificados del servidor
│   ├── certs/                 # ✓ Certificados públicos
│   │   ├── server-cert.pem
│   │   └── server-csr.pem
│   └── private/               # ✗ Claves privadas
│       └── server-key.pem
├── client/                     # Certificados de clientes
│   ├── certs/                 # ✓ Certificados públicos
│   │   ├── client1-cert.pem
│   │   └── ...
│   └── private/               # ✗ Claves privadas
│       ├── client1-key.pem
│       └── ...
├── .gitignore                  # Protege claves privadas
├── README.md                   # Este archivo
├── QUICKSTART.md              # Guía de inicio rápido
└── CHECKLIST_DEMONSTRACAO.md  # Checklist para demostración
```

## 🚀 Inicio Rápido

### Requisitos Previos

**OpenSSL** debe estar instalado en tu sistema Windows:

1. Descargar desde: https://slproweb.com/products/Win32OpenSSL.html
2. Instalar **Win64 OpenSSL v3.x.x** (recomendado)
3. Durante instalación, añadir OpenSSL al PATH del sistema
4. Verificar instalación:
   ```powershell
   openssl version
   ```

### Generar Todos los Certificados (Recomendado)

```powershell
# Navegar al directorio de scripts
cd scripts

# Ejecutar script maestro interactivo
.\generate-all.ps1
```

Este script te guiará paso a paso por:
1. ✅ Generación de la Autoridad Certificadora (CA)
2. ✅ Generación del certificado del servidor
3. ✅ Generación de certificados de clientes (cuantos necesites)

### Generar Certificados Individuales

```powershell
cd scripts

# 1. Generar CA (solo una vez)
.\generate-ca.ps1

# 2. Generar certificado del servidor
.\generate-server-cert.ps1 -ServerName "localhost"

# 3. Generar certificados de clientes
.\generate-client-cert.ps1 -ClientName "alice"
.\generate-client-cert.ps1 -ClientName "bob"
.\generate-client-cert.ps1 -ClientName "charlie"
```

### Verificar Certificados

```powershell
cd scripts
.\verify-certificates.ps1
```

### Limpiar Certificados

```powershell
cd scripts
.\clean-certificates.ps1  # Te pedirá confirmación
```

## 📚 Documentación

### Para Scripts de Certificados
Ver: [scripts/README.md](scripts/README.md)

Incluye:
- Guía detallada de uso
- Explicación de conceptos TLS/SSL
- Solución de problemas
- Referencias técnicas

## 🔐 Conceptos de Seguridad Implementados

### 1. Autoridad Certificadora (CA) Propia
- Certificado raíz autofirmado
- Clave RSA de 4096 bits
- Válido por 10 años
- Firma todos los certificados del sistema

### 2. Certificados del Servidor
- Firmados por nuestra CA
- Clave RSA de 2048 bits
- Incluye Subject Alternative Names (SANs)
- Extended Key Usage: serverAuth

### 3. Certificados de Clientes
- Firmados por nuestra CA
- Clave RSA de 2048 bits
- Extended Key Usage: clientAuth
- Permite autenticación mutua (mTLS)

### 4. Cadena de Confianza
```
CA Raíz (autofirmada)
    ├── Certificado Servidor (firmado por CA)
    └── Certificado Cliente (firmado por CA)
```

## 📦 Uso en Otros Repositorios

### Para el Backend (Servidor)

Los certificados necesarios son:

```
ca/certs/ca-cert.pem          # Para verificar clientes
server/certs/server-cert.pem  # Certificado del servidor
server/private/server-key.pem # Clave privada del servidor
```

**Ejemplo de configuración (Node.js):**
```javascript
const tls = require('tls');
const fs = require('fs');

const options = {
    key: fs.readFileSync('../certificates/server/private/server-key.pem'),
    cert: fs.readFileSync('../certificates/server/certs/server-cert.pem'),
    ca: fs.readFileSync('../certificates/ca/certs/ca-cert.pem'),
    requestCert: true,
    rejectUnauthorized: true
};
```

### Para el Frontend (Cliente)

Los certificados necesarios son:

```
ca/certs/ca-cert.pem              # Para verificar servidor
client/certs/<nombre>-cert.pem    # Certificado del cliente
client/private/<nombre>-key.pem   # Clave privada del cliente
```

**Ejemplo de configuración (Python):**
```python
import ssl

context = ssl.SSLContext(ssl.PROTOCOL_TLS_CLIENT)
context.load_verify_locations(cafile='../certificates/ca/certs/ca-cert.pem')
context.load_cert_chain(
    certfile='../certificates/client/certs/alice-cert.pem',
    keyfile='../certificates/client/private/alice-key.pem'
)
```

## 🔗 Integración con Otros Repositorios

### Opción 1: Git Submodule (Recomendado)

```bash
# En tu repositorio de backend o frontend
git submodule add https://github.com/fertorresst/SECURE-CERTIFICATES-CHAT certificates

# Generar certificados
cd certificates/scripts
./generate-all.ps1
```

### Opción 2: Clonar Manualmente

```bash
# Clonar en carpeta paralela
git clone https://github.com/fertorresst/SECURE-CERTIFICATES-CHAT certificates

# Referenciar desde tu código usando rutas relativas
```

### Opción 3: Copiar Certificados

```bash
# Copiar solo los certificados necesarios
# IMPORTANTE: NO copiar claves privadas a repositorios públicos
```

## 🔗 Repositorios Relacionados

Este repositorio de certificados se integra con:

| Repositorio | Descripción | Link |
|------------|-------------|------|
| **SECURE-CERTIFICATES-CHAT** | 🔐 Certificados TLS/SSL (este repo) | _Este repositorio_ |
| **chat-backend** | 🖥️ Servidor de chat con TLS | _[Próximamente]_ |
| **chat-frontend** | 👤 Cliente/interfaz de usuario | _[Próximamente]_ |

### Cómo están conectados

```bash
# Backend y Frontend usan este repo como submódulo
chat-backend/
└── certificates/  ← Git submodule → SECURE-CERTIFICATES-CHAT

chat-frontend/
└── certificates/  ← Git submodule → SECURE-CERTIFICATES-CHAT
```

Ver [INTEGRATION.md](INTEGRATION.md) para guía completa de integración.

## 🧪 Escenarios de Prueba

Para la demostración, probar:

### ✅ Casos Exitosos
1. Cliente con certificado válido se conecta al servidor
2. Servidor valida certificado del cliente
3. Comunicación cifrada funciona correctamente

### ❌ Casos de Fallo (para demostrar seguridad)
1. Cliente sin certificado no puede conectar
2. Cliente con certificado expirado es rechazado
3. Cliente con certificado no firmado por la CA es rechazado
4. Servidor con certificado inválido es rechazado

## 🔒 Seguridad

**IMPORTANTE:** Nunca commitear las claves privadas al repositorio.

Los siguientes directorios están protegidos por `.gitignore`:
- `ca/private/`
- `server/private/`
- `client/private/`

## 📖 Referencias

- [OpenSSL Documentation](https://www.openssl.org/docs/)
- [RFC 5280 - X.509 PKI Certificate](https://tools.ietf.org/html/rfc5280)
- [RFC 8446 - TLS 1.3](https://tools.ietf.org/html/rfc8446)
- [OWASP TLS Security](https://cheatsheetseries.owasp.org/cheatsheets/Transport_Layer_Protection_Cheat_Sheet.html)

## 👨‍💻 Autor

**Projeto de Segurança em Redes**  
Universidade Federal Fluminense (UFF)  
Niterói, Rio de Janeiro, Brasil

## 📄 Licencia

Este es un proyecto académico para fines educativos.

## 🤝 Contribuciones

Este es un proyecto académico individual. Para consultas o sugerencias:
- Abrir un issue en GitHub
- Fork el proyecto para experimentar

## 📞 Soporte

Para problemas relacionados con:
- **Certificados**: Ver [scripts/README.md](scripts/README.md)
- **Integración**: Ver sección "Uso en Otros Repositorios"
- **Ejemplos de código**: Ver [scripts/EXAMPLES.md](scripts/EXAMPLES.md)
- **Demostración**: Ver [CHECKLIST_DEMONSTRACAO.md](CHECKLIST_DEMONSTRACAO.md)
