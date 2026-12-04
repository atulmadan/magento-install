#!/bin/sh
set -e

MAGENTO_ROOT=/var/www/html

# php-fpm runs as www-data, so www-data must own the Magento files (including
# the empty folder Composer downloads Magento into). Only run the slow
# recursive chown when something is owned by another user, e.g. root.
if [ -n "$(find "$MAGENTO_ROOT" ! -user www-data 2>/dev/null | head -n 1)" ]; then
    echo "Setting ownership of $MAGENTO_ROOT to www-data..."
    chown -R www-data:www-data "$MAGENTO_ROOT"
fi

if [ -f "$MAGENTO_ROOT/bin/magento" ]; then
    chmod +x "$MAGENTO_ROOT/bin/magento"
fi

exec "$@"
