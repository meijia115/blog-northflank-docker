#!/bin/sh
set -e

WEB_ROOT="/var/www/html"

mkdir -p "$WEB_ROOT/data/sessions" "$WEB_ROOT/data/logs" "$WEB_ROOT/data/cache" \
         "$WEB_ROOT/data/vault" "$WEB_ROOT/data/tmp" "$WEB_ROOT/uploads" \
         "$WEB_ROOT/assets/static"

if [ "${SY_INSTALLED:-0}" = "1" ]; then
  php -r '
    $cfg = [
      "db" => [
        "driver" => "mysql",
        "host"   => getenv("DB_HOST") ?: "127.0.0.1",
        "port"   => (int) (getenv("DB_PORT") ?: 3306),
        "name"   => getenv("DB_NAME") ?: "",
        "user"   => getenv("DB_USER") ?: "",
        "pass"   => getenv("DB_PASS") ?: "",
        "prefix" => getenv("DB_PREFIX") ?: "sy_",
      ],
      "app_key" => getenv("SY_APP_KEY") ?: "",
      "debug"   => getenv("SY_DEBUG") === "1",
    ];
    if ($cfg["db"]["name"] === "" || $cfg["app_key"] === "") {
      fwrite(STDERR, "Missing DB_NAME or SY_APP_KEY when SY_INSTALLED=1\n");
      exit(1);
    }
    file_put_contents("/var/www/html/config.php", "<?php\nreturn " . var_export($cfg, true) . ";\n");
  '
  chmod 0640 "$WEB_ROOT/config.php"
  touch "$WEB_ROOT/data/install.lock"
fi

chown -R www-data:www-data "$WEB_ROOT/data" "$WEB_ROOT/uploads" "$WEB_ROOT/assets/static"
chown www-data:www-data "$WEB_ROOT"
[ -f "$WEB_ROOT/config.php" ] && chown www-data:www-data "$WEB_ROOT/config.php"

exec apache2-foreground
