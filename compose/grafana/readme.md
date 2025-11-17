# Grafana Dockerfile

## Descrição
Este Dockerfile configura um container com **Grafana**, uma plataforma de visualização de dados de código aberto com suporte integrado para Loki, Prometheus, InfluxDB e Elasticsearch.

## Características
- **Imagem Base:** Grafana oficial (versão mais recente)
- **Porta:** 3000 (padrão do Grafana)
- **Credenciais Padrão:** 
  - Usuário: `admin`
  - Senha: `admin`
- **Plugins:** 
  - Grafana Piechart Panel
  - Elasticsearch Datasource Plugin
- **Datasources Integrados:**
  - Prometheus (padrão)
  - InfluxDB
  - Elasticsearch
  - Loki
- **Persistência:** Volume para armazenar dados do Grafana
- **Loki Local:** Stackd de logging integrado no projeto

## Como Usar

### 1. Construir a Imagem
```bash
docker build -t meu-grafana .
```

### 2. Executar o Container
```bash
docker run -d \
  -p 3000:3000 \
  -v grafana-storage:/var/lib/grafana \
  --name grafana \
  meu-grafana
```

### 3. Acessar o Grafana
Abra seu navegador e acesse: `http://localhost:3000`

**Credenciais padrão:**
- Usuário: `admin`
- Senha: `admin`

## Variáveis de Ambiente

| Variável | Valor Padrão | Descrição |
|----------|--------------|-----------|
| `GF_SECURITY_ADMIN_USER` | `admin` | Usuário administrador |
| `GF_SECURITY_ADMIN_PASSWORD` | `admin` | Senha do administrador |
| `GF_INSTALL_PLUGINS` | `grafana-piechart-panel,grafana-elasticsearch-datasource-plugin` | Plugins a instalar |
| `GF_USERS_ALLOW_SIGN_UP` | `false` | Permite registros de novos usuários |

## Datasources Pré-configurados

Os datasources abaixo são provisionados automaticamente:

### 1. **Prometheus** (Padrão)
- URL: `http://prometheus:9090`
- Tipo: Time Series
- Métricas do sistema e aplicações

### 2. **InfluxDB**
- URL: `http://influxdb:8086`
- Tipo: Time Series
- Suporte a Flux queries

### 3. **Elasticsearch**
- URL: `http://elasticsearch:9200`
- Tipo: Logs
- Para logs do Graylog

### 4. **Loki**
- URL: `http://loki:3100`
- Tipo: Logs
- Linguagem LogQL para queries

## Estrutura do Projeto Grafana

```
compose/grafana/
├── Dockerfile                  # Imagem Grafana customizada
├── dashboard/
│   ├── dashboard-config.json   # Dashboard System Monitoring
│   └── readme.md               # Documentação do dashboard
├── datasource/
│   ├── datasource.yaml         # Config de datasources
│   └── readme.md               # Documentação
├── loki/                        # Stack de logging Loki
│   ├── Dockerfile
│   ├── config/
│   │   └── loki-config.yaml
│   └── readme.md
└── readme.md                   # Este arquivo
```

## Plugins Instalados

| Plugin | Descrição |
|--------|-----------|
| `grafana-piechart-panel` | Visualização de gráficos em pizza |
| `grafana-elasticsearch-datasource-plugin` | Suporte para Elasticsearch |

## Personalização

Para alterar as credenciais ao executar o container:
```bash
docker run -d \
  -p 3000:3000 \
  -e GF_SECURITY_ADMIN_USER=novouser \
  -e GF_SECURITY_ADMIN_PASSWORD=suasenha \
  -v grafana-storage:/var/lib/grafana \
  --name grafana \
  meu-grafana
```

## Docker Compose

Para utilizar com Docker Compose:
```yaml
version: '3.8'

services:
  grafana:
    build: .
    ports:
      - "3000:3000"
    volumes:
      - grafana-storage:/var/lib/grafana
    environment:
      - GF_SECURITY_ADMIN_USER=admin
      - GF_SECURITY_ADMIN_PASSWORD=admin
    container_name: grafana

volumes:
  grafana-storage:
```

Então execute:
```bash
docker-compose up -d
```

## Notas Importantes
- Lembre-se de alterar a senha padrão em produção
- Os dados do Grafana são persistentes através do volume
- Para remover o container: `docker rm -f grafana`
- Para remover o volume: `docker volume rm grafana-storage`
