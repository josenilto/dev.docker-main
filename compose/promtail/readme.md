# Promtail - Agente de Coleta de Logs

## Descrição
**Promtail** é o agente oficial do Grafana Loki para coleta e envio de logs. Ele monitora diretórios de log e envia os dados para Loki.

## Características
- Coleta de logs em tempo real
- Suporte a múltiplos jobs
- Filtragem e processamento de logs
- Suporte a volumes Docker
- Configuração flexível via YAML

## Como Usar

### 1. Arquivo de Configuração
```yaml
server:
  http_listen_port: 9080      # Porta de métricas
  grpc_listen_port: 0         # GRPC desabilitado

clients:
  - url: http://loki:3100/loki/api/v1/push  # URL do Loki

positions:
  filename: /tmp/positions.yaml  # Arquivo de posições

scrape_configs:
  - job_name: system
    static_configs:
      - targets: [localhost]
        labels:
          job: system
          __path__: /var/log/**/*log
```

### 2. Executar com Docker

**Simples:**
```bash
docker run -d \
  -v /var/log:/var/log:ro \
  -v ./promtail-config.yaml:/etc/promtail/config.yaml \
  --name promtail \
  grafana/promtail:latest \
  -config.file=/etc/promtail/config.yaml
```

**Com Docker Compose:**
```yaml
promtail:
  image: grafana/promtail:latest
  volumes:
    - /var/log:/var/log:ro
    - ./promtail-config.yaml:/etc/promtail/config.yaml:ro
  command: -config.file=/etc/promtail/config.yaml
  container_name: promtail
```

## Seções da Configuração

### Server
Define porta e configurações do servidor:
```yaml
server:
  http_listen_port: 9080      # Porta HTTP
  grpc_listen_port: 0         # 0 = desabilitado
  log_level: info             # debug, info, warn, error
```

### Clients
Define o endpoint do Loki:
```yaml
clients:
  - url: http://loki:3100/loki/api/v1/push
    tenant_id: acme          # (opcional) ID do tenant
    basic_auth:              # (opcional) Autenticação básica
      username: user
      password: pass
```

### Positions
Armazena a última posição lida em cada arquivo:
```yaml
positions:
  filename: /tmp/positions.yaml  # Arquivo de rastreamento
  sync_period: 10s               # Período de sincronização
```

### Scrape Configs
Define jobs de coleta:
```yaml
scrape_configs:
  - job_name: meu_job
    static_configs:
      - targets: [localhost]
        labels:
          job: meu_job
          env: production
          __path__: /var/log/app/*.log
```

## Labels e Filtragem

### Tipos de Labels
```yaml
static_labels:           # Labels estáticos
  service: myapp

dynamic_labels:          # Labels dinâmicos extraídos do log
  - name: level
    regex: 'level=(?P<level>\w+)'

pipeline_stages:        # Processamento do log
  - match:
      selector: '{job="app"}'
      pipeline:
        - regex:
            expression: '(?P<timestamp>\d+-\d+-\d+T\d+:\d+:\d+).*level=(?P<level>\w+)'
```

## Exemplos de Configurações

### Exemplo 1: Coleta de Logs de Sistema
```yaml
scrape_configs:
  - job_name: system
    static_configs:
      - targets: [localhost]
        labels:
          job: system
          __path__: /var/log/syslog
```

### Exemplo 2: Coleta com Relabel
```yaml
scrape_configs:
  - job_name: app
    static_configs:
      - targets: [localhost]
        labels:
          __path__: /var/log/app/*.log
    relabel_configs:
      - source_labels: [__path__]
        target_label: filename
      - source_labels: [__path__]
        regex: '/var/log/([^/]+)/.*'
        target_label: application
```

### Exemplo 3: Processamento de Pipeline
```yaml
scrape_configs:
  - job_name: docker
    docker: {}
    relabel_configs:
      - source_labels: ['__meta_docker_container_name']
        target_label: 'container'
    pipeline_stages:
      - docker: {}
      - regex:
          expression: '.*"log":"(?P<message>.*)".*'
```

## Suporte a Docker

### Descoberta Automática de Containers
```yaml
scrape_configs:
  - job_name: docker
    docker:
      host: unix:///var/run/docker.sock
    relabel_configs:
      - source_labels: ['__meta_docker_container_name']
        target_label: 'container'
      - source_labels: ['__meta_docker_container_image']
        target_label: 'image'
```

## Comandos Úteis

### Visualizar logs do Promtail:
```bash
docker logs -f promtail
```

### Testar configuração:
```bash
docker run --rm -v ./promtail-config.yaml:/etc/promtail/config.yaml \
  grafana/promtail:latest -config.file=/etc/promtail/config.yaml -verify-config
```

### Verificar métricas:
```bash
curl http://localhost:9080/metrics
```

### Verificar posições:
```bash
cat /tmp/positions.yaml
```

## Integração com Loki

Promtail envia logs para Loki via API:

```
┌──────────────────┐
│  Log Files       │
│  /var/log/app    │
└────────┬─────────┘
         │
         ▼
┌──────────────────┐
│    PROMTAIL      │ (coleta e processa)
└────────┬─────────┘
         │
         ▼
┌──────────────────────────────────────┐
│  LOKI                                │
│  http://loki:3100/loki/api/v1/push  │
└──────────────────────────────────────┘
         │
         ▼
┌──────────────────┐
│    GRAFANA       │ (visualiza com LogQL)
└──────────────────┘
```

## Troubleshooting

| Problema | Solução |
|----------|---------|
| Promtail não coleta logs | Verifique permissões de arquivo e caminho __path__ |
| Erro ao conectar Loki | Confirme URL e conectividade de rede |
| Logs duplicados | Verifique arquivo positions.yaml e caminhos __path__ |
| Alto uso de CPU | Reduza frequency de polling ou número de jobs |
| Posição não atualiza | Verifique permissões da pasta /tmp |

## Performance Tips

1. **Limitar número de jobs:**
   - Quanto menos jobs, melhor o desempenho

2. **Usar glob patterns eficientes:**
   ```yaml
   __path__: /var/log/app/*.log  # Bom
   __path__: /var/log/**/*log    # Pode ser lento
   ```

3. **Implementar batching:**
   ```yaml
   clients:
     - url: http://loki:3100/loki/api/v1/push
       batch_size: 1000
       batch_wait_time: 100ms
   ```

## Segurança

### Autenticação Básica
```yaml
clients:
  - url: http://loki:3100/loki/api/v1/push
    basic_auth:
      username: promtail
      password: secret_password
```

### Bearer Token
```yaml
clients:
  - url: http://loki:3100/loki/api/v1/push
    bearer_token: seu_token_aqui
```

## Referências

- [Promtail Official Documentation](https://grafana.com/docs/loki/latest/clients/promtail/)
- [Scrape Configs](https://grafana.com/docs/loki/latest/clients/promtail/configuration/)
- [Grafana Loki](https://grafana.com/docs/loki/latest/)
