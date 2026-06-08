#!/bin/bash

# exit if any cmd fails so xontainer fail fast
set -e

echo "Starting WordPress..."


cd /var/www/wordpress_files

# Wait for MariaDB properly
until mysqladmin ping -h mariadb -u"$DB_USER" -p"$DB_PW" --silent; do
    echo "Waiting for MariaDB..."
    sleep 1
done

if [ ! -f wp-config.php ]; then
    echo "Installing WordPress..."

    wp core download --allow-root

    wp core config \
        --dbhost=mariadb \
        --dbname="$DB_NAME" \
        --dbuser="$DB_USER" \
        --dbpass="$DB_PW" \
        --allow-root

    wp core install \
        --url="$DOMAIN_NAME" \
        --title="$WEBSITE_TITLE" \
        --admin_user="$ADMIN_USER_WP" \
        --admin_password="$ADMIN_PW_WP" \
        --admin_email="$ADMIN_EMAIL_WP" \
        --allow-root

    wp user create \
        "$USERNAME_WP" "$USER_EMAIL_WP" \
        --user_pass="$USER_PW_WP" \
        --role="$WP_USER_ROLE" \
        --allow-root
fi

PHP_VERSION=$(php -r 'echo PHP_MAJOR_VERSION.".".PHP_MINOR_VERSION;')


sed -i "s|^listen = .*|listen = 9000|" /etc/php/$PHP_VERSION/fpm/pool.d/www.conf


mkdir -p /run/php
chown -R www-data:www-data /var/www/wordpress_files


exec /usr/sbin/php-fpm$PHP_VERSION -F
