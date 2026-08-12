FROM php:8.2-cli

# Instala extensões comuns que o CodeIgniter 3 costuma precisar
RUN apt-get update && apt-get install -y \
    libzip-dev \
    unzip \
    git \
    && docker-php-ext-install mysqli zip

# Instala o Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /app

# Copia primeiro só o composer.json/lock pra aproveitar cache de build
COPY composer.json composer.lock* ./
RUN composer install --no-dev --no-interaction --optimize-autoloader

# Agora copia o resto do projeto
COPY . .

EXPOSE 8080

CMD php -S 0.0.0.0:$PORT router.php