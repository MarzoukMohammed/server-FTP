# Scénario de démonstration — FTP avec `lftp`

Toutes les commandes ci-dessous sont prêtes à être copiées-collées pendant la présentation.

---

## 0. Préparation (avant de présenter)

**Terminal 1 — Démarrer le serveur et préparer un fichier de test :**
```bash
docker compose up -d --build
echo "Bonjour depuis lftp !" > /tmp/demo.txt
```

**Terminal 2 — Afficher les logs du serveur en direct :**
```bash
docker exec ftp-server tail -f /var/log/vsftpd.log
```
> Laissez ce terminal visible pendant toute la démo : chaque connexion, upload, download et échec y apparaîtra en direct.

---

## 1. Connexion, listage, envoi, téléchargement et chroot (session interactive)

### 1.1 Se connecter au serveur (FTPS / TLS obligatoire)
```bash
lftp -u ftpuser,ftppass -e "set ftp:ssl-force true; set ssl:verify-certificate no" 127.0.0.1
```

### 1.2 Commandes à taper une fois connecté dans `lftp`
```text
ls
```
> **Résultat attendu :** on ne voit que le dossier `files/` (l'utilisateur est enfermé dans son répertoire par `chroot`).

```text
cd files
ls
```
> **Résultat attendu :** affiche les fichiers existants (ex. `welcome.txt`).

```text
put /tmp/demo.txt
ls
```
> **Résultat attendu :** `demo.txt` est envoyé (`STOR`). Dans les logs : `OK UPLOAD`. Le fichier apparaît aussi dans `./files/` sur votre PC grâce au volume Docker.

```text
get welcome.txt -o /tmp/welcome-recu.txt
```
> **Résultat attendu :** `welcome.txt` est téléchargé (`RETR`). Dans les logs : `OK DOWNLOAD`.

```text
cd /etc
```
> **Résultat attendu (test chroot) :** `cd: Access failed: 550 Failed to change directory. (/etc)` — impossible de sortir de son dossier.

```text
bye
```
> Ferme la session (`QUIT`).

**Vérifier le fichier téléchargé et le dossier partagé sur votre PC :**
```bash
cat /tmp/welcome-recu.txt
ls files/
```

---

## 2. Tests de sécurité (commandes prêtes en une ligne)

> L'option `set net:max-retries 1` évite que `lftp` réessaie en boucle et affiche l'erreur immédiatement.

### 2.1 Connexion en FTP simple sans chiffrement (doit être REFUSÉE)
```bash
lftp -u ftpuser,ftppass -e "set ftp:ssl-allow no; set net:max-retries 1; ls; bye" 127.0.0.1
```
> **Résultat attendu :** `ls: Login failed: 530 Non-anonymous sessions must use encryption.`

### 2.2 Mauvais mot de passe (doit être REFUSÉE)
```bash
lftp -u ftpuser,mauvais -e "set ftp:ssl-force true; set ssl:verify-certificate no; set net:max-retries 1; ls; bye" 127.0.0.1
```
> **Résultat attendu :** `ls: Login failed: 530 Login incorrect.` (et `FAIL LOGIN` dans les logs).

### 2.3 Utilisateur hors liste blanche : `root` (doit être REFUSÉE)
```bash
lftp -u root,root -e "set ftp:ssl-force true; set ssl:verify-certificate no; set net:max-retries 1; ls; bye" 127.0.0.1
```
> **Résultat attendu :** `ls: Login failed: 530 Permission denied.` (refusé avant même le mot de passe).

### 2.4 Tenter de sortir du dossier vers `/etc` (doit ÉCHOUER)
```bash
lftp -u ftpuser,ftppass -e "set ftp:ssl-force true; set ssl:verify-certificate no; set net:max-retries 1; cd /etc; bye" 127.0.0.1
```
> **Résultat attendu :** `cd: Access failed: 550 Failed to change directory. (/etc)`

---

## 3. Bonus — Montrer le dialogue FTP brut (`lftp -d`)

Pour montrer en direct `AUTH TLS`, `USER`, `331`, `PASS`, `230`, `PASV`, `227`, `LIST`, `226` :
```bash
lftp -d -u ftpuser,ftppass -e "set ftp:ssl-force true; set ssl:verify-certificate no; ls files; bye" 127.0.0.1
```

---

## 4. Remise à zéro (pour refaire la démo proprement)

```bash
rm -f files/demo.txt /tmp/demo.txt /tmp/welcome-recu.txt
```
