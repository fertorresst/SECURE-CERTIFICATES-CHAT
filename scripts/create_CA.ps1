$opensslPath = "C:\Program Files\OpenSSL-Win64\bin\openssl.exe"

if (-not (Test-Path $opensslPath)) {
    exit 1
}

New-Item -ItemType Directory -Force -Path ..\ca\original, ..\server | Out-Null

& $opensslPath genrsa -out ..\ca\original\ca.key 4096

if (-not (Test-Path ..\ca\original\ca.key)) {
    exit 1
}

& $opensslPath req -x509 -new -nodes -key ..\ca\original\ca.key `
    -sha256 -days 3650 -out ..\ca\original\ca.crt `
    -subj "/C=BR/ST=RJ/L=Niteroi/O=UFF/OU=SEGURIDAD EN REDES/CN=localhost"

if (-not (Test-Path ..\ca\original\ca.crt)) {
    exit 1
}
