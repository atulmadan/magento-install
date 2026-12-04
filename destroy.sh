#!/bin/bash

cd "$(dirname "$0")"

RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m'

echo -e "${RED}WARNING: This will remove all containers, volumes and data!${NC}"
read -p "Are you sure? (yes/no): " confirm

if [ "$confirm" != "yes" ]; then
    echo -e "${YELLOW}Aborted.${NC}"
    exit 0
fi

echo -e "${YELLOW}Destroying all containers and volumes...${NC}"
docker compose down -v --remove-orphans

read -p "Also delete Magento source files in ./src? (yes/no): " confirm_src
if [ "$confirm_src" == "yes" ]; then
    echo -e "${YELLOW}Removing ./src directory...${NC}"
    rm -rf src
    echo -e "${GREEN}Source files removed.${NC}"
fi

echo -e "${GREEN}Environment destroyed.${NC}"
