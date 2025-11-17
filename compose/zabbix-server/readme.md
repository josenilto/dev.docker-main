# 📊 Zabbix Server

## Visão Geral

Zabbix é uma plataforma de monitoramento de código aberto que fornece **monitoramento em tempo real** de infraestrutura, aplicações e serviços.

**Características:**
- ✅ Coleta de métricas de múltiplas fontes
- ✅ Dashboard customizável
- ✅ Sistema de alertas avançado
- ✅ Suporte para SNMP, IPMI, JMX
- ✅ API REST completa

---

## 🏗️ Arquitetura

### Componentes

```
┌─────────────────────────────────────────────┐
│         Zabbix Server (este container)      │
│  - Processa dados dos agentes               │
│  - Armazena em MySQL                        │
│  - Gera alertas                             │
│  - Executa ações                            │
└─────────────────────────────────────────────┘
         ↓                      ↓
    ┌─────────┐          ┌──────────┐
    │  MySQL  │          │  Frontend│
    │ 3306    │          │ 8080     │
    └─────────┘          └──────────┘
         ↓
┌─────────────────────────────────────────────┐
│  Zabbix Agents (em servidores monitorados)  │
└─────────────────────────────────────────────┘
```

### Fluxo de Dados

```
Zabbix Agent
    ↓
Coleta métricas
    ↓
Envia para Zabbix Server (porta 10051)
    ↓
Zabbix Server processa
    ↓
Armazena em MySQL
    ↓
Frontend Grafana/Zabbix Frontend visualiza
    ↓
Alertas acionam se limiares ultrapassados
```

---

## 📦 Dockerfile

### Base Image
```dockerfile
FROM zabbix/zabbix-server-mysql:latest
```

**Por que MySQL?**
- ✅ Suporte nativo do Zabbix
- ✅ Melhor performance que PostgreSQL para este uso
- ✅ Mais simples de configurar
- ✅ Comunidade maior

### Packages Instalados
```dockerfile
- curl       # Verificação de saúde
- wget       # Downloads
- net-tools  # Utilitários de rede
- iputils    # Ping e ferramentas
- telnet     # Testes de conectividade
- vim-tiny   # Editor leve
```

### Health Check
```dockerfile
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3
```

**Detalhes:**
- **interval=30s**: Verifica a cada 30 segundos
- **timeout=10s**: Aguarda 10 segundos antes de considerar falha
- **start-period=40s**: Aguarda 40 segundos antes de começar verificações
- **retries=3**: 3 falhas consecutivas = container unhealthy

---

## ⚙️ Configuração

### Arquivo: `config/zabbix_server.conf`

#### Parâmetros Principais

| Parâmetro | Valor | Descrição |
|-----------|-------|-----------|
| ServerName | Zabbix Server | Nome único do servidor |
| ListenPort | 10051 | Porta de escuta |
| Forks | 4 | Número de processos filhos |
| DBHost | mysql | Host do banco de dados |
| DBName | zabbix | Nome do banco |
| DBUser | zabbix | Usuário do banco |
| DBPort | 3306 | Porta MySQL |

#### Cache e Performance

| Parâmetro | Valor | Descrição |
|-----------|-------|-----------|
| CacheSize | 32M | Cache de valores |
| HistoryCacheSize | 16M | Cache de histórico |
| HistoryIndexCacheSize | 4M | Cache de índice |
| TrendCacheSize | 4M | Cache de tendências |
| TextLogCacheSize | 64M | Cache de logs de texto |

#### Limpeza de Dados

| Parâmetro | Valor | Descrição |
|-----------|-------|-----------|
| MaxHousekeeperDelete | 5000 | Máx itens deletados por ciclo |
| HousekeeperFrequency | 1 | Frequência de limpeza |

#### Logging

| Parâmetro | Valor | Descrição |
|-----------|-------|-----------|
| LogFile | /var/log/zabbix/zabbix_server.log | Caminho do log |
| LogFileSize | 10M | Tamanho máximo do log |
| DebugLevel | 3 | Nível de debug |

---

## 🚀 Como Usar

### 1. **Build da Imagem**

```bash
docker-compose build zabbix-server
```

### 2. **Iniciar o Container**

```bash
docker-compose up -d zabbix-server
```

### 3. **Verificar Logs**

```bash
docker-compose logs -f zabbix-server
```

### 4. **Verificar Status**

```bash
docker-compose ps zabbix-server
```

---

## 🔌 Conectividade

### Portas

| Porta | Protocolo | Descrição |
|-------|-----------|-----------|
| 10051 | TCP | Comunicação com agentes |
| 10050 | TCP | Porta padrão de agentes (optional) |

### Redes

- **monitoring-network**: Conexão com MySQL, Frontend, Prometheus

### Dependências

```
zabbix-server
    ↓
    └─→ mysql (DB)
    └─→ zabbix-frontend (UI)
    └─→ Agents (Monitoramento)
```

---

## 📊 Integrações

### Com Grafana

```
Zabbix Server
    ↓
MySQL (dados)
    ↓
Grafana (via plugin/datasource)
    ↓
Dashboards Personalizados
```

**Como configurar em Grafana:**
1. Settings → Data Sources
2. Add data source → Zabbix
3. URL: `http://zabbix-server:10051`
4. Configurar credenciais

### Com Prometheus

```
Zabbix Server
    ↓
Exporta métricas
    ↓
Prometheus scrape
    ↓
Grafana visualiza
```

---

## 🛠️ Troubleshooting

### Problema: Container não inicia

```bash
docker-compose logs zabbix-server
```

**Causas comuns:**
- ❌ MySQL não disponível
- ❌ Banco não inicializado
- ❌ Arquivo de config inválido

**Solução:**
```bash
docker-compose up -d mysql    # Inicie MySQL primeiro
docker-compose up -d zabbix-server
```

### Problema: Agents não conectam

**Verificar:**
```bash
docker-compose exec zabbix-server netstat -tuln | grep 10051
```

**Solução:**
```bash
# Verificar firewall
docker-compose logs zabbix-server | grep "refused"
```

### Problema: Performance lenta

**Aumentar cache:**
```bash
# Edite config/zabbix_server.conf
CacheSize=64M              # Aumentar
HistoryCacheSize=32M       # Aumentar
TrendCacheSize=8M          # Aumentar
```

**Reiniciar:**
```bash
docker-compose restart zabbix-server
```

### Problema: Disco cheio (logs grandes)

**Limpar logs antigos:**
```bash
docker-compose exec zabbix-server bash
# rm /var/log/zabbix/zabbix_server.log.* 2>/dev/null
```

---

## 📈 Monitoramento do Zabbix

### O que monitorar?

| Métrica | Alerta | Ação |
|---------|--------|------|
| CPU | > 80% | Notificar |
| Memória | > 85% | Notificar |
| Disco | > 90% | Notificar |
| Processos | Down | Restart |
| Conexões DB | > 80 | Notificar |

---

## 🔐 Segurança

### Melhores Práticas

✅ **Senhas**
- Use variáveis de ambiente
- Nunca commite senhas no git

✅ **Network**
- Isole em rede interna
- Use TLS para comunicação remota

✅ **Acesso**
- Firewall: apenas porta 10051
- Use credenciais forte para API

---

## 📚 Referências

- [Documentação Oficial Zabbix](https://www.zabbix.com/documentation)
- [Zabbix API](https://www.zabbix.com/documentation/current/manual/api)
- [MySQL Best Practices](https://www.zabbix.com/documentation/current/manual/installation/requirements)

---

## 🆘 Suporte

Para problemas específicos, consulte:
1. `docker-compose logs zabbix-server` - Logs do container
2. `/var/log/zabbix/zabbix_server.log` - Log interno (dentro do container)
3. `docker-compose exec zabbix-server bash` - Shell interativo
