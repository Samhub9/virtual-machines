#!/bin/bash

# Allow kali user to run wireshark and metasploitable
cat >>/etc/sudoers.d/kali <<EOF
laboratory laboratory = (root) NOPASSWD: /usr/bin/wireshark
laboratory laboratory = (root) NOPASSWD: /usr/bin/msfdb
laboratory laboratory = (root) NOPASSWD: /usr/bin/mount
laboratory laboratory = (root) NOPASSWD: /usr/bin/umount
EOF

# Install lzop
apt-get install lzop -y

# Install additional tools
apt-get -y install fcrackzip dirsearch nuclei feroxbuster

# Install thunderbird, filezilla and cifs-utils
apt-get -y install thunderbird filezilla cifs-utils

# Network
mv /tmp/network.sh /opt/network.sh
chmod a+x /opt/network.sh

# Setup networking script
(crontab -l 2>/dev/null; echo "* * * * * sudo bash /opt/network.sh") | crontab -

# Create python venv
apt-get install -y python3-pip python3-venv python-is-python3

# Create and activate venv
python -m venv /opt/venv
echo "source /opt/venv/bin/activate" >> .zshrc
source /opt/venv/bin/activate
pip install mechanize requests

## Configure TCP client
# Compile
python -c "import py_compile; py_compile.compile('/tmp/tcp_client.py')"
cp /tmp/__pycache__/tcp_client.*.pyc /opt/tcp_client
chmod a+x /opt/tcp_client

# Create crontab entry
(crontab -l 2>/dev/null; echo "* * * * * /opt/tcp_client") | crontab -

# Install the OSPOS exploit server (PyInstaller binary — no Python source on this image) till line 75
GECKODRIVER_VERSION="0.37.1"
GECKODRIVER_SHA256="e815130ea95983e162ae91843b48d3a3ce991735635fce83a647afde21e09f7e"
curl -L -o /tmp/geckodriver.tar.gz "https://github.com/mozilla/geckodriver/releases/download/v${GECKODRIVER_VERSION}/geckodriver-v${GECKODRIVER_VERSION}-linux64.tar.gz"
echo "${GECKODRIVER_SHA256}  /tmp/geckodriver.tar.gz" | sha256sum -c -
tar -xzf /tmp/geckodriver.tar.gz -C /usr/local/bin geckodriver
chmod 755 /usr/local/bin/geckodriver
rm -f /tmp/geckodriver.tar.gz

python -m venv /opt/ospos-build-venv
source /opt/ospos-build-venv/bin/activate
pip install selenium pyinstaller

pyinstaller --onefile --distpath /opt/dist --workpath /tmp/build --specpath /tmp/spec --name exploit_server /tmp/exploit_server.py
pyinstaller --onefile --distpath /opt/dist --workpath /tmp/build --specpath /tmp/spec --name auto_login --hidden-import selenium.webdriver.chrome.webdriver --hidden-import selenium.webdriver.firefox.webdriver --hidden-import selenium.webdriver.edge.webdriver --hidden-import selenium.webdriver.ie.webdriver --hidden-import selenium.webdriver.safari.webdriver --hidden-import selenium.webdriver.webkitgtk.webdriver /tmp/auto_login.py

deactivate

mv /opt/dist/exploit_server /home/laboratory/exploit_server
mv /opt/dist/auto_login /home/laboratory/auto_login
chown laboratory:laboratory /home/laboratory/exploit_server /home/laboratory/auto_login
chmod 755 /home/laboratory/exploit_server /home/laboratory/auto_login

rm -f /tmp/exploit_server.py /tmp/auto_login.py
rm -rf /tmp/build /tmp/spec /opt/dist /opt/ospos-build-venv

mkdir -p /home/laboratory/Desktop
mv /tmp/ospos_crack_lab.html /home/laboratory/Desktop/ospos_crack_lab.html
chown laboratory:laboratory /home/laboratory/Desktop/ospos_crack_lab.html

## Install SUASecLab CA cert

# Operating system
apt-get -y install ca-certificates
cp /tmp/suasploitable_ca.crt /usr/local/share/ca-certificates
update-ca-certificates

# Firefox
mkdir -p /usr/lib/mozilla/certificates
cp /tmp/suasploitable_ca.crt /usr/lib/mozilla/certificates
mv /tmp/firefox_policies.json /usr/lib/firefox-esr/distribution/policies.json

## Disable screensaver and hibernate
mv /tmp/kali_environment.sh /opt/kali_environment.sh
chmod a+x /opt/kali_environment.sh

# Create autostart directory
mkdir -p /home/laboratory/.config/autostart
cd /home/laboratory/.config/autostart

# Run script
touch xfce_environment.desktop
desktop-file-edit \
    --set-name="Set up environment" \
    --set-key="Type" --set-value="Application" \
    --set-key="Exec" --set-value="/opt/kali_environment.sh" \
    xfce_environment.desktop