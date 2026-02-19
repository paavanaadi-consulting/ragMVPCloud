from qdrant_client import QdrantClient
from qdrant_client.models import Distance, VectorParams, PointStruct

# Connect to local Qdrant
client = QdrantClient("localhost", port=6333)

print("Testing Qdrant connection...")

# Get collections
collections = client.get_collections()
print(f"✓ Connected to Qdrant")
print(f"Existing collections: {[c.name for c in collections.collections]}")

# Create test collection
collection_name = "test_collection"
try:
    client.create_collection(
        collection_name=collection_name,
        vectors_config=VectorParams(size=1536, distance=Distance.COSINE)
    )
    print(f"✓ Created collection: {collection_name}")
except Exception as e:
    print(f"Collection already exists: {e}")

# Insert test vector
client.upsert(
    collection_name=collection_name,
    points=[
        PointStruct(
            id=1,
            vector=[0.1] * 1536,
            payload={"text": "test document", "source": "test.pdf"}
        )
    ]
)
print("✓ Inserted test vector")

# Search
results = client.search(
    collection_name=collection_name,
    query_vector=[0.1] * 1536,
    limit=1
)
print(f"✓ Search successful: {len(results)} results")
print(f"Result payload: {results[0].payload}")

print("\n✅ Qdrant connection successful!")