FROM nginx:1.27-alpine

LABEL maintainer="Grupo Case 3 - LAB11 Projeto Cloud"
LABEL project="DermaPura Cosmeticos One-Page"
LABEL case="Case 3 - Cosmeticos e Higiene Pessoal"

ENV INSTANCE_LABEL="ec2-dermapura-01"

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY index.html /usr/share/nginx/html/index.html
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

RUN chmod +x /usr/local/bin/docker-entrypoint.sh

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1/health >/dev/null || exit 1

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["nginx", "-g", "daemon off;"]
