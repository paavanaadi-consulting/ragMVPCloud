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
