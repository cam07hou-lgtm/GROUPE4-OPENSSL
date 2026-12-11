#!/usr/bin/env bash
set -euo pipefail
export MSYS_NO_PATHCONV=1

# --- Configuration ---
WORKDIR="./mini_ca_lab"
CA_DIR="$WORKDIR/ca"
SRV_DIR="$WORKDIR/server"
CA_PASS="PassMiniCA2026!"
SRV_DOMAIN="localhost"

mkdir -p "$CA_DIR" "$SRV_DIR"

echo "[1/5] Génération de la clé privée chiffrée de la Mini-CA..."
openssl genrsa -aes256 -passout "pass:$CA_PASS" -out "$CA_DIR/ca.key" 4096

echo "[2/5] Création du certificat racine auto-signé de la Mini-CA..."
openssl req -x509 -new -nodes \
  -key "$CA_DIR/ca.key" \
  -passin "pass:$CA_PASS" \
  -sha256 -days 365 \
  -out "$CA_DIR/ca.crt" \
  -subj "/C=BJ/ST=Littoral/L=Cotonou/O=Mini-CA Lab/OU=PKI/CN=Mini-CA Root"

echo "[3/5] Génération de la clé privée et du CSR du serveur..."
openssl genrsa -out "$SRV_DIR/server.key" 2048
openssl req -new \
  -key "$SRV_DIR/server.key" \
  -out "$SRV_DIR/server.csr" \
  -subj "/C=BJ/ST=Littoral/L=Cotonou/O=Mini-CA Lab/OU=Web/CN=$SRV_DOMAIN"

echo "[4/5] Signature du certificat serveur par la Mini-CA (avec SAN)..."
EXT_FILE="$WORKDIR/san.ext"
cat > "$EXT_FILE" <<EOF
subjectAltName=DNS:$SRV_DOMAIN,IP:127.0.0.1
EOF

openssl x509 -req -sha256 \
  -in "$SRV_DIR/server.csr" \
  -CA "$CA_DIR/ca.crt" \
  -CAkey "$CA_DIR/ca.key" \
  -passin "pass:$CA_PASS" \
  -CAcreateserial \
  -extfile "$EXT_FILE" \
  -out "$SRV_DIR/server.crt" \
  -days 180

rm -f "$EXT_FILE"

echo "[5/5] Vérification du certificat serveur avec openssl verify..."
openssl verify -CAfile "$CA_DIR/ca.crt" "$SRV_DIR/server.crt"

echo ""
echo "Terminé. Fichiers générés dans : $WORKDIR"
ls -la "$CA_DIR" "$SRV_DIR"
