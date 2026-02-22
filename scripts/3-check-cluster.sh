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
