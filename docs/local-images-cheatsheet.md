# Local Container Images in k3s (Podman → containerd)

Kubernetes does not build `Dockerfile` / `Containerfile` images (there is no equivalent to Compose's `build:` block). It only pulls and runs pre-built OCI images.

For a single-node **k3s** cluster, you can build images locally with **Podman** and import them directly into k3s's `containerd` runtime — no container registry required.

---

## 1. Build the Image

Build from a `Dockerfile` or `Containerfile` using a `:local` tag:
```bash
podman build -t <image-name>:local ./<context-dir>
```

Example:
```bash
podman build -t ovh-panel:local ./game-panel
```

---

## 2. Import into k3s (`containerd`)

### On the same machine (local k3s)
```bash
podman save <image-name>:local | sudo k3s ctr images import -
```

### From your PC to a remote k3s server (over SSH)
```bash
podman save <image-name>:local | ssh user@server "sudo k3s ctr images import -"
```

---

## 3. Configure the Deployment YAML

Set `imagePullPolicy: Never` so k3s uses the locally imported image instead of trying to pull from Docker Hub (which causes `ImagePullBackOff`):

```yaml
spec:
  containers:
    - name: my-app
      image: <image-name>:local
      imagePullPolicy: Never
```

---

## 4. Verify & Rollout

Check that k3s sees the imported image:
```bash
sudo k3s crictl images | grep <image-name>
```

Apply the manifest (first time):
```bash
kubectl apply -f <service>/deployment.yaml
```

After rebuilding and re-importing an updated `:local` image, restart the deployment so pods pick up the new image:
```bash
kubectl rollout restart deployment/<deployment-name> -n <namespace>
kubectl rollout status deployment/<deployment-name> -n <namespace>
```

---

## 5. Cleanup Old Local Images

Remove an unused image from k3s:
```bash
sudo k3s crictl rmi <image-name>:local
```

Remove from local Podman cache:
```bash
podman rmi <image-name>:local
```
