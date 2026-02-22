#!/bin/bash
set -e

echo "=== Week 3: Deploy Monitoring Stack ==="

# Step 1: Add Helm repo
echo "Step 1: Adding Prometheus Helm repository..."
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update

# Step 2: Create monitoring namespace
echo "Step 2: Creating monitoring namespace..."
kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -

# Step 3: Install monitoring stack
echo "Step 3: Installing kube-prometheus-stack..."
echo "(This takes 3-5 minutes...)"
helm install monitoring prometheus-community/kube-prometheus-stack \
  --namespace monitoring \
  --values helm/monitoring/values.yaml \
  --wait \
  --timeout 10m

# Step 4: Wait for all pods
echo ""
echo "Step 4: Waiting for all monitoring pods to be ready..."
kubectl wait --for=condition=Ready pods --all -n monitoring --timeout=600s

# Step 5: Verify deployment
echo ""
echo "Step 5: Verifying deployment..."
kubectl get pods -n monitoring
kubectl get svc -n monitoring

echo ""
echo "✅ Monitoring stack deployed successfully!"
echo ""
echo "Access Grafana:"
echo "  kubectl port-forward -n monitoring svc/monitoring-grafana 3000:80"
echo "  Then open: http://localhost:3000"
echo "  Username: admin"
echo "  Password: admin123"
