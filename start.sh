#!/bin/bash
set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}"
echo "╔══════════════════════════════════════╗"
echo "║       Magento 2 Docker Setup         ║"
echo "╚══════════════════════════════════════╝"
echo -e "${NC}"

# Check dependencies
echo -e "${YELLOW}Checking dependencies...${NC}"
if ! command -v docker &> /dev/null; then
    echo -e "${RED}Docker is not installed. Please install Docker first.${NC}"
    exit 1
fi
if ! command -v docker compose &> /dev/null; then
    echo -e "${RED}Docker Compose is not installed. Please install Docker Compose first.${NC}"
    exit 1
fi
echo -e "${GREEN}Dependencies OK${NC}"

# Create required directories
echo -e "${YELLOW}Creating required directories...${NC}"
mkdir -p src nginx php

# Copy nginx config if not present
if [ ! -f "nginx/default.conf" ]; then
    echo -e "${YELLOW}Copying nginx config...${NC}"
    cp config/nginx.conf nginx/default.conf
fi

# Copy entrypoint if not present in php folder
if [ ! -f "php/docker-entrypoint.sh" ]; then
    echo -e "${YELLOW}Copying entrypoint script...${NC}"
    cp config/docker-entrypoint.sh php/docker-entrypoint.sh
    chmod +x php/docker-entrypoint.sh
fi

# Build PHP image
echo -e "${YELLOW}Building PHP image...${NC}"
docker compose build php
echo -e "${GREEN}PHP image built successfully${NC}"

# Start all containers
echo -e "${YELLOW}Starting containers...${NC}"
docker compose up -d
echo -e "${GREEN}Containers started${NC}"

# Wait for MySQL to be ready
echo -e "${YELLOW}Waiting for MySQL to be ready...${NC}"
until docker exec magento-db mysqladmin ping -h "localhost" --silent 2>/dev/null; do
    printf '.'
    sleep 2
done
echo -e "\n${GREEN}MySQL is ready${NC}"

# Wait for OpenSearch to be ready
echo -e "${YELLOW}Waiting for OpenSearch to be ready...${NC}"
until curl -s http://localhost:9200 > /dev/null 2>&1; do
    printf '.'
    sleep 2
done
echo -e "\n${GREEN}OpenSearch is ready${NC}"

# Check if Magento is already installed
if [ -f "src/app/etc/env.php" ]; then
    echo -e "${GREEN}Magento already installed. Skipping setup:install.${NC}"
    echo -e "${YELLOW}Running cache flush...${NC}"
    docker exec magento-php php bin/magento cache:flush
else
    echo -e "${YELLOW}Magento not installed. Running setup:install...${NC}"
    echo -e "${YELLOW}Please run: bash scripts/install-magento.sh${NC}"
fi

echo -e "${GREEN}"
echo "╔══════════════════════════════════════╗"
echo "║         Setup Complete!              ║"
echo "║                                      ║"
echo "║  Store:  http://magento.test         ║"
echo "║  Admin:  http://magento.test/admin   ║"
echo "╚══════════════════════════════════════╝"
echo -e "${NC}"
