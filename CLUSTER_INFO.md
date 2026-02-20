# RAG MVP - EKS Cluster Information

## Cluster Details
- **Name:** rag-mvp
- **Region:** us-east-1
- **Kubernetes Version:** 1.31.14
- **Nodes:** 2x t3.small (ip-172-31-36-238, ip-172-31-7-10)
- **Storage:** EBS CSI Driver with gp2 StorageClass

## Quick Commands
```bash
# Configure kubectl
aws eks update-kubeconfig --name rag-mvp --region us-east-1

# Check cluster
kubectl get nodes
kubectl get pods -A
kubectl cluster-info

# Check costs
aws ce get-cost-and-usage --time-period Start=2026-02-18,End=2026-02-19 --granularity DAILY --metrics BlendedCost
```

## Cost Estimate
- EKS Control Plane: $73/month
- 2x t3.small: $30/month
- EBS volumes: ~$6/month
- **Total: ~$109/month**

## Destroy When Done
```bash
cd terraform/aws
terraform destroy
```

## Created
- Date: 2026-02-19
- Week: 1 of 8
