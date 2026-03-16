#!/bin/sh
set -e

MAGENTO_ROOT=/var/www/html

if [ -d "$MAGENTO_ROOT/pub" ]; then
    echo "Setting Magento directory permissions..."
    find $MAGENTO_ROOT/var \
         $MAGENTO_ROOT/generated \
         $MAGENTO_ROOT/pub/static \
         $MAGENTO_ROOT/pub/media \
         $MAGENTO_ROOT/app/etc \
         -type d -exec chmod g+ws {} + 2>/dev/null || true
    find $MAGENTO_ROOT/var \
         $MAGENTO_ROOT/generated \
         $MAGENTO_ROOT/pub/static \
         $MAGENTO_ROOT/pub/media \
         $MAGENTO_ROOT/app/etc \
         -type f -exec chmod g+w {} + 2>/dev/null || true
    chown -R www-data:www-data \
         $MAGENTO_ROOT/var \
         $MAGENTO_ROOT/generated \
         $MAGENTO_ROOT/pub/static \
         $MAGENTO_ROOT/pub/media \
         $MAGENTO_ROOT/app/etc 2>/dev/null || true
    chmod +x $MAGENTO_ROOT/bin/magento 2>/dev/null || true
    echo "Permissions set successfully."
else
    echo "Magento not found yet, skipping permissions setup."
fi

exec "$@"
