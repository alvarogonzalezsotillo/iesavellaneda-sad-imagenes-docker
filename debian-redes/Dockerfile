# syntax=docker/dockerfile:1

FROM docker.io/library/debian:bookworm-slim

LABEL org.opencontainers.image.title="debian-redes" \
      org.opencontainers.image.description="Cliente de pruebas, router y firewall con utilidades de red sobre Debian" \
      org.opencontainers.image.base.name="docker.io/library/debian:bookworm-slim"

# El contexto de construcción es la raíz del repositorio (ver Makefile).
COPY scripts/install-network-tools.sh /usr/local/bin/install-network-tools
RUN chmod +x /usr/local/bin/install-network-tools \
 && install-network-tools

WORKDIR /root

# Sin argumentos arranca una shell interactiva; también sirve para ejecutar
# directamente cualquier herramienta (ping, tcpdump, iptables, etc.).
CMD ["/bin/bash"]
