terraform {
  required_version = ">= 1.0"

  backend "s3" {
    bucket         = "rag-mvp-terraform-state-593200751057"
    key            = "dev/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "rag-mvp-terraform-locks"
    encrypt        = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"

  default_tags {
    tags = {
      Project     = "rag-mvp"
      Environment = "dev"
      ManagedBy   = "terraform"
    }
  }
}
