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
