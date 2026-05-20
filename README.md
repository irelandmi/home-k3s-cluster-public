# Home Lab

K3s-based home server running services that scale to zero when idle and spin up on demand.

## Architecture

- **K3s** — lightweight Kubernetes on a single server (32GB RAM + GPU)
- **Traefik** — ingress routing (bundled with K3s)
- **KEDA + HTTP Add-on** — scale-to-zero, activates pods on first HTTP request
- **kube-prometheus-stack** — Prometheus, Grafana, Node Exporter, kube-state-metrics
- **Loki + Alloy** — log aggregation and collection, viewable in Grafana
- **Headlamp** — lightweight Kubernetes cluster UI

## Services

| Service | Namespace | URL | Scale-to-zero |
|---------|-----------|-----|---------------|
| Grafana | monitoring | `grafana.home.lab` | No |
| MLflow | ml | `mlflow.home.lab` | Yes (15min idle) |
| Ollama | ml | `ollama.home.lab` | Yes (15min idle) |
| PostgreSQL | ml | internal only | No |
| Headlamp | headlamp | `headlamp.home.lab` | No |

## Structure

```
infra/
  keda/           # KEDA + HTTP add-on install
  monitoring/     # kube-prometheus-stack Helm values + install
  loki/           # Loki + Alloy log aggregation
  headlamp/       # Headlamp Kubernetes UI
  nvidia/         # NVIDIA device plugin for GPU support
services/
  mlflow/         # MLflow deployment, service, PVC, HTTPScaledObject
  ollama/         # Ollama LLM inference with GPU, HTTPScaledObject
  postgres/       # Shared PostgreSQL 18 instance
```

## Setup

### Prerequisites

- K3s installed on the server
- Helm 4
- `KUBECONFIG=~/.kube/config` set

### Node setup

Run once on each node to configure OS-level settings (inotify limits, etc.):

```bash
./infra/node-setup.sh
```

### Deploy

```bash
# 1. Monitoring
./infra/monitoring/install.sh

# 2. KEDA
./infra/keda/install.sh

# 3. Loki + Alloy (log aggregation)
./infra/loki/install.sh

# 4. Headlamp (cluster UI)
./infra/headlamp/install.sh

# 5. NVIDIA GPU support (optional)
./infra/nvidia/install.sh

# 6. Services
kubectl apply -f services/mlflow/
kubectl apply -f services/ollama/
kubectl apply -f services/postgres/
```

### DNS

Add entries to your `/etc/hosts` or local DNS pointing to the server's LAN IP:

```
SERVER_IP grafana.home.lab
SERVER_IP mlflow.home.lab
SERVER_IP ollama.home.lab
SERVER_IP headlamp.home.lab
```

## Multi-Node (optional)

Laptops can join as burst compute nodes:

```bash
# On each laptop
curl -sfL https://get.k3s.io | K3S_URL=https://SERVER_IP:6443 K3S_TOKEN=<token> sh -
```

Get the token from the server: `sudo cat /var/lib/rancher/k3s/server/node-token`
