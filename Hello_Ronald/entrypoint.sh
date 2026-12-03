#!/bin/sh
set -e

# Extraer información del contenedor en tiempo de arranque
HOSTNAME_VAL=$(hostname)
CONTAINER_IP=$(hostname -i 2>/dev/null || ip route get 1.1.1.1 2>/dev/null | awk '{print $7}' || echo "N/A")
DNS_VAL=$(awk '/nameserver/ {print $2}' /etc/resolv.conf | paste -sd ", " - || echo "N/A")

# Reemplazar placeholders en index.html
if [ -f /usr/share/nginx/html/index.template.html ]; then
  sed -e "s|__HOSTNAME__|${HOSTNAME_VAL}|g" \
      -e "s|__CONTAINER_IP__|${CONTAINER_IP}|g" \
      -e "s|__DNS_IP__|${DNS_VAL}|g" \
      /usr/share/nginx/html/index.template.html > /usr/share/nginx/html/index.html
fi

echo "[$(date '+%Y-%m-%d %H:%M:%S')] [INFO] Container ready - Hostname: ${HOSTNAME_VAL}, IP: ${CONTAINER_IP}, DNS: ${DNS_VAL}"

