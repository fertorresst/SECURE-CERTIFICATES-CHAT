# 🏛️ Autoridade Certificadora (CA)

Esta carpeta contiene la **Autoridad Certificadora Raíz** para el proyecto de chat seguro.

## 📁 Estructura

```
ca/
├── certs/              # Certificados públicos
│   └── ca-cert.pem    # Certificado raíz de la CA (compartir)
└── private/            # Claves privadas
    └── ca-key.pem     # Clave privada de la CA (PROTEGER)
```

## 🔐 Archivos

### ✅ `certs/ca-cert.pem` - Certificado Raíz (Público)

**Propósito**: Certificado autofirmado de la CA raíz.

**Características**:
- Tipo: Certificado X.509 autofirmado
- Algoritmo: RSA 4096 bits
- Hash: SHA-256
- Validez: 10 años
- Extensiones: CA:TRUE (puede firmar otros certificados)

**Uso**:
- ✅ Distribuir a servidores y clientes
- ✅ Usar para verificar certificados firmados
- ✅ Incluir en trust stores
- ✅ Compartir en repositorio (es público)

**Dónde se necesita**:
```
Backend (Servidor):  Para verificar certificados de clientes
Frontend (Cliente):  Para verificar certificado del servidor
```

### 🔒 `private/ca-key.pem` - Clave Privada (SECRETA)

**Propósito**: Clave privada de la CA para firmar certificados.

**Características**:
- Tipo: Clave privada RSA
- Tamaño: 4096 bits
- Cifrado: AES-256 (protegida con contraseña)

**⚠️ SEGURIDAD CRÍTICA**:
- ❌ NUNCA compartir esta clave
- ❌ NUNCA commitear a Git (está en .gitignore)
- ❌ NUNCA enviar por email/chat
- ❌ NUNCA copiar a servidores
- ✅ Mantener en máquina segura
- ✅ Hacer backup cifrado
- ✅ Guardar contraseña en lugar seguro

**Uso**:
Solo se usa localmente para firmar nuevos certificados.

## 🔑 Información de la CA

**Distinguished Name (DN)**:
```
Country (C):             BR
State (ST):              Rio de Janeiro
Locality (L):            Niteroi
Organization (O):        Universidade Federal Fluminense
Organizational Unit:     Autoridade Certificadora - Projeto Seguranca em Redes
Common Name (CN):        CA Raiz UFF - Seguranca em Redes
Email:                   ca@seguranca-redes.uff.br
```

## 📊 Verificar el Certificado CA

```powershell
# Ver información completa
openssl x509 -in certs/ca-cert.pem -text -noout

# Ver solo DN
openssl x509 -in certs/ca-cert.pem -noout -subject -issuer

# Ver fechas de validez
openssl x509 -in certs/ca-cert.pem -noout -dates

# Verificar que es autofirmado
openssl verify -CAfile certs/ca-cert.pem certs/ca-cert.pem
```

## 🔄 Regenerar CA

**⚠️ ADVERTENCIA**: Regenerar la CA invalidará TODOS los certificados firmados anteriormente.

```powershell
cd scripts
.\clean-certificates.ps1  # Limpia todo
.\generate-ca.ps1         # Genera nueva CA
```

Después de regenerar la CA, debes:
1. Regenerar certificados de servidor
2. Regenerar certificados de clientes
3. Distribuir nueva CA a todos los sistemas

## 🎓 Conceptos

### ¿Qué es una Autoridad Certificadora?

Una CA es una entidad de confianza que:
- Emite certificados digitales
- Verifica la identidad de solicitantes
- Firma certificados con su clave privada
- Mantiene lista de certificados revocados (CRL)

### ¿Por qué crear nuestra propia CA?

**Para este proyecto académico**:
- ✅ Entender el proceso completo de PKI
- ✅ Control total sobre certificados
- ✅ Sin costos ni limitaciones
- ✅ Ideal para desarrollo y demostración

**En producción**:
- Usar CAs públicas (Let's Encrypt, DigiCert, etc.)
- O usar CA corporativa si existe

### Cadena de Confianza

```
CA Raíz (este certificado)
    │
    ├─→ firma → Certificado del Servidor
    │
    └─→ firma → Certificado del Cliente
```

Cuando un cliente verifica el servidor:
1. Cliente recibe certificado del servidor
2. Cliente verifica firma usando CA raíz
3. Si la firma es válida, confía en el servidor

## 📚 Referencias

- [RFC 5280 - X.509 PKI](https://tools.ietf.org/html/rfc5280)
- [OpenSSL CA Documentation](https://www.openssl.org/docs/man1.1.1/man1/ca.html)
- [PKI Best Practices](https://www.owasp.org/index.php/Certificate_and_Public_Key_Pinning)

---

**Universidade Federal Fluminense (UFF)**  
Projeto de Segurança em Redes - Niterói, RJ
