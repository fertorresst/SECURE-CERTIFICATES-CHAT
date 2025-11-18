# 🔐 Instrucciones para Generar Certificados

## 📋 Orden de Ejecución

### 1️⃣ Generar la Autoridad Certificadora (CA)
```bash
./create_CA.sh
```

**Lo que hace:**
- Crea `ca/ca.key` (clave privada, 4096 bits)
- Crea `ca/ca.crt` (certificado autofirmado, válido 10 años)

**Resultado esperado:**
```
✓ CA creada exitosamente en ../ca/
  - ca.key (clave privada - PROTEGER)
  - ca.crt (certificado público)
```

---

### 2️⃣ Generar Certificado del Servidor
```bash
./create_server_cert.sh
```

**Lo que hace:**
- Crea `server/server.key` (clave privada, 2048 bits)
- Crea `server/server.csr` (solicitud de firma)
- Crea `server/server.crt` (certificado firmado por CA, válido 1 año)

**Resultado esperado:**
```
✓ Certificado del servidor generado en ../server/
  - server.key (clave privada)
  - server.crt (certificado)
  - server.csr (CSR - puede eliminarse)
```

---

### 3️⃣ Generar Certificados de Clientes
```bash
./generate-client-cert.sh fer
./generate-client-cert.sh alice
./generate-client-cert.sh bob
```

**Lo que hace:**
- Crea `client/<nombre>/<nombre>.key` (clave privada, 2048 bits)
- Crea `client/<nombre>/<nombre>.csr` (solicitud de firma)
- Crea `client/<nombre>/<nombre>.crt` (certificado firmado por CA, válido 1 año)

**Resultado esperado:**
```
✓ Certificado del cliente generado en ../client/fer/
  - fer.key (clave privada)
  - fer.crt (certificado)
  - fer.csr (CSR - puede eliminarse)
```

---

### 4️⃣ Verificar Todos los Certificados
```bash
./verify.sh
```

**Lo que hace:**
- Verifica que ca.crt existe
- Verifica que server.crt existe y está firmado por la CA
- Verifica todos los certificados de clientes

**Resultado esperado:**
```
=== Verificación de Certificados ===

[1] Verificando CA...
✓ ca.crt encontrado
subject=C = BR, ST = Rio de Janeiro, L = Niteroi, O = UFF...
issuer=C = BR, ST = Rio de Janeiro, L = Niteroi, O = UFF...

[2] Verificando Servidor...
✓ server.crt encontrado
Verificando firma:
../server/server.crt: OK

[3] Verificando Clientes...
✓ fer.crt encontrado
../client/fer/fer.crt: OK
```

---

## ⚠️ Solución de Problemas

### Problema: "No se encontró la CA"
**Causa:** No ejecutaste `create_CA.sh` primero

**Solución:**
```bash
./create_CA.sh
```

### Problema: "Solo se generó .key pero no .crt"
**Causa:** El comando openssl falló al firmar el certificado

**Diagnóstico:**
```bash
# Verificar que ca.crt existe
ls -la ../ca/

# Si solo existe ca.key, ejecuta de nuevo:
./create_CA.sh
```

### Problema: "openssl: command not found"
**Causa:** OpenSSL no está instalado o no está en el PATH de Git Bash

**Solución:**
1. Verifica la instalación: `openssl version`
2. En Windows, asegúrate de usar **Git Bash** (no CMD o PowerShell)
3. Si no funciona, reinstala Git for Windows (incluye OpenSSL)

---

## 📁 Estructura Final

Después de ejecutar todos los scripts, deberías tener:

```
SECURE-CERTIFICATES-CHAT/
├── ca/
│   ├── ca.key         ✓ Clave privada CA
│   └── ca.crt         ✓ Certificado CA
├── server/
│   ├── server.key     ✓ Clave privada servidor
│   ├── server.crt     ✓ Certificado servidor
│   └── server.csr     (opcional)
└── client/
    ├── fer/
    │   ├── fer.key    ✓ Clave privada cliente
    │   ├── fer.crt    ✓ Certificado cliente
    │   └── fer.csr    (opcional)
    ├── alice/
    │   └── ...
    └── bob/
        └── ...
```

---

## 🔒 Archivos Importantes

### ⚠️ NUNCA compartir:
- `ca/ca.key` - Clave privada de la CA
- `server/server.key` - Clave privada del servidor
- `client/*/**.key` - Claves privadas de clientes

### ✅ OK para compartir:
- `ca/ca.crt` - Certificado público de la CA (necesario para todos)
- `server/server.crt` - Certificado del servidor
- `client/*/*.crt` - Certificados de clientes

---

## 🚀 Próximos Pasos

Una vez generados todos los certificados:

1. **Backend (Servidor):** 
   - Usa `server/server.key` y `server/server.crt`
   - Usa `ca/ca.crt` para verificar clientes

2. **Frontend (Cliente):**
   - Usa `client/<nombre>/<nombre>.key` y `client/<nombre>/<nombre>.crt`
   - Usa `ca/ca.crt` para verificar servidor

3. **Implementa TLS/mTLS** en tu aplicación de chat
