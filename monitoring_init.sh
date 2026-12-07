#!/bin/bash
dnf install docker -y
systemctl start docker
dnf install git -y

docker volume create prometheus_data
mkdir -p /etc/prometheus
printf 'global:\n  scrape_interval: 15s\n  evaluation_interval: 15s\n\nscrape_configs:\n  - job_name: "prometheus"\n    static_configs:\n      - targets: ["localhost:9090"]' | tee -a /etc/prometheus/prometheus.yml
docker run -d --name prometheus \
--restart unless-stopped -p 9090:9090 \
-v /etc/prometheus/prometheus.yml:/etc/prometheus/prometheus.yml \
-v prometheus_data:/prometheus prom/prometheus:latest \
--config.file=/etc/prometheus/prometheus.yml \
--storage.tsdb.path=/prometheus \
--web.enable-remote-write-receiver

mkdir -p /opt/alertmanager
aws ssm get-parameter \
  --region us-east-1 \
  --name "Smtp_password" \
  --with-decryption \
  --query "Parameter.Value" \
  --output text > /opt/alertmanager/.smtp_pass

chmod 600 /opt/alertmanager/.smtp_pass

cat <<'EOF' > /opt/alertmanager/alertmanager.yml
global:
  smtp_smarthost: 'smtp.gmail.com:587'
  smtp_from: 'alertfromalertman@gmail.com'
  smtp_auth_username: 'alertfromalertman@gmail.com'
  smtp_auth_password_file: '/opt/alertmanager/.smtp_pass'
  smtp_require_tls: true

route:
  group_by: ['alertname', 'instance']
  group_wait: 30s
  group_interval: 5m
  repeat_interval: 4h
  receiver: 'bieme'

receivers:
  - name: 'bieme'
    email_configs:
      - to: 'bieme@softserveinc.com'
        send_resolved: true
EOF
docker run -d --name alertmanager --restart unless-stopped -p 9093:9093 -v /opt/alertmanager/alertmanager.yml:/etc/alertmanager/alertmanager.yml prom/alertmanager:latest

cat <<'EOF' >> /etc/grafana/grafana.ini
[unified_alerting]
enabled = true

[unified_alerting.external_alertmanagers]
enabled = true
EOF

cat <<'EOF' >> /etc/grafana/provisioning/alerting/alertmanager.yaml
apiVersion: 1

alertmanagers:
  - orgId: 1
    name: "Prometheus Alertmanager"
    type: prometheus
    url: http://127.0.0.1:9093
    basicAuth: false
    jsonData:
      handleGrafanaManagedAlerts: true
      implementation: prometheus
EOF



cat <<'EOF' > /etc/grafana/provisioning/datasources/datasources.yaml
apiVersion: 1

datasources:
  - name: CloudWatch
    type: cloudwatch
    uid: cloudwatch-ds
    isDefault: false
    jsonData:
      authType: default
      defaultRegion: us-east-1

  - name: Prometheus
    type: prometheus
    uid: prometheus-ds
    access: proxy
    url: http://localhost:9090
    jsonData:
      httpMethod: POST
      timeInterval: 15s
  
  - name: Alertmanager
    type: alertmanager
    uid: alertmanager-ds
    access: proxy
    url: http://127.0.0.1:9093
    jsonData:
      implementation: prometheus
      handleGrafanaManagedAlerts: true
    isDefault: false
    editable: false
          
EOF

cat <<'EOF' > /etc/grafana/provisioning/dashboards/dashboards.yaml
apiVersion: 1

providers:
  - name: 'default'
    orgId: 1
    folder: ''
    type: file
    disableDeletion: false
    editable: true
    updateIntervalSeconds: 10
    allowUiUpdates: true
    options:
      path: /var/lib/grafana/dashboards
      foldersFromFilesStructure: true          
EOF

rm -rf /var/lib/grafana/dashboards
git clone https://github.com/EmlBogdan/dashboards /var/lib/grafana/dashboards
chown -R grafana:grafana /var/lib/grafana/dashboards

mkdir /etc/grafana/provisioning/alerting/rules
git clone https://github.com/EmlBogdan/alert_rules.git /etc/grafana/provisioning/alerting/rules
mv /etc/grafana/provisioning/alerting/rules/rules.yaml /etc/grafana/provisioning/alerting
rm -rf /etc/grafana/provisioning/alerting/rules

systemctl restart grafana-server.service
