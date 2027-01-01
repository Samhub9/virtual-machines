#!/bin/bash

echo "127.0.0.1         flags.suaseclab.de" >> /etc/hosts

apt-get install -y python3-pip

FLAG_DB_PASSWORD=$(openssl rand -hex 16)

mysql -u root -e "CREATE DATABASE flag_tracker CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'flag_tracker_user'@'localhost' IDENTIFIED BY '${FLAG_DB_PASSWORD}';
GRANT ALL PRIVILEGES ON flag_tracker.* TO 'flag_tracker_user'@'localhost';"

mkdir -p /opt/flag_portal
mv /tmp/flag_portal.py /opt/flag_portal/flag_portal.py
sed -i "s/__REPLACED_AT_BUILD_TIME__/${FLAG_DB_PASSWORD}/" /opt/flag_portal/flag_portal.py

python3 -m pip install pymysql --target /opt/flag_portal --no-deps --break-system-packages

chown root:root /opt/flag_portal/flag_portal.py
chmod 700 /opt/flag_portal/flag_portal.py

mv /tmp/flag_portal.service /etc/systemd/system/flag_portal.service
systemctl daemon-reload
systemctl enable --now flag_portal.service