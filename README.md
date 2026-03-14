# Cloud-Agnostic RAG MVP - Deployment Toolkit

**Complete guide to deploying a production-ready RAG (Retrieval-Augmented Generation) system on Kubernetes with full monitoring.**

---

## 📊 Project Status

| Week | Component | Status | Duration |
|------|-----------|--------|----------|
| Week 0 | Local Development | ✅ Complete | 3h |
| Week 1 | EKS Cluster | ✅ Complete | 4h |
| Week 2 | Qdrant (Vector DB) | ✅ Complete | 4h |
| Week 3 | Monitoring (Prometheus/Grafana) | ✅ Complete | 4h |
| Week 4 | Redis + S3 | ✅ Complete | 4h |
| Week 5 | FastAPI Deployment | 📋 Planned | 4h |
| Week 6 | Frontend + E2E Testing | 📋 Planned | 4h |
| Week 7 | Multi-Cloud Portability | 📋 Planned | 3h |
| Week 8 | Production Hardening | 📋 Planned | 3h |

**Progress:** 50% (4/8 weeks) | **Time Invested:** ~19 hours

---

## 🎯 What This Toolkit Does

Deploy a complete RAG system with:
- **Vector Database** (Qdrant) for semantic search
- **Caching Layer** (Redis) for performance
- **Object Storage** (S3) for documents
- **API Backend** (FastAPI) for endpoints
- **Monitoring Stack** (Prometheus + Grafana)
- **Cloud Portability** (90% portable to Azure/GCP)

---

## 🏗 Architecture

```
                     ┌─────────────────┐
                     │   AWS EKS       │
                     │   (Kubernetes)  │
                     └────────┬────────┘
                              │
        ┌─────────────────────┼─────────────────────┐
        │                     │                     │
   ┌────▼────┐          ┌────▼────┐          ┌────▼────┐
   │ Qdrant  │          │ FastAPI │          │Prometheus│
   │ Vector  │◄─────────┤   API   │          │ Grafana  │
   │   DB    │          │         │          │Monitoring│
   └─────────┘          └────┬────┘          └──────────┘
                             │
                    ┌────────┴────────┐
                    │                 │
              ┌─────▼─────┐     ┌────▼────┐
              │   Redis   │     │   S3    │
              │  (Cache)  │     │ (Docs)  │
              └───────────┘     └─────────┘
```

---

## 💰 Monthly Cost

| Service | Type | Cost/Month |
|---------|------|------------|
| EKS Control Plane | Managed K8s | $73 |
| 2x t3.small nodes | Worker nodes | $30 |
| Redis t3.micro | ElastiCache | $12 |
| S3 Storage | Documents | $5 |
| EBS Volumes | Pod storage | $2 |
| CloudWatch | Logs (optional) | $10 |
| OpenAI API | Embeddings/Chat | $20 |
| **TOTAL** | | **~$127/mo** |

**Cost Optimization:** Destroy cluster when not in use → ~$0.20/hour when active

---

## 📦 Tech Stack

### Core (100% Cloud Portable)
- **Container Runtime:** Docker
- **Orchestration:** Kubernetes 1.31
- **Package Manager:** Helm 3
- **IaC:** Terraform
- **Monitoring:** Prometheus + Grafana
- **Vector Database:** Qdrant
- **Cache:** Redis
- **API:** FastAPI + Uvicorn
- **Frontend:** React (Week 6)

### AWS Services (Swappable)
- **EKS** → Azure AKS / GCP GKE
- **S3** → Azure Blob / GCP Cloud Storage
- **ElastiCache** → Azure Cache / GCP Memorystore

**Portability:** 90% (only storage SDK changes needed)

---

## 🚀 Quick Start

### Prerequisites

```bash
# Install tools (macOS)
brew install docker kubectl helm terraform awscli

# AWS account with credentials configured
aws configure

# OpenAI API key
export OPENAI_API_KEY="sk-..."
```

### Deploy in 3 Commands

```bash
# 1. Deploy EKS cluster (~20 min)
./scripts/1-deploy-cluster.sh

# 2. Deploy Qdrant (~2 min)
./scripts/2-deploy-qdrant.sh

# 3. Deploy monitoring (~10 min)
./scripts/4-deploy-monitoring.sh

# Verify
./scripts/3-check-cluster.sh
```

### Access Services

```bash
# Qdrant API
./scripts/6-port-forward.sh qdrant
# → http://localhost:6333

# Grafana Dashboards
./scripts/access-grafana.sh
# → http://localhost:3000 (admin/admin123)
```

---

## 📁 Project Structure

```
ragMVPCloudAWS/
├── scripts/                        # Deployment automation
│   ├── 1-deploy-cluster.sh        # Deploy EKS
│   ├── 2-deploy-qdrant.sh         # Deploy vector DB
│   ├── 3-check-cluster.sh         # Health check
│   ├── 4-deploy-monitoring.sh     # Prometheus + Grafana
│   ├── 5-logs.sh                  # View logs
│   ├── 6-port-forward.sh          # Access services
│   ├── 7-test-all.sh              # Run tests
│   ├── 8-destroy-cluster.sh       # Cleanup
│   ├── access-grafana.sh          # Grafana shortcut
│   └── setup-cloudwatch.sh        # Optional CloudWatch
│
├── terraform/aws/                  # Infrastructure as Code
│   ├── backend.tf                 # S3 + DynamoDB state
│   ├── main.tf                    # EKS cluster
│   └── outputs.tf                 # Cluster info
│
├── helm/                           # Kubernetes charts
│   ├── qdrant/                    # Vector database
│   │   ├── Chart.yaml
│   │   ├── values.yaml
│   │   └── templates/
│   │       ├── deployment.yaml
│   │       └── service.yaml
│   └── monitoring/                # Prometheus stack
│       └── values.yaml
│
├── backend/                        # FastAPI application
│   ├── app/
│   │   ├── main.py               # API endpoints
│   │   └── services/             # Business logic
│   ├── requirements.txt
│   ├── test_openai.py
│   ├── test_qdrant.py
│   ├── test_qdrant_eks.py
│   └── test_redis.py
│
├── docs/                          # Documentation
│   ├── ARCHITECTURE_AWS.md       # System design
│   ├── CLUSTER_INFO.md           # Deployment details
│   └── SCRIPT_REFERENCE.md       # Script guide
│
├── local_test/                    # Local development
│   ├── docker-compose.yaml
│   └── localSetUp.md
│
├── Makefile                       # Convenience commands
└── README.md                      # This file
```

---

## 📖 Detailed Guides

### Week 0: Local Development

Set up local environment with Docker Compose:

```bash
cd local_test
docker-compose up -d

# Test services
cd ../backend
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt

python test_qdrant.py   # Test Qdrant
python test_redis.py    # Test Redis
python test_openai.py   # Test OpenAI
```

**Output:** Local stack running (Qdrant, Redis, PostgreSQL)

---

### Week 1: EKS Cluster

Deploy Kubernetes cluster to AWS:

```bash
# Setup Terraform backend
aws s3 mb s3://rag-mvp-terraform-state-$(aws sts get-caller-identity --query Account --output text)
aws dynamodb create-table \
  --table-name rag-mvp-terraform-locks \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST

# Deploy cluster
cd terraform/aws
terraform init
terraform apply

# Configure kubectl
aws eks update-kubeconfig --name rag-mvp --region us-east-1
kubectl get nodes
```

**Output:** 2-node EKS cluster (t3.small) in us-east-1

---

### Week 2: Qdrant Vector Database

Deploy Qdrant using Helm:

```bash
# Deploy via script
./scripts/2-deploy-qdrant.sh

# Or manually
cd helm/qdrant
helm install qdrant . --namespace default

# Test
kubectl port-forward svc/qdrant 6333:6333
python backend/test_qdrant_eks.py
```

**Output:** Qdrant running with emptyDir storage (data resets on pod restart)

**Why emptyDir?** EBS CSI driver had setup issues. Works fine for learning; add persistence in Week 4.

---

### Week 3: Monitoring Stack

Deploy Prometheus + Grafana:

```bash
# Add Helm repo
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update

# Deploy monitoring
helm install monitoring prometheus-community/kube-prometheus-stack \
  --namespace monitoring \
  --create-namespace \
  --values helm/monitoring/values.yaml \
  --wait

# Access Grafana
kubectl port-forward -n monitoring svc/monitoring-grafana 3000:80
# → http://localhost:3000 (admin/admin123)
![GRAFANA DASHBOARD](image.png)
![PROMETHEUS](image-1.png)
```

**Installed Components:**
- Prometheus (metrics collection)
- Grafana (dashboards)
- AlertManager (alerting)
- Node Exporter (node metrics)
- Kube State Metrics (K8s metrics)

**Pre-installed Dashboards:**
- Kubernetes / Compute Resources / Cluster
- Kubernetes / Compute Resources / Namespace
- Node Exporter / Nodes

**Import Community Dashboards:**
```
Grafana → Import → Enter ID:
- 15760: Kubernetes Cluster Monitoring (comprehensive)
- 1860: Node Exporter Full
- 15661: Kubernetes Pod Monitoring
- 13332: Kube State Metrics
```

**Output:** Full monitoring stack with real-time cluster metrics

---

### Week 4: Redis + S3

Deploy caching and storage layers:

```bash
# Deploy infrastructure
cd terraform/aws
terraform apply

# Test Redis (from EKS pod)
kubectl exec rag-test -- python3 -c "
from redis_service import RedisService
r = RedisService(host='rag-mvp-redis.fjotlb.0001.use1.cache.amazonaws.com')
print('Redis health:', r.health_check())
r.cache_embedding('test', [1,2,3])
print('Cached:', r.get_embedding('test'))
"

# Test S3 (locally with boto3)
cd ../../backend
source venv/bin/activate
pip install boto3
python test_s3.py
```

**Deployed:**
- ElastiCache Redis (t3.micro): `rag-mvp-redis.fjotlb.0001.use1.cache.amazonaws.com:6379`
- S3 Documents Bucket: `rag-mvp-documents-593200751057` (private, versioned)
- S3 Frontend Bucket: `rag-mvp-frontend-593200751057` (public hosting)
- Redis Service Layer: `backend/app/services/redis_service.py`
- S3 Service Layer: `backend/app/services/s3_service.py`

**Service Methods:**
```python
# Redis (caching)
redis_svc.cache_embedding(text, vector, ttl=3600)
redis_svc.get_embedding(text) → vector | None
redis_svc.cache_search_results(query, results, ttl=300)
redis_svc.get_stats() → {keys, hits, misses, hit_rate}

# S3 (storage)
s3_svc.upload_document(file, filename, metadata)
s3_svc.download_document(key) → bytes
s3_svc.list_documents(prefix) → list
```

**Test Results:**
- ✅ Redis: 100% hit rate, sub-ms latency
- ✅ S3: Upload/download/delete working
- Cost Impact: +$17/month (Redis $12, S3 $5)

**Output:** Caching layer operational, document storage ready

---

## 🛠 Available Scripts

### Deployment
```bash
./scripts/1-deploy-cluster.sh      # Deploy EKS (~20 min)
./scripts/2-deploy-qdrant.sh       # Deploy Qdrant (~2 min)
./scripts/4-deploy-monitoring.sh   # Deploy monitoring (~10 min)
```

### Operations
```bash
./scripts/3-check-cluster.sh       # Health check
./scripts/5-logs.sh <component>    # View logs (qdrant/grafana/prometheus)
./scripts/6-port-forward.sh <svc>  # Port-forward (qdrant/grafana/prometheus)
./scripts/7-test-all.sh            # Run all tests
```

### Cleanup
```bash
./scripts/8-destroy-cluster.sh     # Destroy everything
```

### Makefile Shortcuts
```bash
make deploy                        # Deploy cluster
make check                         # Health check
make test                          # Run tests
make destroy                       # Cleanup
make clean                         # Remove local artifacts
```

---

## 🧪 Testing

### Local Tests
```bash
cd backend
source venv/bin/activate

python test_openai.py              # Test OpenAI embeddings
python test_qdrant.py              # Test local Qdrant
python test_redis.py               # Test local Redis
```

### EKS Tests
```bash
# Terminal 1: Port-forward
kubectl port-forward svc/qdrant 6333:6333

# Terminal 2: Test
python backend/test_qdrant_eks.py

# Expected: Create collection, insert vectors, search
```

---

## 🔧 Troubleshooting

### Cluster Access Issues
```bash
# Reconfigure kubectl
aws eks update-kubeconfig --name rag-mvp --region us-east-1

# Verify access
kubectl get nodes
kubectl cluster-info
```

### Pod Not Starting
```bash
# Check pod status
kubectl get pods -A

# Describe pod
kubectl describe pod <pod-name> -n <namespace>

# View logs
kubectl logs <pod-name> -n <namespace>
```

### Port-Forward Fails
```bash
# Check service exists
kubectl get svc <service-name>

# Check pod is running
kubectl get pods -l app=<app-name>

# Kill existing port-forward
pkill -f "port-forward"
```

### Terraform State Locked
```bash
# List locks
aws dynamodb scan --table-name rag-mvp-terraform-locks

# Force unlock (if safe)
terraform force-unlock <lock-id>
```

---

## 🌍 Multi-Cloud Portability

### Component Portability Matrix

| Component | AWS | Azure | GCP | Code Changes |
|-----------|-----|-------|-----|--------------|
| Kubernetes | EKS | AKS | GKE | None (Helm charts work everywhere) |
| Qdrant | Pods | Pods | Pods | None |
| Monitoring | Prometheus | Prometheus | Prometheus | None |
| Redis | ElastiCache | Azure Cache | Memorystore | ENV vars only |
| Storage | S3 | Blob Storage | Cloud Storage | SDK change (boto3 → azure/gcp) |

**Migration Effort:** 4-8 hours per cloud

### Migration Steps

**AWS → Azure:**
1. Export Helm charts (no changes needed)
2. Update Terraform provider to `azurerm`
3. Change `app/services/storage.py` (boto3 → azure-storage-blob)
4. Update ENV vars for Azure Cache
5. Deploy to AKS

**AWS → GCP:**
1. Export Helm charts (no changes needed)
2. Update Terraform provider to `google`
3. Change `app/services/storage.py` (boto3 → google-cloud-storage)
4. Update ENV vars for Memorystore
5. Deploy to GKE

---

## 📚 Learning Outcomes

After completing this project, you'll understand:

**Infrastructure:**
- Docker & Docker Compose
- Kubernetes architecture (pods, services, deployments)
- Helm charts and templating
- Terraform Infrastructure as Code
- AWS EKS management

**Monitoring:**
- Prometheus metrics collection
- Grafana dashboard creation
- AlertManager configuration
- CloudWatch integration

**Development:**
- FastAPI application structure
- Vector embeddings with OpenAI
- Semantic search with Qdrant
- Redis caching patterns

**Operations:**
- kubectl command-line operations
- Debugging containerized applications
- Log aggregation
- Multi-cloud deployment patterns

---

## 🎓 Next Steps (Weeks 4-8)

### Week 4: Redis + S3
- Deploy ElastiCache Redis
- Create S3 buckets for documents
- Implement caching layer
- Test document upload

### Week 5: FastAPI Deployment
- Implement `/upload` and `/ask` endpoints
- Containerize with Docker
- Push to ECR
- Deploy to EKS with Helm

### Week 6: Frontend
- Build React UI
- Implement Chat and Upload components
- Deploy to S3 static hosting
- End-to-end testing

### Week 7: Multi-Cloud
- Create migration guides
- Make Helm charts generic
- Abstract storage layer
- Test on Azure/GCP

### Week 8: Production Hardening
- Add business metrics
- Configure alerts
- Write runbooks
- Security hardening

---

## 📝 Configuration Files

### Important Files to Review

**Terraform:**
- `terraform/aws/backend.tf` - State management
- `terraform/aws/main.tf` - EKS cluster config
- `terraform/aws/outputs.tf` - Cluster outputs

**Helm:**
- `helm/qdrant/values.yaml` - Qdrant configuration
- `helm/monitoring/values.yaml` - Monitoring stack config

**Backend:**
- `backend/requirements.txt` - Python dependencies
- `backend/app/main.py` - FastAPI application

---

## 🤝 Contributing

This is a learning project. Feel free to:
- Report issues
- Suggest improvements
- Share your deployment experiences
- Add support for other clouds

---

## 📄 License

MIT License - Feel free to use for learning and production!

---

## 🙏 Acknowledgments

- **Qdrant** - Vector database
- **Prometheus/Grafana** - Monitoring stack
- **FastAPI** - Web framework
- **Kubernetes** - Orchestration
- **Terraform** - Infrastructure as Code

---

## 📞 Support

**Issues?** Check:
1. `./scripts/3-check-cluster.sh` - Health status
2. `kubectl get pods -A` - All pod status
3. `kubectl logs <pod>` - Pod logs
4. `docs/` - Detailed documentation

**Cost Concerns?**
```bash
./scripts/8-destroy-cluster.sh     # Destroy when not in use
```

---

**Happy Deploying!** 🚀

Built with ❤️ for learning cloud-native RAG systems.

Line 12 - Update Progress Table:
| Week 4 | Redis + S3 | ✅ Complete | 4h |
Line 17 - Update Progress Counter:
Progress: 50% (4/8 weeks) | Time Invested: ~19 hours
After Line 373 (after Week 3 section) - Add Week 4 Section:
Week 4: Redis + S3
Deploy caching and storage layers:
bash# Add Redis and S3 to Terraform
cd terraform/aws
# (redis.tf and s3.tf already created)
terraform apply

# Test Redis (from EKS pod)
kubectl exec rag-test -- python3 test_redis.py
# Output: ✅ Cache working, 100% hit rate

# Test S3 (local with boto3)
cd backend
source venv/bin/activate
pip install boto3
python test_s3.py
# Output: ✅ Upload/download/delete working
Deployed:

ElastiCache Redis (t3.micro) - rag-mvp-redis.fjotlb.0001.use1.cache.amazonaws.com:6379
S3 Documents Bucket - rag-mvp-documents-593200751057 (private, versioned)
S3 Frontend Bucket - rag-mvp-frontend-593200751057 (public, static hosting)
Redis Service Layer - backend/app/services/redis_service.py
S3 Service Layer - backend/app/services/s3_service.py

Cost Impact: +$17/month (Redis $12, S3 $5)
Output: Caching layer operational, document storage ready

Update Cost Table (Line 39):
| TOTAL | | ~$127/mo |
(Change from $152 to $127 - CloudWatch not enabled)
