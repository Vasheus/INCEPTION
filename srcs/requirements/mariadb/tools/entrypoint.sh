#!/bin/bash

service mariadb start
sleep 4

echo "...Creating database and user..."

mariadb -uroot -e "CREATE DATABASE IF NOT EXISTS ${DB_NAME};"

mariadb -uroot -e "CREATE USER IF NOT EXISTS '${DB_USER}'@'%' IDENTIFIED BY '${DB_PW}';"

mariadb -uroot -e "GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_USER}'@'%';"

echo "...Initialization done. Restarting MariaDB cleanly..."

mysqladmin -uroot -p"${DB_ROOT_PW}" shutdown

mysqld_safe --port=3306 --bind-address=0.0.0.0 --datadir='/var/lib/mysql'
