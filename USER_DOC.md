
This project deploys a WordPress website using Docker Compose. The stack includes:

* **NGINX** (web server with SSL/TLS)
* **WordPress (php-fpm)**
* **MariaDB** (database)

Only NGINX is exposed to the outside. WordPress and MariaDB are internal services.

---

## Starting

```bash
        make
        #or
        make up 
```
This will:

* Create required data directories
* Build Docker images
* Start all containers in detached mode

---

## Stopping

To stop all running containers without deleting data:

```bash
        make stop
```

To stop and remove containers (data is preserved):

```bash
        make down
```

---

## Restarting the Stack

If the containers already exist and you want to restart them:

```bash
        make start
```

---

## Cleaning

To fully stop the project and remove containers and volumes:

```bash
make clean
```

⚠️ This will delete all WordPress and database data.

---

## Accessing the Website

Open a browser and go to:

                    https://<login>.42.fr 

Notes:

* Only **HTTPS (port 443)** is available
* A browser warning may appear because the certificate is self-signed

---

## Accessing the WordPress Admin Panel

To access the administration dashboard:

                                    https://<login>.42.fr/wp-admin

Log in using the credentials in .env file

---

## Credentials

This includes:

* MariaDB database name
* Database user and password
* WordPress admin username and password

## Basic Checks

You can verify that the stack is running correctly using:

```bash
        docker compose ps
```

## Expected services

* nginx
* wordpress
* mariadb

Check volumes:

```bash
docker volume ls
```

---

## Persistence Verification

After rebooting the machine:

1. Run `make`
2. Access the website
3. Verify that previous WordPress changes are still present