#!/bin/bash

cd "$(dirname "$0")"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}Stopping Magento containers...${NC}"
docker compose down
echo -e "${GREEN}All containers stopped.${NC}"
