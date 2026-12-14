FROM php:8.3-apache

RUN apt-get update && apt-get install -y --no-install-recommends \
    libfreetype6-dev \
    libjpeg62-turbo-dev \
    libpng-dev \
    libwebp-dev \
    libzip-dev \
  && docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp \
  && docker-php-ext-install -j"$(nproc)" gd exif zip pdo_mysql opcache \
  && a2enmod rewrite headers \
  && rm -rf /var/lib/apt/lists/*

RUN { \
    echo "upload_max_filesize = 50M"; \
    echo "post_max_size = 64M"; \
    echo "memory_limit = 256M"; \
    echo "date.timezone = Asia/Shanghai"; \
  } > /usr/local/etc/php/conf.d/suiyue.ini

RUN { \
    echo '<Directory /var/www/html>'; \
    echo '    Options -Indexes +FollowSymLinks'; \
    echo '    AllowOverride All'; \
    echo '    Require all granted'; \
    echo '</Directory>'; \
  } > /etc/apache2/conf-available/suiyue.conf \
  && a2enconf suiyue

WORKDIR /var/www/html
COPY src/ /var/www/html/
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

RUN sed -i 's/\r$//' /usr/local/bin/docker-entrypoint.sh \
  && chmod +x /usr/local/bin/docker-entrypoint.sh

EXPOSE 80
ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
