# FTP server project (vsftpd in Docker)

A secure FTP server (vsftpd on Debian) that runs inside a Docker container,
so it works on any Linux machine (we use Fedora).

## What's in this folder

| File            | What it does                                                  |
|-----------------|---------------------------------------------------------------|
| `Dockerfile`    | Recipe for the "mini Debian computer": installs vsftpd, makes a TLS certificate |
| `vsftpd.conf`   | The FTP server settings (same as in the presentation)          |
| `entrypoint.sh` | Runs when the container starts: creates the user, starts vsftpd |
| `compose.yaml`  | One-command start: username, password, ports                   |
| `test.sh`       | Automatic check that everything works                          |

## Start / stop

```bash
docker compose up -d --build   # start (first time takes ~1 min)
docker compose down            # stop
docker compose logs            # see if it started
```

Login: **user `ftpuser`**, **password `ftppass`** (change them in `compose.yaml`).

## Check it works

```bash
./test.sh
```

You should see: a file listing, an upload, a download, and then 4 refusals
(no encryption, wrong password, unknown user, escaping the home folder).

## Live demo with FileZilla

1. Install it: `sudo dnf install filezilla`
2. File → Site Manager → New site:
   - Protocol: **FTP**
   - Host: **127.0.0.1**, Port: **21**
   - Encryption: **Require explicit FTP over TLS**
   - Logon type: **Normal**, User: `ftpuser`, Password: `ftppass`
3. Connect, then accept the certificate warning. This is normal, because we
   made our own certificate.
4. Open the `files` folder. Drag a file in to upload it, drag it out to download it.
5. In a terminal, show the live log:
   ```bash
   docker exec ftp-server tail -f /var/log/vsftpd.log
   ```

### If classmates should connect from their own computers

All computers must be on the same Wi-Fi/network.

1. Find your laptop's IP: `ip a` (looks like `192.168.x.x`)
2. In `compose.yaml`, set `PASV_ADDRESS` to that IP, then `docker compose up -d`
3. Open the ports in Fedora's firewall:
   ```bash
   sudo firewall-cmd --add-port=21/tcp --add-port=40000-40100/tcp
   ```
4. They connect in FileZilla with Host = your IP.

## Troubleshooting

| Problem | Fix |
|---------|-----|
| `530 Login incorrect` | Wrong user/password, or FileZilla encryption isn't set to "Require explicit FTP over TLS" |
| "Failed to retrieve directory listing" | `PASV_ADDRESS` in `compose.yaml` doesn't match the IP you connect to |
| `port is already allocated` | Something else uses port 21. Run `docker ps` and stop it |
| Certificate warning | Normal, because the certificate is self-signed. Accept it |
