# Use a imagem oficial do Loki como base
FROM grafana/loki:latest

# Crie diretórios para configuração
RUN mkdir -p /etc/loki /loki/chunks

# Copie arquivo de configuração do Loki
COPY config/loki-config.yaml /etc/loki/loki-config.yaml

# Exponha a porta padrão do Loki
EXPOSE 3100

# Volumes para persistência
VOLUME ["/loki/chunks"]

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=3 \
  CMD wget --quiet --tries=1 --spider http://localhost:3100/ready || exit 1

# Comando para iniciar o Loki
CMD ["-config.file=/etc/loki/loki-config.yaml"]
