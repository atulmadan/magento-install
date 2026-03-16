#!/bin/bash

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

CONTAINER="magento-php"

case "$1" in
    cache:flush)
        echo -e "${YELLOW}Flushing Magento cache...${NC}"
        docker exec $CONTAINER php bin/magento cache:flush
        ;;
    cache:clean)
        echo -e "${YELLOW}Cleaning Magento cache...${NC}"
        docker exec $CONTAINER php bin/magento cache:clean
        ;;
    reindex)
        echo -e "${YELLOW}Reindexing...${NC}"
        docker exec $CONTAINER php bin/magento indexer:reindex
        ;;
    deploy:static)
        echo -e "${YELLOW}Deploying static content...${NC}"
        docker exec $CONTAINER php -d memory_limit=2G bin/magento setup:static-content:deploy -f en_US
        ;;
    upgrade)
        echo -e "${YELLOW}Running setup:upgrade...${NC}"
        docker exec $CONTAINER php -d memory_limit=2G bin/magento setup:upgrade
        docker exec $CONTAINER php -d memory_limit=2G bin/magento setup:di:compile
        docker exec $CONTAINER php -d memory_limit=2G bin/magento setup:static-content:deploy -f en_US
        docker exec $CONTAINER php bin/magento cache:flush
        ;;
    di:compile)
        echo -e "${YELLOW}Running DI compile...${NC}"
        docker exec $CONTAINER php -d memory_limit=2G bin/magento setup:di:compile
        ;;
    logs)
        echo -e "${YELLOW}Showing Magento logs...${NC}"
        docker exec $CONTAINER tail -f var/log/system.log var/log/exception.log
        ;;
    shell)
        echo -e "${YELLOW}Opening shell in PHP container...${NC}"
        docker exec -it $CONTAINER bash
        ;;
    composer)
        shift
        echo -e "${YELLOW}Running composer $@...${NC}"
        docker exec $CONTAINER composer "$@"
        ;;
    *)
        echo -e "${GREEN}Magento Docker Utility${NC}"
        echo ""
        echo "Usage: bash scripts/magento.sh <command>"
        echo ""
        echo "Available commands:"
        echo "  cache:flush     Flush all caches"
        echo "  cache:clean     Clean all caches"
        echo "  reindex         Reindex all indexers"
        echo "  deploy:static   Deploy static content"
        echo "  upgrade         Run setup:upgrade + di:compile + static deploy + cache flush"
        echo "  di:compile      Run dependency injection compilation"
        echo "  logs            Tail Magento log files"
        echo "  shell           Open bash shell in PHP container"
        echo "  composer <cmd>  Run composer command inside container"
        ;;
esac
