#!/bin/bash
set -euo pipefail

# Add Helm repo
helm repo add headlamp https://kubernetes-sigs.github.io/headlamp/
helm repo update headlamp

# Install Headlamp
helm upgrade --install headlamp \
	headlamp/headlamp \
	--create-namespace \
	--namespace headlamp \
	--values "$(dirname "$0")/values.yaml" \
	--wait

# Create admin service account
kubectl apply -f "$(dirname "$0")/admin-sa.yaml"

echo "Headlamp deployed."
echo "URL: http://headlamp.home.lab"
echo ""
echo "Login token:"
kubectl get secret headlamp-admin-token -n headlamp -o jsonpath='{.data.token}' | base64 -d
echo ""
