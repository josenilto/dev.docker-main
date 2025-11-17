# Graylog Dockerfile

## Descrição
Este Dockerfile configura um container com **Graylog**, uma plataforma de gerenciamento de logs de código aberto centralizada.

## Características
- **Imagem Base:** Graylog 5.1 oficial
- **Portas:** 
  - 9000 (Web UI)
  - 514/TCP e UDP (Syslog)
  - 1514/TCP e UDP (GELF)
  - 5555/TCP e UDP (Raw/Plaintext)
- **Credenciais Padrão:**
  - Usuário: `admin`
  - Senha: `admin` (SHA2: 8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918)
- **Dependências:** MongoDB e Elasticsearch
- **Persistência:** Volumes para journal e dados de configuração

## Pré-requisitos

Graylog requer dois serviços rodando:
1. **MongoDB** - Banco de dados para configurações e metadados
2. **Elasticsearch** - Engine de busca para armazenamento e indexação de logs

## Como Usar

### 1. Construir a Imagem
```bash
docker build -t meu-graylog .
```

### 2. Executar com Docker Compose (recomendado)
```yaml
version: '3.8'

services:
  mongodb:
    image: mongo:5.0
    volumes:
      - mongo-data:/data/db
    container_name: mongodb

  elasticsearch:
    image: docker.elastic.co/elasticsearch/elasticsearch:7.17.0
    environment:
      - discovery.type=single-node
      - xpack.security.enabled=false
    volumes:
      - elasticsearch-data:/usr/share/elasticsearch/data
    container_name: elasticsearch

  graylog:
    build: ./graylog
    ports:
      - "9000:9000"
      - "514:514"
      - "514:514/udp"
      - "1514:1514"
      - "1514:1514/udp"
      - "5555:5555"
      - "5555:5555/udp"
    volumes:
      - graylog-journal:/usr/share/graylog/data/journal
      - graylog-config:/usr/share/graylog/data/config
    environment:
      - GRAYLOG_ELASTICSEARCH_HOSTS=http://elasticsearch:9200
      - GRAYLOG_MONGODB_URI=mongodb://mongodb:27017/graylog
    depends_on:
      - mongodb
      - elasticsearch
    container_name: graylog

volumes:
  mongo-data:
  elasticsearch-data:
  graylog-journal:
  graylog-config:
```

Execute com:
```bash
docker-compose up -d
```

### 3. Acessar o Graylog
Abra seu navegador e acesse: `http://localhost:9000`

**Credenciais padrão:**
- Usuário: `admin`
- Senha: `admin`

## Variáveis de Ambiente

| Variável | Valor Padrão | Descrição |
|----------|--------------|-----------|
| `GRAYLOG_NODE_ID_FILE` | `/etc/graylog/node-id` | Arquivo de ID do node |
| `GRAYLOG_PASSWORD_SECRET` | `thisIsASecretThatNeedsToBeChangedInProduction` | Chave secreta (MUDE EM PRODUÇÃO) |
| `GRAYLOG_ROOT_PASSWORD_SHA2` | `8c6976...` | SHA2 da senha admin (padrão: "admin") |
| `GRAYLOG_HTTP_BIND_ADDRESS` | `0.0.0.0:9000` | Endereço de bind da web UI |
| `GRAYLOG_HTTP_PUBLISH_URI` | `http://127.0.0.1:9000` | URI publicada externamente |
| `GRAYLOG_ELASTICSEARCH_HOSTS` | `http://elasticsearch:9200` | Host do Elasticsearch |
| `GRAYLOG_MONGODB_URI` | `mongodb://mongodb:27017/graylog` | URI do MongoDB |

## Portas

- **9000/TCP:** Interface Web (HTTP)
- **514/TCP e UDP:** Syslog
- **1514/TCP e UDP:** GELF (Graylog Extended Log Format)
- **5555/TCP e UDP:** Raw/Plaintext

## Inputs Disponíveis

### Syslog (porta 514)
Para enviar logs via syslog:
```bash
echo "<34>Oct 11 22:14:15 myhostname tag: message" | nc -w 0 -u localhost 514
```

### GELF (porta 1514)
Para enviar logs em formato GELF:
```bash
echo '{"version":"1.1","host":"example.com","short_message":"test","full_message":"test message","timestamp":'$(date +%s)',"level":1,"facility":"test"}' | nc -w 0 -u localhost 1514
```

### Raw/Plaintext (porta 5555)
Para enviar logs em texto simples:
```bash
echo "Test log message" | nc -w 0 localhost 5555
```

## Docker Compose Completo com Grafana, Prometheus, InfluxDB e Graylog

```yaml
version: '3.8'

services:
  # --- Monitoring Stack ---
  prometheus:
    build: ./prometheus
    ports:
      - "9090:9090"
    volumes:
      - prometheus-storage:/prometheus
    networks:
      - monitoring-network
    restart: unless-stopped

  influxdb:
    build: ./influxdb
    ports:
      - "8086:8086"
    volumes:
      - influxdb-storage:/var/lib/influxdb2
    environment:
      - INFLUXDB_ADMIN_USER=admin
      - INFLUXDB_ADMIN_PASSWORD=admin
    networks:
      - monitoring-network
    restart: unless-stopped

  grafana:
    build: ./grafana
    ports:
      - "3000:3000"
    volumes:
      - grafana-storage:/var/lib/grafana
    environment:
      - GF_SECURITY_ADMIN_USER=admin
      - GF_SECURITY_ADMIN_PASSWORD=admin
    depends_on:
      - prometheus
      - influxdb
    networks:
      - monitoring-network
    restart: unless-stopped

  node-exporter:
    image: prom/node-exporter:latest
    ports:
      - "9100:9100"
    volumes:
      - /proc:/host/proc:ro
      - /sys:/host/sys:ro
    networks:
      - monitoring-network
    restart: unless-stopped

  # --- Logging Stack ---
  mongodb:
    image: mongo:5.0
    volumes:
      - mongo-data:/data/db
    networks:
      - logging-network
    restart: unless-stopped

  elasticsearch:
    image: docker.elastic.co/elasticsearch/elasticsearch:7.17.0
    environment:
      - discovery.type=single-node
      - xpack.security.enabled=false
    volumes:
      - elasticsearch-data:/usr/share/elasticsearch/data
    networks:
      - logging-network
    restart: unless-stopped

  graylog:
    build: ./graylog
    ports:
      - "9000:9000"
      - "514:514"
      - "514:514/udp"
      - "1514:1514"
      - "1514:1514/udp"
      - "5555:5555"
      - "5555:5555/udp"
    volumes:
      - graylog-journal:/usr/share/graylog/data/journal
      - graylog-config:/usr/share/graylog/data/config
    environment:
      - GRAYLOG_ELASTICSEARCH_HOSTS=http://elasticsearch:9200
      - GRAYLOG_MONGODB_URI=mongodb://mongodb:27017/graylog
      - GRAYLOG_PASSWORD_SECRET=changemechangemechangemechangeme
    depends_on:
      - mongodb
      - elasticsearch
    networks:
      - logging-network
    restart: unless-stopped

networks:
  monitoring-network:
    driver: bridge
  logging-network:
    driver: bridge

volumes:
  prometheus-storage:
  influxdb-storage:
  grafana-storage:
  mongo-data:
  elasticsearch-data:
  graylog-journal:
  graylog-config:
```

## Configuração de Inputs no Graylog

### Via Web UI:

1. Acesse `http://localhost:9000`
2. Vá para **System > Inputs**
3. Clique em **Select input** e escolha:
   - **Syslog UDP** - porta 514
   - **GELF UDP** - porta 1514
   - **Raw/Plaintext TCP** - porta 5555

### Via API:

```bash
# Criar input GELF UDP
curl -X POST http://localhost:9000/api/system/inputs \
  -H "Content-Type: application/json" \
  -u admin:admin \
  -d '{
    "type": "org.graylog2.inputs.gelf.udp.GELFUDPInput",
    "title": "GELF UDP",
    "global": true,
    "configuration": {
      "recv_buffer_size": 262144,
      "bind_address": "0.0.0.0",
      "port": 1514
    }
  }'
```

## Criar Alertas no Graylog

1. Vá para **Alerts > Event Definitions**
2. Clique em **Create Event Definition**
3. Configure as condições de alerta
4. Defina notificações (email, Slack, etc.)

## Integração com Grafana

Para visualizar logs do Graylog no Grafana:

1. Instale o plugin Grafana para Elasticsearch:
```bash
docker exec grafana grafana-cli plugins install grafana-elasticsearch-datasource
docker restart grafana
```

2. Adicione Elasticsearch como datasource em Grafana:
   - **URL:** `http://elasticsearch:9200`
   - **Index:** `graylog_*`

## Segurança em Produção

⚠️ **Importante - MUDE ESTAS CONFIGURAÇÕES:**

1. **Altere a senha admin:**
```bash
# Gere novo SHA2
echo -n "sua_nova_senha" | sha256sum

# Use em docker-compose ou Dockerfile
environment:
  - GRAYLOG_ROOT_PASSWORD_SHA2=novo_hash_aqui
```

2. **Altere o PASSWORD_SECRET:**
```bash
# Gere novo secret (pelo menos 64 caracteres)
openssl rand -base64 32

environment:
  - GRAYLOG_PASSWORD_SECRET=novo_secret_aqui
```

3. **Ative SSL/TLS:**
```yaml
environment:
  - GRAYLOG_HTTP_ENABLE_TLS=true
  - GRAYLOG_HTTP_TLS_CERT_FILE=/etc/graylog/certs/cert.pem
  - GRAYLOG_HTTP_TLS_KEY_FILE=/etc/graylog/certs/key.pem
```

4. **Configure autenticação LDAP/AD** (opcional)

## Troubleshooting

| Problema | Solução |
|----------|---------|
| Graylog não inicia | Verifique se MongoDB e Elasticsearch estão rodando |
| Interface lenta | Aumente heap memory do Elasticsearch |
| Logs não aparecem | Configure inputs em System > Inputs |
| Elasticsearch down | Verifique permissões de volume e espaço em disco |
| Autenticação falha | Verifique PASSWORD_SECRET e ROOT_PASSWORD_SHA2 |

## Comandos Úteis

### Visualizar logs do container:
```bash
docker logs -f graylog
```

### Acessar CLI do Graylog:
```bash
docker exec -it graylog graylog-cli
```

### Verificar status:
```bash
curl http://localhost:9000/api/system/health
```

### Listar inputs:
```bash
curl -u admin:admin http://localhost:9000/api/system/inputs
```

### Limpar índices de Elasticsearch:
```bash
curl -X DELETE "localhost:9200/graylog_*"
```

## Referências

- [Documentação oficial Graylog](https://docs.graylog.org/)
- [Graylog Docker Hub](https://hub.docker.com/r/graylog/graylog)
- [GELF Specification](https://docs.graylog.org/en/latest/pages/gelf.html)
- [Elasticsearch Documentation](https://www.elastic.co/guide/en/elasticsearch/reference/7.17/index.html)
