<?php
/**
 * Apache2 Health Check Page
 * Returns system and Apache status
 */

header('Content-Type: application/json');

$status = array(
    'timestamp' => date('Y-m-d H:i:s'),
    'apache2' => array(
        'running' => true,
        'status_url' => 'http://localhost/server-status',
        'version' => apache_get_version()
    ),
    'system' => array(
        'hostname' => gethostname(),
        'uptime' => shell_exec('uptime -p') ?: 'unknown',
        'load_average' => sys_getloadavg(),
        'memory' => array(
            'total' => shell_exec('grep MemTotal /proc/meminfo | awk \'{print $2}\'') ?: 'unknown',
            'available' => shell_exec('grep MemAvailable /proc/meminfo | awk \'{print $2}\'') ?: 'unknown'
        ),
        'disk' => array(
            'total' => trim(shell_exec('df -h / | tail -1 | awk \'{print $2}\'')) ?: 'unknown',
            'used' => trim(shell_exec('df -h / | tail -1 | awk \'{print $3}\'')) ?: 'unknown',
            'available' => trim(shell_exec('df -h / | tail -1 | awk \'{print $4}\'')) ?: 'unknown'
        ),
        'cpu_cores' => (int)shell_exec('nproc') ?: 1
    ),
    'php' => array(
        'version' => phpversion(),
        'sapi' => php_sapi_name(),
        'memory_usage' => memory_get_usage(),
        'memory_limit' => ini_get('memory_limit')
    ),
    'services' => array(
        'zabbix_agent' => shell_exec('systemctl is-active zabbix-agent') ? true : false,
        'node_exporter' => shell_exec('pgrep -f node_exporter') ? true : false,
        'promtail' => shell_exec('pgrep -f promtail') ? true : false
    )
);

http_response_code(200);
echo json_encode($status, JSON_PRETTY_PRINT);
?>
