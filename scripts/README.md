# secure-certificates

Scripts para crear una CA local y firmar el certificado del servidor.

Uso:
  cd scripts
  bash create_CA.sh
  bash create_server_cert.sh
  bash verify.sh

Copiar:
  cp ../server/*   -> al backend: secure-chat-backend/certs/
  cp ../ca/ca.crt  -> al frontend si quieres mostrar / instalar la CA en navegador
