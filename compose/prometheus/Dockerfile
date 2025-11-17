# Use a imagem oficial do Prometheus como base
FROM prom/prometheus:latest

# Defina variáveis de ambiente
ENV PROMETHEUS_PORT=9090

# Crie diretórios para configuração e dados
RUN mkdir -p /etc/prometheus /prometheus

# Copie os arquivos de configuração do Prometheus
COPY config/ /etc/prometheus/

# Exponha a porta padrão do Prometheus
EXPOSE 9090

# Volumes para persistência de dados
VOLUME ["/prometheus"]

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
  CMD wget --quiet --tries=1 --spider http://localhost:9090/-/healthy || exit 1

# Comando para iniciar o Prometheus
CMD ["--config.file=/etc/prometheus/prometheus.yml", \
     "--storage.tsdb.path=/prometheus", \
     "--web.console.libraries=/usr/share/prometheus/console_libraries", \
     "--web.console.templates=/usr/share/prometheus/consoles"]
