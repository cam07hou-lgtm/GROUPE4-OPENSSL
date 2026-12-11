# Fiche des commandes exécutées — Question 5 (Mini-CA)

Ce document récapitule l'ensemble des commandes tapées dans le terminal **Git Bash** (sous Windows) pour mettre en place la Mini-CA, signer le certificat serveur et vérifier sa validité.

---

## 1. Préparation de l'environnement et création du script

1. **Vérification de l'installation d'OpenSSL :**
   ```bash
   openssl version
   ```

2. **Création et édition du fichier script `mini_ca.sh` :**
   ```bash
   nano mini_ca.sh
   ```
   *(Puis sauvegarde avec `Ctrl + O`, `Entrée`, et sortie avec `Ctrl + X`.)*

3. **Nettoyage en cas de relance et exécution du script complet :**
   ```bash
   rm -rf mini_ca_lab && bash mini_ca.sh
   ```

---

## 2. Détail des commandes OpenSSL exécutées dans le script

Voici les commandes exactes lancées automatiquement par `mini_ca.sh` étape par étape :

### Étape 1 : Génération de la clé privée chiffrée de la Mini-CA
```bash
openssl genrsa -aes256 -passout "pass:PassMiniCA2026!" -out ./mini_ca_lab/ca/ca.key 4096
```
* **Rôle :** Crée une clé privée RSA de 4096 bits pour l'autorité de certification, chiffrée avec AES-256.

### Étape 2 : Création du certificat racine auto-signé de la Mini-CA
```bash
openssl req -x509 -new -nodes \
  -key ./mini_ca_lab/ca/ca.key \
  -passin "pass:PassMiniCA2026!" \
  -sha256 -days 365 \
  -out ./mini_ca_lab/ca/ca.crt \
  -subj "/C=BJ/ST=Littoral/L=Cotonou/O=Mini-CA Lab/OU=PKI/CN=Mini-CA Root"
```
* **Rôle :** Génère le certificat racine (`ca.crt`) valable 365 jours, auto-signé par la Mini-CA.

### Étape 3 : Génération de la clé privée et du CSR du serveur
```bash
openssl genrsa -out ./mini_ca_lab/server/server.key 2048

openssl req -new \
  -key ./mini_ca_lab/server/server.key \
  -out ./mini_ca_lab/server/server.csr \
  -subj "/C=BJ/ST=Littoral/L=Cotonou/O=Mini-CA Lab/OU=Web/CN=localhost"
```
* **Rôle :** Crée la clé privée du serveur (`server.key`) et sa demande de signature (`server.csr`) pour `localhost`.

### Étape 4 : Signature du certificat serveur par la Mini-CA (avec SAN)
```bash
echo "subjectAltName=DNS:localhost,IP:127.0.0.1" > ./mini_ca_lab/san.ext

openssl x509 -req -sha256 \
  -in ./mini_ca_lab/server/server.csr \
  -CA ./mini_ca_lab/ca/ca.crt \
  -CAkey ./mini_ca_lab/ca/ca.key \
  -passin "pass:PassMiniCA2026!" \
  -CAcreateserial \
  -extfile ./mini_ca_lab/san.ext \
  -out ./mini_ca_lab/server/server.crt \
  -days 180
```
* **Rôle :** Signe le certificat du serveur (`server.crt`) pour 180 jours en ajoutant l'extension SAN (`localhost` et `127.0.0.1`) et en générant le fichier de numéros de série `ca.srl`.

### Étape 5 : Vérification du certificat serveur
```bash
openssl verify -CAfile ./mini_ca_lab/ca/ca.crt ./mini_ca_lab/server/server.crt
```
* **Rôle :** Vérifie que `server.crt` a bien été signé par `ca.crt`.
* **Résultat affiché :** `./mini_ca_lab/server/server.crt: OK`

---

## 3. Vérification de l'arborescence générée

```bash
ls -la ./mini_ca_lab/ca ./mini_ca_lab/server
```
* **Dans `ca/` :** `ca.key`, `ca.crt`, `ca.srl`
* **Dans `server/` :** `server.key`, `server.csr`, `server.crt` 


# COMMANDES DU SOUS-THÈME 3

```powershell
# 1. Générer une clé privée chiffrée
openssl genrsa -aes256 -out cle_privee.pem 2048
Get-Content cle_privee.pem -TotalCount 1

# 2. Générer une clé privée non chiffrée (comparaison)
openssl genrsa -out cle_privee_sans_pass.pem 2048
Get-Content cle_privee_sans_pass.pem -TotalCount 1

# 3. Extraire la clé publique
openssl rsa -in cle_privee.pem -pubout -out cle_publique.pem
Get-Content cle_publique.pem

# 4. Test avec la bonne passphrase (Succès)
openssl rsa -in cle_privee.pem -noout
echo "Exit code = $LASTEXITCODE"

# 5. Test avec une mauvaise passphrase (Échec)
openssl rsa -in cle_privee.pem -noout
echo "Exit code = $LASTEXITCODE"

# 6. Inspecter les détails de la clé
openssl rsa -in cle_privee.pem -text -noout