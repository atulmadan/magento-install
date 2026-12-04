#!/bin/bash
set -e
source "$(dirname "$0")/common.sh"

echo -e "${GREEN}"
echo "╔══════════════════════════════════════╗"
echo "║       Magento 2 Docker Setup         ║"
echo "╚══════════════════════════════════════╝"
echo -e "${NC}"

# Check dependencies
info "Checking dependencies..."
command -v docker > /dev/null 2>&1 || fail "Docker is not installed. Please install Docker first."
docker compose version > /dev/null 2>&1 || fail "Docker Compose is not installed. Please install Docker Compose first."
ok "Dependencies OK"

# .env holds the passwords and keys; create it on first run and stop so it can be edited.
if [ ! -f .env ]; then
    cp .env.example .env
    fail "Created .env from .env.example. Edit it (base URL, passwords, Marketplace keys), then run start.sh again."
fi
load_env

mkdir -p src

# Build PHP image
info "Building PHP image..."
docker compose build php
ok "PHP image built successfully"

# Start everything except nginx: nginx needs Magento's files to start.
info "Starting database, Redis, OpenSearch and PHP..."
docker compose up -d db redis opensearch php
ok "Containers started"

wait_for "MySQL" docker exec magento-db mysqladmin ping -h localhost --silent
wait_for "OpenSearch" docker exec "$PHP_CONTAINER" curl -sf "http://${MAGENTO_OPENSEARCH_HOST}:9200"

# Download Magento into ./src the first time.
if [ ! -f src/composer.json ]; then
    if [ -n "$(ls -A src)" ]; then
        fail "./src is not empty but has no composer.json. Empty it (or move its contents away) and run start.sh again."
    fi
    if [ -z "$MAGENTO_COMPOSER_PUBLIC_KEY" ] || [ -z "$MAGENTO_COMPOSER_PRIVATE_KEY" ]; then
        fail "Set MAGENTO_COMPOSER_PUBLIC_KEY and MAGENTO_COMPOSER_PRIVATE_KEY in .env to download Magento.
Get them at https://commercemarketplace.adobe.com/customer/accessKeys/"
    fi
    info "Downloading Magento ${MAGENTO_VERSION} into ./src (this takes several minutes)..."
    composer_run create-project --no-interaction \
        --repository-url=https://repo.magento.com/ \
        "magento/project-community-edition=${MAGENTO_VERSION}" .
    ok "Magento downloaded"
fi

# Start (or restart with the current config) nginx.
info "Starting nginx..."
docker compose up -d web
ok "nginx started on port ${WEB_PORT:-8080}"

if [ -f "src/app/etc/env.php" ]; then
    ok "Magento already installed. Skipping setup:install."
    info "Running cache flush..."
    magento cache:flush
    NEXT=""
else
    NEXT="Magento is not installed yet. Run: bash install-magento.sh"
fi

echo -e "${GREEN}"
echo "╔══════════════════════════════════════╗"
echo "║         Setup Complete!              ║"
echo "╚══════════════════════════════════════╝"
echo "  Store:  ${MAGENTO_BASE_URL}"
echo "  Admin:  ${MAGENTO_BASE_URL}${MAGENTO_ADMIN_FRONTNAME:-admin}"
echo -e "${NC}"
[ -n "$NEXT" ] && info "$NEXT"
exit 0
