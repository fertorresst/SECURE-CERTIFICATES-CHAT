# 📊 Resumen del Proyecto - Sistema de Certificados TLS/SSL

> **Universidade Federal Fluminense (UFF)**  
> Niterói, Rio de Janeiro, Brasil  
> Projeto de Segurança em Redes

---

## 🎯 Objetivo

Crear una **infraestructura completa de PKI (Public Key Infrastructure)** con Autoridad Certificadora propia para soportar un sistema de chat seguro con autenticación mutua TLS/SSL.

---

## ✅ Estado del Proyecto

### Completado (Este Repositorio)

- ✅ **Autoridade Certificadora (CA)** - 2 puntos
  - Scripts automatizados de generación
  - Certificado raíz autofirmado RSA 4096 bits
  - Configuración OpenSSL personalizada
  - Válido por 10 años

- ✅ **Geração de Certificados Seguros** - 2 puntos
  - Certificados de servidor (serverAuth)
  - Certificados de cliente (clientAuth)
  - Subject Alternative Names (SANs)
  - Verificación de cadena de confianza
  - Scripts de verificación y limpieza

- ✅ **Documentação Completa**
  - READMEs detallados para cada componente
  - Guía de integración
  - Ejemplos de código
  - Checklist para demostración

### Pendiente (Otros Repositorios)

- 🔨 **Usabilidade da Aplicação** - 2 puntos
  - Backend: Servidor de chat (Node.js/Python)
  - Frontend: Interfaz de usuario

- 🔨 **Implementação TLS/SSL** - 2 puntos
  - Servidor con autenticación mutua
  - Cliente con verificación de servidor

- 🔨 **Demonstração** - 2 puntos
  - Casos exitosos
  - Casos de fallo
  - Explicación de conceptos

---

## 📁 Estructura del Repositorio

```
SECURE-CERTIFICATES-CHAT/
│
├── 📜 Documentación Principal
│   ├── README.md                    # Documentación general
│   ├── QUICKSTART.md               # Guía rápida
│   ├── INTEGRATION.md              # Guía de integración
│   ├── CHECKLIST_DEMONSTRACAO.md   # Checklist para presentación
│   └── .gitignore                  # Protección de claves privadas
│
├── 🔐 CA - Autoridad Certificadora
│   ├── README.md                   # Documentación de CA
│   ├── certs/                      # Certificados públicos
│   │   └── ca-cert.pem
│   └── private/                    # Claves privadas (protegido)
│       └── ca-key.pem
│
├── 🖥️ Server - Certificados del Servidor
│   ├── README.md                   # Documentación del servidor
│   ├── certs/                      # Certificados públicos
│   │   ├── server-cert.pem
│   │   └── server-csr.pem
│   └── private/                    # Claves privadas (protegido)
│       └── server-key.pem
│
├── 👥 Client - Certificados de Clientes
│   ├── README.md                   # Documentación de clientes
│   ├── certs/                      # Certificados públicos
│   │   ├── alice-cert.pem
│   │   ├── bob-cert.pem
│   │   └── ...
│   └── private/                    # Claves privadas (protegido)
│       ├── alice-key.pem
│       ├── bob-key.pem
│       └── ...
│
└── 🛠️ Scripts - Automatización
    ├── README.md                   # Documentación detallada
    ├── EXAMPLES.md                 # Ejemplos de código
    ├── generate-all.ps1            # Script maestro
    ├── generate-ca.ps1             # Generar CA
    ├── generate-server-cert.ps1    # Generar cert servidor
    ├── generate-client-cert.ps1    # Generar cert cliente
    ├── verify-certificates.ps1     # Verificar certificados
    ├── clean-certificates.ps1      # Limpiar certificados
    ├── openssl-ca.cnf              # Config OpenSSL CA
    ├── openssl-server.cnf          # Config OpenSSL servidor
    └── openssl-client.cnf          # Config OpenSSL cliente
```

---

## 🔑 Archivos Generados

### Públicos (Safe to Share)

| Archivo | Tipo | Uso |
|---------|------|-----|
| `ca/certs/ca-cert.pem` | Certificado CA | Distribuir a todos |
| `server/certs/server-cert.pem` | Cert Servidor | Backend |
| `client/certs/*-cert.pem` | Cert Clientes | Frontend |
| `server/certs/server-csr.pem` | CSR | Temporal |
| `client/certs/*-csr.pem` | CSR | Temporal |

### Privados (NEVER Share)

| Archivo | Tipo | Protección |
|---------|------|------------|
| `ca/private/ca-key.pem` | Clave CA | 🔒 Crítico |
| `server/private/server-key.pem` | Clave Servidor | 🔒 Importante |
| `client/private/*-key.pem` | Clave Clientes | 🔒 Importante |

**Protección en `.gitignore`:**
```gitignore
ca/private/
server/private/
client/private/
```

---

## 🎓 Conceptos Implementados

### 1. Public Key Infrastructure (PKI)

```
┌─────────────────────────────────────────┐
│  Autoridad Certificadora (CA Raíz)      │
│  - Autofirmada                          │
│  - RSA 4096 bits                        │
│  - Válido 10 años                       │
└────────────┬────────────────────────────┘
             │
             ├─→ Firma → Certificado Servidor
             │            - RSA 2048 bits
             │            - serverAuth
             │            - SANs (DNS, IP)
             │            - Válido 2 años
             │
             └─→ Firma → Certificados Clientes
                          - RSA 2048 bits
                          - clientAuth
                          - Válido 1 año
```

### 2. Autenticación Mutua (mTLS)

```
Cliente ←─────────── TLS/SSL ──────────→ Servidor
   │                                         │
   ├─ Presenta: client-cert.pem              │
   │  Verifica: server-cert.pem              │
   │  Confía en: ca-cert.pem                 │
   │                                         │
   │                                         ├─ Presenta: server-cert.pem
   │                                         │  Verifica: client-cert.pem
   │                                         │  Confía en: ca-cert.pem
   │                                         │
   └─────────── Canal Cifrado ───────────────┘
             ✅ Ambos autenticados
             🔒 Comunicación cifrada
```

### 3. Cadena de Confianza

1. **CA genera** certificado raíz autofirmado
2. **CA firma** certificado del servidor
3. **CA firma** certificados de clientes
4. **Servidor verifica** clientes usando CA
5. **Clientes verifican** servidor usando CA

---

## 🚀 Inicio Rápido

### 1. Generar Certificados

```powershell
cd scripts
.\generate-all.ps1
```

### 2. Verificar Generación

```powershell
.\verify-certificates.ps1
```

### 3. Integrar en Backend

```bash
cd ../chat-backend
git submodule add https://github.com/fertorresst/SECURE-CERTIFICATES-CHAT certificates
```

### 4. Integrar en Frontend

```bash
cd ../chat-frontend
git submodule add https://github.com/fertorresst/SECURE-CERTIFICATES-CHAT certificates
```

---

## 📚 Documentación

| Documento | Propósito |
|-----------|-----------|
| [README.md](README.md) | Documentación general del proyecto |
| [QUICKSTART.md](QUICKSTART.md) | Guía rápida de inicio |
| [INTEGRATION.md](INTEGRATION.md) | Cómo integrar con backend/frontend |
| [CHECKLIST_DEMONSTRACAO.md](CHECKLIST_DEMONSTRACAO.md) | Preparación para demostración |
| [scripts/README.md](scripts/README.md) | Guía detallada de scripts |
| [scripts/EXAMPLES.md](scripts/EXAMPLES.md) | Ejemplos de código TLS/SSL |
| [ca/README.md](ca/README.md) | Documentación de CA |
| [server/README.md](server/README.md) | Documentación de servidor |
| [client/README.md](client/README.md) | Documentación de clientes |

---

## 🔐 Seguridad

### Implementado

- ✅ Claves privadas protegidas en `.gitignore`
- ✅ CA con RSA 4096 bits
- ✅ Certificados con RSA 2048 bits
- ✅ Hash SHA-256
- ✅ Extended Key Usage correcto
- ✅ Subject Alternative Names
- ✅ Períodos de validez apropiados

### Mejores Prácticas

- ✅ Un repositorio dedicado para certificados
- ✅ Separación clara entre público/privado
- ✅ Scripts automatizados (reduce errores)
- ✅ Verificación de certificados
- ✅ Documentación completa

---

## 🎯 Próximos Pasos

### En Este Repositorio
- [x] Crear CA
- [x] Generar certificados
- [x] Documentar todo
- [x] Scripts de automatización
- [ ] (Opcional) GitHub Actions para CI/CD

### En Otros Repositorios
- [ ] Implementar backend con TLS
- [ ] Implementar frontend
- [ ] Pruebas de seguridad
- [ ] Captura con Wireshark
- [ ] Preparar demostración

---

## 📊 Métricas del Proyecto

| Métrica | Valor |
|---------|-------|
| **Scripts PowerShell** | 6 |
| **Archivos de configuración** | 3 |
| **Documentos Markdown** | 9 |
| **Total de archivos** | 18+ |
| **Líneas de código** | ~2000+ |
| **Nivel de documentación** | ⭐⭐⭐⭐⭐ |

---

## 🎓 Para la Presentación

### Demostrar (2+2 puntos cubiertos)

1. **Creação de CA** ✅
   - Ejecutar `generate-ca.ps1`
   - Mostrar certificado generado
   - Explicar autofirmado vs firmado

2. **Geração de Certificados** ✅
   - Ejecutar `generate-server-cert.ps1`
   - Ejecutar `generate-client-cert.ps1`
   - Mostrar cadena de confianza
   - Verificar con OpenSSL

3. **Integración** (preparado para backend/frontend)
   - Mostrar estructura de submódulos
   - Ejemplos de código
   - Configuración TLS

### Conceptos a Explicar

- ✅ ¿Qué es PKI?
- ✅ ¿Qué es una CA?
- ✅ ¿Cómo funcionan los certificados?
- ✅ ¿Qué es autenticación mutua?
- ✅ ¿Cómo funciona TLS/SSL?
- ✅ Cadena de confianza
- ✅ Clave pública vs privada

---

## 🏆 Logros

- ✅ **PKI completa** implementada
- ✅ **Scripts automatizados** y probados
- ✅ **Documentación exhaustiva**
- ✅ **Integración** preparada
- ✅ **Buenas prácticas** de seguridad
- ✅ **Arquitectura modular** (3 repos)

---

## 👨‍💻 Información del Proyecto

**Institución**: Universidade Federal Fluminense (UFF)  
**Localización**: Niterói, Rio de Janeiro, Brasil  
**Materia**: Segurança em Redes  
**Tipo**: Trabalho Individual  
**Tecnologías**: OpenSSL, PowerShell, TLS/SSL, PKI  

---

## 📞 Referencias

- [OpenSSL Documentation](https://www.openssl.org/docs/)
- [RFC 5280 - X.509 PKI](https://tools.ietf.org/html/rfc5280)
- [RFC 8446 - TLS 1.3](https://tools.ietf.org/html/rfc8446)
- [OWASP TLS Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Transport_Layer_Protection_Cheat_Sheet.html)

---

**🔒 Projeto completo e pronto para integração! 🎓**
