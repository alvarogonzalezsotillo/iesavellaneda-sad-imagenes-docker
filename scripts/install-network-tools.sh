#!/bin/sh -x
# Instala las utilidades comunes de red de las imágenes del proyecto.
#
# Uso:
#   install-network-tools.sh [paquetes adicionales...]
#
# Detecta automáticamente la distribución y utiliza su gestor de paquetes:
#   - Debian/Ubuntu: apt-get
#   - Alpine: apk
#
# Los paquetes adicionales se pasan al gestor de paquetes correspondiente.
#
set -eu

extra_packages="$*"

# Detectar distribución.
if [ -f /etc/os-release ]; then
    . /etc/os-release
else
    echo "Error: no se puede detectar el sistema operativo (/etc/os-release)." >&2
    exit 1
fi

install_debian() {
    export DEBIAN_FRONTEND=noninteractive

    apt-get update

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
}

install_alpine() {
    apk update

    # Algunos paquetes tienen nombres diferentes en Alpine.
    # shellcheck disable=SC2086
    apk add --no-cache \
        bind-tools \
        bridge-utils \
        ca-certificates \
        conntrack-tools \
        curl \
        ethtool \
        fping \
        iftop \
        iperf3 \
        iproute2 \
        iptables \
        iputils \
        jq \
        ldns \
        less \
        mtr \
        nano \
        net-tools \
        netcat-openbsd \
        nethogs \
        nmap \
        openssh-client \
        procps \
        rsync \
        socat \
        tcpdump \
        busybox-extras \
        traceroute \
        vim \
        wget \
        whois \
        ${extra_packages}
}

case "${ID:-}" in
    debian|ubuntu)
        echo "Distribución detectada: ${PRETTY_NAME:-$ID}"
        install_debian
        ;;
    alpine)
        echo "Distribución detectada: ${PRETTY_NAME:-Alpine}"
        install_alpine
        ;;
    *)
        echo "Error: distribución no soportada: ${ID:-desconocida}" >&2
        exit 1
        ;;
esac

echo "Instalación de utilidades de red completada."
