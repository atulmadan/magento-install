#!/bin/bash
set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${YELLOW}Running Magento setup:install...${NC}"

# Load env variables if .env exists
if [ -f ".env" ]; then
    export $(cat .env | grep -v '#' | xargs)
fi

BASE_URL=${MAGENTO_BASE_URL:-"http://magento.test/"}
ADMIN_USER=${MAGENTO_ADMIN_USER:-"admin"}
ADMIN_PASSWORD=${MAGENTO_ADMIN_PASSWORD:-"Admin123!"}
ADMIN_EMAIL=${MAGENTO_ADMIN_EMAIL:-"admin@example.com"}
DB_HOST=${MAGENTO_DB_HOST:-"magento-db"}
DB_NAME=${MAGENTO_DB_NAME:-"magento"}
DB_USER=${MAGENTO_DB_USER:-"magento"}
DB_PASSWORD=${MAGENTO_DB_PASSWORD:-"magento"}
OPENSEARCH_HOST=${MAGENTO_OPENSEARCH_HOST:-"magento-opensearch"}
REDIS_HOST=${MAGENTO_REDIS_HOST:-"magento-redis"}

docker exec magento-php php -d memory_limit=2G bin/magento setup:install \
  --base-url="$BASE_URL" \
  --db-host="$DB_HOST" \
  --db-name="$DB_NAME" \
  --db-user="$DB_USER" \
  --db-password="$DB_PASSWORD" \
  --admin-firstname=Admin \
  --admin-lastname=User \
  --admin-email="$ADMIN_EMAIL" \
  --admin-user="$ADMIN_USER" \
  --admin-password="$ADMIN_PASSWORD" \
  --language=en_US \
  --currency=USD \
  --timezone=America/Chicago \
  --use-rewrites=1 \
  --search-engine=opensearch \
  --opensearch-host="$OPENSEARCH_HOST" \
  --opensearch-port=9200 \
  --opensearch-index-prefix=magento \
  --opensearch-timeout=15 \
  --cache-backend=redis \
  --cache-backend-redis-server="$REDIS_HOST" \
  --cache-backend-redis-port=6379 \
  --session-save=redis \
  --session-save-redis-host="$REDIS_HOST" \
  --session-save-redis-port=6379

echo -e "${YELLOW}Deploying static content...${NC}"
docker exec magento-php php -d memory_limit=2G bin/magento setup:static-content:deploy -f en_US

echo -e "${YELLOW}Running indexers...${NC}"
docker exec magento-php php bin/magento indexer:reindex

echo -e "${YELLOW}Flushing cache...${NC}"
docker exec magento-php php bin/magento cache:flush

echo -e "${GREEN}"
echo "╔══════════════════════════════════════╗"
echo "║      Magento Install Complete!       ║"
echo "║                                      ║"
echo "║  Store:  $BASE_URL"
echo "║  Admin:  ${BASE_URL}admin"
echo "║  User:   $ADMIN_USER"
echo "║  Pass:   $ADMIN_PASSWORD"
echo "╚══════════════════════════════════════╝"
echo -e "${NC}"
