#!/bin/bash
set -euo pipefail

# Install KEDA
helm repo add kedacore https://kedacore.github.io/charts
helm repo update

kubectl create namespace keda --dry-run=client -o yaml | kubectl apply -f -

helm upgrade --install keda kedacore/keda \
	--namespace keda \
	--wait

# Install KEDA HTTP Add-on
helm upgrade --install keda-http-addon kedacore/keda-add-ons-http \
	--namespace keda \
	--set interceptor.responseHeaderTimeout=120s \
	--wait

echo "KEDA + HTTP Add-on deployed."
echo "You can now create HTTPScaledObjects to scale services to zero."
