#!/bin/bash
set -euo pipefail

exec > >(tee /var/log/user-data.log | logger -t user-data) 2>&1

echo "=== WordPress install started: $(date) ==="

DB_NAME="wordpress"
DB_USER="wordpressuser"
DB_PASSWORD="Password123!"
WEB_ROOT="/var/www/html"

echo ">>> Updating system packages..."
dnf update -y

echo ">>> Installing Apache, PHP, MariaDB, and dependencies..."
dnf install -y \
  httpd \
  mariadb105-server \
  php \
  php-mysqlnd \
  php-fpm \
  php-gd \
  php-xml \
  php-mbstring \
  wget \
  tar

echo ">>> Starting and enabling httpd and mariadb..."
systemctl enable --now httpd
systemctl enable --now mariadb

echo ">>> Configuring MariaDB..."
mysql -u root <<EOF
CREATE DATABASE IF NOT EXISTS ${DB_NAME};
CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_USER}'@'localhost';
FLUSH PRIVILEGES;
EOF

echo ">>> Downloading WordPress..."
cd /tmp
rm -rf wordpress latest.tar.gz
wget -q https://wordpress.org/latest.tar.gz
tar -xzf latest.tar.gz

echo ">>> Deploying WordPress to ${WEB_ROOT}..."
rm -f "${WEB_ROOT}/index.html"
cp -r /tmp/wordpress/* "${WEB_ROOT}/"

echo ">>> Writing wp-config.php..."
cp "${WEB_ROOT}/wp-config-sample.php" "${WEB_ROOT}/wp-config.php"

sed -i "s/database_name_here/${DB_NAME}/" "${WEB_ROOT}/wp-config.php"
sed -i "s/username_here/${DB_USER}/" "${WEB_ROOT}/wp-config.php"
sed -i "s/password_here/${DB_PASSWORD}/" "${WEB_ROOT}/wp-config.php"

echo "define('DISALLOW_FILE_EDIT', true);" >> "${WEB_ROOT}/wp-config.php"

echo ">>> Setting permissions..."
chown -R apache:apache "${WEB_ROOT}"
find "${WEB_ROOT}" -type d -exec chmod 755 {} \;
find "${WEB_ROOT}" -type f -exec chmod 644 {} \;

echo ">>> Restarting Apache..."
systemctl restart httpd

echo ">>> Health check..."
sleep 5

if systemctl is-active --quiet httpd; then
  echo "✓ httpd is running"
else
  echo "✗ httpd failed to start"
  journalctl -u httpd --no-pager | tail -50
  exit 1
fi

if systemctl is-active --quiet mariadb; then
  echo "✓ mariadb is running"
else
  echo "✗ mariadb failed to start"
  journalctl -u mariadb --no-pager | tail -50
  exit 1
fi

curl -I http://localhost || wget -S --spider http://localhost

echo "=== WordPress install completed successfully: $(date) ==="