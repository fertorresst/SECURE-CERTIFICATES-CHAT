$opensslPath = "C:\Program Files\OpenSSL-Win64\bin\openssl.exe"

if (-not (Test-Path ..\ca\fake_ca\ca.crt) -or -not (Test-Path ..\ca\fake_ca\ca.key)) {
    exit 1
}

New-Item -ItemType Directory -Force -Path ..\server\wrong_cn | Out-Null

& $opensslPath genrsa -out ..\server\wrong_cn\server.key 2048

& $opensslPath req -new -key ..\server\wrong_cn\server.key -out ..\server\wrong_cn\server.csr `
    -subj "/C=BR/ST=RJ/L=Niteroi/O=UFF/OU=Chat Server/CN=wrong-hostname.com"

& $opensslPath x509 -req -in ..\server\wrong_cn\server.csr `
    -CA ..\ca\fake_ca\ca.crt -CAkey ..\ca\fake_ca\ca.key `
    -CAcreateserial -out ..\server\wrong_cn\server.crt `
    -days 365 -sha256

if (-not (Test-Path ..\server\wrong_cn\server.crt)) {
    exit 1
}
