8-Week Implementation Plan
Week 0: Local Development Setup (3 hours)
Environment Setup:

 Install: Docker Desktop, kubectl, helm, terraform, aws-cli
 Create OpenAI account, get API key ($50 limit)
 Create AWS account, IAM admin user, configure CLI
 Create GitHub repo

Local Stack with Docker Compose:

 Create docker-compose.yml with Qdrant, Redis, PostgreSQL
 Run locally: docker-compose up
 Test Qdrant connection (localhost:6333)
 Test Redis connection (localhost:6379)

FastAPI Hello World:

 Create FastAPI project, health endpoint
 Run locally: uvicorn app.main:app --reload
 Test: curl http://localhost:8000/health

Deliverable: Everything running locally on Docker

Week 1: Terraform + EKS Setup (4 hours)
Terraform Backend:

 Create S3 bucket for state, DynamoDB for locking
 Configure backend.tf

EKS Cluster:

 Write Terraform for EKS (2x t3.small nodes)
 Add EBS CSI driver addon
 Add IAM roles for cluster access
 Apply: terraform apply (~20 min)
 Configure kubectl: aws eks update-kubeconfig

Verification:

 kubectl get nodes (2 nodes Ready)
 kubectl get storageclass (gp2 exists)

Learning: Terraform modules, EKS architecture, kubectl basics
Deliverable: EKS cluster running

Week 2: Helm Basics + Deploy Qdrant (4 hours)
Learn Helm:

 Install Helm CLI
 Add Helm repos: helm repo add bitnami https://charts.bitnami.com/bitnami
 Understand charts, values.yaml, releases

Create Qdrant Helm Chart:

 Create helm/qdrant/ directory
 Write Chart.yaml, values.yaml, templates/
 Templates: deployment.yaml, service.yaml, pvc.yaml
 Install: helm install qdrant ./helm/qdrant

Alternative - Use K8s Manifests:

 Deploy Qdrant with kubectl (if Helm is complex)
 Port-forward: kubectl port-forward svc/qdrant 6333:6333
 Test connection from laptop

Learning: Helm templating, K8s deployments, PVCs
Deliverable: Qdrant running on EKS, accessible via port-forward

Week 3: Monitoring Stack (4 hours)
Deploy Prometheus + Grafana:

 Add Helm repo: prometheus-community
 Create custom values.yaml (reduce resources for cost)
 Install: helm install monitoring prometheus-community/kube-prometheus-stack -f values.yaml
 Port-forward Grafana: kubectl port-forward svc/monitoring-grafana 3000:80
 Login: admin/prom-operator

Configure Dashboards:

 Import dashboard: Kubernetes cluster monitoring (ID: 15760)
 Create custom dashboard: Qdrant metrics
 Add CloudWatch datasource (optional)

Enable CloudWatch Container Insights:

 Deploy CloudWatch agent via kubectl
 View metrics in AWS Console

Learning: Prometheus queries, Grafana dashboards, metrics scraping
Deliverable: Full monitoring stack operational

Week 4: Redis + S3 with Terraform (4 hours)
Add to Terraform:

 ElastiCache Redis (cache.t3.micro)
 S3 bucket for documents (versioning, CORS)
 S3 bucket for frontend (static website)
 IAM roles for pod access to S3
 Security groups
 Apply: terraform apply

Test Access:

 Deploy test pod with Redis/S3 access
 Test Redis: redis-cli -h <endpoint> PING
 Test S3: aws s3 ls s3://<bucket>

Learning: Terraform resources, IAM for pods, service integration
Deliverable: Redis and S3 operational

Week 5: Backend - FastAPI + Helm Chart (4 hours)
Build FastAPI App:

 Implement endpoints: /health, /upload, /ask
 Add OpenAI service (embeddings, chat)
 Add Qdrant service (vector storage, search)
 Add Redis caching logic
 Test locally with Docker Compose

Containerize:

 Write Dockerfile (multi-stage build)
 Build: docker build -t rag-api:latest .
 Push to ECR: Create repo, authenticate, push

Create Helm Chart:

 Create helm/rag-api/ chart
 Templates: deployment, service, configmap, secret
 Values: image, replicas, resources, env vars
 Install: helm install rag-api ./helm/rag-api

Expose API:

 Create LoadBalancer service
 Get external URL: kubectl get svc rag-api
 Test: curl http://<external-ip>/health

Learning: Docker best practices, Helm charts, K8s secrets
Deliverable: FastAPI running on EKS, accessible externally

Week 6: Frontend + Full Integration (4 hours)
React App:

 Create React app: npx create-react-app frontend
 Build Chat component (message list, input)
 Build Upload component (file picker)
 Connect to API: axios service
 Test locally: npm start

Deploy to S3:

 Build: npm run build
 Sync to S3: aws s3 sync build/ s3://<bucket>
 Access: http://<bucket>.s3-website-us-east-1.amazonaws.com

End-to-End Testing:

 Upload 5 test PDFs
 Ask 10 test queries
 Verify caching (check Redis)
 Monitor in Grafana (latency, errors)

Learning: React deployment, S3 static hosting, integration testing
Deliverable: Working end-to-end RAG system

Week 7: Cloud Portability Prep (3 hours)
Abstract Cloud Services:

 Document AWS → Azure → GCP equivalents
 Create Terraform modules with provider variables
 Test changing provider (don't actually deploy)

Create Migration Guide:

 AWS EKS → Azure AKS steps
 AWS S3 → Azure Blob steps
 Redis → Azure Cache steps
 What changes in Helm charts (nothing!)
 What changes in app code (S3 SDK only)

Helm Chart Portability:

 Use generic storage class (not gp2)
 Parameterize all cloud-specific values
 Test chart validation: helm lint

Learning: Multi-cloud patterns, abstraction layers
Deliverable: Migration documentation, portable Helm charts

Week 8: Advanced Monitoring + Documentation (3 hours)
Advanced Grafana:

 Create business dashboards (queries/day, costs, cache hit rate)
 Set up alerts (high latency, errors, costs)
 Configure Slack/email notifications

Prometheus Custom Metrics:

 Add custom metrics to FastAPI (cache hits, embedding calls)
 Create ServiceMonitor for scraping
 Build custom dashboard

Documentation:

 Write comprehensive README (architecture, deployment, usage)
 Create runbooks (deploy, update, rollback, troubleshoot)
 Document costs breakdown
 Create architecture diagrams (local, AWS, portable)

Cleanup Options:

 Script to destroy all: terraform destroy
 Script to scale down: reduce node count to 0
 Cost optimization review

Deliverable: Production-ready documentation

Project Structure
rag-mvp/
├── docker-compose.yml           # Local development
├── terraform/
│   └── aws/
│       ├── backend.tf
│       ├── main.tf              # EKS, VPC
│       ├── redis.tf             # ElastiCache
│       ├── s3.tf                # Buckets
│       └── outputs.tf
├── helm/
│   ├── qdrant/                  # Qdrant chart
│   ├── rag-api/                 # FastAPI chart
│   └── monitoring/              # Custom values for prometheus
├── backend/
│   ├── Dockerfile
│   ├── app/
│   │   ├── main.py
│   │   ├── services/            # OpenAI, Qdrant, Redis
│   │   └── api/                 # Endpoints
│   └── requirements.txt
├── frontend/
│   └── src/
└── docs/
    ├── ARCHITECTURE.md
    ├── AWS-TO-AZURE.md          # Migration guide
    └── RUNBOOK.md

Monthly Cost Breakdown
ServiceAWSAzure EquivalentGCP EquivalentCostK8s ControlEKS $73AKS FreeGKE $73$73Nodes2x t3.small2x B2s2x e2-small$30RedisElastiCacheAzure CacheMemorystore$12StorageS3 10GBBlob 10GBCloud Storage$1MonitoringCloudWatchAzure MonitorCloud Monitoring$10OpenAI API---$20TOTAL~$146/month

Cloud Portability Matrix
ComponentAWSAzureGCPCode ChangesKubernetesEKSAKSGKENone (kubectl/helm same)QdrantEKS podAKS podGKE podNoneRedisElastiCacheAzure CacheMemorystoreENV var onlyStorageS3Blob StorageCloud StorageSDK change (boto3→azure→gcp)MonitoringPrometheusPrometheusPrometheusNoneIaCTerraformTerraformTerraformProvider change only
Portability Score: 90% - Only storage SDK needs code changes

Key Learning Outcomes
By Week 4: Docker, Terraform, Kubernetes, Helm basics
By Week 6: Full-stack cloud deployment, monitoring
By Week 8: Multi-cloud patterns, production operations
Skills Gained:

Container orchestration (K8s)
Infrastructure as Code (Terraform)
Package management (Helm)
Observability (Prometheus/Grafana)
Cloud architecture patterns
Migration strategies
