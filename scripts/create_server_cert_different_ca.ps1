$opensslPath = "C:\Program Files\OpenSSL-Win64\bin\openssl.exe"

New-Item -ItemType Directory -Force -Path ..\server\invalid_ca | Out-Null
New-Item -ItemType Directory -Force -Path ..\ca\fake_ca | Out-Null

& $opensslPath genrsa -out ..\ca\fake_ca\ca.key 4096

& $opensslPath req -x509 -new -nodes -key ..\ca\fake_ca\ca.key `
    -sha256 -days 365 -out ..\ca\fake_ca\ca.crt `
    -subj "/C=US/ST=CA/L=FakeCity/O=FakeOrg/OU=FAKE CA/CN=fake-ca"

& $opensslPath genrsa -out ..\server\invalid_ca\server.key 2048

& $opensslPath req -new -key ..\server\invalid_ca\server.key -out ..\server\invalid_ca\server.csr `
    -subj "/C=BR/ST=RJ/L=Niteroi/O=UFF/OU=Chat Server/CN=localhost"

& $opensslPath x509 -req -in ..\server\invalid_ca\server.csr `
    -CA ..\ca\fake_ca\ca.crt -CAkey ..\ca\fake_ca\ca.key `
    -CAcreateserial -out ..\server\invalid_ca\server.crt `
    -days 365 -sha256

if (-not (Test-Path ..\server\invalid_ca\server.crt)) {
    exit 1
}
