FROM debian:trixie-slim AS source
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl unzip
ARG RELEASE=latest
RUN curl -fsSL --retry 3 "https://releases.grocy.info/$RELEASE" -o /tmp/app.zip && \
    unzip -q /tmp/app.zip -d /app && ls -la /app && test -f /app/version.json && test -f /app/public/index.php

FROM php:8.5-apache-trixie
LABEL org.opencontainers.image.source="https://github.com/silverrick88/grocy"
RUN apt-get update && apt-get upgrade -y && apt-get install -y --no-install-recommends \
    libicu-dev libjpeg62-turbo-dev libpng-dev libfreetype6-dev libwebp-dev curl && \
    docker-php-ext-configure gd --with-jpeg --with-freetype --with-webp && \
    docker-php-ext-install -j4 gd intl && rm -rf /var/lib/apt/lists/* && \
    cp "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini" && \
    a2enmod rewrite && sed -i 's|/var/www/html|/var/www/html/public|g' /etc/apache2/sites-available/000-default.conf && \
    printf '%s\n' '<Directory /var/www/html/public>' 'Options -Indexes +FollowSymLinks' 'AllowOverride FileInfo' 'FallbackResource /index.php' '</Directory>' > /etc/apache2/conf-enabled/grocy.conf
COPY --from=source /app/ /var/www/html/
RUN mv data /opt/defaults && ln -s /config/data data && \
    php -r 'foreach (["fileinfo","pdo_sqlite","gd","ctype","intl","zlib","mbstring"] as $ext) if (!extension_loaded($ext)) exit(1);'
COPY start.sh /usr/local/bin/grocy-start
EXPOSE 80
ENTRYPOINT ["sh", "/usr/local/bin/grocy-start"]
CMD ["apache2-foreground"]
