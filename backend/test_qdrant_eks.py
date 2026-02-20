"""
Test Qdrant running on EKS via port-forward
Prerequisites: kubectl port-forward svc/qdrant 6333:6333
"""
import sys
from qdrant_client import QdrantClient
from qdrant_client.models import Distance, VectorParams, PointStruct

def test_qdrant_eks():
    print("\n" + "="*60)
    print("Testing Qdrant on EKS (Kubernetes)")
    print("="*60 + "\n")
    
    try:
        # Connect to Qdrant (via port-forward)
        print("📡 Connecting to Qdrant at localhost:6333...")
        client = QdrantClient("localhost", port=6333)
        print("✅ Connected to Qdrant\n")
        
        # Get collections
        collections = client.get_collections()
        collection_names = [c.name for c in collections.collections]
        print(f"📚 Existing collections: {collection_names if collection_names else 'None'}\n")
        
        # Create test collection
        collection_name = "eks_test"
        print(f"🔨 Creating collection: {collection_name}")
        try:
            client.create_collection(
                collection_name=collection_name,
                vectors_config=VectorParams(
                    size=1536,  # OpenAI embedding size
                    distance=Distance.COSINE
                )
            )
            print(f"✅ Created collection: {collection_name}\n")
        except Exception as e:
            if "already exists" in str(e).lower():
                print(f"ℹ️  Collection already exists: {collection_name}\n")
            else:
                raise
        
        # Insert test vectors
        print("📝 Inserting 5 test vectors...")
        test_data = [
            {
                "id": 1,
                "text": "Kubernetes is a container orchestration platform",
                "source": "k8s_guide.pdf",
                "chunk": 0
            },
            {
                "id": 2,
                "text": "Qdrant is a vector database for AI applications",
                "source": "qdrant_docs.pdf",
                "chunk": 1
            },
            {
                "id": 3,
                "text": "FastAPI is a modern Python web framework",
                "source": "fastapi_tutorial.pdf",
                "chunk": 2
            },
            {
                "id": 4,
                "text": "Helm is a package manager for Kubernetes",
                "source": "helm_guide.pdf",
                "chunk": 3
            },
            {
                "id": 5,
                "text": "Terraform manages infrastructure as code",
                "source": "terraform_basics.pdf",
                "chunk": 4
            }
        ]
        
        points = []
        for item in test_data:
            # Create simple embedding (in real app, use OpenAI)
            vector = [0.1 + item["id"] * 0.01] * 1536
            points.append(
                PointStruct(
                    id=item["id"],
                    vector=vector,
                    payload={
                        "text": item["text"],
                        "source": item["source"],
                        "chunk_index": item["chunk"]
                    }
                )
            )
        
        client.upsert(
            collection_name=collection_name,
            points=points
        )
        print(f"✅ Inserted {len(points)} test vectors\n")
        
        # Search vectors
        print("🔍 Searching for similar vectors...")
        query_vector = [0.12] * 1536  # Should match ID 2
        results = client.search(
            collection_name=collection_name,
            query_vector=query_vector,
            limit=3
        )
        
        print(f"✅ Found {len(results)} results:\n")
        for i, result in enumerate(results, 1):
            print(f"   {i}. Score: {result.score:.4f}")
            print(f"      Text: {result.payload['text']}")
            print(f"      Source: {result.payload['source']}")
            print()
        
        # Get collection info
        info = client.get_collection(collection_name)
        print("📊 Collection Statistics:")
        print(f"   - Vectors count: {info.vectors_count}")
        print(f"   - Points count: {info.points_count}")
        print(f"   - Indexed: {info.status}")
        
        print("\n" + "="*60)
        print("✅ ALL TESTS PASSED!")
        print("="*60)
        print("\n🎉 Qdrant is working correctly on Kubernetes!\n")
        print("💡 Note: Data stored in emptyDir (lost on pod restart)")
        print("   This is OK for Week 2 learning!\n")
        
        return True
        
    except ConnectionRefusedError:
        print("\n❌ Connection refused!")
        print("\n📋 Troubleshooting steps:")
        print("   1. Check pod is running:")
        print("      kubectl get pods -l app=qdrant")
        print("   2. Start port-forward in another terminal:")
        print("      kubectl port-forward svc/qdrant 6333:6333")
        print("   3. Run this test again\n")
        return False
        
    except Exception as e:
        print(f"\n❌ Error: {type(e).__name__}: {e}\n")
        print("📋 Check:")
        print("   - Qdrant pod running: kubectl get pods -l app=qdrant")
        print("   - Port-forward active: kubectl port-forward svc/qdrant 6333:6333")
        print("   - Qdrant service exists: kubectl get svc qdrant\n")
        return False

if __name__ == "__main__":
    success = test_qdrant_eks()
    sys.exit(0 if success else 1)
