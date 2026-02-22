# Missing Scripts - Create These Files

Copy and paste each script into your project.

---

## 1. deploy-cluster.sh (Deploy EKS)

```bash
cat > 1-deploy-cluster.sh << 'EOF'
#!/bin/bash
set -e

echo "=== Deploy EKS Cluster ==="

cd terraform/aws

echo "Step 1: Initialize Terraform..."
terraform init

echo ""
echo "Step 2: Planning deployment..."
terraform plan

echo ""
read -p "Continue with deployment? (yes/no): " confirm
if [ "$confirm" != "yes" ]; then
    echo "Deployment cancelled."
    exit 0
fi

echo ""
echo "Step 3: Applying Terraform (takes ~20 minutes)..."
terraform apply

echo ""
echo "Step 4: Configure kubectl..."
aws eks update-kubeconfig --name rag-mvp --region us-east-1

echo ""
echo "Step 5: Verify cluster..."
kubectl get nodes
kubectl get pods -A

echo ""
echo "✅ EKS cluster deployed successfully!"
echo ""
echo "Cluster details:"
terraform output
EOF

chmod +x deploy-cluster.sh
```

---

## 2. deploy-qdrant.sh (Deploy Qdrant)

```bash
cat > 2-deploy-qdrant.sh << 'EOF'
#!/bin/bash
set -e

echo "=== Deploy Qdrant to EKS ==="

# Step 1: Verify cluster access
echo "Step 1: Verifying cluster access..."
if ! kubectl get nodes &> /dev/null; then
    echo "❌ Cannot access cluster. Run:"
    echo "   aws eks update-kubeconfig --name rag-mvp --region us-east-1"
    exit 1
fi

echo "✓ Cluster accessible"
kubectl get nodes

# Step 2: Deploy Qdrant
echo ""
echo "Step 2: Deploying Qdrant with Helm..."
cd helm/qdrant
helm install qdrant . --namespace default

# Step 3: Wait for pod
echo ""
echo "Step 3: Waiting for Qdrant pod to be ready..."
kubectl wait --for=condition=Ready pod -l app=qdrant --timeout=300s

# Step 4: Verify
echo ""
echo "Step 4: Verifying deployment..."
kubectl get pods -l app=qdrant
kubectl get svc qdrant

echo ""
echo "✅ Qdrant deployed successfully!"
echo ""
echo "Access Qdrant:"
echo "  kubectl port-forward svc/qdrant 6333:6333"
echo "  Then test with: python backend/test_qdrant_eks.py"
EOF

chmod +x deploy-qdrant.sh
```

---

## 3. check-cluster.sh (Health Check)

```bash
cat > 3-check-cluster.sh << 'EOF'
#!/bin/bash

echo "=== Kubernetes Cluster Health Check ==="
echo ""

# Cluster access
echo "1. Cluster Access:"
if kubectl cluster-info &> /dev/null; then
    echo "   ✓ Cluster accessible"
    kubectl cluster-info | head -1
else
    echo "   ❌ Cannot access cluster"
    echo "   Run: aws eks update-kubeconfig --name rag-mvp --region us-east-1"
    exit 1
fi

# Nodes
echo ""
echo "2. Nodes:"
kubectl get nodes
node_count=$(kubectl get nodes --no-headers | wc -l | tr -d ' ')
ready_count=$(kubectl get nodes --no-headers | grep -c Ready)
echo "   Total: $node_count, Ready: $ready_count"

# Pods
echo ""
echo "3. Pods (All Namespaces):"
kubectl get pods -A | grep -v "Running\|Completed" || echo "   ✓ All pods running"

# Qdrant
echo ""
echo "4. Qdrant:"
if kubectl get pods -l app=qdrant &> /dev/null; then
    kubectl get pods -l app=qdrant
    kubectl get svc qdrant
else
    echo "   ℹ️  Qdrant not deployed yet"
fi

# Monitoring
echo ""
echo "5. Monitoring:"
if kubectl get pods -n monitoring &> /dev/null; then
    echo "   ✓ Monitoring namespace exists"
    monitoring_pods=$(kubectl get pods -n monitoring --no-headers | wc -l | tr -d ' ')
    monitoring_ready=$(kubectl get pods -n monitoring --no-headers | grep -c Running)
    echo "   Pods: $monitoring_pods, Running: $monitoring_ready"
else
    echo "   ℹ️  Monitoring not deployed yet"
fi

# Storage
echo ""
echo "6. Storage:"
kubectl get storageclass
kubectl get pvc -A

echo ""
echo "=== Health Check Complete ==="
EOF

chmod +x check-cluster.sh
```

---

## 4. destroy-cluster.sh (Cleanup)

```bash
cat > 4-destroy-cluster.sh << 'EOF'
#!/bin/bash
set -e

echo "=== Destroy EKS Cluster ==="
echo ""
echo "⚠️  WARNING: This will delete:"
echo "   - EKS cluster (rag-mvp)"
echo "   - All deployed applications (Qdrant, Monitoring)"
echo "   - All worker nodes"
echo "   - All data in the cluster"
echo ""

read -p "Are you sure? Type 'yes' to confirm: " confirm
if [ "$confirm" != "yes" ]; then
    echo "Destruction cancelled."
    exit 0
fi

echo ""
echo "Step 1: Uninstalling Helm releases..."
helm uninstall qdrant 2>/dev/null || echo "Qdrant not installed"
helm uninstall monitoring -n monitoring 2>/dev/null || echo "Monitoring not installed"

echo ""
echo "Step 2: Deleting namespaces..."
kubectl delete namespace monitoring --ignore-not-found=true
kubectl delete namespace amazon-cloudwatch --ignore-not-found=true

echo ""
echo "Step 3: Running Terraform destroy..."
cd terraform/aws
terraform destroy

echo ""
echo "✅ Cluster destroyed successfully!"
echo "   Monthly savings: ~$109"
EOF

chmod +x destroy-cluster.sh
```

---

## 5. logs.sh (View Logs)

```bash
cat > 5-logs.sh << 'EOF'
#!/bin/bash

if [ -z "$1" ]; then
    echo "Usage: ./logs.sh <component>"
    echo ""
    echo "Components:"
    echo "  qdrant       - Qdrant vector database"
    echo "  monitoring   - All monitoring pods"
    echo "  grafana      - Grafana dashboard"
    echo "  prometheus   - Prometheus metrics"
    echo "  all          - All pods"
    exit 1
fi

case "$1" in
    qdrant)
        echo "=== Qdrant Logs ==="
        kubectl logs -l app=qdrant --tail=100 -f
        ;;
    monitoring)
        echo "=== Monitoring Pods ==="
        kubectl get pods -n monitoring
        echo ""
        read -p "Enter pod name: " pod
        kubectl logs -n monitoring $pod --tail=100 -f
        ;;
    grafana)
        echo "=== Grafana Logs ==="
        kubectl logs -n monitoring -l app.kubernetes.io/name=grafana --tail=100 -f
        ;;
    prometheus)
        echo "=== Prometheus Logs ==="
        kubectl logs -n monitoring -l app.kubernetes.io/name=prometheus --tail=100 -f
        ;;
    all)
        echo "=== All Pods ==="
        kubectl get pods -A
        ;;
    *)
        echo "Unknown component: $1"
        exit 1
        ;;
esac
EOF

chmod +x logs.sh
```

---

## 6. port-forward.sh (Easy Port Forwarding)

```bash
cat > 6-port-forward.sh << 'EOF'
#!/bin/bash

if [ -z "$1" ]; then
    echo "Usage: ./port-forward.sh <service>"
    echo ""
    echo "Services:"
    echo "  qdrant       - Qdrant API (6333)"
    echo "  grafana      - Grafana dashboard (3000)"
    echo "  prometheus   - Prometheus UI (9090)"
    exit 1
fi

case "$1" in
    qdrant)
        echo "🔗 Port-forwarding Qdrant..."
        echo "   Access: http://localhost:6333"
        echo "   Press Ctrl+C to stop"
        echo ""
        kubectl port-forward svc/qdrant 6333:6333
        ;;
    grafana)
        echo "🔗 Port-forwarding Grafana..."
        echo "   Access: http://localhost:3000"
        echo "   Username: admin"
        echo "   Password: admin123"
        echo "   Press Ctrl+C to stop"
        echo ""
        kubectl port-forward -n monitoring svc/monitoring-grafana 3000:80
        ;;
    prometheus)
        echo "🔗 Port-forwarding Prometheus..."
        echo "   Access: http://localhost:9090"
        echo "   Press Ctrl+C to stop"
        echo ""
        kubectl port-forward -n monitoring svc/monitoring-kube-prometheus-prometheus 9090:9090
        ;;
    *)
        echo "Unknown service: $1"
        exit 1
        ;;
esac
EOF

chmod +x port-forward.sh
```

---

## 7. test-all.sh (Run All Tests)

```bash
cat > 7-test-all.sh << 'EOF'
#!/bin/bash

echo "=== Running All Tests ==="

# Check if venv exists
if [ ! -d "backend/venv" ]; then
    echo "Creating virtual environment..."
    cd backend
    python3 -m venv venv
    source venv/bin/activate
    pip install -r requirements.txt
    cd ..
else
    cd backend
    source venv/bin/activate
    cd ..
fi

# Test OpenAI
echo ""
echo "1. Testing OpenAI..."
cd backend
if python test_openai.py; then
    echo "   ✓ OpenAI test passed"
else
    echo "   ❌ OpenAI test failed"
fi
cd ..

# Test Qdrant (local)
echo ""
echo "2. Testing Qdrant (local)..."
if docker ps | grep -q qdrant; then
    cd backend
    if python test_qdrant.py; then
        echo "   ✓ Local Qdrant test passed"
    else
        echo "   ❌ Local Qdrant test failed"
    fi
    cd ..
else
    echo "   ⚠️  Qdrant container not running (run: docker-compose up -d)"
fi

# Test Redis
echo ""
echo "3. Testing Redis..."
if docker ps | grep -q redis; then
    cd backend
    if python test_redis.py; then
        echo "   ✓ Redis test passed"
    else
        echo "   ❌ Redis test failed"
    fi
    cd ..
else
    echo "   ⚠️  Redis container not running (run: docker-compose up -d)"
fi

# Test Qdrant EKS
echo ""
echo "4. Testing Qdrant (EKS)..."
echo "   ℹ️  Start port-forward first: kubectl port-forward svc/qdrant 6333:6333"
read -p "   Port-forward ready? (yes/no): " ready
if [ "$ready" = "yes" ]; then
    cd backend
    if python test_qdrant_eks.py; then
        echo "   ✓ EKS Qdrant test passed"
    else
        echo "   ❌ EKS Qdrant test failed"
    fi
    cd ..
else
    echo "   ⏭️  Skipping EKS test"
fi

echo ""
echo "=== Test Suite Complete ==="
EOF

chmod +x test-all.sh
```

---

## 8. .gitignore (CRITICAL!)

```bash
cat > .gitignore << 'EOF'
# Python
venv/
__pycache__/
*.py[cod]
*$py.class
*.so
.Python
build/
develop-eggs/
dist/
downloads/
eggs/
.eggs/
lib/
lib64/
parts/
sdist/
var/
wheels/
*.egg-info/
.installed.cfg
*.egg

# Environment
.env
.env.local
.env.*.local

# IDE
.vscode/
.idea/
*.swp
*.swo
*~
.DS_Store

# Terraform
.terraform/
*.tfstate
*.tfstate.*
.terraform.lock.hcl
*.backup

# Docker local data
postgres_data/
qdrant_storage/
redis_data/

# Logs
*.log
logs/

# OS
Thumbs.db
EOF
```

---

## 9. Makefile (Convenience Commands)

```bash
cat > Makefile << 'EOF'
.PHONY: help setup deploy destroy check logs test clean

help:
	@echo "RAG MVP Cloud Deployment Toolkit"
	@echo ""
	@echo "Usage: make [target]"
	@echo ""
	@echo "Targets:"
	@echo "  setup         - Install Python dependencies"
	@echo "  deploy        - Deploy EKS cluster"
	@echo "  deploy-qdrant - Deploy Qdrant to cluster"
	@echo "  deploy-monitoring - Deploy monitoring stack"
	@echo "  check         - Check cluster health"
	@echo "  test          - Run all tests"
	@echo "  logs          - View logs (usage: make logs COMPONENT=qdrant)"
	@echo "  destroy       - Destroy cluster"
	@echo "  clean         - Clean local artifacts"

setup:
	@echo "Setting up Python environment..."
	cd backend && python3 -m venv venv
	cd backend && . venv/bin/activate && pip install -r requirements.txt
	@echo "✓ Setup complete"

deploy:
	@./deploy-cluster.sh

deploy-qdrant:
	@./deploy-qdrant.sh

deploy-monitoring:
	@./deploy-monitoring.sh

check:
	@./check-cluster.sh

test:
	@./test-all.sh

logs:
	@./logs.sh $(COMPONENT)

destroy:
	@./destroy-cluster.sh

clean:
	@echo "Cleaning local artifacts..."
	rm -rf backend/venv
	rm -rf postgres_data qdrant_storage redis_data
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete
	@echo "✓ Clean complete"
EOF
```

---

## Quick Setup Commands

Run these in your project root:

```bash
# Create all deployment scripts
chmod +x deploy-cluster.sh deploy-qdrant.sh check-cluster.sh destroy-cluster.sh
chmod +x logs.sh port-forward.sh test-all.sh

# Create .gitignore (IMPORTANT!)
# (Use the .gitignore content above)

# Remove venv from git if accidentally committed
git rm -r --cached backend/venv
git commit -m "Remove venv from git"

# Test the scripts
./check-cluster.sh
```

---

**All scripts are now ready! Save each one and make them executable.**
