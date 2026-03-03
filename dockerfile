
FROM php:8.4-cli-bookworm AS builder

# 1. Instalar dependencias necesarias para Node y Composer
RUN apt-get update && apt-get install -y \
    zip \
    unzip \
    git \
    curl \
    && curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y nodejs

# 2. Instalar Composer copiándolo de su imagen oficial
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer 

WORKDIR /app

# 3. Copiar DEPENDENCIAS (Esto ayuda a aprovechar la caché de Docker)
COPY composer.json composer.lock package.json package-lock.json ./

# 4. Instalar vendor/ y node_modules/
RUN composer install --no-dev --no-scripts --prefer-dist --ignore-platform-reqs \
    && npm install

# 5. Copiar el resto del código del proyecto
COPY . .

# 6. Autoloader optimizado y compilar el Frontend (Vite) a archivos estáticos
RUN composer dump-autoload --optimize \
    && npm run build


# ==========================================
# ETAPA 2: PRODUCCIÓN (Ejecución app web)
# ==========================================
# Aquí usamos FPM (FastCGI) que es el motor real que escuchará peticiones web a través de Nginx
FROM php:8.4-fpm-bookworm

# 1. Instalar librerías del sistema PERO YA NO instalamos Node.js ni Git
RUN apt-get update && apt-get install -y \
    libpng-dev \
    libjpeg-dev \
    libfreetype6-dev \
    libaio1 \
    libxml2-dev \
    unzip \
    && docker-php-ext-install pdo gd bcmath xml

# ==========================================
# INSTALACIÓN DEL CLIENTE DE ORACLE EN LINUX
# ==========================================
WORKDIR /opt/oracle
RUN curl -O https://download.oracle.com/otn_software/linux/instantclient/2112000/instantclient-basic-linux.x64-21.12.0.0.0dbru.zip \
    && curl -O https://download.oracle.com/otn_software/linux/instantclient/2112000/instantclient-sdk-linux.x64-21.12.0.0.0dbru.zip \
    && unzip instantclient-basic-linux.x64-21.12.0.0.0dbru.zip \
    && unzip instantclient-sdk-linux.x64-21.12.0.0.0dbru.zip \
    && rm -f *.zip \
    && ln -s /opt/oracle/instantclient_21_12 /opt/oracle/instantclient

ENV LD_LIBRARY_PATH=/opt/oracle/instantclient
ENV ORACLE_HOME=/opt/oracle/instantclient

# Compilar e instalar extensiones oci8 y pdo_oci para Linux
RUN echo 'instantclient,/opt/oracle/instantclient' | pecl install oci8-3.3.0 \
    && echo 'instantclient,/opt/oracle/instantclient' | pecl install PDO_OCI \
    && docker-php-ext-enable oci8 pdo_oci
# ==========================================

WORKDIR /var/www/html

# 2. COPIAR TODO lo compilado desde la etapa "builder" a esta imagen limpia final
COPY --from=builder /app /var/www/html

# 3. Permisos para los directorios que Laravel necesita escribir
RUN chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache \
    && chmod -R 775 /var/www/html/storage /var/www/html/bootstrap/cache

EXPOSE 9000

CMD ["php-fpm"]
