# Get default VPC
data "aws_vpc" "default" {
  default = true
}

# Get default subnets (excluding us-east-1e which doesn't support EKS)
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }

  filter {
    name   = "availability-zone"
    values = ["us-east-1a", "us-east-1b", "us-east-1c", "us-east-1d", "us-east-1f"]
  }
}

# Get current AWS account
data "aws_caller_identity" "current" {}

# EKS Cluster
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.0"

  cluster_name    = "rag-mvp"
  cluster_version = "1.31"

  # Cluster endpoint access
  cluster_endpoint_public_access = true

  # VPC Configuration
  vpc_id     = data.aws_vpc.default.id
  subnet_ids = data.aws_subnets.default.ids

  # EKS Managed Node Group
  eks_managed_node_groups = {
    main = {
      min_size     = 2
      max_size     = 2
      desired_size = 2

      instance_types = ["t3.small"]
      capacity_type  = "ON_DEMAND"

      labels = {
        role = "general"
      }

      tags = {
        Name = "rag-mvp-node"
      }
    }
  }

  # Cluster access entry for current user
  enable_cluster_creator_admin_permissions = true

  tags = {
    Name = "rag-mvp-eks-cluster"
  }
}

# EBS CSI Driver (required for persistent volumes)
resource "aws_eks_addon" "ebs_csi_driver" {
  cluster_name = module.eks.cluster_name
  addon_name   = "aws-ebs-csi-driver"

  depends_on = [module.eks]
}
