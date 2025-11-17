#!/bin/bash
# Metrics Collection Script for all monitoring systems

# Collect and aggregate metrics for:
# - Apache2 (via mod_status)
# - System metrics (CPU, Memory, Disk)
# - Zabbix metrics
# - Prometheus metrics

TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
LOG_DIR="/var/log/monitoring"
METRICS_FILE="$LOG_DIR/metrics-$(date '+%Y%m%d-%H%M%S').json"

# Ensure log directory exists
mkdir -p "$LOG_DIR"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Collecting metrics..."

# Function to get Apache2 metrics
get_apache_metrics() {
    local status=$(curl -s "http://localhost/server-status?auto" 2>/dev/null)
    
    if [ -z "$status" ]; then
        echo "{\"apache2\": {\"error\": \"Could not fetch Apache status\"}}"
        return
    fi
    
    echo "{\"apache2\": {"
    echo "$status" | grep "Total Accesses" | awk '{print "\"total_accesses\": " $NF ","}'
    echo "$status" | grep "Total kBytes" | awk '{print "\"total_traffic_kb\": " $NF ","}'
    echo "$status" | grep "Requests/sec" | awk '{print "\"requests_per_sec\": \"" $NF "\","}'
    echo "$status" | grep "Bytes/sec" | awk '{print "\"bytes_per_sec\": \"" $NF "\","}'
    echo "$status" | grep "Busy workers" | awk '{print "\"busy_workers\": " $NF ","}'
    echo "$status" | grep "Idle workers" | awk '{print "\"idle_workers\": " $NF}'
    echo "}}"
}

# Function to get system metrics
get_system_metrics() {
    local mem=$(free | awk 'NR==2{printf("%.1f", $3/$2 * 100.0)}')
    local cpu=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1)
    local disk=$(df / | awk 'NR==2{print $5}' | cut -d'%' -f1)
    local uptime=$(uptime -s)
    
    echo "{\"system\": {"
    echo "\"cpu_usage_percent\": $cpu,"
    echo "\"memory_usage_percent\": $mem,"
    echo "\"disk_usage_percent\": $disk,"
    echo "\"uptime_since\": \"$uptime\""
    echo "}}"
}

# Function to get Zabbix agent status
get_zabbix_status() {
    if systemctl is-active --quiet zabbix-agent; then
        echo "{\"zabbix\": {\"status\": \"running\", \"port\": 10050}}"
    else
        echo "{\"zabbix\": {\"status\": \"stopped\"}}"
    fi
}

# Function to get Node Exporter status
get_node_exporter_status() {
    if pgrep -f node_exporter > /dev/null; then
        echo "{\"node_exporter\": {\"status\": \"running\", \"port\": 9100}}"
    else
        echo "{\"node_exporter\": {\"status\": \"stopped\"}}"
    fi
}

# Function to get Promtail status
get_promtail_status() {
    if pgrep -f promtail > /dev/null; then
        echo "{\"promtail\": {\"status\": \"running\"}}"
    else
        echo "{\"promtail\": {\"status\": \"stopped\"}}"
    fi
}

# Collect all metrics
{
    echo "{"
    echo "\"timestamp\": \"$TIMESTAMP\","
    echo "\"hostname\": \"$(hostname)\","
    get_apache_metrics | tr -d '\n' | sed 's/^,//' && echo ","
    get_system_metrics | tr -d '\n' && echo ","
    echo "\"services\": {"
    get_zabbix_status | tr -d '\n' && echo ","
    get_node_exporter_status | tr -d '\n' && echo ","
    get_promtail_status | tr -d '\n'
    echo "}"
    echo "}"
} > "$METRICS_FILE"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Metrics saved to $METRICS_FILE"
echo "Metrics collected:"
cat "$METRICS_FILE"
