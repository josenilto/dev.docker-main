# 🖥️ Ubuntu 20.04 with Apache2 & Monitoring

## 📋 Visão Geral

Container Ubuntu 20.04 com **Apache2** totalmente integrado com o stack de monitoramento:
- ✅ Apache2 HTTP Server
- ✅ Zabbix Agent (monitoramento)
- ✅ Prometheus Node Exporter (métricas)
- ✅ Promtail (logs para Loki)

---

## 🏗️ Arquitetura

```
┌─────────────────────────────────────┐
│   Ubuntu 20.04 Container            │
├─────────────────────────────────────┤
│ Apache2 (porta 80)                  │
│   ├─ Status Page                    │
│   ├─ PHP Support                    │
│   └─ Health Check                   │
├─────────────────────────────────────┤
│ Monitoring Agents                   │
│   ├─ Zabbix Agent (10050)          │
│   ├─ Node Exporter (9100)          │
│   └─ Promtail (logs)               │
└─────────────────────────────────────┘
        ↓
┌─────────────────────────────────────┐
│   Monitoring Stack                  │
├─────────────────────────────────────┤
│ Grafana      │ Zabbix   │ Loki    │
└─────────────────────────────────────┘
```

---

## 📦 O que está incluído

### Apache2
- ✅ HTTP Server
- ✅ PHP Support
- ✅ mod_status habilitado
- ✅ Compression (gzip)
- ✅ Security headers
- ✅ Cache control

### Monitoring Agents
- ✅ **Zabbix Agent** - Monitora sistema e Apache
- ✅ **Prometheus Node Exporter** - Métricas do sistema
- ✅ **Promtail** - Envia logs para Loki

### Scripts Customizados
- ✅ `collect-metrics.sh` - Agregador de métricas
- ✅ `apache2-status.sh` - Status do Apache
- ✅ `system-health.sh` - Health check do sistema

---

## 🔌 Portas Expostas

| Porta | Serviço | Descrição |
|-------|---------|-----------|
| 80 | Apache2 HTTP | Web server |
| 9100 | Prometheus Node Exporter | Métricas do sistema |
| 10050 | Zabbix Agent | Monitoramento Zabbix |

---

## 🚀 Como Usar

### 1. **Build da Imagem**

```bash
docker-compose build ubuntu-20-04
```

### 2. **Iniciar o Container**

```bash
docker-compose up -d ubuntu-20-04
```

### 3. **Verificar Status**

```bash
# Verificar container rodando
docker-compose ps ubuntu-20-04

# Ver logs
docker-compose logs -f ubuntu-20-04

# Acessar shell
docker-compose exec ubuntu-20-04 bash
```

---

## 🌐 Acessar Serviços

### Apache2 Web Server

```
URL: http://localhost:8081
Status: http://localhost:8081/status.php
```

### Prometheus Metrics

```
URL: http://localhost:9100/metrics
Porta: 9100
```

### Zabbix Agent

```
Host: localhost:10050
Configurado em: /etc/zabbix/zabbix_agentd.conf
```

---

## 📊 Monitoramento em Grafana

### 1. **Adicionar como Host em Zabbix**

```
Zabbix Frontend → Configuration → Hosts → Create host
Hostname: Ubuntu-20.04-Server
IP: localhost (ou IP do container)
Port: 10050
```

### 2. **Criar Dashboard em Grafana**

```
Grafana → + → Dashboard → Add panel
Datasource: Prometheus
Métrica: node_* (System metrics)
```

### 3. **Visualizar Logs em Grafana**

```
Grafana → Explore → Loki
Label Filters: {job="apache2-access", host="ubuntu-20-04"}
```

---

## 📈 Métricas Disponíveis

### Sistema (Node Exporter)
- `node_cpu_*` - CPU usage
- `node_memory_*` - Memory usage
- `node_disk_*` - Disk usage
- `node_network_*` - Network traffic
- `node_processes_*` - Process count
- `node_load*` - Load average

### Apache2
- `apache2_total_accesses` - Total de requisições
- `apache2_requests_per_sec` - Requisições por segundo
- `apache2_bytes_per_sec` - Bytes por segundo
- `apache2_busy_workers` - Workers ocupados
- `apache2_idle_workers` - Workers ociosos

### Logs (Loki)
- `apache2-access` - Access logs
- `apache2-error` - Error logs
- `system` - System logs
- `zabbix-agent` - Zabbix agent logs

---

## 🛠️ Troubleshooting

### Apache2 não inicia

```bash
# Verificar erros
docker-compose logs ubuntu-20-04 | grep apache

# Entrar no container e testar
docker-compose exec ubuntu-20-04 apache2ctl configtest

# Reiniciar
docker-compose restart ubuntu-20-04
```

### Status page retorna erro

```bash
# Verificar se mod_status está ativado
docker-compose exec ubuntu-20-04 a2enmod status

# Reiniciar Apache
docker-compose exec ubuntu-20-04 apache2ctl restart
```

### Zabbix Agent não conecta

```bash
# Verificar se está rodando
docker-compose exec ubuntu-20-04 systemctl status zabbix-agent

# Verificar conexão
docker-compose exec ubuntu-20-04 telnet localhost 10050

# Ver logs
docker-compose exec ubuntu-20-04 tail -f /var/log/zabbix/zabbix_agentd.log
```

### Prometheus não consegue scrape

```bash
# Verificar se node exporter está rodando
docker-compose exec ubuntu-20-04 pgrep -f node_exporter

# Testar conexão
docker-compose exec ubuntu-20-04 curl http://localhost:9100/metrics
```

---

## 🔧 Customização

### Alterar Hostname do Zabbix

Editar `/config/zabbix_agentd.conf`:
```
Hostname=Seu-Host-Name
```

### Adicionar conteúdo HTTP

Colocar arquivos em `./config/` e copiar para `/var/www/html/`

### Mudar porta do Apache

```yaml
# docker-compose.yml
ports:
  - "8082:80"  # Alterar para porta desejada
```

### Customizar coleta de logs

Editar `/config/promtail-config.yaml`:
```yaml
scrape_configs:
  - job_name: custom-app
    static_configs:
      - targets:
          - localhost
        labels:
          __path__: /var/log/seu-app.log
```

---

## 📚 Referências

- [Apache2 Documentation](https://httpd.apache.org/)
- [Zabbix Agent](https://www.zabbix.com/documentation/current/manual/config/items/itemtypes/zabbix_agent)
- [Prometheus Node Exporter](https://github.com/prometheus/node_exporter)
- [Promtail Documentation](https://grafana.com/docs/loki/latest/clients/promtail/)

---

## ✅ Checklist

- [x] Dockerfile com Apache2
- [x] Zabbix Agent instalado e configurado
- [x] Node Exporter instalado
- [x] Promtail configurado
- [x] Scripts de monitoramento
- [x] Health checks
- [x] Documentação completa

---

## 📞 Suporte

Para problemas:

1. Ver logs: `docker-compose logs ubuntu-20-04`
2. Acessar container: `docker-compose exec ubuntu-20-04 bash`
3. Executar health check: `docker-compose exec ubuntu-20-04 /usr/local/bin/system-health.sh`
4. Coletar métricas: `docker-compose exec ubuntu-20-04 /usr/local/bin/collect-metrics.sh`
