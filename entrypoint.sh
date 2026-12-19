#!/bin/sh
# Runs every time the container starts.
set -e

FTP_USER="${FTP_USER:-ftpuser}"
FTP_PASS="${FTP_PASS:-ftppass}"
PASV_ADDRESS="${PASV_ADDRESS:-127.0.0.1}"

# Create the FTP user (only the first time)
if ! id "$FTP_USER" >/dev/null 2>&1; then
    useradd -m -s /usr/sbin/nologin "$FTP_USER"
    # Home is owned by root (required by chroot); uploads go in "files"
    chown root:root "/home/$FTP_USER"
    chmod 755 "/home/$FTP_USER"
    mkdir -p "/home/$FTP_USER/files"
    chown "$FTP_USER:$FTP_USER" "/home/$FTP_USER/files"
    echo "Welcome to our FTP server!" > "/home/$FTP_USER/files/welcome.txt"
    chown "$FTP_USER:$FTP_USER" "/home/$FTP_USER/files/welcome.txt"
fi
echo "$FTP_USER:$FTP_PASS" | chpasswd

# Allow-list: only this user may log in
echo "$FTP_USER" > /etc/vsftpd.userlist

# Tell clients which IP to use for data connections
sed -i '/^pasv_address=/d' /etc/vsftpd.conf
echo "pasv_address=$PASV_ADDRESS" >> /etc/vsftpd.conf

touch /var/log/vsftpd.log
echo "FTP server ready: user=$FTP_USER, passive address=$PASV_ADDRESS"
exec /usr/sbin/vsftpd /etc/vsftpd.conf
