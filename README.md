# openkrill-operator Helm Chart

[![Ask DeepWiki](https://deepwiki.com/badge.svg)](https://deepwiki.com/general-intelligence-systems/openkrill-helm)

> [!CAUTION]
> This repository is under active development and is not guaranteed to work.

> [!WARNING]
> Use at your own risk.

> [!NOTE]
> Community contributions are welcome and encouraged — especially from those with Nix experience!

Helm chart for the openkrill-operator, a Metatron-based Metacontroller webhook
server that manages AI agent CRDs on Kubernetes.

The operator handles four Custom Resource Definitions under `cia.net/v1`:

| CRD | Purpose | Child Resources |
|-----|---------|-----------------|
| **Heartbeat** | Run containers on flexible schedules (cron, natural language, durations) | CronJob + Secret |
| **Skill** | Store AI agent skill definitions as markdown | ConfigMap |
| **MCP** | Store Model Context Protocol server configurations | ConfigMap |
| **Tool** | Store tool definitions | ConfigMap |

## Prerequisites

- Kubernetes 1.26+
- Helm 3.x
- [Metacontroller](https://metacontroller.github.io/metacontroller/) installed in the cluster

## Quick Start

```sh
helm repo add openkrill https://general-intelligence-systems.github.io/openkrill-helm
helm repo update

helm install agent-controller openkrill/openkrill-operator \
  --namespace agent-controller \
  --create-namespace \
  --set fullnameOverride=agent-controller
```

Or install directly from source:

```sh
git clone https://github.com/general-intelligence-systems/openkrill-helm.git
helm install agent-controller ./openkrill-helm/charts/openkrill-operator \
  --namespace agent-controller \
  --create-namespace \
  --set fullnameOverride=agent-controller
```

## Configuration

| Parameter | Description | Default |
|-----------|-------------|---------|
| `replicaCount` | Number of webhook server replicas | `1` |
| `image.repository` | Container image repository | `ghcr.io/general-intelligence-systems/openkrill-operator` |
| `image.tag` | Image tag (defaults to chart `appVersion`) | `""` |
| `image.pullPolicy` | Image pull policy | `IfNotPresent` |
| `imagePullSecrets` | Image pull secrets for private registries | `[]` |
| `nameOverride` | Override the chart name | `""` |
| `fullnameOverride` | Override the full release name | `""` |
| `namespace.create` | Create a dedicated namespace | `false` |
| `namespace.name` | Namespace name (defaults to release namespace) | `""` |
| `serviceAccount.create` | Create a ServiceAccount | `true` |
| `serviceAccount.name` | ServiceAccount name (generated if not set) | `""` |
| `serviceAccount.annotations` | ServiceAccount annotations | `{}` |
| `service.type` | Service type | `ClusterIP` |
| `service.port` | Service port | `9292` |
| `resources.requests.cpu` | CPU request | `50m` |
| `resources.requests.memory` | Memory request | `64Mi` |
| `resources.limits.memory` | Memory limit | `128Mi` |
| `podAnnotations` | Pod annotations | `{}` |
| `podSecurityContext` | Pod security context | `runAsUser: 65532, runAsNonRoot: true` |
| `securityContext` | Container security context | `readOnlyRootFilesystem: true, drop ALL` |
| `nodeSelector` | Node selector | `{}` |
| `tolerations` | Tolerations | `[]` |
| `affinity` | Affinity rules | `{}` |

## Example Usage

After installation, verify the operator is running:

```sh
kubectl get pods -n agent-controller
```

Create a test Skill resource:

```yaml
apiVersion: cia.net/v1
kind: Skill
metadata:
  name: hello-world
  namespace: default
spec:
  content: |
    # Hello World Skill
    A simple test skill to verify the operator is working.
  description: Test skill
```

```sh
kubectl apply -f skill.yaml
kubectl get skills
kubectl get configmap hello-world-skill -o yaml
```

Create a Heartbeat resource:

```yaml
apiVersion: cia.net/v1
kind: Heartbeat
metadata:
  name: daily-check
  namespace: default
spec:
  image: busybox:latest
  schedule: "@daily"
  command: ["echo", "heartbeat"]
```

## Uninstalling

```sh
helm uninstall agent-controller -n agent-controller
```

Note: Helm does not delete CRDs on uninstall. This is intentional to prevent
accidental data loss. To remove CRDs manually:

```sh
kubectl delete crd heartbeats.cia.net skills.cia.net mcps.cia.net tools.cia.net
```

## Upgrading

When upgrading, Helm will update the Deployment, Service, ServiceAccount, and
CompositeControllers. CRDs in the `crds/` directory are only installed on
first install -- Helm does not upgrade CRDs automatically. To update CRDs:

```sh
kubectl apply -f charts/openkrill-operator/crds/crds.yaml
```

## Development

```sh
# Lint the chart
helm lint charts/openkrill-operator

# Render templates locally
helm template agent-controller charts/openkrill-operator \
  --namespace agent-controller \
  --set fullnameOverride=agent-controller

# Render with namespace creation
helm template agent-controller charts/openkrill-operator \
  --namespace agent-controller \
  --set fullnameOverride=agent-controller \
  --set namespace.create=true
```

## License

Apache License 2.0
