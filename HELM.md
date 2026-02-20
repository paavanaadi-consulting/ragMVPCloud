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

### helm install
**Purpose:** Deploy a chart to Kubernetes  
**What it does:** Creates all K8s resources defined in the chart  
**Example:**
```bash
helm install qdrant ./helm/qdrant
# Deploys Qdrant: creates Deployment, Service, Pod
# Release name: "qdrant"
```

### helm list
**Purpose:** Show all deployed releases  
**What it does:** Lists releases with status, namespace, version  
**Example:**
```bash
helm list
# NAME    NAMESPACE  REVISION  STATUS    CHART          APP VERSION
# qdrant  default    1         deployed  qdrant-1.0.0   latest
```

### helm status
**Purpose:** Show release details  
**What it does:** Displays resources, status, last deployment time  
**Example:**
```bash
helm status qdrant
# Shows: Deployment status, Pod status, Service info, Notes
```

### helm upgrade
**Purpose:** Update an existing release  
**What it does:** Applies changes from updated chart or values  
**Example:**
```bash
helm upgrade qdrant ./helm/qdrant --set replicaCount=2
# Updates Qdrant to run 2 pods instead of 1
```

### helm uninstall
**Purpose:** Remove a release  
**What it does:** Deletes all K8s resources created by the chart  
**Example:**
```bash
helm uninstall qdrant
# Deletes: Deployment, Pod, Service
# Cluster is clean
```

### helm lint
**Purpose:** Validate chart syntax  
**What it does:** Checks for errors in YAML and templates  
**Example:**
```bash
helm lint ./helm/qdrant
# ==> Linting ./helm/qdrant
# [INFO] Chart.yaml: icon is recommended
# 1 chart(s) linted, 0 chart(s) failed
```

### helm template
**Purpose:** Preview generated YAML  
**What it does:** Shows final K8s manifests without deploying  
**Example:**
```bash
helm template ./helm/qdrant
# Outputs: Full deployment.yaml, service.yaml with values injected
# Use to verify templates before deploying
```

---

## Advanced Commands

```bash
# Install with custom values
helm install qdrant ./helm/qdrant --set replicaCount=2
# Overrides default replicaCount from values.yaml

# Install from repository
helm repo add bitnami https://charts.bitnami.com/bitnami
helm install my-redis bitnami/redis
# Installs Redis from Bitnami's chart repository

# Upgrade or install (if not exists)
helm upgrade --install qdrant ./helm/qdrant
# Upgrades if exists, installs if doesn't

# Rollback to previous version
helm rollback qdrant
# Reverts to previous deployment (revision N-1)

# Wait for resources to be ready
helm install qdrant ./helm/qdrant --wait --timeout 5m
# Waits up to 5 minutes for pods to be Running
```