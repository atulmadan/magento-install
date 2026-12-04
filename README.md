# Magento 2 Docker Setup

A Docker-based Magento 2.4.8 environment, for local development or a single server.

## Stack

| Service     | Image                          | Reachable from        |
|-------------|--------------------------------|-----------------------|
| Nginx       | nginx:1.25-alpine              | host port `WEB_PORT` (default 8080) |
| PHP-FPM     | php:8.2-fpm-alpine (custom)    | containers only       |
| MySQL       | mysql:8.0                      | containers only       |
| Redis       | redis:7-alpine                 | containers only       |
| OpenSearch  | opensearchproject/opensearch:3 | containers only       |

MySQL, Redis and OpenSearch publish no ports, so they are not exposed to the internet on a public server.

## Project Structure

```
magento-install/
├── docker-compose.yml
├── .env.example           # copy to .env and edit
├── nginx.conf             # includes Magento's own src/nginx.conf.sample
├── php/
│   ├── Dockerfile
│   └── docker-entrypoint.sh
├── src/                   # Magento source, downloaded by start.sh (not in git)
├── common.sh              # helpers shared by the scripts
├── start.sh               # build, start, and download Magento on first run
├── install-magento.sh     # run Magento setup:install (first time only)
├── magento.sh             # utility commands
├── stop.sh                # stop containers
└── destroy.sh             # remove containers and volumes
```

## Quick Start

### 1. Prerequisites
- Docker with Docker Compose
- Adobe Commerce Marketplace access keys (free), from
  https://commercemarketplace.adobe.com/customer/accessKeys/ , used to download Magento
- At least 4 GB of RAM for MySQL, OpenSearch and Magento together
- For local use, add `magento.test` to your hosts file:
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
# Edit .env: base URL, passwords, admin path, Marketplace keys
```
The database passwords are only applied when the MySQL volume is first created.
To change them before Magento is installed, run `docker compose down -v` (this deletes the database) and start again.

### 3. Start the environment
```bash
bash start.sh
```
On the first run this downloads Magento into `./src`, which takes several minutes.

### 4. Install Magento (first time only)
```bash
bash install-magento.sh
```

### 5. Access
- **Store**: the `MAGENTO_BASE_URL` from `.env`
- **Admin**: `MAGENTO_BASE_URL` followed by `MAGENTO_ADMIN_FRONTNAME`

## Running on a public server with HTTPS

Put an HTTPS reverse proxy (for example nginx or Caddy on the host) in front of port `WEB_PORT`, and:

- set `MAGENTO_BASE_URL=https://your-domain/` (with the trailing slash) before running `install-magento.sh`;
  the install then turns on HTTPS for the store and admin;
- have the proxy send the `X-Forwarded-Proto: https` header, otherwise Magento can loop redirecting to HTTPS;
- change every password in `.env` and use a hard-to-guess `MAGENTO_ADMIN_FRONTNAME`.

## Utility Commands

```bash
bash stop.sh       # stop containers
bash destroy.sh    # remove containers + volumes (+ optionally ./src)

bash magento.sh cache:flush
bash magento.sh cache:clean
bash magento.sh reindex
bash magento.sh deploy:static
bash magento.sh upgrade
bash magento.sh di:compile
bash magento.sh logs
bash magento.sh shell
bash magento.sh composer require vendor/package
```

## Notes

- Magento source files live in `./src` and are mounted into both the nginx and php containers
- Magento and Composer commands run as `www-data`, the user PHP-FPM runs as, so the web server can always write the files they create
- On every PHP container start, files in `./src` not owned by `www-data` are fixed by the entrypoint script
- PHP memory limit is set to 2G for Magento compatibility
- OpenSearch security is disabled; it is only reachable from the other containers
- MySQL binary logging trust is enabled for Magento triggers
