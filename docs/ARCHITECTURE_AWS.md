# EKS Architecture - Qdrant Deployment

Visual guide to Qdrant on EKS and port-forwarding mechanism.

---

## EKS Cluster Architecture

```
┌────────────────────────────────────────────────────────────┐
│              AWS EKS Cluster (rag-mvp)                     │
│                                                            │
│  Control Plane (AWS Managed)                               │
│  ├─ API Server                                            │
│  ├─ etcd (state)                                          │
│  └─ Scheduler                                             │
│                                                            │
│  Worker Nodes (2x t3.small EC2)                           │
│  ┌──────────────────┐      ┌──────────────────┐          │
│  │   Node 1         │      │   Node 2         │          │
│  │                  │      │                  │          │
│  │  ┌────────────┐  │      │  ┌────────────┐  │          │
│  │  │ Qdrant Pod │  │      │  │System Pods │  │          │
│  │  │ :6333      │  │      │  │(coredns)   │  │          │
│  │  │ emptyDir   │  │      │  └────────────┘  │          │
│  │  └────────────┘  │      │                  │          │
│  └──────────────────┘      └──────────────────┘          │
│                                                            │
│  Service: qdrant (ClusterIP 10.100.x.x)                   │
│  ├─ Selector: app=qdrant                                  │
│  └─ Ports: 6333 (http), 6334 (grpc)                      │
└────────────────────────────────────────────────────────────┘
            ▲
            │ kubectl commands
            │
     ┌──────┴────────┐
     │  Your MacBook │
     └───────────────┘
```

---

## Port-Forward Flow

```
MacBook                          AWS EKS
───────                          ───────

Python Script                  
localhost:6333                  
    │                          
    ▼                          
kubectl port-forward ────HTTPS───▶ EKS API Server
(intercepts request)                    │
                                        │
                                        ▼
                                 Service: qdrant
                                 ClusterIP
                                        │
                                        ▼
                                 Qdrant Pod
                                 Container :6333

Commands:
Terminal 1: kubectl port-forward svc/qdrant 6333:6333
Terminal 2: python test_qdrant_eks.py

Flow:
1. Python → localhost:6333
2. kubectl creates encrypted tunnel to API Server
3. API Server routes to Service
4. Service routes to Pod
5. Response back through same path
```

---

## Kubernetes Resources

```
Helm Release: qdrant
│
├─ Deployment: qdrant
│  └─ ReplicaSet: qdrant-xxxxx
│     └─ Pod: qdrant-xxxxx-yyyyy
│        ├─ Container: qdrant/qdrant:latest
│        │  ├─ Ports: 6333, 6334
│        │  ├─ CPU: 100m-250m
│        │  └─ Memory: 256Mi-512Mi
│        └─ Volume: emptyDir → /qdrant/storage
│
└─ Service: qdrant
   ├─ Type: ClusterIP
   ├─ Selector: app=qdrant
   └─ Ports: 6333→6333, 6334→6334
```

---

## Storage Comparison

```
emptyDir (Current):              PersistentVolume (Future):
───────────────────              ──────────────────────────

Pod                              Pod
 └─ /qdrant/storage               └─ /qdrant/storage
      ↓                                ↓
    emptyDir                        PersistentVolumeClaim
    (node temp dir)                    ↓
                                    PersistentVolume
✗ Lost on pod restart                  ↓
✓ Fast (local)                      AWS EBS Volume (10GB)
✓ Simple                         
                                 ✓ Survives pod restart
                                 ✓ Can migrate pods
                                 ✗ Requires CSI driver
                                 ✗ Costs $0.80/month
```

---

## Network Details

```
How Service Routes to Pod:
──────────────────────────

Service: qdrant
├─ ClusterIP: 10.100.x.x (virtual IP)
├─ Selector: app=qdrant
└─ Endpoints: 192.168.1.x:6333 (pod IP)

When request hits Service:
1. kube-proxy creates iptables rules
2. Traffic NAT'd from ClusterIP → Pod IP
3. Pod receives request on port 6333
4. Response goes back to caller
```

---

## Quick Commands

```bash
# Cluster access
aws eks update-kubeconfig --name rag-mvp --region us-east-1

# View resources
kubectl get nodes

Week 4 Architecture - Redis + S3
AWS Cloud
│
├── EKS Cluster (rag-mvp)
│   └── Pods connect to external services below
│
├── ElastiCache Redis
│   ├── Endpoint: rag-mvp-redis.fjotlb.0001.use1.cache.amazonaws.com:6379
│   ├── Type: t3.micro (555MB)
│   ├── Security Group: Ingress from VPC (172.31.0.0/16)
│   └── Use Case:
│       ├── Cache embeddings (1 hour TTL)
│       └── Cache search results (5 min TTL)
│
└── S3 Buckets
    ├── rag-mvp-documents-593200751057
    │   ├── Access: Private (IAM roles needed - Week 5)
    │   ├── Versioning: Enabled
    │   ├── Path: documents/YYYYMMDD-HHMMSS-filename
    │   └── Use Case: PDF/document storage
    │
    └── rag-mvp-frontend-593200751057
        ├── Access: Public (website hosting)
        ├── Website: .s3-website-us-east-1.amazonaws.com
        └── Use Case: React app (Week 6)

Service Layers
python# Redis Service (backend/app/services/redis_service.py)
RedisService(host, port)
├── cache_embedding(text, vector, ttl=3600)
├── get_embedding(text) → vector | None
├── cache_search_results(query, results, ttl=300)
├── get_search_results(query) → results | None
├── get_stats() → {keys, hits, misses, hit_rate}
└── health_check() → bool

# S3 Service (backend/app/services/s3_service.py)
S3Service(bucket_name)
├── upload_document(file, filename, metadata)
├── download_document(key) → bytes
├── list_documents(prefix) → list[docs]
├── delete_document(key)
├── get_document_metadata(key)
└── health_check() → bool

Testing Results
✅ Redis (from EKS pod):
   - Health: OK
   - Cache: Working
   - Stats: 100% hit rate

✅ S3 (from local with AWS creds):
   - Health: OK
   - Upload: Working
   - Download: Working
   - Delete: Working
