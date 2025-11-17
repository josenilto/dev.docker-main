# Datasources Configuration - Grafana

## Descrição
Este arquivo contém as configurações de fontes de dados (datasources) para o Grafana, incluindo **InfluxDB** e **Prometheus**, que serão carregadas automaticamente quando o container for iniciado.

## Arquivo de Configuração

### datasource.yaml

#### InfluxDB

```yaml
name: InfluxDB
type: influxdb
access: proxy
url: http://influxdb:8086
isDefault: false
```

**Configurações:**
- **name:** Nome da datasource no Grafana
- **type:** Tipo de datasource (influxdb)
- **access:** Tipo de acesso (proxy - conexão do servidor Grafana)
- **url:** URL do InfluxDB (http://influxdb:8086)
- **isDefault:** Não é a datasource padrão

**Parâmetros JSON:**
- **version:** `Flux` - Linguagem de query do InfluxDB 2.x
- **organization:** `myorg` - Organização padrão do InfluxDB
- **defaultBucket:** `mybucket` - Bucket padrão para queries
- **tlsSkipVerify:** `false` - Verifica certificado SSL

**Token:**
- **secureJsonData.token:** Token de autenticação do InfluxDB (deve ser fornecido)

#### Prometheus

```yaml
name: Prometheus
type: prometheus
access: proxy
url: http://prometheus:9090
isDefault: true
```

**Configurações:**
- **name:** Nome da datasource no Grafana
- **type:** Tipo de datasource (prometheus)
- **access:** Tipo de acesso (proxy)
- **url:** URL do Prometheus (http://prometheus:9090)
- **isDefault:** É a datasource padrão

**Parâmetros JSON:**
- **timeInterval:** `15s` - Intervalo padrão de scrape

## Como Configurar

### 1. Obter Token do InfluxDB

Para gerar um token válido no InfluxDB:

```bash
# Conectar ao container InfluxDB
docker exec -it influxdb influx

# Gerar um novo token
influx auth create --org myorg --description "Grafana Token" --all-access
```

Copie o token gerado e adicione em `secureJsonData.token`.

### 2. Atualizar o Dockerfile do Grafana

O Dockerfile já está configurado para copiar automaticamente os datasources:

```dockerfile
# Crie arquivo de provisionamento de datasource Prometheus
RUN echo 'apiVersion: 1\n\n\
datasources:\n\
  - name: Prometheus\n\
    type: prometheus\n\
    access: proxy\n\
    url: http://prometheus:9090\n\
    isDefault: true\n\
    editable: true' > /etc/grafana/provisioning/datasources/prometheus.yaml
```

### 3. Adicionar Arquivo de Provisionamento de Datasources

Atualize o Dockerfile para incluir:

```dockerfile
# Copie o arquivo de configuração de datasources
COPY datasource/datasource.yaml /etc/grafana/provisioning/datasources/
```

### 4. Executar o Build

```bash
docker build -t meu-grafana .
```

### 5. Executar com Docker Compose

```yaml
version: '3.8'

services:
  influxdb:
    build: ./influxdb
    ports:
      - "8086:8086"
    volumes:
      - influxdb-storage:/var/lib/influxdb2
    environment:
      - INFLUXDB_DB=mydb
      - INFLUXDB_ADMIN_USER=admin
      - INFLUXDB_ADMIN_PASSWORD=admin
    container_name: influxdb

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
      - influxdb
    container_name: grafana

  prometheus:
    image: prom/prometheus:latest
    ports:
      - "9090:9090"
    volumes:
      - ./prometheus.yml:/etc/prometheus/prometheus.yml
    container_name: prometheus

volumes:
  influxdb-storage:
  grafana-storage:
```

Execute com:
```bash
docker-compose up -d
```

## Variáveis de Ambiente para Datasources

Você pode personalizar os datasources usando variáveis de ambiente no Dockerfile:

```dockerfile
ENV GF_DATASOURCE_INFLUXDB_URL=http://influxdb:8086
ENV GF_DATASOURCE_PROMETHEUS_URL=http://prometheus:9090
```

## Persistência de Datasources

Os datasources são automaticamente salvos em:
- `/var/lib/grafana/datasources` (dentro do container)

Para fazer backup:
```bash
docker cp grafana:/var/lib/grafana/datasources ./backup-datasources
```

## Adicionando Novos Datasources

Para adicionar uma nova datasource (ex: Loki):

1. Edite `datasource.yaml`:
```json
{
  "name": "Loki",
  "type": "loki",
  "access": "proxy",
  "url": "http://loki:3100",
  "isDefault": false,
  "editable": true
}
```

2. Reconstrua o Dockerfile:
```bash
docker build -t meu-grafana .
```

## Troubleshooting

| Problema | Solução |
|----------|---------|
| InfluxDB datasource offline | Verifique se InfluxDB está rodando em http://influxdb:8086 |
| Token inválido | Gere um novo token no InfluxDB |
| Prometheus datasource não conecta | Verifique se Prometheus está em http://prometheus:9090 |
| Datasources não aparecem | Verifique logs: `docker logs grafana` |

## Comandos Úteis

### Testar conexão com InfluxDB via CLI:
```bash
curl -X GET http://localhost:8086/api/v2/buckets \
  -H "Authorization: Token seu_token_aqui"
```

### Testar conexão com Prometheus:
```bash
curl http://localhost:9090/api/v1/query?query=up
```

### Listar datasources via API Grafana:
```bash
curl -H "Authorization: Bearer seu_token_grafana" \
  http://localhost:3000/api/datasources
```

## Segurança

⚠️ **Importante:**
- Nunca commite tokens reais no git
- Use variáveis de ambiente para tokens em produção
- Altere as senhas padrão em ambientes de produção
- Considere usar .env files ou Docker secrets

Exemplo com .env:
```bash
# .env
INFLUXDB_TOKEN=seu_token_seguro_aqui
INFLUXDB_ORG=myorg
INFLUXDB_BUCKET=mybucket
```

```dockerfile
# Dockerfile
ARG INFLUXDB_TOKEN
ENV INFLUXDB_TOKEN=${INFLUXDB_TOKEN}
```

Build:
```bash
docker build --build-arg INFLUXDB_TOKEN=$(cat .env | grep INFLUXDB_TOKEN | cut -d '=' -f2) -t meu-grafana .
```

## Referências

- [Documentação Grafana Datasources](https://grafana.com/docs/grafana/latest/datasources/)
- [InfluxDB Grafana Plugin](https://grafana.com/grafana/plugins/influxdata-influxdb-datasource/)
- [Prometheus Grafana Plugin](https://grafana.com/grafana/plugins/prometheus/)
