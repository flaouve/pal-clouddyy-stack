# pal-clouddyy-stack-k3s

Self-hosted infrastructure stack running on **k3s (Kubernetes)**, managed with declarative YAML manifests and **SOPS + age** for secret encryption.

---

## Stack Overview

| Component | Path | Description |
| --- | --- | --- |
| **Cloudflare Tunnel** | `cloudflare/` | `cloudflared` Deployment routing external traffic into cluster `ClusterIP` services without opening inbound ports. |
| **Prometheus** | `monitoring/prometheus/` | Metrics scraper (`Deployment`, `Service`, `ConfigMap`, `PVC`) collecting Prometheus, host `node_exporter`, and `cadvisor` metrics. |
| **Grafana** | `monitoring/grafana/` | Visualization & dashboards (`Deployment`, `Service`, `ConfigMap`, `Secret`, `PVC`) connected to `http://prometheus-app:9090`. |
| **cAdvisor** | `monitoring/cadvisor/` | Container & node metrics (`DaemonSet` + `Service` on port `8080`) integrated with k3s `containerd`. |
| **GitLab Runner** | `gitlabrunner/` | CI/CD runner using the native `kubernetes` executor (`rbac.yaml`, `configmap.yaml`, `secret.yaml`, `deployment.yaml`) to spawn ephemeral job pods. |
| **OVH Game Panel** | `game-panel/ovh-game-panel/` | Game server management panel (`Deployment`, `Service`, `ConfigMap`, `Secret`, `PVC`, custom image). |
| **Discord Bot** | `discord-bots/icelatte/` | Discord bot workload (`Deployment`, `ConfigMap`, `Secret`, `PVC`). |

---

## Quick Start

### 1. Apply Component Manifests

Deploy any component with `kubectl apply`:

```bash
kubectl apply -f cloudflare/
kubectl apply -f monitoring/prometheus/
kubectl apply -f monitoring/grafana/
kubectl apply -f monitoring/cadvisor/
kubectl apply -f gitlabrunner/
kubectl apply -f game-panel/ovh-game-panel/
kubectl apply -f discord-bots/icelatte/
```

> **Note:** For files encrypted with SOPS (`*secret*.yaml`), decrypt before applying (see below).

---

## Secrets Management (SOPS + age)

`.sops.yaml` is configured to encrypt `data` and `stringData` keys in any `*secret*.yml` / `*secret*.yaml` file using `age`.

- **Encrypt a secret file before committing:**
  ```bash
  sops -e -i <component>/secret.yaml
  ```
- **Decrypt and apply to k3s:**
  ```bash
  sops -d <component>/secret.yaml | kubectl apply -f -
  ```

---

## Notes & Troubleshooting

### Host `node_exporter` & Firewall (Fedora / `firewalld`)
If `node_exporter` runs directly on the host via `systemd` (`:9100`) and Prometheus reports `connect: no route to host`, allow port `9100/tcp` through `firewalld`:

```bash
sudo firewall-cmd --add-port=9100/tcp --permanent
sudo firewall-cmd --reload
```

### Grafana SQLite Migration / Volume Permissions
The official `grafana/grafana` image runs as UID `472`. Ensure `securityContext.fsGroup: 472` is set in `monitoring/grafana/deployment.yaml` so Grafana can write to its PersistentVolumeClaim.

---

## Additional Docs & Scripts

- [docs/cheatsheet.md](docs/cheatsheet.md) — General k3s / Kubernetes cheatsheet
- [docs/local-images-cheatsheet.md](docs/local-images-cheatsheet.md) — Working with local container images in k3s
- [scripts/setup-k9s-theme.sh](scripts/setup-k9s-theme.sh) — k9s theme setup script
