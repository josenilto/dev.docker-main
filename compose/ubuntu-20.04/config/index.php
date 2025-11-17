<?php
/**
 * Default index page
 * Simple health check
 */
?>
<!DOCTYPE html>
<html>
<head>
    <title>Ubuntu 20.04 - Apache2 Status</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            margin: 20px;
            background-color: #f5f5f5;
        }
        .container {
            max-width: 900px;
            margin: 0 auto;
            background-color: white;
            padding: 20px;
            border-radius: 5px;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
        }
        h1 { color: #333; border-bottom: 2px solid #FF6600; padding-bottom: 10px; }
        .status { margin: 15px 0; padding: 10px; background-color: #f9f9f9; border-left: 4px solid #FF6600; }
        .ok { color: green; font-weight: bold; }
        .link { margin-top: 20px; }
        a { color: #FF6600; text-decoration: none; }
        a:hover { text-decoration: underline; }
        code { background-color: #f0f0f0; padding: 2px 5px; border-radius: 3px; }
    </style>
</head>
<body>
    <div class="container">
        <h1>✓ Apache2 is Running</h1>
        
        <div class="status">
            <p><strong>Status:</strong> <span class="ok">ONLINE</span></p>
            <p><strong>Hostname:</strong> <?php echo gethostname(); ?></p>
            <p><strong>Apache Version:</strong> <?php echo apache_get_version(); ?></p>
            <p><strong>PHP Version:</strong> <?php echo phpversion(); ?></p>
            <p><strong>Timestamp:</strong> <?php echo date('Y-m-d H:i:s'); ?></p>
        </div>

        <h2>📊 Monitoring Status</h2>
        <div class="status">
            <p><strong>Zabbix Agent:</strong> <?php echo shell_exec('systemctl is-active zabbix-agent') ? '<span class="ok">Running</span>' : 'Stopped'; ?></p>
            <p><strong>Node Exporter:</strong> <?php echo shell_exec('pgrep -f node_exporter') ? '<span class="ok">Running</span>' : 'Stopped'; ?></p>
            <p><strong>Promtail (Loki):</strong> <?php echo shell_exec('pgrep -f promtail') ? '<span class="ok">Running</span>' : 'Stopped'; ?></p>
        </div>

        <h2>🔗 Quick Links</h2>
        <div class="link">
            <p><a href="/status.php">📈 JSON Status</a> - Machine readable status</p>
            <p><a href="/server-status">🖥️ Apache Status</a> - Apache2 detailed status</p>
        </div>

        <h2>📚 Available Endpoints</h2>
        <div class="status">
            <p><strong>HTTP:</strong> <code>http://localhost</code></p>
            <p><strong>Apache Status:</strong> <code>http://localhost/server-status</code></p>
            <p><strong>JSON Status:</strong> <code>http://localhost/status.php</code></p>
            <p><strong>Prometheus Metrics:</strong> <code>http://localhost:9100/metrics</code></p>
            <p><strong>Zabbix Agent:</strong> Port 10050</p>
        </div>

        <hr style="margin-top: 30px; border: none; border-top: 1px solid #ddd;">
        <p style="text-align: center; color: #666; font-size: 12px;">
            Ubuntu 20.04 | Apache2 | Zabbix Agent | Node Exporter | Promtail
        </p>
    </div>
</body>
</html>
