# Magento 2 Docker Setup

A complete Docker-based Magento 2.4.8 development environment.

## Stack

| Service     | Image                          | Port  |
|-------------|--------------------------------|-------|
| Nginx       | nginx:1.25-alpine              | 80    |
| PHP-FPM     | php:8.2-fpm-alpine (custom)    | 9000  |
| MySQL       | mysql:8.0                      | 3306  |
| Redis       | redis:7-alpine                 | 6379  |
| OpenSearch  | opensearchproject/opensearch:3 | 9200  |

## Project Structure

```
magento-docker/
├── docker-compose.yml
├── .env.example
├── config/
│   ├── nginx.conf
│   └── docker-entrypoint.sh
├── php/
│   └── Dockerfile
├── nginx/
│   └── default.conf          # auto-created by start.sh
├── src/                      # Magento source files
└── scripts/
    ├── start.sh              # Build and start environment
    ├── stop.sh               # Stop containers
    ├── destroy.sh            # Remove containers and volumes
    ├── install-magento.sh    # Run Magento setup:install
    └── magento.sh            # Utility commands
```

## Quick Start

### 1. Prerequisites
- Docker & Docker Compose installed
- Add `magento.test` to your hosts file:
  - **Windows** (PowerShell as Administrator):
    ```powershell
    Add-Content -Path "C:\Windows\System32\drivers\etc\hosts" -Value "127.0.0.1 magento.test"
    ```
  - **Linux/Mac**:
    ```bash
    echo "127.0.0.1 magento.test" | sudo tee -a /etc/hosts
    ```

### 2. Configure environment
```bash
cp .env.example .env
# Edit .env with your preferred settings
```

### 3. Start the environment
```bash
bash scripts/start.sh
```

### 4. Install Magento (first time only)
```bash
bash scripts/install-magento.sh
```

### 5. Access
- **Store**: http://magento.test
- **Admin**: http://magento.test/admin

## Utility Commands

```bash
# Stop containers
bash scripts/stop.sh

# Destroy everything (containers + volumes + optionally src/)
bash scripts/destroy.sh

# Magento utility commands
bash scripts/magento.sh cache:flush
bash scripts/magento.sh cache:clean
bash scripts/magento.sh reindex
bash scripts/magento.sh deploy:static
bash scripts/magento.sh upgrade
bash scripts/magento.sh di:compile
bash scripts/magento.sh logs
bash scripts/magento.sh shell
bash scripts/magento.sh composer require vendor/package
```

## Notes

- Magento source files live in `./src` and are mounted into both nginx and php containers
- PHP memory limit is set to 2G for Magento compatibility
- OpenSearch security is disabled for local development
- MySQL binary logging trust is enabled for Magento triggers
- On every container start, file permissions are automatically fixed via the entrypoint script
