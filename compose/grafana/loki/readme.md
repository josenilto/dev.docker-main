# Loki Dockerfile

## Descrição
Este Dockerfile configura um container com **Grafana Loki**, uma stack de logging distribuído inspirada no Prometheus e otimizada para logs.

## Características
- **Imagem Base:** Grafana Loki (versão latest)
- **Porta:** 3100 (padrão do Loki)
- **Armazenamento:** BoltDB + Filesystem
- **Autenticação:** Desabilitada (configure conforme necessário)
- **Health Check:** Verificação automática de saúde
- **Persistência:** Volume para armazenar chunks de logs

## Como Usar

### 1. Construir a Imagem
```bash
docker build -t meu-loki .
```

### 2. Executar o Container
```bash
docker run -d \
  -p 3100:3100 \
  -v loki-chunks:/loki/chunks \
  --name loki \
  meu-loki
```

### 3. Conectar com Grafana
1. Acesse Grafana: `http://localhost:3000`
2. Vá para **Configuration > Data Sources**
3. Clique em **Add data source**
4. Selecione **Loki**
5. Configure URL: `http://loki:3100`
6. Clique em **Save & Test**

## Arquivo de Configuração: loki-config.yaml

### Seções Principais

#### 1. **Auth (Autenticação)**
```yaml
auth_enabled: false  # Desabilitada por padrão
```

#### 2. **Ingester (Ingestão de Logs)**
```yaml
ingester:
  chunk_idle_period: 3m      # Período ocioso do chunk
  chunk_retain_period: 1m    # Período de retenção
  max_chunk_age: 1h          # Idade máxima do chunk
  chunk_encoding: snappy     # Compressão Snappy
```

#### 3. **Limits (Limites)**
```yaml
limits_config:
  ingestion_rate_mb: 10           # Taxa de ingestão 10MB/s
  ingestion_burst_size_mb: 20     # Burst até 20MB
```

#### 4. **Schema (Esquema de Dados)**
```yaml
schema_config:
  store: boltdb-shipper      # Armazenamento BoltDB
  object_store: filesystem   # Filesystem para chunks
```

#### 5. **Storage (Armazenamento)**
```yaml
storage_config:
  boltdb_shipper:
    directory: /loki/chunks   # Diretório de chunks
```

#### 6. **Server (Servidor)**
```yaml
server:
  http_listen_port: 3100
  log_level: info
```

## Portas

- **3100/TCP:** HTTP API e ingestion do Loki

## Volumes

- **`/loki/chunks`:** Armazenamento de chunks de logs (persistência)

## Variáveis de Ambiente

Você pode sobrescrever configurações via variáveis de ambiente:

```bash
docker run -d \
  -p 3100:3100 \
  -e LOKI_CONFIG_LOG_LEVEL=debug \
  meu-loki
```

## Docker Compose

### Exemplo com Loki isolado:
```yaml
version: '3.8'

services:
  loki:
    build: ./grafana/loki
    ports:
      - "3100:3100"
    volumes:
      - loki-chunks:/loki/chunks
    container_name: loki

volumes:
  loki-chunks:
```

### Exemplo com Grafana e Promtail:
```yaml
version: '3.8'

services:
  loki:
    build: ./grafana/loki
    ports:
      - "3100:3100"
    volumes:
      - loki-chunks:/loki/chunks
    container_name: loki

  promtail:
    image: grafana/promtail:latest
    volumes:
      - /var/log:/var/log:ro
      - ./compose/promtail/promtail-config.yaml:/etc/promtail/config.yaml:ro
    command: -config.file=/etc/promtail/config.yaml
    container_name: promtail

  grafana:
    build: ./compose/grafana
    ports:
      - "3000:3000"
    environment:
      - GF_SECURITY_ADMIN_PASSWORD=admin
    depends_on:
      - loki
    container_name: grafana

volumes:
  loki-chunks:
```

## Promtail - Agente de Coleta de Logs

Promtail é o agente que coleta logs e os envia para Loki.

### Configuração básica (promtail-config.yaml):
```yaml
server:
  http_listen_port: 9080
  grpc_listen_port: 0

clients:
  - url: http://loki:3100/loki/api/v1/push

scrape_configs:
  - job_name: system
    static_configs:
      - targets:
          - localhost
        labels:
          job: varlogs
          __path__: /var/log/*log

  - job_name: docker
    static_configs:
      - targets:
          - localhost
        labels:
          job: docker
          __path__: /var/lib/docker/containers/*/*-json.log
```

### Executar Promtail:
```bash
docker run -d \
  -v /var/log:/var/log:ro \
  -v ./compose/promtail/promtail-config.yaml:/etc/promtail/config.yaml \
  --name promtail \
  grafana/promtail:latest \
  -config.file=/etc/promtail/config.yaml
```

## Integração com Grafana

### 1. Adicionar Datasource Loki no Grafana

**Via UI:**
1. Grafana > Configuration > Data Sources
2. Clique em "Add data source"
3. Selecione "Loki"
4. URL: `http://loki:3100`
5. Clique "Save & Test"

**Via arquivo de provisionamento:**
```yaml
apiVersion: 1

datasources:
  - name: Loki
    type: loki
    access: proxy
    url: http://loki:3100
    isDefault: false
    editable: true
```

### 2. Criar Dashboard com Logs

1. Em Grafana, crie um novo dashboard
2. Adicione um painel
3. Selecione datasource "Loki"
4. Use LogQL para consultar logs:
   ```logql
   {job="varlogs"}
   {job="varlogs"} |= "error"
   ```

## LogQL - Linguagem de Query do Loki

### Exemplos de Queries

```logql
# Todos os logs de um job
{job="myjob"}

# Logs com filtro de conteúdo
{job="myjob"} |= "error"

# Logs sem a palavra específica
{job="myjob"} != "debug"

# Filtro regex
{job="myjob"} |~ ".*error.*"

# Múltiplos filtros
{job="myjob"} |= "error" |= "database"

# Métrica de taxa
rate({job="myjob"}[5m])

# Bytes processados
bytes_over_time({job="myjob"}[1h])
```

## Comandos Úteis

### Acessar logs do container:
```bash
docker logs -f loki
```

### Verificar saúde:
```bash
curl http://localhost:3100/ready
curl http://localhost:3100/metrics
```

### Backup de dados:
```bash
docker cp loki:/loki/chunks ./backup-loki
```

### Verificar série de rótulos:
```bash
curl 'http://localhost:3100/loki/api/v1/series?match={job=~".+"}'
```

## Performance Tips

1. **Aumentar limites de ingestão:**
```yaml
limits_config:
  ingestion_rate_mb: 50
  ingestion_burst_size_mb: 100
```

2. **Ativar caching:**
```yaml
query_range:
  cache_results: true
```

3. **Otimizar retention policy:**
```yaml
limits_config:
  retention_period: 720h  # 30 dias
```

## Troubleshooting

| Problema | Solução |
|----------|---------|
| Loki não inicia | Verifique permissões de volume: `chmod 755 /loki/chunks` |
| Logs não aparecem | Verifique se Promtail está rodando e conectado |
| Queries lentas | Aumentar cache, reduzir range de tempo |
| Alto uso de disco | Reduzir retention_period ou ingestion_rate_mb |
| Não consegue conectar Grafana | Verifique URL: `http://loki:3100` |

## Segurança em Produção

⚠️ **Recomendações:**

1. **Ativar autenticação:**
```yaml
auth_enabled: true
auth_providers:
  - type: basic
```

2. **Usar HTTPS:**
```yaml
server:
  http_tls_cert_file: /etc/loki/certs/tls.crt
  http_tls_key_file: /etc/loki/certs/tls.key
```

3. **Limitar acesso:**
```yaml
limits_config:
  ingestion_rate_mb: 5
  ingestion_burst_size_mb: 10
```

4. **Implementar retenção:**
```yaml
table_manager:
  enabled: true
  retention_enabled: true
  retention_deletes_enabled: true
```

## Referências

- [Documentação oficial Loki](https://grafana.com/docs/loki/latest/)
- [LogQL Documentation](https://grafana.com/docs/loki/latest/logql/)
- [Promtail Documentation](https://grafana.com/docs/loki/latest/clients/promtail/)
- [Grafana Logging Stack](https://grafana.com/docs/grafana/latest/datasources/loki/)
