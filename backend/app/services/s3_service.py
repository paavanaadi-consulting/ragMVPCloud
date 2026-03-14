"""S3 service for document storage."""
import boto3
from typing import BinaryIO, Dict, Any, List
import os
from datetime import datetime


class S3Service:
    """S3 service for document upload and retrieval."""
    
    def __init__(self, bucket_name: str = None):
        """Initialize S3 client.
        
        Args:
            bucket_name: S3 bucket name (default from env DOCUMENTS_BUCKET)
        """
        self.bucket_name = bucket_name or os.getenv("DOCUMENTS_BUCKET")
        self.s3_client = boto3.client("s3", region_name="us-east-1")
        
    def upload_document(
        self, 
        file: BinaryIO, 
        filename: str,
        metadata: Dict[str, str] = None
    ) -> Dict[str, Any]:
        """Upload document to S3.
        
        Args:
            file: File object
            filename: Original filename
            metadata: Optional metadata
            
        Returns:
            Upload response with key and URL
        """
        # Generate unique key with timestamp
        timestamp = datetime.utcnow().strftime("%Y%m%d-%H%M%S")
        key = f"documents/{timestamp}-{filename}"
        
        # Upload file
        self.s3_client.upload_fileobj(
            file,
            self.bucket_name,
            key,
            ExtraArgs={
                "Metadata": metadata or {},
                "ContentType": self._get_content_type(filename)
            }
        )
        
        return {
            "key": key,
            "bucket": self.bucket_name,
            "filename": filename,
            "uploaded_at": timestamp
        }
    
    def download_document(self, key: str) -> bytes:
        """Download document from S3.
        
        Args:
            key: S3 object key
            
        Returns:
            Document content as bytes
        """
        response = self.s3_client.get_object(Bucket=self.bucket_name, Key=key)
        return response["Body"].read()
    
    def list_documents(self, prefix: str = "documents/") -> List[Dict[str, Any]]:
        """List documents in bucket.
        
        Args:
            prefix: S3 prefix to filter by
            
        Returns:
            List of document metadata
        """
        response = self.s3_client.list_objects_v2(
            Bucket=self.bucket_name,
            Prefix=prefix
        )
        
        if "Contents" not in response:
            return []
        
        return [
            {
                "key": obj["Key"],
                "size": obj["Size"],
                "last_modified": obj["LastModified"].isoformat(),
                "filename": obj["Key"].split("/")[-1]
            }
            for obj in response["Contents"]
        ]
    
    def delete_document(self, key: str) -> bool:
        """Delete document from S3.
        
        Args:
            key: S3 object key
            
        Returns:
            True if deleted successfully
        """
        self.s3_client.delete_object(Bucket=self.bucket_name, Key=key)
        return True
    
    def get_document_metadata(self, key: str) -> Dict[str, Any]:
        """Get document metadata.
        
        Args:
            key: S3 object key
            
        Returns:
            Document metadata
        """
        response = self.s3_client.head_object(Bucket=self.bucket_name, Key=key)
        return {
            "key": key,
            "size": response["ContentLength"],
            "last_modified": response["LastModified"].isoformat(),
            "content_type": response["ContentType"],
            "metadata": response.get("Metadata", {})
        }
    
    def _get_content_type(self, filename: str) -> str:
        """Get content type from filename.
        
        Args:
            filename: File name
            
        Returns:
            Content type
        """
        extension = filename.lower().split(".")[-1]
        content_types = {
            "pdf": "application/pdf",
            "txt": "text/plain",
            "md": "text/markdown",
            "docx": "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
            "doc": "application/msword"
        }
        return content_types.get(extension, "application/octet-stream")
    
    def health_check(self) -> bool:
        """Check if S3 bucket is accessible.
        
        Returns:
            True if bucket exists and is accessible
        """
        try:
            self.s3_client.head_bucket(Bucket=self.bucket_name)
            return True
        except Exception:
            return False
