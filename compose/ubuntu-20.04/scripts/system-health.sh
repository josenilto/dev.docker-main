#!/bin/bash
# System Health Check Script

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "=== System Health Report ==="
echo "Timestamp: $(date '+%Y-%m-%d %H:%M:%S')"
echo ""

# ==================== CPU ====================
echo "📊 CPU Information:"
cpu_cores=$(nproc)
cpu_load=$(uptime | awk -F'load average:' '{print $2}')
echo "  Cores: $cpu_cores"
echo "  Load Average: $cpu_load"

# Calculate CPU usage percentage
cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1)
echo "  Usage: ${cpu_usage}%"

# ==================== MEMORY ====================
echo ""
echo "💾 Memory Information:"
mem_info=$(free -h | awk 'NR==2{print "  Total: " $2 "\n  Used: " $3 "\n  Available: " $7}')
echo "$mem_info"

mem_percent=$(free | awk 'NR==2{printf("%.1f", $3/$2 * 100.0)}')
echo "  Usage: ${mem_percent}%"

# ==================== DISK ====================
echo ""
echo "💿 Disk Information:"
df_info=$(df -h / | awk 'NR==2{print "  Total: " $2 "\n  Used: " $3 "\n  Available: " $4}')
echo "$df_info"

disk_percent=$(df / | awk 'NR==2{print $5}')
echo "  Usage: $disk_percent"

# ==================== UPTIME ====================
echo ""
echo "⏱️  System Uptime:"
uptime_info=$(uptime -p)
echo "  $uptime_info"

# ==================== NETWORK ====================
echo ""
echo "🌐 Network Information:"
hostname=$(hostname)
echo "  Hostname: $hostname"

# Get IP address
ip_address=$(hostname -I | awk '{print $1}')
echo "  IP Address: $ip_address"

# Network stats
netstat_info=$(netstat -i 2>/dev/null | awk 'NR==2{print "  RX Packets: " $2 "\n  TX Packets: " $6}' || echo "  N/A")
echo "$netstat_info"

# ==================== RUNNING PROCESSES ====================
echo ""
echo "🔄 Key Processes:"
processes=("apache2" "zabbix_agentd" "node_exporter" "promtail" "sshd")

for process in "${processes[@]}"; do
    if pgrep -x "$process" > /dev/null; then
        echo -e "  ${GREEN}✓${NC} $process"
    else
        echo -e "  ${RED}✗${NC} $process"
    fi
done

# ==================== SERVICES STATUS ====================
echo ""
echo "🔧 Service Status:"
services=("apache2" "zabbix-agent" "ssh")

for service in "${services[@]}"; do
    if systemctl is-active --quiet "$service" 2>/dev/null; then
        echo -e "  ${GREEN}✓${NC} $service"
    else
        echo -e "  ${RED}✗${NC} $service"
    fi
done

# ==================== LOG FILES ====================
echo ""
echo "📋 Recent Log Entries:"

# Apache2 errors
apache_errors=$(tail -n 3 /var/log/apache2/error.log 2>/dev/null | wc -l)
echo "  Apache2 Error Logs: $apache_errors recent entries"

# System logs
syslog_errors=$(tail -n 3 /var/log/syslog 2>/dev/null | grep -i error | wc -l)
echo "  System Errors: $syslog_errors recent entries"

# ==================== DISK I/O ====================
echo ""
echo "📈 Disk I/O (if iostat available):"
if command -v iostat &> /dev/null; then
    iostat -dx 1 1 2>/dev/null | tail -n +3 | head -1
else
    echo "  iostat not available"
fi

# ==================== SUMMARY ====================
echo ""
echo "=== Summary ==="

# Check critical thresholds
status="HEALTHY"
if (( $(echo "$cpu_usage > 80" | bc -l) )); then
    status="WARNING: High CPU usage"
fi

if (( $(echo "$mem_percent > 85" | bc -l) )); then
    status="WARNING: High memory usage"
fi

disk_num=$(echo $disk_percent | sed 's/%//')
if (( $(echo "$disk_num > 90" | bc -l) )); then
    status="CRITICAL: Disk full"
fi

echo "Overall Status: $status"
echo ""
