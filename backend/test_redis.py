import redis

# Connect to local Redis
r = redis.Redis(host='localhost', port=6379, decode_responses=True)

print("Testing Redis connection...")

# Test SET/GET
r.set('test_key', 'Hello Redis!')
value = r.get('test_key')
print(f"✓ SET/GET successful: {value}")

# Test expiration
r.setex('temp_key', 5, 'This will expire in 5 seconds')
print(f"✓ SET with expiration successful")

# Test hash
r.hset('user:1', mapping={'name': 'Test', 'age': '30'})
user = r.hgetall('user:1')
print(f"✓ Hash operations successful: {user}")

print("\n✅ Redis connection successful!")