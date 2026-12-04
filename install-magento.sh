#!/bin/bash
set -e
source "$(dirname "$0")/common.sh"

load_env
require_php_running

[ -f src/bin/magento ] || fail "Magento has not been downloaded into ./src yet. Run: bash start.sh"
if [ -f src/app/etc/env.php ]; then
    ok "Magento is already installed (src/app/etc/env.php exists). Nothing to do."
    exit 0
fi

: "${MAGENTO_BASE_URL:?Set MAGENTO_BASE_URL in .env}"
case "$MAGENTO_BASE_URL" in
    */) ;;
    *) fail "MAGENTO_BASE_URL must end with a slash, e.g. https://example.com/" ;;
esac
ADMIN_FRONTNAME=${MAGENTO_ADMIN_FRONTNAME:-admin}

# For an https:// base URL, make Magento use HTTPS for the store and the admin.
SECURE_ARGS=()
case "$MAGENTO_BASE_URL" in
    https://*) SECURE_ARGS=(--base-url-secure="$MAGENTO_BASE_URL" --use-secure=1 --use-secure-admin=1) ;;
esac

info "Running Magento setup:install..."
magento setup:install \
  --base-url="$MAGENTO_BASE_URL" \
  "${SECURE_ARGS[@]}" \
  --backend-frontname="$ADMIN_FRONTNAME" \
  --db-host="$MAGENTO_DB_HOST" \
  --db-name="$MAGENTO_DB_NAME" \
  --db-user="$MAGENTO_DB_USER" \
  --db-password="$MAGENTO_DB_PASSWORD" \
  --admin-firstname=Admin \
  --admin-lastname=User \
  --admin-email="$MAGENTO_ADMIN_EMAIL" \
  --admin-user="$MAGENTO_ADMIN_USER" \
  --admin-password="$MAGENTO_ADMIN_PASSWORD" \
  --language=en_US \
  --currency=USD \
  --timezone=America/Chicago \
  --use-rewrites=1 \
  --search-engine=opensearch \
  --opensearch-host="$MAGENTO_OPENSEARCH_HOST" \
  --opensearch-port=9200 \
  --opensearch-index-prefix=magento \
  --opensearch-timeout=15 \
  --cache-backend=redis \
  --cache-backend-redis-server="$MAGENTO_REDIS_HOST" \
  --cache-backend-redis-port=6379 \
  --session-save=redis \
  --session-save-redis-host="$MAGENTO_REDIS_HOST" \
  --session-save-redis-port=6379

info "Deploying static content..."
magento setup:static-content:deploy -f en_US

info "Running indexers..."
magento indexer:reindex

info "Flushing cache..."
magento cache:flush

echo -e "${GREEN}"
echo "╔══════════════════════════════════════╗"
echo "║      Magento Install Complete!       ║"
echo "╚══════════════════════════════════════╝"
echo "  Store:  ${MAGENTO_BASE_URL}"
echo "  Admin:  ${MAGENTO_BASE_URL}${ADMIN_FRONTNAME}"
echo "  User:   ${MAGENTO_ADMIN_USER}"
echo -e "${NC}"
