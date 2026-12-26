FROM dunglas/frankenphp:1-php8.5

RUN install-php-extensions pdo_pgsql pcntl zip intl
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /app
COPY . .
RUN composer install --no-dev --optimize-autoloader --no-interaction

ENV SERVER_NAME=:80
