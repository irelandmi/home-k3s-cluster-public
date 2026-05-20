#!/bin/bash
set -euo pipefail

# Add Helm repo
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update

# Create namespace
kubectl apply -f "$(dirname "$0")/namespace.yaml"

# Install kube-prometheus-stack
helm upgrade --install kube-prometheus-stack \
	prometheus-community/kube-prometheus-stack \
	--namespace monitoring \
	--values "$(dirname "$0")/values.yaml" \
	--wait

echo "Monitoring stack deployed."
echo "Grafana: http://grafana.home.lab (admin/admin)"
echo ""
echo "If DNS isn't set up yet, port-forward with:"
echo "  kubectl port-forward -n monitoring svc/kube-prometheus-stack-grafana 3000:80"
