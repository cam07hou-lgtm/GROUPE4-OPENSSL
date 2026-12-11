# Titre : Création et gestion des clés de chiffrement avec OpenSSL

## 1. Le concept théorique
L'objectif de ma partie est de manipuler le cœur de la sécurité informatique : la **cryptographie asymétrique (RSA)**.

Contrairement au chiffrement symétrique (une seule clé pour chiffrer et déchiffrer), l'asymétrie repose sur une paire de clés :
- **La clé privée** : c'est mon identité numérique. Elle doit rester absolument secrète.
- **La clé publique** : elle est distribuée à tout le monde (elle servira à créer mon certificat).

Pour protéger cette clé privée, on utilise une **passphrase**. C'est un mot de passe qui va venir chiffrer le fichier de la clé (avec l'algorithme AES-256). Ainsi, même si un pirate vole le fichier `.pem`, il ne pourra pas l'utiliser sans la passphrase.

## 2. La démonstration pratique
À travers un script et des commandes exécutées sous Windows PowerShell, j'ai démontré 6 étapes clés :

- **Génération de la clé privée sécurisée** : La commande `openssl genrsa -aes256` génère une clé de 2048 bits. L'en-tête du fichier affiche `BEGIN ENCRYPTED PRIVATE KEY` : la clé est bien protégée.
- **Comparaison sans protection** : Sans l'option `-aes256`, l'en-tête devient `BEGIN PRIVATE KEY`. Le fichier est en clair, ce qui est dangereux.
- **Extraction de la clé publique** : La commande `openssl rsa -pubout` permet d'extraire la clé publique (en-tête `BEGIN PUBLIC KEY`) à partir de la clé privée.
- **Test de la passphrase (Succès)** : Avec la bonne passphrase, OpenSSL déverrouille le fichier (code de retour `0`).
- **Test de la passphrase (Échec)** : Avec une mauvaise passphrase, OpenSSL refuse l'accès (message `Could not find private key`, code de retour `1`). C'est la preuve que la protection fonctionne.
- **Inspection** : La commande `-text -noout` montre que la clé fait bien 2048 bits et utilise l'exposant public standard `65537`.

## 3. Les bonnes pratiques
Pour terminer, j'ai rappelé les règles d'or :
- Ne jamais partager sa clé privée (seule la publique se partage).
- Toujours utiliser une passphrase forte.
- Restreindre les permissions du fichier sur le système d'exploitation (via `icacls` sous Windows ou `chmod 600` sous Linux).