#!/bin/bash
set -euo pipefail

# Install NVIDIA Container Toolkit on the host (K3s)
# Reference: https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html
# Requires: NVIDIA drivers already installed, K3s running

echo "=== Installing NVIDIA Container Toolkit ==="

curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | \
	sudo gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg

curl -s -L https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list | \
	sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' | \
	sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list

sudo apt-get update
sudo apt-get install -y nvidia-container-toolkit

# Configure K3s containerd with nvidia runtime
sudo nvidia-ctk runtime configure --runtime=containerd \
	--config=/var/lib/rancher/k3s/agent/etc/containerd/config.toml

sudo systemctl restart k3s
echo "Waiting for K3s to come back up..."
sleep 10

# Generate CDI specs for device discovery
sudo nvidia-ctk cdi generate --output=/etc/cdi/nvidia.yaml

# Label node for NVIDIA device plugin scheduling
NODE_NAME=$(kubectl get nodes -o jsonpath='{.items[0].metadata.name}')
kubectl label node "$NODE_NAME" feature.node.kubernetes.io/pci-10de.present=true --overwrite

# Create RuntimeClass for nvidia
kubectl apply -f - <<'EOF'
apiVersion: node.k8s.io/v1
kind: RuntimeClass
metadata:
  name: nvidia
handler: nvidia
EOF

# Deploy NVIDIA Device Plugin via Helm
echo "=== Installing NVIDIA Device Plugin ==="

helm repo add nvdp https://nvidia.github.io/k8s-device-plugin
helm repo update

helm upgrade --install nvidia-device-plugin nvdp/nvidia-device-plugin \
	--namespace kube-system \
	--set runtimeClassName=nvidia \
	--wait

echo "=== NVIDIA Device Plugin deployed ==="
echo "Verify with: kubectl -n kube-system get pods | grep nvidia"
echo "Check GPU:   kubectl describe node | grep nvidia"
