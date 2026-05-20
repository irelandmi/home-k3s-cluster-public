# Home Lab — Planning
 
## Goals
 
- Host multiple services locally over home network (no cloud/tunnels)
- Services spin up on request and scale to zero when idle
- Support ML workloads (MLflow, light training/inference)
- Multi-node cluster with optional laptop burst nodes
 
## Hardware
 
### Server (primary node)
- 32GB RAM
- GPU (model TBD)
- Multicore CPU
- Role: K3s server, stateful services, GPU workloads
 
### Laptops (optional agent nodes)
- Specs TBD
- Role: burst compute for batch jobs, ML training, overflow
- Not suitable for stateful workloads (may go offline)
 
## Architecture
 
### K3s Cluster
- **K3s** — lightweight single-binary Kubernetes distribution
- **Traefik** — bundled with K3s, handles ingress routing (e.g., `mlflow.home.lab`)
- **KEDA + HTTP Add-on** — scale-to-zero, spin up pods on first HTTP request, idle timeout
- **NVIDIA Device Plugin** — GPU passthrough to ML pods, time-slicing for sharing
 
### DNS
- Local DNS (router config, Pi-hole, or AdGuard Home) resolving `*.home.lab` to server LAN IP
 
### Storage
- K3s local-path provisioner for persistent volumes
- Dedicated data directory on server for Postgres + MLflow artifacts
 
### Multi-Node
- Laptops join as K3s agents with `k3s agent`
- Static DHCP leases for stable LAN IPs
- Node labels: `tier: burst` on laptops
- Taints to keep stateful workloads on the server only
 
## Services
 
| Service | Always On | GPU | Node |
|---------|-----------|-----|------|
| Postgres | Yes | No | Server |
| MLflow (tracking + artifacts) | Scale-to-zero | No | Server |
| ML training/inference | On demand | Yes | Server / Laptops |
| Prometheus + Grafana | Yes | No | Server |
 
## Resource Budget (approximate)
 
| Component | RAM |
|-----------|-----|
| K3s + Traefik | ~512MB |
| KEDA | ~128MB |
| Postgres | ~256MB–1GB |
| MLflow | ~512MB |
| Monitoring | ~512MB |
| **Total infra** | **~2–3GB** |
| **Available for workloads** | **~29GB** |
 
## TODO
 
- [ ] Inventory server hardware (CPU model, GPU model, disk)
- [ ] Inventory laptop specs
- [ ] Decide on local DNS approach
- [ ] Set up static DHCP leases
- [ ] Bootstrap K3s on server
- [ ] Install KEDA + HTTP add-on
- [ ] Install NVIDIA device plugin
- [ ] Deploy Postgres
- [ ] Deploy MLflow
- [ ] Set up monitoring
- [ ] Join laptops as agent nodes
