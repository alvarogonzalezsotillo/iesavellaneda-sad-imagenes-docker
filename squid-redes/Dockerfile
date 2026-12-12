FROM b4tman/squid:7.5.0

LABEL org.opencontainers.image.title="squid-redes" \
      org.opencontainers.image.description="Proxy Squid con las utilidades de red de debian-redes" \
      org.opencontainers.image.base.name="docker.io/library/debian:bookworm-slim"

# El contexto de construcción es la raíz del repositorio (ver Makefile).

USER root

RUN ls -la /var/run
RUN ls -la /run
COPY scripts/install-network-tools.sh /usr/local/bin/install-network-tools
RUN chmod +x /usr/local/bin/install-network-tools
RUN install-network-tools squid

# Por alguna razón al instalar cosas squid deja de poder escribir en /var/run --> /run
RUN chmod o+w /run
RUN ls -la /var/run
RUN ls -la /run

USER squid
