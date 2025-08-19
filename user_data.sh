#!/bin/bash

# ----------------------------
# System Update & NGINX Setup
# ----------------------------
sudo apt-get update -y
sudo apt-get install -y nginx curl

sudo systemctl start nginx
sudo systemctl enable nginx

# ----------------------------
# Install Node Exporter
# ----------------------------
cd /tmp
sudo useradd -rs /bin/false node_exporter

curl -LO https://github.com/prometheus/node_exporter/releases/download/v1.8.0/node_exporter-1.8.0.linux-amd64.tar.gz
tar -xvf node_exporter-1.8.0.linux-amd64.tar.gz

sudo cp node_exporter-1.8.0.linux-amd64/node_exporter /usr/local/bin/
sudo chown node_exporter:node_exporter /usr/local/bin/node_exporter
rm -rf node_exporter-1.8.0*

# Create Node Exporter systemd service
cat <<EOF | sudo tee /etc/systemd/system/node_exporter.service
[Unit]
Description=Node Exporter
Wants=network-online.target
After=network-online.target

[Service]
User=node_exporter
Group=node_exporter
Type=simple
ExecStart=/usr/local/bin/node_exporter

[Install]
WantedBy=default.target
EOF

sudo systemctl daemon-reload
sudo systemctl start node_exporter
sudo systemctl enable node_exporter

# ----------------------------
# Install Prometheus
# ----------------------------
sudo useradd --no-create-home --shell /bin/false prometheus
sudo mkdir -p /etc/prometheus /var/lib/prometheus
sudo chown prometheus:prometheus /etc/prometheus /var/lib/prometheus

cd /tmp
curl -LO https://github.com/prometheus/prometheus/releases/download/v2.51.2/prometheus-2.51.2.linux-amd64.tar.gz
tar -xvf prometheus-2.51.2.linux-amd64.tar.gz

cd prometheus-2.51.2.linux-amd64
sudo cp prometheus promtool /usr/local/bin/
sudo chown prometheus:prometheus /usr/local/bin/prometheus /usr/local/bin/promtool

sudo cp -r consoles console_libraries /etc/prometheus/
sudo chown -R prometheus:prometheus /etc/prometheus/consoles /etc/prometheus/console_libraries

# Prometheus configuration
cat <<EOF | sudo tee /etc/prometheus/prometheus.yml
global:
  scrape_interval: 15s

scrape_configs:
  - job_name: "prometheus"
    scrape_interval: 5s
    static_configs:
      - targets: ["localhost:9090"]

  - job_name: "node_exporter"
    scrape_interval: 5s
    static_configs:
      - targets: ["localhost:9100"]
EOF

sudo chown prometheus:prometheus /etc/prometheus/prometheus.yml

# Prometheus systemd service
cat <<EOF | sudo tee /etc/systemd/system/prometheus.service
[Unit]
Description=Prometheus Monitoring
Wants=network-online.target
After=network-online.target

[Service]
User=prometheus
Group=prometheus
Type=simple
ExecStart=/usr/local/bin/prometheus \
  --config.file=/etc/prometheus/prometheus.yml \
  --storage.tsdb.path=/var/lib/prometheus/ \
  --web.console.templates=/etc/prometheus/consoles \
  --web.console.libraries=/etc/prometheus/console_libraries

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl start prometheus
sudo systemctl enable prometheus

# ----------------------------
# Install Grafana (Debian/Ubuntu)
# ----------------------------
cd /tmp
wget https://dl.grafana.com/oss/release/grafana_10.3.1_amd64.deb
sudo apt-get install -y ./grafana_10.3.1_amd64.deb

sudo systemctl enable grafana-server
sudo systemctl start grafana-server

# ----------------------------
# Create Static Website (NGINX)
# ----------------------------
sudo mkdir -p /var/www/html
cat <<EOF | sudo tee /usr/share/nginx/html/index.html
<html>
  <head><title>My Static Site</title></head>
  <body><h1>HELLO FROM AMAZON!!!</h1></body>
</html>
EOF
