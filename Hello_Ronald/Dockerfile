FROM nginx:alpine

# Metadata
LABEL maintainer="Ronald Villacorta"
LABEL description="Base greeting container image for Ronald with ALB diagnostics"

# Copiar configuración personalizada de Nginx con logs estructurados y endpoints
COPY default.conf /etc/nginx/conf.d/default.conf

# Copiar index.html como plantilla
COPY index.html /usr/share/nginx/html/index.template.html

# Copiar script de arranque para inyectar datos (Host, IP, DNS) en index.html
COPY entrypoint.sh /docker-entrypoint.d/40-inject-env.sh
RUN sed -i 's/\r$//' /docker-entrypoint.d/40-inject-env.sh && \
  chmod +x /docker-entrypoint.d/40-inject-env.sh

# Exponer puerto HTTP
EXPOSE 80

# Healthcheck para el ALB / ECS
HEALTHCHECK --interval=10s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- http://localhost/health || exit 1

CMD ["nginx", "-g", "daemon off;"]
