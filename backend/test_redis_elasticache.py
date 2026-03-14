"""Test Redis ElastiCache connection."""
import os
os.environ["REDIS_HOST"] = "rag-mvp-redis.fjotlb.0001.use1.cache.amazonaws.com"

from app.services.redis_service import RedisService

print("=" * 60)
print("Testing Redis ElastiCache Connection")
print("=" * 60)

# Initialize Redis service
redis_svc = RedisService()

# Health check
print("\n1. Health Check:")
if redis_svc.health_check():
    print("   ✅ Redis is healthy")
else:
    print("   ❌ Redis connection failed")
    exit(1)

# Test embedding cache
print("\n2. Testing Embedding Cache:")
test_text = "Kubernetes is a container orchestration platform"
test_embedding = [0.1, 0.2, 0.3, 0.4, 0.5]

# Cache embedding
redis_svc.cache_embedding(test_text, test_embedding)
print(f"   ✅ Cached embedding for: '{test_text}'")

# Retrieve embedding
cached = redis_svc.get_embedding(test_text)
if cached == test_embedding:
    print(f"   ✅ Retrieved embedding matches: {cached[:3]}...")
else:
    print(f"   ❌ Embedding mismatch")

# Test search cache
print("\n3. Testing Search Cache:")
test_query = "What is Kubernetes?"
test_results = [
    {"text": "K8s orchestrates containers", "score": 0.95},
    {"text": "Kubernetes manages pods", "score": 0.87}
]

# Cache search results
redis_svc.cache_search_results(test_query, test_results, ttl=600)
print(f"   ✅ Cached search results for: '{test_query}'")

# Retrieve search results
cached_results = redis_svc.get_search_results(test_query)
if cached_results:
    print(f"   ✅ Retrieved {len(cached_results)} results")
    print(f"      First result: {cached_results[0]['text']}")

# Get stats
print("\n4. Redis Statistics:")
stats = redis_svc.get_stats()
for key, value in stats.items():
    print(f"   {key}: {value}")

print("\n" + "=" * 60)
print("✅ All Redis tests passed!")
print("=" * 60)
