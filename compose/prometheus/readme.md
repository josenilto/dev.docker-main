# Prometheus Dockerfile

## Descrição
Este Dockerfile configura um container com **Prometheus**, um sistema de monitoramento e alertas de código aberto especializado em métricas de série temporal.

## Características
- **Imagem Base:** Prometheus oficial (versão latest)
- **Porta:** 9090 (padrão do Prometheus)
- **Configuração:** Arquivo `prometheus.yml` pré-configurado
- **Alertas:** Arquivo `alerts.yml` com regras de alertas predefinidas
- **Health Check:** Verificação automática de saúde
- **Persistência:** Volume TSDB para armazenar séries temporais

## Como Usar

### 1. Construir a Imagem
```bash
docker build -t meu-prometheus .
```

### 2. Executar o Container
```bash
docker run -d \
  -p 9090:9090 \
  -v prometheus-storage:/prometheus \
  --name prometheus \
  meu-prometheus
```

### 3. Acessar o Prometheus
Abra seu navegador e acesse: `http://localhost:9090`

## Estrutura de Arquivos

```
prometheus/
├── Dockerfile
├── config/
│   ├── prometheus.yml      # Configuração principal
│   └── alerts.yml          # Regras de alertas
├── readme.md
```

## Arquivo de Configuração: prometheus.yml

### Seções Principais

#### 1. **Global Configuration**
```yaml
global:
  scrape_interval: 15s       # Intervalo padrão de coleta
  evaluation_interval: 15s   # Intervalo de avaliação de regras
  external_labels:
    monitor: 'prometheus-monitor'
```

#### 2. **Alerting**
```yaml
alerting:
  alertmanagers:
    - static_configs:
        - targets: []
```

#### 3. **Rule Files**
```yaml
rule_files:
  - '/etc/prometheus/alerts.yml'
```

#### 4. **Scrape Configs**

**Prometheus (Auto-monitoramento):**
- **Job:** prometheus
- **Alvo:** localhost:9090
- **Intervalo:** 15s (padrão)

**Node Exporter:**
- **Job:** node-exporter
- **Alvo:** node-exporter:9100
- **Intervalo:** 10s

**Grafana:**
- **Job:** grafana
- **Alvo:** grafana:3000
- **Intervalo:** 30s

**InfluxDB:**
- **Job:** influxdb
- **Alvo:** influxdb:8086
- **Intervalo:** 30s

**Docker:**
- **Job:** docker
- **Alvo:** docker-exporter:9323
- **Intervalo:** 30s

## Arquivo de Alertas: alerts.yml

### Alertas Configurados

#### 1. **HighCPUUsage** (⚠️ Warning)
- **Condição:** CPU > 80% por 5 minutos
- **Métrica:** `(100 - (avg(rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)) > 80`

#### 2. **HighMemoryUsage** (🔴 Critical)
- **Condição:** Memória > 90% por 5 minutos
- **Métrica:** `(1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100 > 90`

#### 3. **LowDiskSpace** (🔴 Critical)
- **Condição:** Disco < 10% disponível por 5 minutos
- **Métrica:** `(node_filesystem_avail_bytes / node_filesystem_size_bytes) * 100 < 10`

#### 4. **PrometheusDown** (🔴 Critical)
- **Condição:** Prometheus down por 1 minuto
- **Métrica:** `up{job="prometheus"} == 0`

#### 5. **TargetDown** (⚠️ Warning)
- **Condição:** Qualquer target down por 5 minutos
- **Métrica:** `up == 0`

## Variáveis de Ambiente

| Variável | Valor Padrão |
|----------|--------------|
| `PROMETHEUS_PORT` | 9090 |

## Portas

- **9090:** HTTP API e UI web do Prometheus

## Health Check

```bash
# Manual
curl http://localhost:9090/-/healthy

# Automático a cada 30s
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3
```

## Volumes

- **`/prometheus`:** Armazenamento TSDB das métricas (persistência)

## Docker Compose

### Exemplo Completo com Node Exporter:
```yaml
version: '3.8'

services:
  prometheus:
    build: ./prometheus
    ports:
      - "9090:9090"
    volumes:
      - prometheus-storage:/prometheus
    container_name: prometheus

  node-exporter:
    image: prom/node-exporter:latest
    ports:
      - "9100:9100"
    volumes:
      - /proc:/host/proc:ro
      - /sys:/host/sys:ro
    command:
      - '--path.procfs=/host/proc'
      - '--path.sysfs=/host/sys'
      - '--collector.filesystem.mount-points-exclude=^/(sys|proc|dev|host|etc)($$|/)'
    container_name: node-exporter

volumes:
  prometheus-storage:
```

Execute com:
```bash
docker-compose up -d
```

### Exemplo Completo com Grafana, InfluxDB e Prometheus:
```yaml
version: '3.8'

services:
  prometheus:
    build: ./prometheus
    ports:
      - "9090:9090"
    volumes:
      - prometheus-storage:/prometheus
    container_name: prometheus

  influxdb:
    build: ./influxdb
    ports:
      - "8086:8086"
    volumes:
      - influxdb-storage:/var/lib/influxdb2
    environment:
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
      - prometheus
      - influxdb
    container_name: grafana

  node-exporter:
    image: prom/node-exporter:latest
    ports:
      - "9100:9100"
    volumes:
      - /proc:/host/proc:ro
      - /sys:/host/sys:ro
    container_name: node-exporter

volumes:
  prometheus-storage:
  influxdb-storage:
  grafana-storage:
```

## Comandos Úteis

### Acessar o container:
```bash
docker exec -it prometheus /bin/sh
```

### Visualizar logs:
```bash
docker logs -f prometheus
```

### Verificar configuração:
```bash
docker exec prometheus promtool check config /etc/prometheus/prometheus.yml
```

### Verificar regras de alertas:
```bash
docker exec prometheus promtool check rules /etc/prometheus/alerts.yml
```

### Backup de dados:
```bash
docker cp prometheus:/prometheus ./backup-prometheus
```

### Restaurar dados:
```bash
docker cp ./backup-prometheus prometheus:/prometheus
```

### Testar PromQL:
```bash
# Via curl
curl 'http://localhost:9090/api/v1/query?query=up'

# Via navegador
http://localhost:9090/graph
```

## Query Exemplos (PromQL)

### Usar diretamente no Prometheus UI:

```promql
# Total de targets up
count(up)

# Uso de CPU por job
rate(node_cpu_seconds_total{mode="user"}[5m]) * 100

# Memória disponível
node_memory_MemAvailable_bytes

# Espaço em disco
node_filesystem_avail_bytes{fstype!="tmpfs"}

# Taxa de requisições HTTP
rate(prometheus_http_requests_total[5m])
```

## Integração com Grafana

1. Grafana já está pré-configurado no `datasource/datasource.yaml`
2. Ao executar o build, o Prometheus é automaticamente adicionado como datasource padrão
3. Crie dashboards usando as métricas disponíveis

## Segurança em Produção

⚠️ **Recomendações:**

1. **Limitar acesso ao Prometheus:**
```dockerfile
# Use proxy reverso (nginx, traefik)
```

2. **Autenticação básica:**
```yaml
# Via arquivo de configuração
global_auth_header: "Authorization: Basic user:pass"
```

3. **SSL/TLS:**
```dockerfile
# Adicionar certificados
COPY certs/ /etc/prometheus/certs/
```

4. **Limpeza de dados antigos:**
```bash
# Modificar retention no Dockerfile
CMD ["--storage.tsdb.retention.time=30d", ...]
```

## Troubleshooting

| Problema | Solução |
|----------|---------|
| Targets aparecem como RED | Verifique conectividade de rede e portas |
| Não há dados sendo coletados | Confirme que exporters estão rodando |
| Alertas não funcionam | Verifique sintaxe em `alerts.yml` com `promtool` |
| Alto uso de disco | Reduza `scrape_interval` ou aumente `retention` |
| Lentidão ao queryar | Considere usar long-term storage (Thanos) |

## Performance Tips

1. **Aumentar o intervalo de scrape** para reduzir carga:
```yaml
scrape_interval: 30s  # ao invés de 15s
```

2. **Limitar targets por job:**
```yaml
scrape_limit: 100
```

3. **Configurar retention policy:**
```bash
# 30 dias de dados
--storage.tsdb.retention.time=30d
```

## Referências

- [Documentação oficial Prometheus](https://prometheus.io/docs/)
- [PromQL Documentation](https://prometheus.io/docs/prometheus/latest/querying/basics/)
- [Alerting Overview](https://prometheus.io/docs/prometheus/latest/alerting/overview/)
- [Node Exporter](https://github.com/prometheus/node_exporter)
