#!/bin/sh
# Instala las utilidades comunes de red de las imágenes del proyecto.
#
# Uso:
#   install-network-tools.sh [paquetes adicionales...]
#
# Está pensado para ejecutarse durante el `docker build` sobre una base
# Debian/Ubuntu. Los paquetes adicionales se pasan a apt-get, por ejemplo:
#   install-network-tools.sh squid
set -eu

export DEBIAN_FRONTEND=noninteractive

extra_packages="$*"

apt-get update

# Se instalan solo las dependencias necesarias: son imágenes de laboratorio,
# no servidores de producción.
# shellcheck disable=SC2086
apt-get install -y --no-install-recommends \
    bind9-dnsutils \
    bridge-utils \
    ca-certificates \
    conntrack \
    curl \
    ethtool \
    fping \
    iftop \
    iperf3 \
    iproute2 \
    iptables \
    iputils-arping \
    iputils-ping \
    iputils-tracepath \
    jq \
    ldnsutils \
    less \
    mtr-tiny \
    nano \
    net-tools \
    netcat-openbsd \
    nethogs \
    nftables \
    nmap \
    openssh-client \
    procps \
    rsync \
    socat \
    tcpdump \
    telnet \
    traceroute \
    vim-tiny \
    wget \
    whois \
    ${extra_packages}

rm -rf /var/lib/apt/lists/*

# "tracert" es el nombre habitual en Windows; en Linux el comando equivalente
# es "traceroute". Se deja un alias global para facilitar las pruebas.
ln -sf /usr/bin/traceroute /usr/local/bin/tracert

# Alias y atajos útiles para las sesiones interactivas.
cat > /etc/profile.d/redes.sh <<'EOF'
# Utilidades de red del proyecto iesavellaneda-sad-imagenes-docker
alias ll='ls -alF'
alias netstat='netstat -tulpen'
alias iptables-l='iptables -L -n -v --line-numbers'
alias nft-l='nft list ruleset'
EOF

chmod 0644 /etc/profile.d/redes.sh
