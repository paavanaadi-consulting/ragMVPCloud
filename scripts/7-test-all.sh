#!/bin/bash

echo "=== Running All Tests ==="

# Check if venv exists
if [ ! -d "backend/venv" ]; then
    echo "Creating virtual environment..."
    cd backend
    python3 -m venv venv
    source venv/bin/activate
    pip install -r requirements.txt
    cd ..
else
    cd backend
    source venv/bin/activate
    cd ..
fi

# Test OpenAI
echo ""
echo "1. Testing OpenAI..."
cd backend
if python test_openai.py; then
    echo "   ✓ OpenAI test passed"
else
    echo "   ❌ OpenAI test failed"
fi
cd ..

# Test Qdrant (local)
echo ""
echo "2. Testing Qdrant (local)..."
if docker ps | grep -q qdrant; then
    cd backend
    if python test_qdrant.py; then
        echo "   ✓ Local Qdrant test passed"
    else
        echo "   ❌ Local Qdrant test failed"
    fi
    cd ..
else
    echo "   ⚠️  Qdrant container not running (run: docker-compose up -d)"
fi

# Test Redis
echo ""
echo "3. Testing Redis..."
if docker ps | grep -q redis; then
    cd backend
    if python test_redis.py; then
        echo "   ✓ Redis test passed"
    else
        echo "   ❌ Redis test failed"
    fi
    cd ..
else
    echo "   ⚠️  Redis container not running (run: docker-compose up -d)"
fi

# Test Qdrant EKS
echo ""
echo "4. Testing Qdrant (EKS)..."
echo "   ℹ️  Start port-forward first: kubectl port-forward svc/qdrant 6333:6333"
read -p "   Port-forward ready? (yes/no): " ready
if [ "$ready" = "yes" ]; then
    cd backend
    if python test_qdrant_eks.py; then
        echo "   ✓ EKS Qdrant test passed"
    else
        echo "   ❌ EKS Qdrant test failed"
    fi
    cd ..
else
    echo "   ⏭️  Skipping EKS test"
fi

echo ""
echo "=== Test Suite Complete ==="
