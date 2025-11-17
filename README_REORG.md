# Dev Docker Compose — Projeto

**Visão Geral**
- Este repositório contém um conjunto de definições Docker Compose para um ambiente de observabilidade e serviços de infraestrutura (Prometheus, Grafana, InfluxDB, Elasticsearch, MySQL, MongoDB, Node Exporter, entre outros).

**Objetivo:** fornecer um ambiente local pronto para testar integração entre serviços de monitoramento, logging e aplicações.

**Última atualização:** 17 de novembro de 2025

**Status atual (observado localmente):**
- Prometheus: 9090 (Healthy)
- Grafana: 3000
- InfluxDB: 8086 (Healthy)
- MySQL: 3306 (Healthy)
- MongoDB: 27017 (Healthy)
- Elasticsearch: 9200 (Healthy)
- Node Exporter: 9100
- Ubuntu (app container): 8081

**Nota:** Alguns serviços (Zabbix, Graylog, Loki) foram desabilitados temporariamente para facilitar o boot do ambiente — ver seção Troubleshooting.

**Visão rápida — comandos úteis**
```powershell
# Subir todos os serviços
docker-compose up -d

# Parar e remover containers (inclui --remove-orphans)
docker-compose down --remove-orphans

# Ver status
docker-compose ps

# Ver logs de um serviço
docker-compose logs grafana
```

**Pré-requisitos**
- Docker Engine instalado (Linux/Windows/Mac). Siga: https://docs.docker.com/engine/install/
- Docker Compose (integrado ao Docker Desktop ou como binário separado).

**Estrutura do projeto (resumida)**
- `compose/` — definições e Dockerfiles de serviços por pasta (e.g., `compose/grafana`, `compose/prometheus`, `compose/ubuntu-20.04`).
- `docker-compose.yml` — orquestra os serviços.
- `readme.md` — este arquivo (versão original).

**Serviços e portas expostas (padrão do compose)**
- Prometheus: `9090`
- Grafana: `3000` (user: `admin` / pass: `admin`)
- InfluxDB: `8086`
- MySQL: `3306`
- MongoDB: `27017`
- Elasticsearch: `9200`
- Node Exporter: `9100`
- Ubuntu app: `8081`

**Como usar (exemplo rápido)**
1. Clonar o repositório
```powershell
git clone <repo-url>
cd dev.docker-main
```
2. Subir o ambiente
```powershell
docker-compose up -d
```
3. Conferir se os serviços estão saudáveis
```powershell
docker-compose ps
```

**Provisionamento do Grafana**
- Os datasources são carregados via `compose/grafana/datasource/datasource.yaml`.

**Troubleshooting (principais problemas já encontrados)**
- Grafana: problemas com plugins incompatíveis. Solução aplicada: removidos plugins problemáticos do `Dockerfile` e `docker-compose.yml`.
- Ubuntu container: script `start-services.sh` provocava falha do Apache; temporariamente substituído por loop para manter o container ativo. Quando quiser, posso reativar e corrigir o start-script.
- Graylog / Loki / Zabbix: desabilitados temporariamente — se você precisar, posso isolar e corrigir cada serviço.

**Contribuição**
- Abra uma issue descrevendo o problema/feature.
- Envie um pull request com mudanças pequenas e testes quando aplicável.

**Referências**
- Docker: https://docs.docker.com/
- Prometheus: https://prometheus.io/
- Grafana: https://grafana.com/

---

Se quiser, posso:
- Substituir o `readme.md` original por esta versão reorganizada.
- Incluir um sumário (TOC) ou badges.
- Adicionar instruções passo-a-passo para instalação do Docker no seu SO.
