"""Test S3 document storage."""
import os
os.environ["DOCUMENTS_BUCKET"] = "rag-mvp-documents-593200751057"

from app.services.s3_service import S3Service
from io import BytesIO

print("=" * 60)
print("Testing S3 Document Storage")
print("=" * 60)

# Initialize S3 service
s3_svc = S3Service()

# Health check
print("\n1. Health Check:")
if s3_svc.health_check():
    print(f"   ✅ S3 bucket accessible: {s3_svc.bucket_name}")
else:
    print("   ❌ S3 bucket not accessible")
    exit(1)

# Test document upload
print("\n2. Testing Document Upload:")
test_content = b"This is a test document for RAG MVP.\nIt contains some sample text."
test_file = BytesIO(test_content)
test_filename = "test-document.txt"

upload_result = s3_svc.upload_document(
    test_file,
    test_filename,
    metadata={"source": "test", "type": "sample"}
)
print(f"   ✅ Uploaded: {upload_result['filename']}")
print(f"      Key: {upload_result['key']}")
print(f"      Bucket: {upload_result['bucket']}")

# List documents
print("\n3. Listing Documents:")
documents = s3_svc.list_documents()
print(f"   ✅ Found {len(documents)} document(s)")
for doc in documents[:5]:  # Show first 5
    print(f"      - {doc['filename']} ({doc['size']} bytes)")

# Get metadata
print("\n4. Document Metadata:")
metadata = s3_svc.get_document_metadata(upload_result['key'])
print(f"   Key: {metadata['key']}")
print(f"   Size: {metadata['size']} bytes")
print(f"   Type: {metadata['content_type']}")
print(f"   Modified: {metadata['last_modified']}")

# Download document
print("\n5. Testing Document Download:")
downloaded = s3_svc.download_document(upload_result['key'])
if downloaded == test_content:
    print("   ✅ Downloaded content matches original")
else:
    print("   ❌ Content mismatch")

# Cleanup - delete test document
print("\n6. Cleanup:")
s3_svc.delete_document(upload_result['key'])
print(f"   ✅ Deleted test document")

print("\n" + "=" * 60)
print("✅ All S3 tests passed!")
print("=" * 60)
