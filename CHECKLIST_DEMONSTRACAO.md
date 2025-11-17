# ✅ Checklist para Demonstração do Projeto

Este documento te ayudará a preparar y ejecutar la demostración completa del proyecto de seguridad en redes.

## 📋 Criterios de Evaluación (10 puntos)

### 1. Criação de uma Autoridade Certificadora (2 pontos) ✅

**Lo que debes mostrar:**
- [ ] Proceso de generación de la CA
- [ ] Explicar qué es una Autoridad Certificadora
- [ ] Mostrar el certificado raíz generado
- [ ] Explicar la diferencia entre CA raíz y certificados firmados

**Comandos a ejecutar:**
```powershell
cd scripts
.\generate-ca.ps1
```

**Conceptos a explicar:**
- CA = Entidad de confianza que firma certificados
- Certificado autofirmado vs firmado por CA
- Cadena de confianza
- Clave pública vs privada
- Por qué crear nuestra propia CA

**Verificación:**
```powershell
# Mostrar información de la CA
openssl x509 -in ..\ca\certs\ca-cert.pem -text -noout

# Mostrar que es autofirmada
openssl x509 -in ..\ca\certs\ca-cert.pem -noout -subject -issuer
```

---

### 2. Geração de Certificados/Chaves Seguros (2 pontos) ✅

**Lo que debes mostrar:**
- [ ] Generación de certificado del servidor
- [ ] Generación de certificados de clientes
- [ ] Explicar el proceso CSR (Certificate Signing Request)
- [ ] Mostrar la firma por la CA
- [ ] Verificar cadena de confianza

**Comandos a ejecutar:**
```powershell
# Generar certificado del servidor
.\generate-server-cert.ps1 -ServerName "localhost"

# Generar certificados de clientes
.\generate-client-cert.ps1 -ClientName "alice"
.\generate-client-cert.ps1 -ClientName "bob"

# Verificar todos
.\verify-certificates.ps1
```

**Conceptos a explicar:**
- CSR (Certificate Signing Request)
- Subject Alternative Names (SANs)
- Extended Key Usage (serverAuth vs clientAuth)
- Tamaño de claves (4096 bits CA, 2048 bits server/client)
- Período de validez
- Cadena de confianza: CA → Server/Client

**Verificación:**
```powershell
# Ver detalles del certificado del servidor
openssl x509 -in ..\server\certs\server-cert.pem -text -noout

# Verificar firma
openssl verify -CAfile ..\ca\certs\ca-cert.pem ..\server\certs\server-cert.pem

# Ver diferencias entre certificados
openssl x509 -in ..\server\certs\server-cert.pem -noout -purpose
openssl x509 -in ..\client\certs\alice-cert.pem -noout -purpose
```

---

### 3. Usabilidade da Aplicação (2 pontos) 🔨

**Lo que debes mostrar:**
- [ ] Interfaz intuitiva del chat
- [ ] Facilidad para conectar clientes
- [ ] Mensajes claros de estado
- [ ] Manejo de errores amigable
- [ ] Documentación clara

**Elementos a implementar:**
- Chat funcional (enviar/recibir mensajes)
- Indicador de conexión segura
- Lista de usuarios conectados
- Notificaciones de conexión/desconexión
- Comandos simples

**Ejemplo de interfaz esperada:**
```
=================================
    CHAT SEGURO TLS/SSL
=================================
Estado: Conectado ✓ (TLS 1.3)
Cifrado: TLS_AES_256_GCM_SHA384

Usuarios conectados:
  - Alice (certificado válido)
  - Bob (certificado válido)

[Alice] Hola a todos!
[Bob] Hola Alice!
[Tú] Hola equipo!

> _
```

---

### 4. Implementação do Mecanismo de Segurança (2 pontos) 🔨

**Lo que debes mostrar:**
- [ ] TLS/SSL funcionando correctamente
- [ ] Autenticación mutua (mTLS)
- [ ] Cifrado de mensajes
- [ ] Verificación de certificados
- [ ] Código bien estructurado

**Funcionalidades a implementar:**

#### Servidor:
```python
✓ Cargar certificado y clave del servidor
✓ Cargar CA para verificar clientes
✓ Requerir certificado del cliente (CERT_REQUIRED)
✓ Verificar certificado del cliente contra CA
✓ Establecer conexión TLS/SSL
✓ Recibir y enviar mensajes cifrados
```

#### Cliente:
```python
✓ Cargar certificado y clave del cliente
✓ Cargar CA para verificar servidor
✓ Verificar certificado del servidor
✓ Establecer conexión TLS/SSL
✓ Enviar y recibir mensajes cifrados
```

**Conceptos a explicar:**
- Handshake TLS
- Autenticación mutua (mTLS)
- Cifrado simétrico vs asimétrico
- Perfect Forward Secrecy
- Cipher suites

---

### 5. Demonstração e Explicação do Funcionamento (2 pontos) 🔨

**Lo que debes mostrar:**
- [ ] Troca de mensagens seguras
- [ ] Processo de geração de certificados
- [ ] Falha ao usar certificado inválido

---

## 🧪 Escenarios de Prueba Requeridos

### ✅ Escenario 1: Conexión Exitosa

**Setup:**
```powershell
# Terminal 1: Iniciar servidor
python server.py

# Terminal 2: Conectar cliente Alice
python client.py --name alice --cert client/certs/alice-cert.pem

# Terminal 3: Conectar cliente Bob
python client.py --name bob --cert client/certs/bob-cert.pem
```

**Demostración:**
1. Mostrar que ambos clientes se conectan exitosamente
2. Enviar mensajes entre clientes
3. Mostrar que los mensajes están cifrados (captura con Wireshark)
4. Mostrar información de la conexión TLS (versión, cipher)

**Conceptos a explicar:**
- Handshake TLS completado exitosamente
- Certificados verificados correctamente
- Cifrado activo
- Autenticación mutua funcionando

---

### ❌ Escenario 2: Cliente Sin Certificado

**Setup:**
```powershell
# Intentar conectar sin certificado
python client_sin_cert.py
```

**Resultado esperado:**
- Conexión rechazada
- Error: "certificate required"

**Demostración:**
1. Mostrar que el servidor rechaza la conexión
2. Mostrar mensaje de error claro
3. Explicar por qué es importante

**Conceptos a explicar:**
- Autenticación mutua (mTLS)
- Por qué requerimos certificados del cliente
- Seguridad: solo clientes autorizados

---

### ❌ Escenario 3: Certificado Expirado

**Setup:**
```powershell
# Generar certificado expirado (modificar script)
.\generate-client-cert.ps1 -ClientName "expired" -Days -10

# Intentar conectar con certificado expirado
python client.py --name expired --cert client/certs/expired-cert.pem
```

**Resultado esperado:**
- Conexión rechazada
- Error: "certificate has expired"

**Demostración:**
1. Verificar fecha de expiración del certificado
2. Intentar conectar
3. Mostrar rechazo del servidor

**Conceptos a explicar:**
- Período de validez de certificados
- Importancia de renovar certificados
- Verificación de fechas en TLS

---

### ❌ Escenario 4: Certificado No Firmado por CA

**Setup:**
```powershell
# Generar certificado autofirmado (no firmado por nuestra CA)
openssl req -new -x509 -days 365 -key malicious-key.pem -out malicious-cert.pem

# Intentar conectar
python client.py --name malicious --cert malicious-cert.pem
```

**Resultado esperado:**
- Conexión rechazada
- Error: "certificate verify failed"

**Demostración:**
1. Mostrar que el certificado no está firmado por nuestra CA
2. Intentar conectar
3. Mostrar rechazo del servidor

**Conceptos a explicar:**
- Cadena de confianza
- Importancia de la CA
- Prevención de ataques man-in-the-middle

---

### ❌ Escenario 5: Servidor con Certificado Inválido

**Setup:**
```powershell
# Iniciar servidor con certificado diferente
python server.py --cert otro-cert.pem

# Intentar conectar cliente
python client.py --name alice
```

**Resultado esperado:**
- Cliente rechaza conexión
- Error: "certificate verify failed"

**Demostración:**
1. Cliente verifica certificado del servidor
2. Detecta que no está firmado por CA confiable
3. Rechaza conexión

**Conceptos a explicar:**
- Verificación bidireccional
- Cliente también verifica servidor
- Prevención de servidores falsos

---

### 📊 Escenario 6: Captura de Tráfico con Wireshark

**Setup:**
```powershell
# Iniciar Wireshark
# Filtro: tcp.port == 8443
```

**Demostración:**
1. Capturar handshake TLS
2. Mostrar mensajes cifrados
3. Comparar con conexión sin TLS (opcional)

**Conceptos a explicar:**
- TLS Handshake (Client Hello, Server Hello, etc.)
- Application Data cifrado
- Imposibilidad de leer mensajes
- Diferencia con texto plano

---

## 📝 Guión de Presentación Sugerido

### Introducción (2 min)
```
"Bom dia! Hoje vou apresentar minha aplicação de chat seguro utilizando TLS/SSL 
com certificados gerados por uma Autoridade Certificadora própria.

O objetivo é demonstrar:
1. Como criar uma CA
2. Como gerar certificados seguros
3. Como implementar TLS/SSL em uma aplicação real
4. Como garantir segurança rejeitando certificados inválidos"
```

### Parte 1: Autoridade Certificadora (5 min)
```
"Primeiro, vou explicar o que é uma Autoridade Certificadora e por que 
precisamos dela...

[Ejecutar generate-ca.ps1]
[Mostrar certificado gerado]
[Explicar conceitos]"
```

### Parte 2: Geração de Certificados (5 min)
```
"Agora vou gerar os certificados para o servidor e clientes...

[Ejecutar generate-server-cert.ps1]
[Ejecutar generate-client-cert.ps1]
[Verificar certificados]
[Explicar diferencias]"
```

### Parte 3: Aplicação em Funcionamento (5 min)
```
"Vou demonstrar a aplicação funcionando...

[Iniciar servidor]
[Conectar clientes]
[Enviar mensagens]
[Mostrar cifrado]"
```

### Parte 4: Testes de Segurança (8 min)
```
"Agora vou demonstrar que a segurança realmente funciona, 
tentando cenários de falha...

[Ejecutar cada escenario de falla]
[Explicar por qué falla cada uno]"
```

### Conclusión (2 min)
```
"Em resumo, implementei com sucesso:
✓ Uma CA própria
✓ Certificados seguros
✓ Aplicação de chat funcional
✓ Mecanismo TLS/SSL robusto
✓ Validação de certificados

Obrigado! Perguntas?"
```

---

## 🎯 Tips para la Presentación

### Preparación:
- [ ] Probar todos los scripts antes
- [ ] Tener certificados ya generados (backup)
- [ ] Preparar dos terminales (servidor + cliente)
- [ ] Tener Wireshark listo
- [ ] Preparar slides con conceptos clave

### Durante la presentación:
- [ ] Hablar claro y pausado
- [ ] Explicar conceptos antes de ejecutar comandos
- [ ] Mostrar resultados en pantalla
- [ ] Anticipar preguntas comunes
- [ ] Tener documentación a mano

### Conceptos que debes dominar:
- [ ] Qué es una CA
- [ ] Qué es un certificado X.509
- [ ] Cómo funciona TLS/SSL
- [ ] Qué es autenticación mutua (mTLS)
- [ ] Diferencia entre cifrado simétrico y asimétrico
- [ ] Qué es un handshake TLS
- [ ] Por qué son importantes los certificados

---

## 📚 Posibles Preguntas del Profesor

**P: ¿Por qué creaste tu propia CA en lugar de usar una pública?**
R: "Para este projeto acadêmico, criar uma CA própria permite demonstrar 
todo o processo de geração e assinatura de certificados. En producción, 
usaríamos CAs públicas como Let's Encrypt."

**P: ¿Qué versión de TLS estás usando?**
R: "Mi aplicación soporta TLS 1.2 y 1.3, preferentemente 1.3 por ser 
la versión más reciente y segura. [Mostrar en código]"

**P: ¿Cómo garantizas que los mensajes no puedan ser leídos?**
R: "TLS establece un canal cifrado usando cifrado simétrico para los datos 
y asimétrico para intercambiar claves. [Mostrar en Wireshark]"

**P: ¿Qué pasa si alguien roba el certificado del cliente?**
R: "El certificado público no es suficiente. El atacante también necesitaría 
la clave privada, que nunca se transmite y debe ser protegida."

**P: ¿Cómo renovarías certificados expirados?**
R: "Ejecutaría nuevamente el script generate-client-cert.ps1 con el mismo 
nombre, generando un nuevo par de claves y certificado válido."

---

## ✅ Checklist Final Antes de Presentar

### Archivos:
- [ ] Todos los scripts en `scripts/`
- [ ] CA generada en `ca/certs/ca-cert.pem`
- [ ] Certificado del servidor en `server/certs/`
- [ ] Certificados de clientes en `client/certs/`
- [ ] Aplicación de servidor implementada
- [ ] Aplicación de cliente implementada
- [ ] README.md completo
- [ ] .gitignore protegiendo claves privadas

### Funcionamiento:
- [ ] Scripts generan certificados correctamente
- [ ] Servidor inicia sin errores
- [ ] Clientes pueden conectarse
- [ ] Mensajes se envían/reciben
- [ ] Certificados inválidos son rechazados
- [ ] Wireshark muestra tráfico cifrado

### Documentación:
- [ ] Código comentado
- [ ] README con instrucciones
- [ ] Ejemplos de uso
- [ ] Explicación de conceptos

### Demostración:
- [ ] Todos los escenarios probados
- [ ] Backups de certificados
- [ ] Presentación preparada
- [ ] Conceptos dominados

---

## 🎓 ¡Buena suerte con tu presentación!

Recuerda: La clave es demostrar que entiendes los conceptos, no solo que la aplicación funciona.

**Puntos clave a enfatizar:**
1. Seguridad por diseño
2. Autenticación mutua
3. Cifrado end-to-end
4. Validación de confianza
5. Manejo de errores robusto

¡Você consegue! 💪🔒
