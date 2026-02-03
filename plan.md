# Cloud-Agnostic RAG MVP - Plan

**Time:** 8 weeks @ 3-4h/week | **Budget:** ~$150/mo | **Cloud:** AWS (→Azure/GCP)

## Stack (100% Portable)
Docker Compose, Kubernetes, Terraform, Helm, Prometheus/Grafana, Qdrant, Redis, FastAPI, React

**Cloud Equivalents:** EKS→AKS→GKE | ElastiCache→Azure Cache→Memorystore | S3→Blob→Cloud Storage

## Setup
```bash
brew install docker kubectl helm terraform awscli
# Get: AWS account, OpenAI key, GitHub
``` 

## Week 0: Local (3h)
```bash
# Docker Compose: Qdrant + Redis
docker-compose up -d
# FastAPI: app/main.py with /health
uvicorn app.main:app --reload
curl http://localhost:8000/health
```
**✅ Local stack**

## Week 1: EKS (4h)
```bash
# AWS setup
aws configure
aws s3 mb s3://rag-mvp-tfstate-$(aws sts get-caller-identity --query Account --output text)
aws dynamodb create-table --table-name rag-mvp-locks --attribute-definitions AttributeName=LockID,AttributeType=S --key-schema AttributeName=LockID,KeyType=HASH --billing-mode PAY_PER_REQUEST
# Terraform: backend.tf, main.tf (EKS, 2x t3.small)
terraform init && terraform apply
aws eks update-kubeconfig --name rag-mvp --region us-east-1
kubectl get nodes
```
**✅ EKS ready**

## Week 2: Helm + Qdrant (4h)
```bash
# helm/qdrant: Chart.yaml, values.yaml, templates/
helm install qdrant ./helm/qdrant
kubectl port-forward svc/qdrant 6333:6333
```
**✅ Qdrant on K8s**

---

## Week 3: Monitoring (4h)

```bash
# Prometheus + Grafana
cat > helm/monitoring/values.yaml << 'EOF'
grafana:
  adminPassword: admin123
prometheus:
  prometheusSpec:
    resources:
      requests: {memory: 512Mi, cpu: 250m}
EOF

helm install monitoring prometheus-community/kube-prometheus-stack \
  -f helm/monitoring/values.yaml -n monitoring --create-namespace

# Access
kubectl port-forward -n monitoring svc/monitoring-grafana 3000:80
# http://localhost:3000 (admin/admin123)

# Import dashboard: ID 15760 (K8s cluster)

# CloudWatch
kubectl apply -f https://raw.githubusercontent.com/aws-samples/amazon-cloudwatch-container-insights/latest/k8s-deployment-manifest-templates/deployment-mode/daemonset/container-insights-monitoring/quickstart/cwagent-fluentd-quickstart.yaml
```

**✅ Monitoring stack operational**

---

## Week 4: Redis + S3 (4h)

```bash
cd terraform/aws
# Create: redis.tf (ElastiCache t3.micro), s3.tf (docs + frontend buckets)
terraform apply

# Test
terraform output redis_endpoint
aws s3 ls s3://$(terraform output -raw documents_bucket)
```

**✅ Redis + S3 ready**

---

## Week 5: FastAPI Deploy (4h)

```bash
cd backend
# Implement: /upload, /ask endpoints
# Services: openai_service.py, qdrant_service.py, redis_service.py

# Containerize
docker build -t rag-api:latest .
aws ecr create-repository --repository-name rag-api
aws ecr get-login-password | docker login --username AWS --password-stdin <account>.dkr.ecr.us-east-1.amazonaws.com
docker tag rag-api:latest <account>.dkr.ecr.us-east-1.amazonaws.com/rag-api:latest
docker push <account>.dkr.ecr.us-east-1.amazonaws.com/rag-api:latest

# Helm chart
cd helm
helm create rag-api
# Edit: values.yaml (image, env), templates/ (add configmap, secret)
helm install rag-api . --set image.repository=<ecr-repo>

kubectl get svc rag-api
curl http://<external-ip>/health
```

**✅ API deployed**

---

## Week 6: Frontend + Testing (4h)

```bash
# React
cd frontend
npx create-react-app .
# Create: Chat.js, Upload.js components
# Connect to API

npm run build
aws s3 sync build/ s3://$(cd ../terraform/aws && terraform output -raw frontend_bucket)

# Test
- Upload 5 PDFs
- Ask 10 queries
- Check cache in Redis
- Monitor in Grafana
```

**✅ Full system working**

---

## Week 7: Portability (3h)

**Create docs/MIGRATION.md:**

```markdown
# AWS → Azure
- EKS → AKS: helm charts unchanged
- S3 → Blob: Update storage SDK only
- ElastiCache → Azure Cache: ENV vars only

# Migration steps
1. Export Helm charts (no changes)
2. Change Terraform provider
3. Update app/services/storage.py (boto3 → azure SDK)
4. Redeploy

Effort: 4-8 hours
```

**Make Helm charts generic:**
- Use storageClassName: "default" (not gp2)
- Parameterize cloud-specific values

**✅ Migration guide complete**

---

## Week 8: Advanced + Docs (3h)

**Grafana:**
- Business metrics (queries/day, cache hit rate, costs)
- Alerts (Slack/email)

**Documentation:**
- README.md: Architecture, deployment, usage
- RUNBOOK.md: Deploy, update, rollback
- TROUBLESHOOTING.md: Common issues

**✅ Production-ready**

---

## Project Structure

```
rag-mvp/
├── docker-compose.yml
├── terraform/aws/
│   ├── backend.tf
│   ├── main.tf (EKS)
│   ├── redis.tf
│   └── s3.tf
├── helm/
│   ├── qdrant/
│   ├── rag-api/
│   └── monitoring/values.yaml
├── backend/
│   ├── Dockerfile
│   └── app/
│       ├── main.py
│       └── services/
└── frontend/src/
```

---

## Monthly Costs

| Service | Cost |
|---------|------|
| EKS | $73 |
| 2x t3.small | $30 |
| Redis t3.micro | $12 |
| S3 + EBS | $7 |
| CloudWatch | $10 |
| OpenAI | $20 |
| **TOTAL** | **$152** |

---

## Quick Commands

```bash
# Local
docker-compose up -d
uvicorn app.main:app --reload

# Terraform
terraform init/plan/apply/destroy

# K8s
kubectl get pods -A
kubectl logs <pod>
kubectl port-forward svc/<name> 8080:80

# Helm
helm install/upgrade/uninstall <name> ./chart
helm lint ./chart

# Monitoring
kubectl port-forward -n monitoring svc/monitoring-grafana 3000:80
```

---

## Cloud Portability Matrix

| Component | AWS | Azure | GCP | Code Changes |
|-----------|-----|-------|-----|--------------|
| K8s | EKS | AKS | GKE | None |
| Helm Charts | ✓ | ✓ | ✓ | None |
| Qdrant | ✓ | ✓ | ✓ | None |
| Redis | ElastiCache | Azure Cache | Memorystore | ENV only |
| Storage | S3 | Blob | Cloud Storage | SDK change |
| Monitoring | Prometheus | Prometheus | Prometheus | None |

**Portability: 90%** - Only storage SDK needs code changes

---

## Learning Outcomes

- Docker & Docker Compose
- Kubernetes (kubectl, pods, services)
- Helm (charts, templating)
- Terraform (IaC, modules)
- Prometheus + Grafana (monitoring)
- Multi-cloud patterns
- Production operations

---

## Troubleshooting

```bash
# Pod pending
kubectl describe pod <name>

# Can't connect
kubectl port-forward svc/<name> 8080:80

# TF locked
terraform force-unlock <id>

# EKS auth
aws eks update-kubeconfig --name rag-mvp --region us-east-1
```

---

**Start Week 0!**
