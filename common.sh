#!/bin/bash
# Shared helpers, sourced by start.sh, install-magento.sh and magento.sh.

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

PHP_CONTAINER=magento-php
MAGENTO_VERSION=2.4.8

# Always run from the project folder, wherever the script was called from.
cd "$(dirname "${BASH_SOURCE[0]}")"

info()  { echo -e "${YELLOW}$*${NC}"; }
ok()    { echo -e "${GREEN}$*${NC}"; }
fail()  { echo -e "${RED}$*${NC}" >&2; exit 1; }

# Load .env into the environment. Carriage returns are stripped so a file
# edited on Windows still works.
load_env() {
    [ -f .env ] || fail ".env not found. Run: cp .env.example .env  and edit it."
    set -a
    # shellcheck disable=SC1090
    . <(tr -d '\r' < .env)
    set +a
}

require_php_running() {
    docker ps --format '{{.Names}}' | grep -qx "$PHP_CONTAINER" \
        || fail "The $PHP_CONTAINER container is not running. Run: bash start.sh"
}

# Run a command in the PHP container as www-data, the user php-fpm runs as,
# so every file Magento or Composer creates stays writable by the web server.
php_exec() {
    local tty=()
    if [ -t 0 ] && [ -t 1 ]; then tty=(-it); fi
    docker exec "${tty[@]}" -u www-data -e COMPOSER_HOME=/tmp/composer "$PHP_CONTAINER" "$@"
}

magento() {
    php_exec php -d memory_limit=2G bin/magento "$@"
}

# Run Composer with the Marketplace keys from .env. The keys are written to
# Composer's auth.json inside the container (through stdin, so they never
# appear on a command line) rather than into ./src.
composer_run() {
    if [ -n "$MAGENTO_COMPOSER_PUBLIC_KEY" ] && [ -n "$MAGENTO_COMPOSER_PRIVATE_KEY" ]; then
        printf '{"http-basic":{"repo.magento.com":{"username":"%s","password":"%s"}}}\n' \
            "$MAGENTO_COMPOSER_PUBLIC_KEY" "$MAGENTO_COMPOSER_PRIVATE_KEY" \
            | docker exec -i -u www-data "$PHP_CONTAINER" \
                sh -c 'mkdir -p /tmp/composer && umask 077 && cat > /tmp/composer/auth.json'
    fi
    local tty=()
    if [ -t 0 ] && [ -t 1 ]; then tty=(-it); fi
    docker exec "${tty[@]}" -u www-data \
        -e COMPOSER_HOME=/tmp/composer -e COMPOSER_MEMORY_LIMIT=-1 \
        "$PHP_CONTAINER" composer "$@"
}

# wait_for <description> <command...>: retry the command every 2s, up to 5 min.
wait_for() {
    local what=$1; shift
    info "Waiting for $what to be ready..."
    local tries=0
    until "$@" > /dev/null 2>&1; do
        tries=$((tries + 1))
        [ $tries -ge 150 ] && fail "\n$what did not become ready within 5 minutes. Check: docker compose logs"
        printf '.'
        sleep 2
    done
    echo
    ok "$what is ready"
}
