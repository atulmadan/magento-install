#!/bin/bash
source "$(dirname "$0")/common.sh"

if [ -n "$1" ]; then
    load_env
    require_php_running
fi

case "$1" in
    cache:flush)
        info "Flushing Magento cache..."
        magento cache:flush
        ;;
    cache:clean)
        info "Cleaning Magento cache..."
        magento cache:clean
        ;;
    reindex)
        info "Reindexing..."
        magento indexer:reindex
        ;;
    deploy:static)
        info "Deploying static content..."
        magento setup:static-content:deploy -f en_US
        ;;
    upgrade)
        info "Running setup:upgrade..."
        magento setup:upgrade &&
        magento setup:di:compile &&
        magento setup:static-content:deploy -f en_US &&
        magento cache:flush
        ;;
    di:compile)
        info "Running DI compile..."
        magento setup:di:compile
        ;;
    logs)
        info "Showing Magento logs..."
        php_exec tail -f var/log/system.log var/log/exception.log
        ;;
    shell)
        info "Opening shell in PHP container (as www-data)..."
        php_exec bash
        ;;
    composer)
        shift
        info "Running composer $*..."
        composer_run "$@"
        ;;
    *)
        echo -e "${GREEN}Magento Docker Utility${NC}"
        echo ""
        echo "Usage: bash magento.sh <command>"
        echo ""
        echo "Available commands:"
        echo "  cache:flush     Flush all caches"
        echo "  cache:clean     Clean all caches"
        echo "  reindex         Reindex all indexers"
        echo "  deploy:static   Deploy static content"
        echo "  upgrade         Run setup:upgrade + di:compile + static deploy + cache flush"
        echo "  di:compile      Run dependency injection compilation"
        echo "  logs            Tail Magento log files"
        echo "  shell           Open bash shell in PHP container (as www-data)"
        echo "  composer <cmd>  Run composer command inside container"
        ;;
esac
