# DEV_DOC.md

This document explains the technical choices of the Inception project and how the infrastructure is organized.
It is written for developers and evaluators who want to understand how the project works internally.

The project is intended to run inside a Linux virtual machine.
---

## Prerequisites

The following tools must be installed on the system:

- Docker
- Docker Compose
- Make

You can check them with:

```bash
docker --version
docker compose version
make --version
```

## Docker Compose Commands

Docker Compose is responsible for building images, creating containers, managing the network, and attaching volumes.
All commands are executed from the directory containing `docker-compose.yml`.

### Build Images

Build all images defined in `docker-compose.yml`:

```bash
        docker compose build
```

*Create and start all containers*:

```bash
        docker compose up 
```
*Stop running containers without removing them*:

```bash
       docker compose stop
```

*Stop and remove containers*:

```bash
      docker compose down (volumes stay)
```


Containers can be restarted later without being rebuilt.


Containers can be restarted later without being rebuilt.


**The project follows the structure required by the subject**

inception/
├── Makefile
├── .env
├── README.md
├── USER_DOC.md
├── DEV_DOC.md
└── srcs/
    ├── docker-compose.yml
    └── requirements/
        ├── nginx/
        │   ├── Dockerfile
        │   └── conf/nginx.conf
        ├── wordpress/
        │   ├── Dockerfile
        │   └── tools/entrypoint.sh
        └── mariadb/
            ├── Dockerfile
            └── tools/entrypoint.sh

**Makefile Usage**:

The Makefile is used to simplify Docker Compose commands, instead of typing long commands, we use short rules

## Main rules:

    Builds all images and starts the containers.
```bash
    make up
```

    Stops and removes the containers, but keeps volumes.
```bash
    make down
```

    Stops containers without removing them.
```bash
    make stop
```

    Restarts stopped containers.
```bash
    make start
```

    Stops everything and removes containers, volumes, and orphans.
```bash
    make clean
```

**Docker Images and Containers**:

## Docker images:
    built from Dockerfiles.
    They are read-only templates that describe what the container should contain.

## Containers 
    are running instances of images.
    They can change at runtime, but important data is not stored inside containers.

## Docker Compose:

Docker Compose reads the docker-compose.yml file and does the following:

* Builds images from Dockerfiles

* Creates containers

* Creates a Docker bridge network

* Attaches volumes to containers

* Starts services in the correct order

* Services communicate using their service names, not IP addresses.
* Docker provides internal DNS automatically.

## Networking:

A custom bridge network is used.

* Each container has a private internal IP

* Containers can talk to each other internally

* The host cannot access containers unless a port is explicitly exposed

***Communication***

* NGINX → WordPress (FastCGI, port 9000)

* WordPress → MariaDB (MySQL, port 3306)

* Only NGINX exposes a port to the host.

## Volumes and Persistence

This project uses Docker volumes to ensure data persistence across container restarts, removals, and system reboots.
Two volumes are used:   
                    MariaDB data----WordPress files

They are bind-mounted to: /home/login/data/

why???

    Data survives container deletion
    Data survives VM reboot
    Data is lost only if volumes are removed

***Host directories***:

        /home/login/data/mariadb
        /home/login/data/wordpress

*These directories contain*:

        MariaDB database files
        WordPress core files and uploads

*They are mounted into containers at*:

        /var/lib/mysql       (MariaDB)
        /var/www/wordpress_files    (WordPress)

*List Docker volumes*:

    ```bash
        docker volume ls
    ```

*Inspect a volume*:

    ```bash
        docker volume inspect mariadb
    ```

*Remove a volume (data will be lost)*:

    ```bash
        docker volume rm mariadb
    ```


## Services :

***NGINX and TLS***

* NGINX is the only public entry point on port 443

* TLSv1.2 and TLSv1.3 are enabled

* A self-signed SSL certificate is used

NGINX acts as a reverse proxy:

* It receives HTTPS requests

* It forwards PHP requests to WordPress using FastCGI



***WordPress***

* WordPress runs with PHP-FPM only.

* No NGINX inside the container

* PHP-FPM listens on port 9000 (internal only)

An entrypoint script:

* Waits for MariaDB

* Installs WordPress if not already installed

* Creates users using WP-CLI



***MariaDB***

* Not exposed to the host

* Accessible only from inside the Docker network

On first startup:

* The database is created

* A user is created

* Permissions are granted

* Database files are stored in a persistent volume.