#!/bin/sh
# Automated check: login, list, upload, download, and security tests.
cd "$(dirname "$0")"
H=ftp://127.0.0.1
OPTS="-sS --ssl-reqd -k --disable-epsv"

echo "--- 1. List files"
curl $OPTS $H/files/ -u ftpuser:ftppass
echo "--- 2. Upload"
echo "hello from the test" > /tmp/test-upload.txt
curl $OPTS -T /tmp/test-upload.txt $H/files/ -u ftpuser:ftppass && echo "uploaded"
echo "--- 3. Download it back"
curl $OPTS $H/files/test-upload.txt -u ftpuser:ftppass
echo "--- 4. Plain FTP without encryption (should be REFUSED)"
curl -sS $H/ -u ftpuser:ftppass
echo "--- 5. Wrong password (should be REFUSED)"
curl $OPTS $H/ -u ftpuser:wrong
echo "--- 6. Unknown user (should be REFUSED)"
curl $OPTS $H/ -u root:root
echo "--- 7. Try to escape to /etc (should FAIL: user is locked in)"
curl $OPTS $H/etc/ -u ftpuser:ftppass
echo "--- 8. Server log"
docker exec ftp-server cat /var/log/vsftpd.log
