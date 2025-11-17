# Zabbix Server Dockerfile
# Zabbix monitoring server with database support

FROM zabbix/zabbix-server-mysql:latest

# Metadata
LABEL maintainer="DevOps Team" \
      version="6.0" \
      description="Zabbix Server with MySQL support"

# Copy configuration files (will be read from volumes in docker-compose)
# The config is mounted as a volume to avoid permission issues

# Expose ports
EXPOSE 10051

# Default command
CMD ["/usr/sbin/zabbix_server", "-f"]
