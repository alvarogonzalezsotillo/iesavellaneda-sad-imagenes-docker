# syntax=docker/dockerfile:1

FROM docker.io/library/mariadb:11.4

LABEL org.opencontainers.image.title="mariadb-redes" \
      org.opencontainers.image.description="Servidor MariaDB con las utilidades de red de debian-redes" \
      org.opencontainers.image.base.name="docker.io/library/mariadb:11.4"

# Se conservan el ENTRYPOINT y el CMD de la imagen oficial de MariaDB
# (docker-entrypoint.sh + mariadbd). Solo se añaden las herramientas de red.
COPY scripts/install-network-tools.sh /usr/local/bin/install-network-tools
RUN chmod +x /usr/local/bin/install-network-tools \
 && install-network-tools

EXPOSE 3306
