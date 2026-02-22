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
