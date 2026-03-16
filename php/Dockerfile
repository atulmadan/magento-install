FROM php:8.2-fpm-alpine

# Install system dependencies
RUN apk add --no-cache \
    bash \
    curl \
    git \
    unzip \
    icu-dev \
    icu-libs \
    libzip-dev \
    oniguruma-dev \
    freetype-dev \
    libpng-dev \
    libjpeg-turbo-dev \
    libxml2-dev \
    zlib-dev \
    libxslt-dev \
    libsodium-dev \
    openssl-dev \
    linux-headers \
    $PHPIZE_DEPS

# Configure and install GD
RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
 && docker-php-ext-install -j$(nproc) gd

# Install extensions one by one (easier to spot which one fails)
RUN docker-php-ext-install bcmath
RUN docker-php-ext-install intl
RUN docker-php-ext-install mysqli
RUN docker-php-ext-install pdo
RUN docker-php-ext-install pdo_mysql
RUN docker-php-ext-install mbstring
RUN docker-php-ext-install soap
RUN docker-php-ext-install zip
RUN docker-php-ext-install ftp
RUN docker-php-ext-install opcache
RUN docker-php-ext-install xsl
RUN docker-php-ext-install sockets

# Enable sodium (already compiled into PHP 8.2)
RUN docker-php-ext-enable sodium

# Install Composer
RUN curl -sS https://getcomposer.org/installer | php \
 && mv composer.phar /usr/local/bin/composer

WORKDIR /var/www/html

# PHP config for Magento
RUN echo "memory_limit=2G" > /usr/local/etc/php/conf.d/magento.ini \
 && echo "max_execution_time=1800" >> /usr/local/etc/php/conf.d/magento.ini \
 && echo "zlib.output_compression=On" >> /usr/local/etc/php/conf.d/magento.ini

# Copy and set entrypoint script for permissions fix on startup
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["php-fpm"]
