#!/bin/sh
# Prepara la caché y arranca Squid en primer plano.
set -eu

CONF="${SQUID_CONF:-/etc/squid/squid.conf}"

mkdir -p /var/spool/squid /var/log/squid
chown -R proxy:proxy /var/spool/squid /var/log/squid

# Crea la estructura de directorios de caché la primera vez que se arranca.
if [ ! -d /var/spool/squid/00 ]; then
    # -N evita que el proceso de inicialización se quede en segundo plano y
    # deje un /run/squid.pid que impida el arranque posterior.
    squid -z -N -f "$CONF"
fi

exec squid -N -f "$CONF" "$@"
