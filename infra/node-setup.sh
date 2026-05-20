#!/bin/bash
set -euo pipefail

# Node-level OS configuration for k3s
# Run once on each node (server and any worker nodes that join)

echo "=== Configuring sysctl ==="

# Increase inotify limits — needed for log collectors (Alloy), Grafana,
# and other services that watch files/directories for changes.
# Default (8192) is too low for a cluster with many pods.
cat <<'EOF' | sudo tee /etc/sysctl.d/99-k3s.conf
fs.inotify.max_user_watches=524288
fs.inotify.max_user_instances=1024
EOF

sudo sysctl --system

echo ""
echo "Node setup complete."
echo "Current inotify limits:"
echo "  max_user_watches:   $(cat /proc/sys/fs/inotify/max_user_watches)"
echo "  max_user_instances: $(cat /proc/sys/fs/inotify/max_user_instances)"
