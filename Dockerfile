FROM php:8.3-apache

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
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

# 启用 PDO MySQL TLS，适配 Northflank 强制加密连接（--require_secure_transport=ON）
RUN php -r '$f="/var/www/html/core/db/MysqlDialect.php"; $s=file_get_contents($f); $old="PDO::ATTR_TIMEOUT => 5,"; $new="PDO::ATTR_TIMEOUT => 5, PDO::MYSQL_ATTR_SSL_CA => \"/etc/ssl/certs/ca-certificates.crt\", PDO::MYSQL_ATTR_SSL_VERIFY_SERVER_CERT => false,"; if(strpos($s,$old)===false){exit(1);} file_put_contents($f, str_replace($old,$new,$s));' \
  && sed -i 's/\r$//' /usr/local/bin/docker-entrypoint.sh \
  && chmod +x /usr/local/bin/docker-entrypoint.sh

EXPOSE 80
ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
