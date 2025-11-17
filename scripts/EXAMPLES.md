# Ejemplos de Uso de Certificados TLS/SSL

Este documento contiene ejemplos de código para usar los certificados generados en diferentes lenguajes de programación.

## 📋 Tabla de Contenidos

1. [Python](#python)
2. [Node.js](#nodejs)
3. [Java](#java)
4. [Verificación con OpenSSL](#verificación-con-openssl)

---

## Python

### Servidor TLS con Socket

```python
import socket
import ssl

# Configurar contexto SSL para el servidor
context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)

# Cargar certificado y clave privada del servidor
context.load_cert_chain(
    certfile='server/certs/server-cert.pem',
    keyfile='server/private/server-key.pem'
)

# Cargar CA para verificar clientes (autenticación mutua)
context.load_verify_locations(cafile='ca/certs/ca-cert.pem')
context.verify_mode = ssl.CERT_REQUIRED  # Requerir certificado del cliente

# Crear socket del servidor
with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as sock:
    sock.bind(('localhost', 8443))
    sock.listen(5)
    
    # Envolver socket con SSL/TLS
    with context.wrap_socket(sock, server_side=True) as ssock:
        print("Servidor TLS escuchando en puerto 8443...")
        
        while True:
            conn, addr = ssock.accept()
            print(f"Conexión segura desde: {addr}")
            
            # Obtener información del certificado del cliente
            client_cert = conn.getpeercert()
            print(f"Cliente: {client_cert['subject']}")
            
            # Recibir y enviar datos
            data = conn.recv(1024)
            conn.sendall(b"Mensaje recibido de forma segura!")
            conn.close()
```

### Cliente TLS con Socket

```python
import socket
import ssl

# Configurar contexto SSL para el cliente
context = ssl.SSLContext(ssl.PROTOCOL_TLS_CLIENT)

# Cargar CA para verificar el servidor
context.load_verify_locations(cafile='ca/certs/ca-cert.pem')

# Cargar certificado y clave del cliente para autenticación mutua
context.load_cert_chain(
    certfile='client/certs/client1-cert.pem',
    keyfile='client/private/client1-key.pem'
)

# Verificar hostname del servidor
context.check_hostname = True

# Crear conexión TLS
with socket.create_connection(('localhost', 8443)) as sock:
    with context.wrap_socket(sock, server_hostname='localhost') as ssock:
        print(f"Conectado con cifrado: {ssock.cipher()}")
        print(f"Versión TLS: {ssock.version()}")
        
        # Verificar certificado del servidor
        server_cert = ssock.getpeercert()
        print(f"Servidor: {server_cert['subject']}")
        
        # Enviar datos
        ssock.sendall(b"Hola desde cliente TLS!")
        
        # Recibir respuesta
        data = ssock.recv(1024)
        print(f"Respuesta: {data.decode()}")
```

### Verificar Certificado en Python

```python
import ssl
from cryptography import x509
from cryptography.hazmat.backends import default_backend

def verificar_certificado(cert_path, ca_path):
    """Verifica un certificado contra una CA"""
    
    # Cargar certificado
    with open(cert_path, 'rb') as f:
        cert = x509.load_pem_x509_certificate(f.read(), default_backend())
    
    # Cargar CA
    with open(ca_path, 'rb') as f:
        ca = x509.load_pem_x509_certificate(f.read(), default_backend())
    
    # Mostrar información
    print(f"Subject: {cert.subject}")
    print(f"Issuer: {cert.issuer}")
    print(f"Válido desde: {cert.not_valid_before}")
    print(f"Válido hasta: {cert.not_valid_after}")
    
    # Verificar firma
    try:
        ca.public_key().verify(
            cert.signature,
            cert.tbs_certificate_bytes,
            padding.PKCS1v15(),
            cert.signature_hash_algorithm
        )
        print("✓ Certificado válido")
        return True
    except Exception as e:
        print(f"✗ Certificado inválido: {e}")
        return False

# Uso
verificar_certificado(
    'server/certs/server-cert.pem',
    'ca/certs/ca-cert.pem'
)
```

---

## Node.js

### Servidor TLS con Node.js

```javascript
const tls = require('tls');
const fs = require('fs');

// Opciones de TLS
const options = {
    // Certificado y clave del servidor
    key: fs.readFileSync('server/private/server-key.pem'),
    cert: fs.readFileSync('server/certs/server-cert.pem'),
    
    // CA para verificar clientes
    ca: fs.readFileSync('ca/certs/ca-cert.pem'),
    
    // Requerir certificado del cliente (autenticación mutua)
    requestCert: true,
    rejectUnauthorized: true
};

// Crear servidor TLS
const server = tls.createServer(options, (socket) => {
    console.log('Cliente conectado de forma segura');
    
    // Información del certificado del cliente
    const cert = socket.getPeerCertificate();
    console.log('Cliente:', cert.subject);
    
    socket.on('data', (data) => {
        console.log('Recibido:', data.toString());
        socket.write('Mensaje recibido de forma segura!\n');
    });
    
    socket.on('end', () => {
        console.log('Cliente desconectado');
    });
});

server.listen(8443, () => {
    console.log('Servidor TLS escuchando en puerto 8443');
});
```

### Cliente TLS con Node.js

```javascript
const tls = require('tls');
const fs = require('fs');

// Opciones de TLS
const options = {
    // Certificado y clave del cliente
    key: fs.readFileSync('client/private/client1-key.pem'),
    cert: fs.readFileSync('client/certs/client1-cert.pem'),
    
    // CA para verificar el servidor
    ca: fs.readFileSync('ca/certs/ca-cert.pem'),
    
    // Hostname del servidor
    host: 'localhost',
    port: 8443,
    
    // Verificar certificado del servidor
    rejectUnauthorized: true
};

// Crear conexión TLS
const socket = tls.connect(options, () => {
    console.log('Conectado al servidor de forma segura');
    console.log('Cifrado:', socket.getCipher());
    
    // Verificar servidor
    const cert = socket.getPeerCertificate();
    console.log('Servidor:', cert.subject);
    
    // Enviar datos
    socket.write('Hola desde cliente TLS!\n');
});

socket.on('data', (data) => {
    console.log('Respuesta:', data.toString());
    socket.end();
});

socket.on('error', (error) => {
    console.error('Error:', error.message);
});
```

---

## Java

### Servidor TLS con Java

```java
import javax.net.ssl.*;
import java.io.*;
import java.security.*;

public class SecureServer {
    public static void main(String[] args) throws Exception {
        // Cargar KeyStore con certificado del servidor
        KeyStore keyStore = KeyStore.getInstance("PKCS12");
        
        // Convertir PEM a PKCS12 primero:
        // openssl pkcs12 -export -in server/certs/server-cert.pem 
        //   -inkey server/private/server-key.pem 
        //   -out server.p12 -name server
        
        FileInputStream keyStoreFile = new FileInputStream("server.p12");
        keyStore.load(keyStoreFile, "password".toCharArray());
        
        // Configurar KeyManagerFactory
        KeyManagerFactory kmf = KeyManagerFactory.getInstance("SunX509");
        kmf.init(keyStore, "password".toCharArray());
        
        // Cargar TrustStore con CA
        KeyStore trustStore = KeyStore.getInstance("PKCS12");
        FileInputStream trustStoreFile = new FileInputStream("ca.p12");
        trustStore.load(trustStoreFile, "password".toCharArray());
        
        // Configurar TrustManagerFactory
        TrustManagerFactory tmf = TrustManagerFactory.getInstance("SunX509");
        tmf.init(trustStore);
        
        // Crear SSLContext
        SSLContext sslContext = SSLContext.getInstance("TLS");
        sslContext.init(kmf.getKeyManagers(), tmf.getTrustManagers(), null);
        
        // Crear servidor TLS
        SSLServerSocketFactory factory = sslContext.getServerSocketFactory();
        SSLServerSocket serverSocket = 
            (SSLServerSocket) factory.createServerSocket(8443);
        
        // Requerir autenticación del cliente
        serverSocket.setNeedClientAuth(true);
        
        System.out.println("Servidor TLS escuchando en puerto 8443...");
        
        while (true) {
            SSLSocket socket = (SSLSocket) serverSocket.accept();
            System.out.println("Cliente conectado");
            
            // Manejar conexión
            handleClient(socket);
        }
    }
    
    private static void handleClient(SSLSocket socket) throws Exception {
        BufferedReader in = new BufferedReader(
            new InputStreamReader(socket.getInputStream()));
        PrintWriter out = new PrintWriter(socket.getOutputStream(), true);
        
        String line = in.readLine();
        System.out.println("Recibido: " + line);
        
        out.println("Mensaje recibido de forma segura!");
        
        socket.close();
    }
}
```

### Cliente TLS con Java

```java
import javax.net.ssl.*;
import java.io.*;
import java.security.*;

public class SecureClient {
    public static void main(String[] args) throws Exception {
        // Cargar KeyStore con certificado del cliente
        KeyStore keyStore = KeyStore.getInstance("PKCS12");
        FileInputStream keyStoreFile = new FileInputStream("client1.p12");
        keyStore.load(keyStoreFile, "password".toCharArray());
        
        // Configurar KeyManagerFactory
        KeyManagerFactory kmf = KeyManagerFactory.getInstance("SunX509");
        kmf.init(keyStore, "password".toCharArray());
        
        // Cargar TrustStore con CA
        KeyStore trustStore = KeyStore.getInstance("PKCS12");
        FileInputStream trustStoreFile = new FileInputStream("ca.p12");
        trustStore.load(trustStoreFile, "password".toCharArray());
        
        // Configurar TrustManagerFactory
        TrustManagerFactory tmf = TrustManagerFactory.getInstance("SunX509");
        tmf.init(trustStore);
        
        // Crear SSLContext
        SSLContext sslContext = SSLContext.getInstance("TLS");
        sslContext.init(kmf.getKeyManagers(), tmf.getTrustManagers(), null);
        
        // Crear socket cliente TLS
        SSLSocketFactory factory = sslContext.getSocketFactory();
        SSLSocket socket = (SSLSocket) factory.createSocket("localhost", 8443);
        
        System.out.println("Conectado al servidor de forma segura");
        
        // Enviar datos
        PrintWriter out = new PrintWriter(socket.getOutputStream(), true);
        out.println("Hola desde cliente TLS!");
        
        // Recibir respuesta
        BufferedReader in = new BufferedReader(
            new InputStreamReader(socket.getInputStream()));
        String response = in.readLine();
        System.out.println("Respuesta: " + response);
        
        socket.close();
    }
}
```

---

## Verificación con OpenSSL

### Iniciar Servidor de Prueba

```bash
# Servidor TLS con autenticación mutua
openssl s_server \
    -accept 8443 \
    -cert server/certs/server-cert.pem \
    -key server/private/server-key.pem \
    -CAfile ca/certs/ca-cert.pem \
    -Verify 1 \
    -tls1_3
```

### Conectar Cliente de Prueba

```bash
# Cliente TLS con certificado
openssl s_client \
    -connect localhost:8443 \
    -cert client/certs/client1-cert.pem \
    -key client/private/client1-key.pem \
    -CAfile ca/certs/ca-cert.pem \
    -showcerts
```

### Verificar Certificado

```bash
# Verificar certificado del servidor
openssl verify \
    -CAfile ca/certs/ca-cert.pem \
    server/certs/server-cert.pem

# Verificar certificado del cliente
openssl verify \
    -CAfile ca/certs/ca-cert.pem \
    client/certs/client1-cert.pem
```

### Ver Información del Certificado

```bash
# Ver detalles del certificado
openssl x509 \
    -in server/certs/server-cert.pem \
    -text \
    -noout

# Ver solo fechas de validez
openssl x509 \
    -in server/certs/server-cert.pem \
    -noout \
    -dates

# Ver solo Subject y Issuer
openssl x509 \
    -in server/certs/server-cert.pem \
    -noout \
    -subject \
    -issuer
```

---

## 🔐 Mejores Prácticas

1. **Siempre verificar certificados**: No desactivar la verificación en producción
2. **Usar autenticación mutua**: Tanto servidor como cliente deben verificarse
3. **Proteger claves privadas**: Nunca compartir ni commitear
4. **Renovar certificados**: Antes de que expiren
5. **Usar TLS 1.2+**: Desactivar versiones antiguas
6. **Cifrados seguros**: Usar suite de cifrado moderna

## 🧪 Pruebas de Seguridad

### Probar Certificado Inválido

```python
# Python: Intentar conectar sin certificado del cliente
context = ssl.SSLContext(ssl.PROTOCOL_TLS_CLIENT)
context.load_verify_locations(cafile='ca/certs/ca-cert.pem')
# NO cargar certificado del cliente
# Debería fallar si el servidor requiere autenticación mutua
```

### Probar Certificado Expirado

```bash
# Generar certificado con fecha de expiración ya pasada
openssl req -new -x509 -days -365 ...
# Debería fallar al verificar
```

### Probar CA No Confiable

```python
# Intentar verificar certificado con CA diferente
# Debería fallar la verificación
```

---

## 📚 Referencias

- [Python SSL Documentation](https://docs.python.org/3/library/ssl.html)
- [Node.js TLS Documentation](https://nodejs.org/api/tls.html)
- [Java JSSE Reference Guide](https://docs.oracle.com/javase/8/docs/technotes/guides/security/jsse/JSSERefGuide.html)
- [OpenSSL s_server/s_client](https://www.openssl.org/docs/man1.1.1/man1/s_server.html)
