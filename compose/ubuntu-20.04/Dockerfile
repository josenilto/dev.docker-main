# Ubuntu 20.04 with Apache2, Monitoring Agents and System Tools
# Includes: Zabbix Agent, Prometheus Node Exporter, Promtail (Loki), Apache2

FROM ubuntu:20.04

# Prevent interactive prompts during build
ENV DEBIAN_FRONTEND=noninteractive \
    TZ=America/Sao_Paulo

# Metadata
LABEL maintainer="DevOps Team" \
      version="20.04" \
      description="Ubuntu 20.04 with Apache2 and Monitoring Agents"

# Update system and install base packages
RUN apt-get update && apt-get install -y --no-install-recommends \
    # System utilities
    curl \
    wget \
    net-tools \
    iputils-ping \
    telnet \
    vim-tiny \
    git \
    htop \
    tmux \
    unzip \
    # Apache2
    apache2 \
    apache2-utils \
    libapache2-mod-php \
    php \
    php-mysql \
    php-curl \
    php-json \
    # Zabbix Agent
    zabbix-agent \
    # Monitoring utilities
    sysstat \
    procps \
    # Promtail (Loki agent) dependencies
    ca-certificates \
    # Cleanup
    && rm -rf /var/lib/apt/lists/*

# ==================== APACHE2 CONFIGURATION ====================

# Enable necessary Apache modules
RUN a2enmod rewrite && \
    a2enmod headers && \
    a2enmod ssl && \
    a2enmod status && \
    a2enmod proxy && \
    a2enmod proxy_http

# Copy Apache configuration
COPY config/apache2.conf /etc/apache2/apache2.conf
COPY config/000-default.conf /etc/apache2/sites-available/000-default.conf
COPY config/apache2-status.conf /etc/apache2/mods-enabled/status.conf

# Create web root directory
RUN mkdir -p /var/www/html && \
    chown -R www-data:www-data /var/www/html && \
    chmod -R 755 /var/www/html

# Copy sample PHP files for health check
COPY config/index.php /var/www/html/index.php
COPY config/status.php /var/www/html/status.php
RUN chown www-data:www-data /var/www/html/*.php

# ==================== ZABBIX AGENT CONFIGURATION ====================

# Copy Zabbix agent configuration
COPY config/zabbix_agentd.conf /etc/zabbix/zabbix_agentd.conf

# Set permissions for Zabbix
RUN chown zabbix:zabbix /etc/zabbix/zabbix_agentd.conf && \
    chmod 644 /etc/zabbix/zabbix_agentd.conf && \
    mkdir -p /var/log/zabbix && \
    chown zabbix:zabbix /var/log/zabbix

# ==================== PROMTAIL CONFIGURATION (LOKI) ====================

# Create Promtail configuration directory (será adicionado depois se necessário)
RUN mkdir -p /etc/promtail

# ==================== PROMETHEUS NODE EXPORTER ====================

# Download and install Node Exporter
RUN mkdir -p /opt/node-exporter && \
    cd /opt/node-exporter && \
    wget https://github.com/prometheus/node_exporter/releases/download/v1.6.1/node_exporter-1.6.1.linux-amd64.tar.gz && \
    tar xzf node_exporter-1.6.1.linux-amd64.tar.gz && \
    mv node_exporter-1.6.1.linux-amd64/node_exporter /usr/local/bin/ && \
    chmod +x /usr/local/bin/node_exporter && \
    rm -rf node_exporter-1.6.1.linux-amd64*

# ==================== CUSTOM SCRIPTS ====================

# Copy monitoring scripts
COPY scripts/collect-metrics.sh /usr/local/bin/collect-metrics.sh
COPY scripts/apache2-status.sh /usr/local/bin/apache2-status.sh
COPY scripts/system-health.sh /usr/local/bin/system-health.sh
COPY scripts/start-services.sh /usr/local/bin/start-services.sh

# Make scripts executable
RUN chmod +x /usr/local/bin/collect-metrics.sh && \
    chmod +x /usr/local/bin/apache2-status.sh && \
    chmod +x /usr/local/bin/system-health.sh && \
    chmod +x /usr/local/bin/start-services.sh

# ==================== LOG CONFIGURATION ====================

# Create log directories
RUN mkdir -p /var/log/apache2 && \
    mkdir -p /var/log/monitoring && \
    chown www-data:www-data /var/log/apache2

# ==================== PORT EXPOSURE ====================

# Port 80: Apache2 HTTP
# Port 9100: Prometheus Node Exporter
# Port 10050: Zabbix Agent
EXPOSE 80 9100 10050

# ==================== HEALTH CHECK ====================

HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
    CMD curl -sf http://localhost/status.php || exit 1

# ==================== ENTRYPOINT ====================

# Set working directory
WORKDIR /var/www/html

# Just keep container running - services can be started manually
CMD ["/bin/bash", "-c", "while true; do sleep 3600; done"]
