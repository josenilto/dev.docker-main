# Dashboard Configuration - Grafana

## Descrição
Este arquivo contém a configuração de um **Dashboard de Monitoramento de Sistema** para o Grafana, integrado com **Prometheus** como fonte de dados.

## Estrutura do Dashboard

### Painéis Inclusos

#### 1. **CPU Usage** (Uso de CPU)
- **Tipo:** Gráfico de linha
- **Posição:** Canto superior esquerdo (12x8)
- **Métrica:** Percentual de uso de CPU em tempo real
- **Expressão PromQL:** `100 - (avg(rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)`
- **Unidade:** Porcentagem (%)

#### 2. **Memory Usage** (Uso de Memória)
- **Tipo:** Gráfico de linha
- **Posição:** Canto superior direito (12x8)
- **Métrica:** Percentual de memória utilizada
- **Expressão PromQL:** `(1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100`
- **Unidade:** Porcentagem (%)

#### 3. **Disk Usage** (Uso de Disco)
- **Tipo:** Gráfico Pizza (Piechart)
- **Posição:** Canto inferior esquerdo (12x8)
- **Métrica:** Espaço disponível em disco por dispositivo
- **Expressão PromQL:** `node_filesystem_avail_bytes{fstype!="tmpfs"}`
- **Unidade:** Bytes

#### 4. **Network Traffic** (Tráfego de Rede)
- **Tipo:** Gráfico de linha
- **Posição:** Canto inferior direito (12x8)
- **Métricas:** Tráfego recebido e transmitido por interface
- **Expressões PromQL:**
  - Recebimento: `rate(node_network_receive_bytes_total[5m])`
  - Transmissão: `rate(node_network_transmit_bytes_total[5m])`
- **Unidade:** Bytes por segundo (Bps)

## Configurações Gerais

| Configuração | Valor |
|-------------|-------|
| **Título** | System Monitoring Dashboard |
| **Descrição** | Dashboard para monitoramento de sistema e aplicações |
| **Tags** | monitoring, system, performance |
| **Timezone** | Browser |
| **Intervalo de Atualização** | 30 segundos |
| **Período de Tempo Padrão** | Últimas 6 horas |

## Variáveis de Template

### 1. **datasource**
- **Tipo:** Datasource
- **Valor Padrão:** prometheus
- **Descrição:** Seleção da fonte de dados (Prometheus)

### 2. **instance**
- **Tipo:** Query
- **Query:** `label_values(up, instance)`
- **Valor Padrão:** localhost:9090
- **Descrição:** Seleção da instância a monitorar

## Fonte de Dados (Datasource)

```json
{
  "name": "Prometheus",
  "type": "prometheus",
  "url": "http://prometheus:9090",
  "access": "proxy",
  "isDefault": true
}
```

**Pré-requisitos:**
- Prometheus deve estar rodando em `http://prometheus:9090`
- Node Exporter deve estar instalado para coletar métricas do sistema

## Alertas Configurados

### 1. **High CPU Usage** (CPU Muito Alta)
- **Condição:** CPU média < 30% (ociosidade)
- **Duração:** 5 minutos
- **Severidade:** ⚠️ Warning

### 2. **High Memory Usage** (Memória Crítica)
- **Condição:** Memória utilizada > 90%
- **Duração:** 5 minutos
- **Severidade:** 🔴 Critical

## Anotações

Este dashboard inclui anotações automáticas que exibem alertas do Prometheus:
- **Expressão:** `ALERTS{alertstate="firing"}`
- **Cor:** Vermelha (para alertas ativos)
- **Formato:** Nome do alerta
- **Intervalo:** 60 segundos

## Como Importar no Grafana

### Método 1: Via Interface Web
1. Abra Grafana em `http://localhost:3000`
2. Vá para **Home > Import**
3. Clique em **Upload JSON file**
4. Selecione `dashboard-config.json`
5. Configure o Datasource como **Prometheus**
6. Clique em **Import**

### Método 2: Via API REST
```bash
curl -X POST http://localhost:3000/api/dashboards/db \
  -H "Content-Type: application/json" \
  -d @dashboard-config.json
```

## Pré-requisitos

Para que o dashboard funcione corretamente, você precisa de:

1. **Grafana** - Rodando na porta 3000
2. **Prometheus** - Rodando em `http://prometheus:9090`
3. **Node Exporter** - Instalado na máquina a monitorar
4. **Métricas sendo coletadas** - Prometheus deve estar colhendo dados do Node Exporter

## Exemplo: Docker Compose Completo

```yaml
version: '3.8'

services:
  grafana:
    image: grafana/grafana:latest
    ports:
      - "3000:3000"
    environment:
      - GF_SECURITY_ADMIN_PASSWORD=admin
    volumes:
      - grafana-storage:/var/lib/grafana
      - ./dashboard/dashboard-config.json:/etc/grafana/provisioning/dashboards/dashboard-config.json

  prometheus:
    image: prom/prometheus:latest
    ports:
      - "9090:9090"
    volumes:
      - ./prometheus.yml:/etc/prometheus/prometheus.yml
      - prometheus-storage:/prometheus

  node-exporter:
    image: prom/node-exporter:latest
    ports:
      - "9100:9100"
    volumes:
      - /proc:/host/proc:ro
      - /sys:/host/sys:ro

volumes:
  grafana-storage:
  prometheus-storage:
```

## Customização

Para modificar o dashboard:

1. **Alterar o período de atualização:** Mude o valor de `"refresh"` (ex: "1m" para 1 minuto)
2. **Adicionar novos painéis:** Adicione objetos ao array `"panels"`
3. **Alterar cores:** Modifique a configuração de `"color"` em cada painel
4. **Ajustar alertas:** Modifique as condições em `"alerting.rules"`

## Troubleshooting

| Problema | Solução |
|----------|---------|
| Painéis mostram "No data" | Verifique se Prometheus está rodando e coletando dados |
| Datasource não encontrado | Confirme que o Prometheus está em `http://prometheus:9090` |
| Alertas não funcionam | Verifique se as expressões PromQL retornam dados |
| Instâncias não aparecem | Execute `label_values(up, instance)` no Prometheus para validar |

## UID do Dashboard

- **UID:** `system-monitoring-dashboard`
- **Versão:** 1

## Notas Importantes

- Este dashboard é uma configuração de exemplo e pode ser customizado conforme necessário
- As métricas dependem de Node Exporter estar instalado e configurado
- O intervalo de atualização (30s) pode impactar o desempenho; ajuste conforme necessário
- Em produção, altere sempre a senha padrão do Grafana
