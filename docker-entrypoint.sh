#!/bin/sh
# Podmiana placeholderow w index.html przy starcie kontenera

HOSTNAME_VAL=$(hostname)
IP_VAL=$(hostname -i 2>/dev/null | awk '{print $1}')
[ -z "$IP_VAL" ] && IP_VAL=$(ip addr show eth0 2>/dev/null | grep 'inet ' | awk '{print $2}' | cut -d'/' -f1)

sed -i "s|__HOSTNAME__|${HOSTNAME_VAL}|g" /usr/share/nginx/html/index.html
sed -i "s|__IP__|${IP_VAL}|g" /usr/share/nginx/html/index.html

exec "$@"
