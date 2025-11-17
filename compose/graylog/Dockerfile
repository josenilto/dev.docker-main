# Use a imagem oficial do Graylog como base
FROM graylog/graylog:5.1

# Defina variáveis de ambiente
ENV GRAYLOG_NODE_ID_FILE=/etc/graylog/node-id
ENV GRAYLOG_PASSWORD_SECRET=thisIsASecretThatNeedsToBeChangedInProduction
ENV GRAYLOG_ROOT_PASSWORD_SHA2=8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918
ENV GRAYLOG_HTTP_BIND_ADDRESS=0.0.0.0:9000
ENV GRAYLOG_HTTP_PUBLISH_URI=http://127.0.0.1:9000
ENV GRAYLOG_ELASTICSEARCH_HOSTS=http://elasticsearch:9200
ENV GRAYLOG_MONGODB_URI=mongodb://mongodb:27017/graylog

# Crie diretórios para volumes
RUN mkdir -p /usr/share/graylog/data/journal \
    && mkdir -p /usr/share/graylog/data/config \
    && mkdir -p /usr/share/graylog/data/log

# Exponha as portas do Graylog
EXPOSE 9000
EXPOSE 514
EXPOSE 514/udp
EXPOSE 1514
EXPOSE 1514/udp
EXPOSE 5555
EXPOSE 5555/udp

# Volumes para persistência de dados
VOLUME ["/usr/share/graylog/data/journal"]
VOLUME ["/usr/share/graylog/data/config"]

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
  CMD curl --fail http://localhost:9000/api/system/liveness || exit 1

# Comando padrão
CMD ["graylog"]
