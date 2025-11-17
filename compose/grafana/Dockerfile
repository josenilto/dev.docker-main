# Use a imagem oficial do Grafana como base
FROM grafana/grafana:latest

# Defina variáveis de ambiente
ENV GF_SECURITY_ADMIN_USER=admin
ENV GF_SECURITY_ADMIN_PASSWORD=admin
ENV GF_USERS_ALLOW_SIGN_UP=false
ENV GF_PATHS_PROVISIONING=/etc/grafana/provisioning
# Crie os diretórios necessários para provisionamento
RUN mkdir -p /etc/grafana/provisioning/dashboards \
    && mkdir -p /etc/grafana/provisioning/datasources

# Copie o arquivo de datasources
COPY datasource/datasource.yaml /etc/grafana/provisioning/datasources/

# Exponha a porta padrão do Grafana
EXPOSE 3000

# Volume para persistência de dados
VOLUME ["/var/lib/grafana"]

# Comando padrão para iniciar o Grafana
CMD [""]
