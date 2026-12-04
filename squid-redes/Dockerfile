# syntax=docker/dockerfile:1

FROM docker.io/library/debian:bookworm-slim

LABEL org.opencontainers.image.title="squid-redes" \
      org.opencontainers.image.description="Proxy Squid con las utilidades de red de debian-redes" \
      org.opencontainers.image.base.name="docker.io/library/debian:bookworm-slim"

# El contexto de construcción es la raíz del repositorio (ver Makefile).
COPY scripts/install-network-tools.sh /usr/local/bin/install-network-tools
RUN chmod +x /usr/local/bin/install-network-tools \
 && install-network-tools squid

COPY squid-redes/squid.conf /etc/squid/squid.conf
COPY scripts/squid-entrypoint.sh /usr/local/bin/squid-entrypoint
RUN chmod +x /usr/local/bin/squid-entrypoint

EXPOSE 3128

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD nc -z 127.0.0.1 3128 || exit 1

ENTRYPOINT ["/usr/local/bin/squid-entrypoint"]
CMD []
