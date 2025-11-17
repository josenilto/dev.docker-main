#!/bin/bash
# Apache2 Status and Metrics Collection Script

# Get Apache2 extended status
get_apache_status() {
    local status_url="http://localhost/server-status?auto"
    
    echo "=== Apache2 Status ==="
    echo "Timestamp: $(date '+%Y-%m-%d %H:%M:%S')"
    echo ""
    
    # Fetch status
    if command -v curl &> /dev/null; then
        curl -s "$status_url" 2>/dev/null | while read line; do
            echo "$line"
        done
    else
        echo "curl not available"
    fi
}

# Parse and format Apache metrics
parse_apache_metrics() {
    echo "=== Apache2 Metrics ==="
    
    local status=$(curl -s "http://localhost/server-status?auto" 2>/dev/null)
    
    if [ -z "$status" ]; then
        echo "ERROR: Could not fetch Apache status"
        return 1
    fi
    
    # Extract metrics
    local total_accesses=$(echo "$status" | grep "Total Accesses" | awk '{print $NF}')
    local total_traffic=$(echo "$status" | grep "Total kBytes" | awk '{print $NF}')
    local uptime=$(echo "$status" | grep "Uptime" | awk '{print $NF}')
    local req_per_sec=$(echo "$status" | grep "Requests/sec" | awk '{print $NF}')
    local bytes_per_sec=$(echo "$status" | grep "Bytes/sec" | awk '{print $NF}')
    local workers=$(echo "$status" | grep "Busy workers" | awk '{print $NF}')
    local idle=$(echo "$status" | grep "Idle workers" | awk '{print $NF}')
    
    echo "Total Accesses: $total_accesses"
    echo "Total Traffic (KB): $total_traffic"
    echo "Uptime (seconds): $uptime"
    echo "Requests/sec: $req_per_sec"
    echo "Bytes/sec: $bytes_per_sec"
    echo "Busy Workers: $workers"
    echo "Idle Workers: $idle"
}

# Export metrics in Prometheus format
export_prometheus_format() {
    echo "=== Prometheus Metrics ==="
    
    local status=$(curl -s "http://localhost/server-status?auto" 2>/dev/null)
    
    if [ -z "$status" ]; then
        return 1
    fi
    
    # Extract and export in Prometheus format
    echo "# HELP apache2_total_accesses Total number of accesses"
    echo "# TYPE apache2_total_accesses counter"
    echo "$status" | grep "Total Accesses" | awk '{print "apache2_total_accesses " $NF}'
    
    echo "# HELP apache2_total_traffic Total traffic in kBytes"
    echo "# TYPE apache2_total_traffic counter"
    echo "$status" | grep "Total kBytes" | awk '{print "apache2_total_traffic " $NF}'
    
    echo "# HELP apache2_requests_per_sec Requests per second"
    echo "# TYPE apache2_requests_per_sec gauge"
    echo "$status" | grep "Requests/sec" | awk '{print "apache2_requests_per_sec " $NF}'
    
    echo "# HELP apache2_bytes_per_sec Bytes per second"
    echo "# TYPE apache2_bytes_per_sec gauge"
    echo "$status" | grep "Bytes/sec" | awk '{print "apache2_bytes_per_sec " $NF}'
    
    echo "# HELP apache2_busy_workers Number of busy workers"
    echo "# TYPE apache2_busy_workers gauge"
    echo "$status" | grep "Busy workers" | awk '{print "apache2_busy_workers " $NF}'
    
    echo "# HELP apache2_idle_workers Number of idle workers"
    echo "# TYPE apache2_idle_workers gauge"
    echo "$status" | grep "Idle workers" | awk '{print "apache2_idle_workers " $NF}'
}

# Main execution
case "$1" in
    "status")
        get_apache_status
        ;;
    "metrics")
        parse_apache_metrics
        ;;
    "prometheus")
        export_prometheus_format
        ;;
    *)
        echo "Usage: $0 {status|metrics|prometheus}"
        echo ""
        get_apache_status
        ;;
esac
