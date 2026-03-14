# RAG MVP - EKS Cluster Information

## Cluster Details
- **Name:** rag-mvp
- **Region:** us-east-1
- **Kubernetes Version:** 1.31.14-eks-70ce843
- **Account ID:** 593200751057
- **Nodes:** 2x t3.small (ip-172-31-10-234, ip-172-31-90-126)
- **Storage:** gp2 StorageClass (no EBS CSI driver - using emptyDir)
- **Created:** February 21, 2026
- **Status:** ✅ Operational

---

## Deployed Components

### Week 1-2: Core Infrastructure
- ✅ EKS Cluster (2 worker nodes)
- ✅ Qdrant Vector Database (emptyDir storage)
- ✅ kubectl configured

### Week 3: Monitoring Stack
- ✅ Prometheus (metrics collection)
- ✅ Grafana (dashboards)
- ✅ AlertManager (alerting)
- ✅ Node Exporter (node metrics)
- ✅ Kube State Metrics (K8s metrics)

### Week 4: External Services

✅ ElastiCache Redis (rag-mvp-redis.fjotlb.0001.use1.cache.amazonaws.com:6379)
✅ S3 Documents Bucket (rag-mvp-documents-593200751057)
✅ S3 Frontend Bucket (rag-mvp-frontend-593200751057)
✅ Redis Service Layer (redis_service.py)
✅ S3 Service Layer (s3_service.py)
---

## Quick Access Commands

### Cluster Configuration
```bash
# Configure kubectl
aws eks update-kubeconfig --name rag-mvp --region us-east-1

# Verify access
kubectl cluster-info
kubectl get nodes
```

### Health Checks
```bash
# Quick health check
./scripts/3-check-cluster.sh

# Check all pods
kubectl get pods -A

# Check services
kubectl get svc -A
```

### Access Services
```bash
# Qdrant API
./scripts/6-port-forward.sh qdrant
# → http://localhost:6333

# Grafana Dashboard
./scripts/access-grafana.sh
# → http://localhost:3000 (admin/admin123)

# Prometheus UI
kubectl port-forward -n monitoring svc/monitoring-kube-prometheus-prometheus 9090:9090
# → http://localhost:9090
```

### View Logs
```bash
# Qdrant logs
./scripts/5-logs.sh qdrant

# Grafana logs
./scripts/5-logs.sh grafana

# All monitoring pods
kubectl get pods -n monitoring
kubectl logs -n monitoring <pod-name>
```

---

## Cost Breakdown

### Monthly Costs
| Service | Type | Cost/Month |
|---------|------|------------|
| EKS Control Plane | Managed Kubernetes | $73.00 |
| 2x t3.small nodes | EC2 instances (us-east-1) | $30.24 |
| EBS volumes | Node storage (~20GB each) | $6.40 |
| Monitoring (emptyDir) | No additional cost | $0.00 |
| Qdrant (emptyDir) | No additional cost | $0.00 |
| **Subtotal** | **Current Setup** | **$109.64** |
| Redis t3.micro | ElastiCache (Week 4) | $12.41 |
| S3 storage | Documents (Week 4) | $5.00 |
| CloudWatch | Logs (optional) | $10.00 |
| OpenAI API | Embeddings/Chat (usage-based) | ~$20.00 |
| **Total (Full Stack)** | **Weeks 4+** | **~$157.05** |

### Hourly Rate
- **Current:** ~$0.15/hour
- **Full stack:** ~$0.22/hour

### Cost Optimization
```bash
# Destroy cluster when not in use
./scripts/8-destroy-cluster.sh

# Recreate when needed (~20 min)
./scripts/1-deploy-cluster.sh
```

---

## Cluster Endpoints

### Kubernetes API
```
https://F41A8F6887D72E1FEE8CE6B748A44FE5.gr7.us-east-1.eks.amazonaws.com
```

### Services (Internal)
```bash
# Qdrant
qdrant.default.svc.cluster.local:6333

# Grafana
monitoring-grafana.monitoring.svc.cluster.local:80

# Prometheus
monitoring-kube-prometheus-prometheus.monitoring.svc.cluster.local:9090
```

---

## Namespaces

```bash
# Default namespace (applications)
kubectl get pods -n default

# Monitoring namespace
kubectl get pods -n monitoring

# System namespace
kubectl get pods -n kube-system
```

---

## Storage Configuration

### Current Setup (EmptyDir)
- **Type:** emptyDir (temporary storage)
- **Location:** Node local disk
- **Persistence:** ❌ Lost on pod restart
- **Use Case:** Development/testing
- **Cost:** $0 (included in node storage)

### Why EmptyDir?
EBS CSI driver had setup issues during Week 2. EmptyDir works fine for:
- ✅ Learning and development
- ✅ Testing deployments
- ✅ Cost optimization

### Future (Week 4+)
- Consider S3 for Qdrant snapshots
- Redis ElastiCache (managed, no local storage needed)
- Production apps may need PersistentVolumes

---

## Terraform State

### Backend Configuration
- **S3 Bucket:** `rag-mvp-terraform-state-593200751057`
- **DynamoDB Table:** `rag-mvp-terraform-locks`
- **Region:** us-east-1
- **State File:** `dev/terraform.tfstate`

### View State
```bash
cd terraform/aws

# Show current state
terraform show

# List resources
terraform state list

# Get outputs
terraform output
```

---

## Useful Terraform Commands

```bash
cd ~/Desktop/ALPHA/ragMVPCloudAWS/terraform/aws

# View cluster info
terraform output

# Plan changes
terraform plan

# Apply changes
terraform apply

# Destroy cluster
terraform destroy
```

---

## Monitoring Access

### Grafana Dashboards
**URL:** http://localhost:3000 (after port-forward)  
**Username:** admin  
**Password:** admin123

**Pre-installed Dashboards:**
- Kubernetes / Compute Resources / Cluster
- Kubernetes / Compute Resources / Namespace (Pods)
- Kubernetes / Compute Resources / Node (Pods)

**Import These (Dashboard ID):**
- 15760: Kubernetes Cluster Monitoring
- 1860: Node Exporter Full
- 15661: Kubernetes Pod Monitoring
- 13332: Kube State Metrics

### Prometheus Queries
**URL:** http://localhost:9090 (after port-forward)

**Useful Queries:**
```promql
# Node CPU usage
100 - (avg by (instance) (irate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)

# Pod memory usage
sum(container_memory_usage_bytes{pod=~"qdrant.*"}) by (pod)

# Cluster pod count
count(kube_pod_info)
```

---

## Troubleshooting

### Pod Issues
```bash
# Describe pod
kubectl describe pod <pod-name> -n <namespace>

# View logs
kubectl logs <pod-name> -n <namespace>

# Get events
kubectl get events -n <namespace> --sort-by='.lastTimestamp'
```

### Connection Issues
```bash
# Reconfigure kubectl
aws eks update-kubeconfig --name rag-mvp --region us-east-1

# Test connection
kubectl cluster-info
kubectl get nodes

# Check API server
curl -k $(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}')
```

### Port-Forward Issues
```bash
# Kill existing port-forwards
pkill -f "port-forward"

# Restart port-forward
kubectl port-forward svc/qdrant 6333:6333
```

---

## Cleanup / Destroy

### Safe Destruction Process
```bash
# 1. Uninstall Helm releases
helm uninstall qdrant
helm uninstall monitoring -n monitoring

# 2. Delete namespaces
kubectl delete namespace monitoring

# 3. Destroy infrastructure
cd terraform/aws
terraform destroy

# Confirm: type 'yes'
```

### What Gets Deleted
- ✅ EKS cluster
- ✅ Worker nodes (EC2)
- ✅ Security groups
- ✅ IAM roles
- ✅ All deployed applications

### What Persists
- ✅ Terraform state (S3)
- ✅ Terraform locks (DynamoDB)
- ✅ Your code (local files)

---

## Deployment History

| Date | Event | Duration | Cost |
|------|-------|----------|------|
| 2026-02-21 | Week 1: EKS deployed | 20 min | Start |
| 2026-02-21 | Week 2: Qdrant deployed | 5 min | - |
| 2026-02-21 | Week 3: Monitoring deployed | 30 min | - |
| TBD | Week 4: Redis + S3 | - | +$17/mo |

---

## Next Steps

### Week 4 (Planned)
- [ ] Deploy Redis ElastiCache
- [ ] Create S3 buckets
- [ ] Test caching layer
- [ ] Document upload workflow

### Week 5 (Planned)
- [ ] Deploy FastAPI backend
- [ ] Implement /upload endpoint
- [ ] Implement /ask endpoint
- [ ] End-to-end RAG pipeline

---

## Support

**Issues?**
1. Run `./scripts/3-check-cluster.sh`
2. Check pod logs: `kubectl logs <pod>`
3. Review events: `kubectl get events -A`
4. Consult `docs/` for guides

**Cost Concerns?**
```bash
# Destroy when not in use
./scripts/8-destroy-cluster.sh

# Estimated savings: $109/month
```

---

**Last Updated:** February 21, 2026  
**Cluster Status:** ✅ Operational  

Line 58 - Update Terraform Outputs Section (add after existing outputs):
Week 4 Outputs
bashredis_endpoint = "rag-mvp-redis.fjotlb.0001.use1.cache.amazonaws.com"
redis_port = "6379"
documents_bucket = "rag-mvp-documents-593200751057"
frontend_bucket = "rag-mvp-frontend-593200751057"
frontend_website_endpoint = "rag-mvp-frontend-593200751057.s3-website-us-east-1.amazonaws.com"
Line 65 - Update Monthly Costs Table (Change Subtotal):
| Subtotal | Week 1-4 Setup | $127.05 |
Add new rows:
| Redis t3.micro | ElastiCache (Week 4) | $12.41 |
| S3 storage | Documents (Week 4) | $5.00 |
Line 195 - Update Deployment History:
| 2026-03-14 | Week 4: Redis + S3 deployed | 4 hours | +$17/mo |
Line 202 - Update Week 4 Status:
Week 4 (Complete ✅)

 Deploy Redis ElastiCache
 Create S3 buckets
 Test caching layer
 Implement service layers

Line 226 - Update Last Updated:
Last Updated: March 14, 2026
Cluster Status: ✅ Operational (Week 4 Complete)
Progress: 50% (4/8 weeks)