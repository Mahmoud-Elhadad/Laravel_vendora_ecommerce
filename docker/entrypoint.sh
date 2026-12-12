#!/usr/bin/env bash
set -euo pipefail
cd /var/www/html

if [ -z "${APP_KEY:-}" ]; then
  APP_KEY="$(php artisan key:generate --show --no-ansi)"
  export APP_KEY
fi

PORT_TO_USE="${PORT:-8080}"
sed -ri "s/^Listen .*/Listen ${PORT_TO_USE}/" /etc/apache2/ports.conf
sed -ri "s/<VirtualHost \*:[0-9]+>/<VirtualHost *:${PORT_TO_USE}>/" /etc/apache2/sites-available/000-default.conf

mkdir -p storage/framework/sessions storage/framework/views storage/framework/cache storage/logs storage/app/public bootstrap/cache database
chown -R www-data:www-data storage bootstrap/cache database

php artisan config:clear --no-ansi >/dev/null 2>&1 || true

# wait for the database, then run pending migrations
for i in $(seq 1 25); do
  if php artisan migrate --force --no-interaction; then
    break
  fi
  echo "database not ready (attempt ${i}), retrying in 3s"
  sleep 3
done

# drop cached query results so the site reflects the current database after a deploy
php artisan cache:clear --no-ansi >/dev/null 2>&1 || true
php artisan storage:link --no-ansi >/dev/null 2>&1 || true

exec apache2-foreground
