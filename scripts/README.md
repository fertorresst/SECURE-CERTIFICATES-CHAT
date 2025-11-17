# Scripts de Generación de Certificados TLS/SSL

Este directorio contiene scripts de PowerShell para generar y gestionar certificados TLS/SSL para el proyecto de chat seguro.

## 📋 Requisitos Previos

### OpenSSL
Debes tener OpenSSL instalado en tu sistema Windows:

1. Descarga OpenSSL desde: https://slproweb.com/products/Win32OpenSSL.html
2. Instala la versión "Win64 OpenSSL v3.x.x" (recomendado)
3. Durante la instalación, asegúrate de añadir OpenSSL al PATH del sistema

**Verificar instalación:**
```powershell
openssl version
```

## 🚀 Uso Rápido

### Opción 1: Generar todo automáticamente
```powershell
cd scripts
.\generate-all.ps1
```
Este script interactivo te guiará por todo el proceso.

### Opción 2: Generar paso a paso

#### 1. Generar la Autoridad Certificadora (CA)
```powershell
cd scripts
.\generate-ca.ps1
```
- Crea la CA raíz que firmará todos los certificados
- Te pedirá una contraseña (¡guárdala!)
- Válido por 10 años

#### 2. Generar certificado del servidor
```powershell
.\generate-server-cert.ps1 -ServerName "localhost"
```
- Crea el certificado para el servidor de chat
- Válido por 2 años
- Puedes cambiar el nombre del servidor

#### 3. Generar certificados de clientes
```powershell
.\generate-client-cert.ps1 -ClientName "client1"
.\generate-client-cert.ps1 -ClientName "client2"
# ... genera tantos como necesites
```
- Crea certificados para cada cliente
- Válido por 1 año

## 📁 Estructura de Archivos Generados

```
SECURE-CERTIFICATES-CHAT/
├── ca/
│   ├── certs/
│   │   └── ca-cert.pem          # Certificado raíz de la CA
│   └── private/
│       └── ca-key.pem           # Clave privada de la CA (PROTEGER)
├── server/
│   ├── certs/
│   │   ├── server-cert.pem      # Certificado del servidor
│   │   └── server-csr.pem       # CSR del servidor
│   └── private/
│       └── server-key.pem       # Clave privada del servidor
└── client/
    ├── certs/
    │   ├── client1-cert.pem     # Certificado del cliente 1
    │   ├── client2-cert.pem     # Certificado del cliente 2
    │   └── ...
    └── private/
        ├── client1-key.pem      # Clave privada del cliente 1
        ├── client2-key.pem      # Clave privada del cliente 2
        └── ...
```

## 🔍 Scripts Disponibles

| Script | Descripción |
|--------|-------------|
| `generate-all.ps1` | Genera todos los certificados de forma interactiva |
| `generate-ca.ps1` | Genera solo la Autoridad Certificadora |
| `generate-server-cert.ps1` | Genera certificado del servidor |
| `generate-client-cert.ps1` | Genera certificado de un cliente |
| `verify-certificates.ps1` | Verifica todos los certificados generados |
| `clean-certificates.ps1` | Elimina todos los certificados (con confirmación) |

### Archivos de Configuración OpenSSL

| Archivo | Uso |
|---------|-----|
| `openssl-ca.cnf` | Configuración para la CA |
| `openssl-server.cnf` | Configuración para certificados de servidor |
| `openssl-client.cnf` | Configuración para certificados de cliente |

## 🔐 Seguridad

### Archivos Críticos (NO compartir):
- `ca/private/ca-key.pem` - Clave privada de la CA
- `server/private/server-key.pem` - Clave privada del servidor
- `client/private/*-key.pem` - Claves privadas de los clientes

### Archivos Públicos (OK compartir):
- `ca/certs/ca-cert.pem` - Certificado raíz (debe ser compartido)
- `server/certs/server-cert.pem` - Certificado del servidor
- `client/certs/*-cert.pem` - Certificados de clientes

## 🧪 Verificación

### Verificar todos los certificados:
```powershell
.\verify-certificates.ps1
```

### Verificar manualmente un certificado:
```powershell
# Ver información del certificado
openssl x509 -in ..\server\certs\server-cert.pem -text -noout

# Verificar cadena de confianza
openssl verify -CAfile ..\ca\certs\ca-cert.pem ..\server\certs\server-cert.pem
```

### Verificar fechas de expiración:
```powershell
openssl x509 -in ..\server\certs\server-cert.pem -noout -dates
```

## 🎓 Para la Demostración del Proyecto

### 1. Creación de la CA (2 puntos)
Ejecuta y muestra:
```powershell
.\generate-ca.ps1
.\verify-certificates.ps1
```
Explica:
- Qué es una Autoridad Certificadora
- Por qué usamos una CA propia
- Diferencia entre CA raíz y certificados firmados

### 2. Generación de Certificados (2 puntos)
Ejecuta y muestra:
```powershell
.\generate-server-cert.ps1
.\generate-client-cert.ps1 -ClientName "alice"
.\generate-client-cert.ps1 -ClientName "bob"
```
Explica:
- Proceso de CSR (Certificate Signing Request)
- Extensiones del certificado (serverAuth, clientAuth)
- Subject Alternative Names (SANs)
- Cadena de confianza

### 3. Demostrar Fallos de Seguridad (parte de la nota)
- Mostrar fallo al usar certificado expirado
- Mostrar fallo al usar certificado no firmado por la CA
- Mostrar fallo al usar certificado de cliente como servidor

## 📚 Conceptos Importantes

### TLS/SSL
- **TLS** (Transport Layer Security): Protocolo de seguridad para comunicaciones
- **SSL** (Secure Sockets Layer): Predecesor de TLS (obsoleto)

### Certificados X.509
- Estándar para certificados de clave pública
- Contiene: clave pública, identidad, firma de la CA
- Formato PEM (base64 encoded)

### Autenticación Mutua (mTLS)
- Servidor autentica al cliente
- Cliente autentica al servidor
- Ambos verifican certificados contra la CA

### Algoritmos Usados
- **RSA**: Algoritmo de clave pública
  - CA: 4096 bits (mayor seguridad)
  - Servidor/Cliente: 2048 bits (balance seguridad/rendimiento)
- **SHA-256**: Función hash para firmas

## 🔧 Solución de Problemas

### Error: "openssl no se reconoce como comando"
- OpenSSL no está instalado o no está en el PATH
- Solución: Instalar OpenSSL y añadir al PATH

### Error al firmar certificados
- Verificar que la CA existe
- Verificar la contraseña de la CA
- Ejecutar `generate-ca.ps1` primero

### Certificado no válido
- Verificar fechas de validez
- Verificar cadena de confianza
- Regenerar si es necesario

## 🧹 Limpieza

Para eliminar todos los certificados y empezar de nuevo:
```powershell
.\clean-certificates.ps1
```

## 💡 Próximos Pasos

1. ✅ Generar certificados (estás aquí)
2. 📝 Implementar servidor de chat con TLS
3. 📱 Implementar cliente de chat con TLS
4. 🔒 Configurar autenticación mutua (mTLS)
5. 🧪 Probar escenarios de fallo
6. 🎤 Preparar demostración

## 📖 Referencias

- [OpenSSL Documentation](https://www.openssl.org/docs/)
- [RFC 5280 - X.509 Certificate](https://tools.ietf.org/html/rfc5280)
- [RFC 8446 - TLS 1.3](https://tools.ietf.org/html/rfc8446)
- [OWASP TLS Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Transport_Layer_Protection_Cheat_Sheet.html)
