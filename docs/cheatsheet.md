# k3s, SOPS & age Cheatsheet

Quick reference for managing encrypted Kubernetes secrets with **SOPS + age** and operating services on **k3s**.

---

## age (Key Management)

Generate a new keypair (one-time setup):
```bash
mkdir -p ~/.config/sops/age && chmod 700 ~/.config/sops/age
age-keygen -o ~/.config/sops/age/keys.txt
chmod 600 ~/.config/sops/age/keys.txt
```

Show your public key (safe to share / put in `.sops.yaml`):
```bash
age-keygen -y ~/.config/sops/age/keys.txt
```

Copy private key to a remote k3s server (only needed if running `sops` on the server):
```bash
ssh user@server "mkdir -p ~/.config/sops/age && chmod 700 ~/.config/sops/age"
scp ~/.config/sops/age/keys.txt user@server:~/.config/sops/age/keys.txt
ssh user@server "chmod 600 ~/.config/sops/age/keys.txt"
```

> **Important:** Back up `~/.config/sops/age/keys.txt` in a secure password manager. Never commit it to Git.

---

## SOPS (Secret Encryption)

Encryption rules are defined in [`.sops.yaml`](../.sops.yaml) — only `data` and `stringData` fields in `secret.yaml` / `secrets.yaml` files are encrypted.

Encrypt a new secret file in place:
```bash
sops -e -i <service>/secret.yaml
```

Edit an encrypted secret file directly in your `$EDITOR`:
```bash
sops <service>/secret.yaml
```

Decrypt to stdout (for inspection or piping):
```bash
sops -d <service>/secret.yaml
```

Decrypt and apply directly to k3s:
```bash
sops -d <service>/secret.yaml | kubectl apply -f -
```

Re-encrypt all secrets after updating keys in `.sops.yaml`:
```bash
sops updatekeys <service>/secret.yaml
```

---

## kubectl (k3s Operations)

### Apply & Delete
```bash
# Apply a single manifest
kubectl apply -f <service>/deployment.yaml

# Apply all non-secret manifests in a service folder
kubectl apply -f <service>/configmap.yaml -f <service>/pvc.yaml -f <service>/deployment.yaml

# Apply an encrypted secret
sops -d <service>/secret.yaml | kubectl apply -f -

# Delete a resource
kubectl delete -f <service>/deployment.yaml
```

### Inspect & Debug
```bash
# List pods, deployments, services, PVCs
kubectl get pods -A
kubectl get deploy,svc,pvc -n <namespace>

# View pod logs (live)
kubectl logs -f deployment/<name> -n <namespace>

# View previous crashed container logs
kubectl logs --previous deployment/<name> -n <namespace>

# Detailed pod/resource events & status
kubectl describe pod <pod-name> -n <namespace>

# Open a shell inside a running pod
kubectl exec -it deployment/<name> -n <namespace> -- sh
```

### Rollout & Restart
```bash
# Restart a deployment (e.g., after updating a Secret or ConfigMap)
kubectl rollout restart deployment/<name> -n <namespace>

# Watch rollout progress
kubectl rollout status deployment/<name> -n <namespace>
```
