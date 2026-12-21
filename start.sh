#!/bin/sh
set -eu
uid=${PUID:-99}
gid=${PGID:-100}
for n in "$uid" "$gid"; do
  case "$n" in *[!0-9]*|'') exit 2;; esac
  test "$n" -gt 0
done
umask "${UMASK:-002}"
# Keep the existing LinuxServer data path. Never replace user files.
cd /var/www/html
test ! -L /config/data
mkdir -p /config/data
cp -Rn /opt/defaults/. /config/data/
cp -n config-dist.php /config/data/config.php
test ! -L /config/data/viewcache
mkdir -p /config/data/viewcache
find /config/data/viewcache -type f -name '*.php' -delete
chown -hR "$uid:$gid" /config/data
usermod -o -u "$uid" www-data
sed -i "s/^export APACHE_RUN_GROUP=.*/export APACHE_RUN_GROUP=\"#$gid\"/" /etc/apache2/envvars
printf 'date.timezone=%s\n' "${TZ:-UTC}" > "$PHP_INI_DIR/conf.d/timezone.ini"
exec "$@"
