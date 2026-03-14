"""Redis caching service for RAG application."""
import redis
import json
import hashlib
from typing import Optional, List, Dict, Any
import os


class RedisService:
    """Redis service for caching embeddings and search results."""
    
    def __init__(self, host: str = None, port: int = 6379):
        """Initialize Redis connection.
        
        Args:
            host: Redis host (default from env REDIS_HOST)
            port: Redis port (default 6379)
        """
        self.host = host or os.getenv("REDIS_HOST", "localhost")
        self.port = port
        self.client = redis.Redis(
            host=self.host,
            port=self.port,
            decode_responses=True,
            socket_connect_timeout=5
        )
        
    def _generate_key(self, prefix: str, data: str) -> str:
        """Generate cache key from prefix and data.
        
        Args:
            prefix: Key prefix (e.g., 'embedding', 'search')
            data: Data to hash
            
        Returns:
            Cache key
        """
        hash_value = hashlib.md5(data.encode()).hexdigest()
        return f"{prefix}:{hash_value}"
    
    def cache_embedding(self, text: str, embedding: List[float], ttl: int = 3600) -> bool:
        """Cache text embedding.
        
        Args:
            text: Original text
            embedding: Embedding vector
            ttl: Time to live in seconds (default 1 hour)
            
        Returns:
            True if cached successfully
        """
        key = self._generate_key("embedding", text)
        value = json.dumps(embedding)
        return self.client.setex(key, ttl, value)
    
    def get_embedding(self, text: str) -> Optional[List[float]]:
        """Get cached embedding for text.
        
        Args:
            text: Original text
            
        Returns:
            Embedding vector or None if not cached
        """
        key = self._generate_key("embedding", text)
        cached = self.client.get(key)
        if cached:
            return json.loads(cached)
        return None
    
    def cache_search_results(
        self, 
        query: str, 
        results: List[Dict[str, Any]], 
        ttl: int = 300
    ) -> bool:
        """Cache search results.
        
        Args:
            query: Search query
            results: Search results
            ttl: Time to live in seconds (default 5 minutes)
            
        Returns:
            True if cached successfully
        """
        key = self._generate_key("search", query)
        value = json.dumps(results)
        return self.client.setex(key, ttl, value)
    
    def get_search_results(self, query: str) -> Optional[List[Dict[str, Any]]]:
        """Get cached search results.
        
        Args:
            query: Search query
            
        Returns:
            Search results or None if not cached
        """
        key = self._generate_key("search", query)
        cached = self.client.get(key)
        if cached:
            return json.loads(cached)
        return None
    
    def get_stats(self) -> Dict[str, Any]:
        """Get Redis statistics.
        
        Returns:
            Dictionary with cache statistics
        """
        info = self.client.info()
        return {
            "connected_clients": info.get("connected_clients", 0),
            "used_memory_human": info.get("used_memory_human", "0B"),
            "total_keys": self.client.dbsize(),
            "hits": info.get("keyspace_hits", 0),
            "misses": info.get("keyspace_misses", 0),
            "hit_rate": self._calculate_hit_rate(
                info.get("keyspace_hits", 0),
                info.get("keyspace_misses", 0)
            )
        }
    
    def _calculate_hit_rate(self, hits: int, misses: int) -> float:
        """Calculate cache hit rate.
        
        Args:
            hits: Number of cache hits
            misses: Number of cache misses
            
        Returns:
            Hit rate as percentage
        """
        total = hits + misses
        if total == 0:
            return 0.0
        return round((hits / total) * 100, 2)
    
    def clear_cache(self) -> bool:
        """Clear all cached data.
        
        Returns:
            True if cleared successfully
        """
        return self.client.flushdb()
    
    def health_check(self) -> bool:
        """Check if Redis is healthy.
        
        Returns:
            True if Redis is accessible
        """
        try:
            return self.client.ping()
        except Exception:
            return False
