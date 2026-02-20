# Helm - Kubernetes Package Manager

Complete guide to Helm concepts and commands from Week 2.

---

## What is Helm?

**Package manager for Kubernetes** (like npm, pip, brew)

**Purpose:** Simplify deploying and managing K8s applications

---

## Core Concepts

**Chart:** Package of K8s templates  
**Release:** Running instance of a chart  
**Values:** Configuration variables  
**Template:** K8s YAML with `{{ .Values.x }}` placeholders

---

## Chart Structure

```
helm/qdrant/
├── Chart.yaml           # Metadata (name, version)
├── values.yaml          # Default configuration
└── templates/           # K8s YAML templates
    ├── deployment.yaml  # Pod spec
    └── service.yaml     # Service spec
```

---

## How Helm Works

```
Step 1: Read Chart              Step 2: Template Engine        Step 3: Deploy
───────────────                 ───────────────────            ──────────────
Chart.yaml                      Replaces {{ .Values.x }}       kubectl apply
values.yaml          ────▶      with actual values    ────▶    Final YAML
templates/*.yaml                                               to Kubernetes

Example:
Input:  replicas: {{ .Values.replicaCount }}
Values: replicaCount: 1
Output: replicas: 1
```

---

## Essential Commands

```bash
# Install
helm install qdrant ./helm/qdrant

# List releases
helm list

# Status
helm status qdrant

# Upgrade
helm upgrade qdrant ./helm/qdrant

# Delete
helm uninstall qdrant

# Validate
helm lint ./helm/qdrant

# Preview YAML
helm template ./helm/qdrant

# Dry-run
helm install qdrant ./helm/qdrant --dry-run --debug
```

---

## Advanced Commands

```bash
# Install with custom values
helm install qdrant ./helm/qdrant --set replicaCount=2

# Install from repo
helm install aws-ebs-csi-driver aws-ebs-csi-driver/aws-ebs-csi-driver \
  --namespace kube-system

# Upgrade or install
helm upgrade --install qdrant ./helm/qdrant

# Rollback
helm rollback qdrant

# Get values
helm get values qdrant

# History
helm history qdrant
```

---

## Helm Repositories

```bash
# Add repo
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts

# Update repos
helm repo update

# Search
helm search repo qdrant
```

---

## Our Qdrant Chart

### Chart.yaml
```yaml
apiVersion: v2
name: qdrant
version: 1.0.0
appVersion: "latest"
```

### values.yaml
```yaml
replicaCount: 1

image:
  repository: qdrant/qdrant
  tag: latest

service:
  type: ClusterIP
  httpPort: 6333
  grpcPort: 6334

resources:
  requests:
    memory: "256Mi"
    cpu: "100m"
