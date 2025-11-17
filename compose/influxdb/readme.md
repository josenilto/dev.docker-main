# InfluxDB Dockerfile

## Descrição
Este Dockerfile configura um container com **InfluxDB 2.7**, um banco de dados de séries temporais de código aberto otimizado para armazenamento e análise de dados de tempo real.

## Características
- **Imagem Base:** InfluxDB 2.7 (Alpine Linux - mais leve)
- **Porta:** 8086 (padrão do InfluxDB)
- **Credenciais Padrão:**
  - Usuário: `admin`
  - Senha: `admin`
- **Autenticação:** Habilitada
- **Health Check:** Verificação automática de saúde a cada 30 segundos
- **Persistência:** Volume para armazenar dados do InfluxDB

## Como Usar

### 1. Construir a Imagem
```bash
docker build -t meu-influxdb .
```

### 2. Executar o Container
```bash
docker run -d \
  -p 8086:8086 \
  -v influxdb-storage:/var/lib/influxdb2 \
  --name influxdb \
  meu-influxdb
```

### 3. Acessar o InfluxDB
Abra seu navegador e acesse: `http://localhost:8086`

**Credenciais padrão:**
- Usuário: `admin`
- Senha: `admin`

## Variáveis de Ambiente

| Variável | Valor Padrão | Descrição |
|----------|--------------|-----------|
| `INFLUXDB_DB` | `mydb` | Banco de dados padrão |
| `INFLUXDB_ADMIN_USER` | `admin` | Usuário administrador |
| `INFLUXDB_ADMIN_PASSWORD` | `admin` | Senha do administrador |
| `INFLUXDB_HTTP_AUTH_ENABLED` | `true` | Ativa autenticação HTTP |
| `INFLUXDB_REPORTING_DISABLED` | `false` | Desabilita relatórios de uso |

## Portas

- **8086:** HTTP API (padrão para InfluxDB 2.x)

## Health Check

O container inclui verificação de saúde automática:
```bash
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3
```

Para verificar a saúde manualmente:
```bash
curl http://localhost:8086/health
```

## Persistência de Dados

Os dados são armazenados em volume Docker:
```bash
docker run -d \
  -p 8086:8086 \
  -v influxdb-storage:/var/lib/influxdb2 \
  --name influxdb \
  meu-influxdb
```

Para remover o volume (CUIDADO - deleta dados):
```bash
docker volume rm influxdb-storage
```

## Docker Compose

### Exemplo básico:
```yaml
version: '3.8'

services:
  influxdb:
    build: .
    ports:
      - "8086:8086"
    volumes:
      - influxdb-storage:/var/lib/influxdb2
    environment:
      - INFLUXDB_DB=mydb
      - INFLUXDB_ADMIN_USER=admin
      - INFLUXDB_ADMIN_PASSWORD=admin
    container_name: influxdb

volumes:
  influxdb-storage:
```

Execute com:
```bash
docker-compose up -d
```

### Exemplo com Grafana e InfluxDB:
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

volumes:
  influxdb-storage:
  grafana-storage:
```

## Comandos Úteis

### Conectar ao container e usar InfluxDB CLI:
```bash
docker exec -it influxdb influx
```

### Criar um banco de dados:
```bash
docker exec -it influxdb influx bucket create --name meu-bucket --org myorg
```

### Listar buckets:
```bash
docker exec -it influxdb influx bucket list
```

### Visualizar logs:
```bash
docker logs -f influxdb
```

### Backup dos dados:
```bash
docker exec influxdb influx backup /var/lib/influxdb2/backup
docker cp influxdb:/var/lib/influxdb2/backup ./backup-influxdb
```

### Restaurar dados:
```bash
docker cp ./backup-influxdb influxdb:/var/lib/influxdb2/backup
docker exec influxdb influx restore /var/lib/influxdb2/backup
```

## Integração com Grafana

Para conectar o InfluxDB com Grafana:

1. Acesse Grafana (`http://localhost:3000`)
2. Vá para **Configuration > Data Sources**
3. Clique em **Add data source**
4. Selecione **InfluxDB**
5. Configure:
   - **URL:** `http://influxdb:8086`
   - **Organization:** `myorg` (padrão)
   - **Token:** (gere um token no InfluxDB)
   - **Bucket:** `mybucket` (seu bucket)
6. Clique em **Save & Test**

## Integração com Telegraf (Coleta de Métricas)

Para coletar métricas do sistema:

```yaml
version: '3.8'

services:
  telegraf:
    image: telegraf:latest
    volumes:
      - ./telegraf.conf:/etc/telegraf/telegraf.conf:ro
      - /var/run/docker.sock:/var/run/docker.sock:ro
    depends_on:
      - influxdb
    container_name: telegraf

  influxdb:
    build: .
    ports:
      - "8086:8086"
    volumes:
      - influxdb-storage:/var/lib/influxdb2
    environment:
      - INFLUXDB_DB=mydb
      - INFLUXDB_ADMIN_USER=admin
      - INFLUXDB_ADMIN_PASSWORD=admin
    container_name: influxdb
```

## Segurança em Produção

⚠️ **Importante:** Para ambientes de produção:

1. **Altere as credenciais padrão:**
```bash
docker run -d \
  -p 8086:8086 \
  -e INFLUXDB_ADMIN_USER=seu_usuario \
  -e INFLUXDB_ADMIN_PASSWORD=sua_senha_forte \
  -v influxdb-storage:/var/lib/influxdb2 \
  meu-influxdb
```

2. **Use HTTPS:**
```bash
docker run -d \
  -p 8086:8086 \
  -v influxdb-storage:/var/lib/influxdb2 \
  -v /path/to/certs:/etc/influxdb2/certs:ro \
  meu-influxdb
```

3. **Implemente backup automático:**
```bash
# Adicionar cron job para backup diário
0 2 * * * docker exec influxdb influx backup /var/lib/influxdb2/backup-$(date +\%Y\%m\%d)
```

## Troubleshooting

| Problema | Solução |
|----------|---------|
| Não consegue acessar http://localhost:8086 | Verifique se o container está rodando: `docker ps` |
| Erro de autenticação | Verifique credenciais e se autenticação está habilitada |
| Container para após iniciar | Verifique logs: `docker logs influxdb` |
| Volume não persiste dados | Verifique permissões da pasta: `chmod 755 /var/lib/influxdb2` |
| Health check falhando | Aguarde mais tempo de inicialização (40s) |

## Versões Disponíveis

Você pode alterar a versão no Dockerfile:
- `influxdb:2.7-alpine` (recomendado - mais leve)
- `influxdb:2.6-alpine`
- `influxdb:2.7` (imagem completa)
- `influxdb:latest`

## Mais Informações

- [Documentação oficial do InfluxDB](https://docs.influxdata.com/)
- [InfluxDB 2.x API](https://docs.influxdata.com/influxdb/v2.7/api/)
- [CLI do InfluxDB](https://docs.influxdata.com/influxdb/v2.7/reference/cli/)
