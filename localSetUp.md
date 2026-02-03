# Week 0 - Local Development Architecture

Complete guide with diagrams explaining what we built and how everything works together.

---

## Table of Contents

1. [Overall Architecture](#1-overall-local-architecture)
2. [What is FastAPI?](#2-what-is-fastapi)
3. [What is Uvicorn?](#3-what-is-uvicorn)
4. [Request Flow](#4-request-flow---what-happens-when-you-test)
5. [Docker Compose](#5-docker-compose---what-it-does)
6. [Testing Flow](#6-testing-flow---what-we-did)
7. [FastAPI as Wrapper](#7-is-fastapi-a-wrapper-yes)
8. [Future Architecture](#8-future-architecture-week-5)
9. [Summary Table](#summary---what-each-tool-does)

---

## 1. Overall Local Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Your MacBook (Local)                     │
│                                                             │
│  ┌──────────────┐                                          │
│  │   Browser    │  http://localhost:8000/health            │
│  │      or      │────────┐                                 │
│  │     curl     │        │                                 │
│  └──────────────┘        │                                 │
│                          ▼                                  │
│  ┌─────────────────────────────────────────────┐          │
│  │            FastAPI Application               │          │
│  │  (Python code in app/main.py)               │          │
│  │                                              │          │
│  │  ┌────────────────────────────────────┐    │          │
│  │  │  Endpoints:                        │    │          │
│  │  │  GET  /         → Welcome message  │    │          │
│  │  │  GET  /health   → Status check     │    │          │
│  │  │  POST /upload   → (Week 5)         │    │          │
│  │  │  POST /ask      → (Week 5)         │    │          │
│  │  └────────────────────────────────────┘    │          │
│  │                                              │          │
│  │  Runs on: Uvicorn (ASGI server)            │          │
│  │  Port: 8000                                 │          │
│  └──────────────┬──────────────┬───────────────┘          │
│                 │              │                           │
│                 │              │                           │
│  ┌──────────────▼──┐  ┌───────▼────────┐  ┌───────────┐ │
│  │   Qdrant        │  │     Redis       │  │ PostgreSQL│ │
│  │ (Vector DB)     │  │    (Cache)      │  │ (Future)  │ │
│  │ Port: 6333      │  │  Port: 6379     │  │Port: 5432 │ │
│  │                 │  │                 │  │           │ │
│  │ Docker Container│  │Docker Container │  │Docker Cont│ │
│  └─────────────────┘  └─────────────────┘  └───────────┘ │
│                                                             │
│  Started with: docker-compose up -d                        │
└─────────────────────────────────────────────────────────────┘
```

**What's happening:**
- Your MacBook runs everything locally
- FastAPI is your Python application (the API layer)
- Qdrant, Redis, PostgreSQL run in Docker containers
- You test by calling http://localhost:8000 from browser or curl

---

## 2. What is FastAPI?

```
┌──────────────────────────────────────────────────────────┐
│                      FastAPI                             │
│  (A Python Web Framework - like Express.js for Node)    │
└──────────────────────────────────────────────────────────┘

What it does:
├─ Receives HTTP requests (GET, POST, etc.)
├─ Routes requests to Python functions
├─ Validates input data automatically
├─ Returns JSON responses
└─ Auto-generates API documentation

Example:
┌──────────────────────────────────────────────┐
│  @app.get("/health")                         │  ← Decorator: defines endpoint
│  async def health_check():                   │  ← Function: handles request
│      return {"status": "healthy"}            │  ← Response: JSON
└──────────────────────────────────────────────┘

When you call: curl http://localhost:8000/health
FastAPI executes: health_check()
You get: {"status": "healthy"}
```

**Key Concepts:**

| Concept | Explanation | Example |
|---------|-------------|---------|
| **Endpoint** | A URL path that accepts requests | `/health`, `/upload`, `/ask` |
| **Decorator** | Python syntax to define routes | `@app.get("/health")` |
| **Handler** | Function that processes request | `def health_check():` |
| **Response** | Data returned to client | `{"status": "healthy"}` |

**Why FastAPI?**
- ✅ Fast (built on async Python)
- ✅ Auto-validates input data
- ✅ Auto-generates documentation (http://localhost:8000/docs)
- ✅ Type hints for better code quality
- ✅ Easy to learn

---

## 3. What is Uvicorn?

```
┌─────────────────────────────────────────────────────────┐
│                 Uvicorn = Web Server                    │
│  (Like nginx or Apache, but for Python async apps)     │
└─────────────────────────────────────────────────────────┘

Relationship:

┌──────────────┐      ┌──────────────┐      ┌──────────────┐
│   Browser    │─────▶│   Uvicorn    │─────▶│   FastAPI    │
│   (Client)   │ HTTP │  (Server)    │ ASGI │ (Your code)  │
└──────────────┘      └──────────────┘      └──────────────┘
                       
                       Listens on        Calls your
                       port 8000         Python functions

Think of it as:
- Uvicorn = The waiter who takes orders
- FastAPI = The kitchen that prepares food
- Your functions = The recipes
```

**What Uvicorn Does:**

1. **Listens** on port 8000 for incoming HTTP requests
2. **Receives** requests from browsers/curl/apps
3. **Passes** requests to FastAPI via ASGI protocol
4. **Returns** responses back to client
5. **Handles** multiple requests concurrently (async)

**Command Breakdown:**

```bash
uvicorn app.main:app --reload
│        │   │    │    │
│        │   │    │    └─ Auto-restart on code changes (dev mode)
│        │   │    └────── The FastAPI instance (app = FastAPI())
│        │   └─────────── Python module (main.py)
│        └─────────────── Package name (app directory)
└──────────────────────── The web server
```

---

## 4. Request Flow - What Happens When You Test

```
Step-by-Step: curl http://localhost:8000/health

1. You send request
   ┌────────┐
   │  curl  │──── HTTP GET /health ────┐
   └────────┘                           │
                                        │
2. Uvicorn receives it                 │
                              ┌─────────▼────────┐
                              │     Uvicorn      │
                              │ Listening on     │
                              │   port 8000      │
                              └─────────┬────────┘
                                        │
3. Uvicorn passes to FastAPI           │
                              ┌─────────▼────────┐
                              │     FastAPI      │
                              │ Routes to        │
                              │ health_check()   │
                              └─────────┬────────┘
                                        │
4. Your function executes              │
                         ┌──────────────▼──────────────┐
                         │  def health_check():        │
                         │    return {"status": ...}   │
                         └──────────────┬──────────────┘
                                        │
5. FastAPI sends response back         │
                              ┌─────────▼────────┐
                              │     FastAPI      │
                              │ Converts to JSON │
                              └─────────┬────────┘
                                        │
6. Uvicorn sends to you                │
                              ┌─────────▼────────┐
                              │     Uvicorn      │
                              │ Sends HTTP 200   │
                              └─────────┬────────┘
                                        │
7. You receive response                │
   ┌────────┐                          │
   │  curl  │◀──── {"status": "healthy"}
   └────────┘
```

**Timing:**
- Entire flow takes ~5-20 milliseconds locally
- Most time spent in your Python function
- Network latency is minimal (same machine)

---

## 5. Docker Compose - What It Does

```
┌────────────────────────────────────────────────────────┐
│           docker-compose.yml                           │
│  (Recipe for starting multiple services together)     │
└────────────────────────────────────────────────────────┘

Command: docker-compose up -d

Creates 3 isolated containers:

┌─────────────────────────────────────────────────────────┐
│  MacBook (Host Machine)                                 │
│                                                         │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐ │
│  │ Container 1  │  │ Container 2  │  │ Container 3  │ │
│  │             │  │             │  │             │ │
│  │   Qdrant    │  │    Redis    │  │  PostgreSQL │ │
│  │             │  │             │  │             │ │
│  │ Port 6333   │  │  Port 6379  │  │  Port 5432  │ │
│  └──────────────┘  └──────────────┘  └──────────────┘ │
│         ▲                  ▲                  ▲         │
│         └──────────────────┴──────────────────┘         │
│                    Accessible via                       │
│                    localhost:PORT                       │
└─────────────────────────────────────────────────────────┘

Each container:
- Runs isolated (like a mini virtual machine)
- Has its own filesystem
- Shares network with host (your Mac)
- Can be started/stopped independently
```

**Docker Compose Commands:**

```bash
# Start all services in background
docker-compose up -d

# View running containers
docker-compose ps

# View logs
docker-compose logs qdrant
docker-compose logs redis

# Stop all services
docker-compose down

# Restart a service
docker-compose restart qdrant

# View resource usage
docker stats
```

**What Each Service Does:**

| Service | Purpose | Port | Used For |
|---------|---------|------|----------|
| **Qdrant** | Vector database | 6333 | Store document embeddings for semantic search |
| **Redis** | In-memory cache | 6379 | Cache query results and embeddings |
| **PostgreSQL** | Relational DB | 5432 | Metadata storage (future) |

---

## 6. Testing Flow - What We Did

### Test 1: FastAPI Health Check

```
┌────────┐                      ┌──────────┐
│  curl  │─── GET /health ─────▶│ FastAPI  │
└────────┘                      └────┬─────┘
    ▲                                │
    └──── {"status":"healthy"} ──────┘
```

**Command:**
```bash
curl http://localhost:8000/health
```

**What it tests:**
- ✅ Uvicorn is running
- ✅ FastAPI is responding
- ✅ Basic routing works

---

### Test 2: OpenAI Connection

```
┌─────────────────┐              ┌────────────────┐
│ test_openai.py  │─── API call ─▶│ OpenAI Servers │
│ (Python script) │              │   (Internet)   │
└─────────────────┘              └────────┬───────┘
         ▲                                │
         └───── Embedding/Chat ───────────┘
```

**Command:**
```bash
python test_openai.py
```

**What it tests:**
- ✅ OpenAI API key is valid
- ✅ Can generate embeddings (1536 dimensions)
- ✅ Can call GPT-3.5-turbo chat API
- ✅ Internet connection works

**Output:**
```
Testing OpenAI embeddings...
✓ Embedding generated: 1536 dimensions

Testing OpenAI chat...
✓ Chat response: Hello from OpenAI!

✅ OpenAI connection successful!
```

---

### Test 3: Qdrant Connection

```
┌─────────────────┐              ┌──────────────────┐
│ test_qdrant.py  │─── REST API ─▶│ Qdrant Container │
│ (Python script) │              │  localhost:6333  │
└─────────────────┘              └────────┬─────────┘
         ▲                                │
         └── Create/Insert/Search ────────┘
```

**Command:**
```bash
python test_qdrant.py
```

**What it tests:**
- ✅ Qdrant is running in Docker
- ✅ Can create collections
- ✅ Can insert vectors (1536 dimensions)
- ✅ Can search vectors
- ✅ Network connection works

**Operations Tested:**
1. **Create Collection** - Like creating a table
2. **Insert Vector** - Store embedding with metadata
3. **Search** - Find similar vectors

---

### Test 4: Redis Connection

```
┌────────────────┐              ┌─────────────────┐
│ test_redis.py  │─── Commands ─▶│ Redis Container │
│ (Python script)│              │ localhost:6379  │
└────────────────┘              └────────┬────────┘
         ▲                               │
         └──── SET/GET/HSET ─────────────┘
```

**Command:**
```bash
python test_redis.py
```

**What it tests:**
- ✅ Redis is running in Docker
- ✅ Can SET/GET key-value pairs
- ✅ Can set expiration (TTL)
- ✅ Can use hash data structures

**Operations Tested:**
1. **SET/GET** - Basic key-value storage
2. **SETEX** - Set with expiration
3. **HSET/HGETALL** - Hash operations

---

## 7. Is FastAPI a Wrapper? YES!

```
┌─────────────────────────────────────────────────────────┐
│                FastAPI as a Wrapper                     │
└─────────────────────────────────────────────────────────┘

Client Request
      │
      ▼
┌─────────────────────────────────────┐
│         FastAPI (Wrapper)           │  ← Your API layer
│                                     │
│  Handles:                           │
│  - Authentication                   │
│  - Input validation                 │
│  - Error handling                   │
│  - Rate limiting (future)           │
│  - Logging                          │
└──────────────┬──────────────────────┘
               │
     ┌─────────┴─────────┬─────────────┐
     ▼                   ▼             ▼
┌─────────┐         ┌─────────┐   ┌─────────┐
│ Qdrant  │         │  Redis  │   │ OpenAI  │  ← Backend services
│ (Data)  │         │ (Cache) │   │  (AI)   │
└─────────┘         └─────────┘   └─────────┘
```

**Why use a wrapper?**

| Benefit | Explanation | Example |
|---------|-------------|---------|
| **Security** | Clients never talk directly to databases | User can't delete all vectors |
| **Validation** | Check data before sending to services | Reject invalid file types |
| **Abstraction** | Change backend without changing API | Switch from Qdrant to Pinecone |
| **Caching** | Add Redis layer transparently | Cache frequently asked queries |
| **Monitoring** | Track all requests in one place | Log every API call |

**Without Wrapper (Bad):**
```
Browser → Qdrant directly  ❌ No validation
Browser → Redis directly   ❌ No security
Browser → OpenAI directly  ❌ Exposed API key
```

**With Wrapper (Good):**
```
Browser → FastAPI → Validation → Qdrant  ✅
Browser → FastAPI → Auth → Redis         ✅
Browser → FastAPI → Rate limit → OpenAI  ✅
```

---

## 8. Future Architecture (Week 5+)

What we'll build by the end:

```
┌──────────────┐
│ React Frontend│
│ (Browser)    │
└──────┬───────┘
       │ HTTP requests
       ▼
┌─────────────────────────────────────┐
│      FastAPI (deployed on EKS)      │
│                                     │
│  POST /upload                       │
│    ├─ Extract text from PDF        │
│    ├─ Chunk into pieces            │
│    ├─ Generate embeddings (OpenAI) │
│    └─ Store vectors (Qdrant)       │
│                                     │
│  POST /ask                          │
│    ├─ Check cache (Redis)          │
│    ├─ Generate query embedding     │
│    ├─ Search vectors (Qdrant)      │
│    ├─ Build context                │
│    ├─ Call LLM (OpenAI)            │
│    └─ Return answer + cache        │
└──────┬──────────────┬───────────────┘
       │              │
   ┌───▼───┐      ┌───▼────┐
   │Qdrant │      │ Redis  │
   │(K8s)  │      │(AWS)   │
   └───────┘      └────────┘
```

**Evolution:**

| Week | What Changes |
|------|-------------|
| **Week 0** | Everything runs locally on your Mac |
| **Week 1** | Deploy Kubernetes cluster to AWS (EKS) |
| **Week 2** | Deploy Qdrant to Kubernetes |
| **Week 3** | Add Prometheus + Grafana monitoring |
| **Week 4** | Add AWS Redis (ElastiCache) |
| **Week 5** | Deploy FastAPI to Kubernetes |
| **Week 6** | Build React frontend, deploy to S3 |
| **Week 7** | Make it portable to Azure/GCP |
| **Week 8** | Production-ready monitoring + docs |

---

## Summary - What Each Tool Does

| Tool | What It Is | Role | Analogy |
|------|-----------|------|---------|
| **FastAPI** | Python web framework | Defines your API endpoints | Restaurant menu |
| **Uvicorn** | ASGI web server | Runs FastAPI, handles HTTP | Waiter taking orders |
| **Docker** | Container platform | Isolates services | Separate kitchen stations |
| **Docker Compose** | Multi-container tool | Starts all services together | Restaurant manager |
| **Qdrant** | Vector database | Stores embeddings | Library with smart search |
| **Redis** | In-memory cache | Fast temporary storage | Notepad for quick notes |
| **OpenAI API** | AI service | Generates embeddings/text | Expert consultant |
| **curl** | Command-line tool | Tests HTTP endpoints | Placing phone order |

---

## Quick Reference

### Start/Stop Services

```bash
# Start all Docker services
docker-compose up -d

# Stop all Docker services
docker-compose down

# Start FastAPI
cd backend
source venv/bin/activate
uvicorn app.main:app --reload

# Stop FastAPI
Ctrl + C
```

### Test Endpoints

```bash
# Test FastAPI
curl http://localhost:8000/health

# Test OpenAI
cd backend && python test_openai.py

# Test Qdrant
cd backend && python test_qdrant.py

# Test Redis
cd backend && python test_redis.py
```

### View Logs

```bash
# Docker logs
docker-compose logs -f qdrant
docker-compose logs -f redis

# FastAPI logs (printed to terminal)
# Just watch the terminal where uvicorn is running
```

### Common Issues

**Port 8000 already in use:**
```bash
lsof -i :8000
kill -9 <PID>
```

**Docker container won't start:**
```bash
docker-compose down
docker-compose up -d
docker-compose logs <service-name>
```

**Can't connect to Qdrant/Redis:**
```bash
# Check if containers are running
docker ps

# Restart specific service
docker-compose restart qdrant
```

---

## Next Steps

Now that you understand the local architecture, you're ready for **Week 1: Deploy to AWS EKS!**

Week 1 will take this exact same architecture and deploy it to the cloud using:
- **Terraform** - Infrastructure as Code
- **EKS** - Managed Kubernetes on AWS
- **Helm** - Kubernetes package manager

The beauty: Your FastAPI code won't change at all! Only where it runs.

---

**Week 0 Complete!** 🎉