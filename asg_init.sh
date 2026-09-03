#!/bin/bash
export PGPASSWORD="${db_password}"
psql -h ${db_address} -p 5432 -U ${db_username} -d postgres -c 'CREATE EXTENSION IF NOT EXISTS vector;'
mkdir -p /etc/systemd/system/ollama.service.d/
touch /etc/systemd/system/ollama.service.d/environment.conf
printf '[Service]\nEnvironment=\"OLLAMA_HOST=0.0.0.0\"' | tee -a /etc/systemd/system/ollama.service.d/environment.conf

wget -q -O gpg.key https://rpm.grafana.com/gpg.key
rpm --import gpg.key
touch /etc/yum.repos.d/grafana.repo
printf '[grafana]\nname=grafana\nbaseurl=https://rpm.grafana.com\nrepo_gpgcheck=1\nenabled=1\ngpgcheck=1\ngpgkey=https://rpm.grafana.com/gpg.key\nsslverify=1' | tee -a /etc/yum.repos.d/grafana.repo
dnf install grafana-agent -y
rm /etc/grafana-agent.yaml
touch /etc/grafana-agent.yaml
cat <<'EOF' >> /etc/grafana-agent.yaml
server: 
  log_level: info
metrics: 
  global: 
    scrape_interval: 15s 
    remote_write: 
      - url: http://${monitoring_ip}:9090/api/v1/write
  configs: 
    - name: llm-agent 
      scrape_configs: 
        - job_name: node
          static_configs:
            - targets: ['127.0.0.1:12345']
          metrics_path: /integrations/node_exporter/metrics

integrations:
  node_exporter:
    enabled: true
    include_exporter_metrics: true
    enable_collectors:
      - systemd
    systemd_unit_include: 'ollama.service'                                     
EOF

systemctl daemon-reload
systemctl start grafana-agent.service
systemctl restart ollama