# Use a imagem oficial do InfluxDB como base
FROM influxdb:2.7-alpine

# Defina variáveis de ambiente
ENV INFLUXDB_DB=mydb
ENV INFLUXDB_ADMIN_USER=admin
ENV INFLUXDB_ADMIN_PASSWORD=admin
ENV INFLUXDB_HTTP_AUTH_ENABLED=true
ENV INFLUXDB_REPORTING_DISABLED=false

# Crie diretórios para volumes
RUN mkdir -p /var/lib/influxdb2 /etc/influxdb2

# Exponha a porta padrão do InfluxDB
EXPOSE 8086

# Volumes para persistência de dados
VOLUME ["/var/lib/influxdb2"]

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
  CMD wget --quiet --tries=1 --spider http://localhost:8086/health || exit 1

# Comando padrão para iniciar o InfluxDB
CMD ["influxd"]
