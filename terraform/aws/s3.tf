# S3 buckets for document storage

# Documents bucket (for uploaded PDFs, etc.)
resource "aws_s3_bucket" "documents" {
  bucket = "rag-mvp-documents-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name        = "rag-mvp-documents"
    Environment = "dev"
  }
}

# Block public access for documents
resource "aws_s3_bucket_public_access_block" "documents" {
  bucket = aws_s3_bucket.documents.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Versioning for documents
resource "aws_s3_bucket_versioning" "documents" {
  bucket = aws_s3_bucket.documents.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Frontend bucket (for React app - Week 6)
resource "aws_s3_bucket" "frontend" {
  bucket = "rag-mvp-frontend-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name        = "rag-mvp-frontend"
    Environment = "dev"
  }
}

# Frontend public access - ALLOW public for static hosting
resource "aws_s3_bucket_public_access_block" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# Frontend website configuration
resource "aws_s3_bucket_website_configuration" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "index.html"
  }
}

# Frontend bucket policy - depends on public access block being configured first
resource "aws_s3_bucket_policy" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  # Explicit dependency to ensure public access block is configured first
  depends_on = [aws_s3_bucket_public_access_block.frontend]

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.frontend.arn}/*"
      }
    ]
  })
}
