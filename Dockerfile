FROM debian:bookworm-slim

# 1. Install the FTP server (vsftpd) and openssl (to make a certificate)
RUN apt-get update \
    && apt-get install -y --no-install-recommends vsftpd openssl \
    && rm -rf /var/lib/apt/lists/*

# 2. Self-signed TLS certificate, same command as in the presentation
RUN openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
      -subj "/CN=ftp-server" \
      -keyout /etc/ssl/private/vsftpd.key \
      -out /etc/ssl/certs/vsftpd.crt

# 3. Folder vsftpd needs (normally created by the OS at boot)
RUN mkdir -p /var/run/vsftpd/empty

# 4. Allow the "nologin" shell, so FTP users can't open a terminal
#    session but can still log in to FTP
RUN echo "/usr/sbin/nologin" >> /etc/shells

COPY vsftpd.conf /etc/vsftpd.conf
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# 21 = control channel, 40000-40100 = passive data ports
EXPOSE 21 40000-40100

ENTRYPOINT ["/entrypoint.sh"]
