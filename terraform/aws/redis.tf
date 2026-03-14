# Redis ElastiCache for caching layer

# Security group for Redis
resource "aws_security_group" "redis" {
  name_prefix = "rag-mvp-redis-"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "Redis from EKS nodes"
    from_port   = 6379
    to_port     = 6379
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.default.cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "rag-mvp-redis"
  }
}

# Subnet group for Redis (use default VPC subnets)
resource "aws_elasticache_subnet_group" "redis" {
  name       = "rag-mvp-redis-subnet"
  subnet_ids = data.aws_subnets.default.ids

  tags = {
    Name = "rag-mvp-redis"
  }
}

# Redis cluster
resource "aws_elasticache_cluster" "redis" {
  cluster_id           = "rag-mvp-redis"
  engine               = "redis"
  node_type            = "cache.t3.micro"
  num_cache_nodes      = 1
  parameter_group_name = "default.redis7"
  engine_version       = "7.1"
  port                 = 6379
  
  subnet_group_name    = aws_elasticache_subnet_group.redis.name
  security_group_ids   = [aws_security_group.redis.id]

  tags = {
    Name = "rag-mvp-redis"
  }
}
