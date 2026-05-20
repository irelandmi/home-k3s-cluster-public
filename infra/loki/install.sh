#!/bin/bash
set -euo pipefail

# Add Helm repo
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update grafana

# Install Loki (log storage)
helm upgrade --install loki \
	grafana/loki \
	--namespace monitoring \
	--values "$(dirname "$0")/values.yaml" \
	--wait

# Install Alloy (log collector)
helm upgrade --install alloy \
	grafana/alloy \
	--namespace monitoring \
	--values "$(dirname "$0")/alloy-values.yaml" \
	--wait

echo "Loki + Alloy deployed."
echo "Loki endpoint: http://loki.monitoring.svc.cluster.local:3100"
echo ""
echo "Add Loki as a datasource in Grafana, or re-run the monitoring install.sh to pick up the datasource config."
