#!/bin/bash
# Startup script for all monitoring services

set -e

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Starting Ubuntu 20.04 monitoring container..."

# ==================== APACHE2 ====================
echo "[$(date '+%Y-%m-%d %H:%M:%S')] Starting Apache2..."
apache2ctl start 2>/dev/null || apache2ctl restart 2>/dev/null

# Verify Apache2 is running
sleep 2
if pgrep -x "apache2" > /dev/null; then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] ✓ Apache2 started successfully"
else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] ✗ Apache2 failed to start"
fi

# ==================== ZABBIX AGENT ====================
echo "[$(date '+%Y-%m-%d %H:%M:%S')] Starting Zabbix Agent..."

# Ensure zabbix user has correct permissions
mkdir -p /var/run/zabbix
chown zabbix:zabbix /var/run/zabbix

# Start Zabbix agent
if systemctl is-active --quiet zabbix-agent; then
    systemctl restart zabbix-agent
else
    systemctl start zabbix-agent
fi

sleep 2
if systemctl is-active --quiet zabbix-agent; then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] ✓ Zabbix Agent started successfully"
else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] ✗ Zabbix Agent failed to start"
fi

# ==================== PROMETHEUS NODE EXPORTER ====================
echo "[$(date '+%Y-%m-%d %H:%M:%S')] Starting Prometheus Node Exporter..."

/usr/local/bin/node_exporter \
    --web.listen-address=:9100 \
    --web.telemetry-path=/metrics \
    --collector.filesystem.mount-points-exclude=^/(sys|proc|dev|host|etc)($$|/) \
    --collector.netclass.ignored-devices=^(veth.*|docker.*|br.*) \
    > /var/log/monitoring/node-exporter.log 2>&1 &

NODE_EXPORTER_PID=$!
sleep 2
if ps -p $NODE_EXPORTER_PID > /dev/null 2>&1; then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] ✓ Node Exporter started successfully (PID: $NODE_EXPORTER_PID)"
else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] ✗ Node Exporter failed to start"
fi

# ==================== PROMTAIL (LOKI) ====================
echo "[$(date '+%Y-%m-%d %H:%M:%S')] Starting Promtail (Loki agent)..."

/usr/local/bin/promtail \
    --config.file=/etc/promtail/config.yaml \
    --positions.filename=/tmp/promtail-positions.yaml \
    > /var/log/monitoring/promtail.log 2>&1 &

PROMTAIL_PID=$!
sleep 2
if ps -p $PROMTAIL_PID > /dev/null 2>&1; then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] ✓ Promtail started successfully (PID: $PROMTAIL_PID)"
else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] ✗ Promtail failed to start"
fi

# ==================== BACKGROUND MONITORING ====================
echo "[$(date '+%Y-%m-%d %H:%M:%S')] Starting background monitoring..."

# Create monitoring log directory if not exists
mkdir -p /var/log/monitoring

# Function to monitor services
monitor_services() {
    while true; do
        sleep 60
        
        # Check Apache2
        if ! pgrep -x "apache2" > /dev/null; then
            echo "[$(date '+%Y-%m-%d %H:%M:%S')] WARNING: Apache2 is not running, restarting..."
            apache2ctl start 2>/dev/null || apache2ctl restart 2>/dev/null
        fi
        
        # Check Zabbix Agent
        if ! systemctl is-active --quiet zabbix-agent; then
            echo "[$(date '+%Y-%m-%d %H:%M:%S')] WARNING: Zabbix Agent is not running, restarting..."
            systemctl start zabbix-agent
        fi
        
        # Check Node Exporter
        if ! ps -p $NODE_EXPORTER_PID > /dev/null 2>&1; then
            echo "[$(date '+%Y-%m-%d %H:%M:%S')] WARNING: Node Exporter is not running, restarting..."
            /usr/local/bin/node_exporter \
                --web.listen-address=:9100 \
                > /var/log/monitoring/node-exporter.log 2>&1 &
            NODE_EXPORTER_PID=$!
        fi
        
        # Check Promtail
        if ! ps -p $PROMTAIL_PID > /dev/null 2>&1; then
            echo "[$(date '+%Y-%m-%d %H:%M:%S')] WARNING: Promtail is not running, restarting..."
            /usr/local/bin/promtail \
                --config.file=/etc/promtail/config.yaml \
                > /var/log/monitoring/promtail.log 2>&1 &
            PROMTAIL_PID=$!
        fi
    done
}

# Start monitoring in background
monitor_services &
MONITOR_PID=$!

echo "[$(date '+%Y-%m-%d %H:%M:%S')] ✓ All services started successfully"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] Container ready for monitoring"
echo ""
echo "Available endpoints:"
echo "  - Apache2 HTTP: http://localhost:80"
echo "  - Status Page: http://localhost/status.php"
echo "  - Apache2 Status: http://localhost/server-status"
echo "  - Prometheus Metrics: http://localhost:9100/metrics"
echo "  - Zabbix Agent: localhost:10050"
echo ""

# Keep container running
tail -f /var/log/apache2/access.log 2>/dev/null &
wait
