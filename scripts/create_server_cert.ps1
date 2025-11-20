$opensslPath = "C:\Program Files\OpenSSL-Win64\bin\openssl.exe"

if (-not (Test-Path ..\ca\original\ca.crt) -or -not (Test-Path ..\ca\original\ca.key)) {
    exit 1
}

New-Item -ItemType Directory -Force -Path ..\server\original | Out-Null

& $opensslPath genrsa -out ..\server\original\server.key 2048

& $opensslPath req -new -key ..\server\original\server.key -out ..\server\original\server.csr `
    -subj "/C=BR/ST=RJ/L=Niteroi/O=UFF/OU=SEGURIDAD EN REDES/CN=localhost"

& $opensslPath x509 -req -in ..\server\original\server.csr `
    -CA ..\ca\original\ca.crt -CAkey ..\ca\original\ca.key `
    -CAcreateserial -out ..\server\original\server.crt `
    -days 365 -sha256

if (-not (Test-Path ..\server\original\server.crt)) {
    exit 1
}
