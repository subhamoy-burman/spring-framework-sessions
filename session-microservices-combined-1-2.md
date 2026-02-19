# 90-Minute YouTube Session: Production-Grade Microservices Foundation

**Domain**: FinTech Transaction Platform  
**Audience**: 8+ years backend/platform engineers  
**Pre-requisites**: Spring Boot, REST APIs, Docker basics  
**Focus**: Microservices-specific architecture, not framework tutorials

---

## Reference System: FinTech Transaction Platform

A cloud-native payment processing platform demonstrating real-world microservices patterns:

**Core Services**:
1. **account-service** - Account management and balance tracking (PostgreSQL)
2. **transaction-service** - Transaction processing and history (PostgreSQL)
3. **fraud-detection-service** - Real-time fraud scoring (Redis cache + PostgreSQL)
4. **transaction-composite-service** - Orchestration layer (aggregates account + transaction + fraud score)

**Why This System?**
- Demonstrates synchronous REST patterns (composite → downstream services)
- Real failure scenarios (fraud detection timeout shouldn't block legitimate transactions)
- Data consistency challenges (account balance vs transaction ledger)
- Clear bounded contexts (payments, accounts, risk management)
- Realistic for distributed tracing (multi-hop latency analysis)

---

## Session Timing Breakdown

| Section | Topic | Duration | Key Takeaways |
|---------|-------|----------|---------------|
| 1 | Opening Context | 5-7 min | Why most microservices tutorials fail in production |
| 2 | Microservices Baseline (Conceptual) | 15-20 min | Bounded contexts, aggregation pattern, cascade failures |
| 3 | Containerization as System Contract | 15 min | Health checks, readiness vs liveness, machine-readable contracts |
| 4 | Docker Compose as Orchestrator | 20 min | Dependency graphs, startup order, health-based dependencies |
| 5 | System-Level Testing Mindset | 20 min | Integration vs system tests, cross-service validation |
| 6 | Failure-Driven Thinking | 10 min | Partial failures, graceful degradation, forward-looking patterns |
| 7 | Closing & Forward Link | 5 min | What we've built, what comes next (gateways, K8s, resilience) |

**Total**: ~90 minutes

---

## SECTION 1: Opening Context (5-7 minutes)

### Narrative Hook

> "You've built Spring Boot REST APIs. You've deployed them. You've even containerized them. But here's the problem: **a collection of services is not a system**."

### The Gap Most Tutorials Don't Address

**What tutorials teach**:
- How to create a Spring Boot app
- How to write a REST controller
- How to package a JAR
- How to create a Dockerfile

**What production demands**:
- How to **trust** that 5 services start in the right order
- How to **validate** that the system behaves correctly as a whole
- How to **detect** when one service is broken before users notice
- How to **recover** from partial failures without manual intervention

### The Core Problem

```
Developer mindset:        Production reality:
┌──────────────┐         ┌──────────────┐
│   Service A  │         │   Service A  │─┐
└──────────────┘         └──────────────┘ │
                                          │ What happens when
┌──────────────┐         ┌──────────────┐ │ A starts before
│   Service B  │         │   Service B  │◄┘ its database is ready?
└──────────────┘         └──────────────┘
                                          │ What if B is slow
┌──────────────┐         ┌──────────────┐ │ to initialize but
│   Service C  │         │   Service C  │◄┘ A needs it immediately?
└──────────────┘         └──────────────┘
```

### What This Session Will Build

By the end of 90 minutes, you will have:

✅ A **multi-service FinTech system** with clear bounded contexts  
✅ **Health-aware orchestration** that prevents race conditions  
✅ **Automated system tests** that catch cross-service failures  
✅ **Failure scenarios** that demonstrate graceful degradation  
✅ **Mental models** for circuit breakers, gateways, and Kubernetes (covered in future sessions)

### The Journey: Single App → Trusted System

```
Phase 1: "I can build services"           ← Most tutorials stop here
   ↓
Phase 2: "I can containerize services"    ← Docker basics stop here
   ↓
Phase 3: "I can orchestrate a system"     ← We are building THIS
   ↓
Phase 4: "I can deploy to production"     ← Kubernetes, service mesh (future sessions)
```

---

### **Diagram 1: The Trust Gap**

**Description for live drawing**:

```
┌─────────────────────────────────────────────────────────────┐
│  Developer Confidence                                        │
│                                                              │
│  100% │████████                                             │
│       │                                                      │
│   75% │████████                                             │
│       │                                                      │
│   50% │████████                    ⚠️  Production Reality   │
│       │████████                       ███                   │
│   25% │████████                       ███                   │
│       │████████                       ███                   │
│    0% └────────┴─────────┴─────────┴───────────────────────│
│         Unit      API     Docker   Multi-Service System    │
│        Tests    Tests     Build      Orchestration         │
│                                                              │
│  The Gap: Services work in isolation but fail when          │
│           orchestrated together (startup order, health,     │
│           dependencies, race conditions)                    │
└─────────────────────────────────────────────────────────────┘
```

**Key point to emphasize**:
- Traditional testing gives false confidence
- The gap widens with more services
- This session fills that gap

---

### Transition to Section 2

> "So let's start where most production failures start: with the architecture of the system itself. Not the code. The **boundaries between services**."

---

## SECTION 2: Microservices Baseline - Conceptual Architecture (15-20 minutes)

### Why Bounded Contexts Matter

> "In a monolith, boundaries are suggestions. In microservices, boundaries are firewalls."

**The FinTech Context Breakdown**:

```
┌─────────────────────┐  ┌─────────────────────┐  ┌─────────────────────┐
│  Account Service    │  │ Transaction Service │  │ Fraud Detection     │
│                     │  │                     │  │    Service          │
│ Domain:             │  │ Domain:             │  │ Domain:             │
│ - Account balance   │  │ - Payment ledger    │  │ - Risk scoring      │
│ - User profiles     │  │ - Transaction hist. │  │ - Pattern analysis  │
│ - KYC status        │  │ - Settlement        │  │ - Blacklist check   │
│                     │  │                     │  │                     │
│ Database:           │  │ Database:           │  │ Database:           │
│ PostgreSQL          │  │ PostgreSQL          │  │ PostgreSQL + Redis  │
│ (accounts table)    │  │ (transactions)      │  │ (scores, cache)     │
└─────────────────────┘  └─────────────────────┘  └─────────────────────┘
```

**Why these boundaries?**
- **Accounts** change independently of transaction history
- **Fraud detection** needs different scaling (CPU-intensive, cacheable)
- **Transactions** need strict consistency (ACID), fraud scoring can be eventually consistent
- Each team can deploy independently

### The Composite/Aggregation Pattern

**Problem**: Client needs consolidated view: "Process payment with fraud check and account validation"

**Solution**: Composite service orchestrates multiple downstream calls

```
Client Request: POST /api/payments
              ↓
┌─────────────────────────────────────────┐
│  Transaction Composite Service          │
│                                          │
│  Orchestration Logic:                   │
│  1. Validate account (account-service)  │
│  2. Check fraud score (fraud-service)   │
│  3. Process transaction (txn-service)   │
│  4. Aggregate response                  │
└─────────────────────────────────────────┘
              ↓
      /─────────┬────────────\
     ↓          ↓             ↓
┌────────┐ ┌──────────┐ ┌────────────┐
│Account │ │  Fraud   │ │Transaction │
│Service │ │ Detection│ │  Service   │
└────────┘ └──────────┘ └────────────┘
```

### The Danger of Synchronous Calls (Critical Understanding)

**Code Snippet - Naive Composite Implementation**:

```java
@RestController
public class TransactionCompositeController {
    
    private final RestTemplate restTemplate;
    
    @PostMapping("/api/payments")
    public ResponseEntity<PaymentResponse> processPayment(@RequestBody PaymentRequest req) {
        // Call 1: Validate account (network call, ~50ms)
        Account account = restTemplate.getForObject(
            "http://account-service/accounts/" + req.getAccountId(), 
            Account.class
        );
        
        // Call 2: Check fraud score (network call, ~200ms - ML inference)
        FraudScore score = restTemplate.postForObject(
            "http://fraud-detection-service/scores",
            new FraudCheckRequest(req), 
            FraudScore.class
        );
        
        // Call 3: Process transaction (network call, ~100ms)
        Transaction txn = restTemplate.postForObject(
            "http://transaction-service/transactions",
            new TransactionRequest(req, account, score),
            Transaction.class
        );
        
        // Total latency: 50 + 200 + 100 = 350ms (best case)
        return ResponseEntity.ok(new PaymentResponse(account, score, txn));
    }
}
```

**What's wrong here?** (Ask the audience to think)

1. **Latency multiplication**: 350ms per request (and that's optimistic)
2. **Cascade failures**: If fraud-service is down, payment fails completely
3. **No timeouts**: If fraud-service hangs for 30s, so does this request
4. **Thread exhaustion**: Blocking threads while waiting for I/O
5. **No fallback**: Fraud score 404 → entire payment rejected

### Diagram 2: Cascade Failure Scenario

**Description for live drawing**:

```
Normal Flow (350ms total):
Client → Composite → Account (50ms) ✓
                  → Fraud (200ms) ✓
                  → Transaction (100ms) ✓
       ← Response ✓

Failure Cascade:
Client → Composite → Account (50ms) ✓
                  → Fraud (10 seconds timeout) ✗
                  ↳ Composite thread blocked for 10s
                  ✗ Transaction never called
       ← 500 Internal Server Error (after 10s)

Impact on System:
┌──────────────────────────────────────────────────────┐
│ Composite Service Thread Pool (200 threads)          │
│                                                       │
│ T=0s:   [Active: 10]  [Waiting: 0]   [Available: 190]│
│ T=5s:   [Active: 50]  [Waiting: 0]   [Available: 150]│
│ T=10s:  [Active: 120] [Waiting: 30]  [Available: 50] │
│ T=15s:  [Active: 200] [Waiting: 150] [Available: 0]  │
│                                       ↑                │
│         Service now fully blocked     │                │
│         New requests = 503 Unavailable                │
└──────────────────────────────────────────────────────┘

One slow service kills the entire platform.
```

### Key Production Takeaways (Pause and emphasize)

🎯 **Microservices amplify failure modes**  
- In a monolith: method call fails instantly  
- In microservices: network call can hang, timeout, or retry  

🎯 **Aggregation services are critical failure points**  
- They coordinate multiple dependencies  
- Without resilience patterns, they become bottlenecks  

🎯 **Synchronous REST is unavoidable for read-heavy queries**  
- But you need: timeouts, circuit breakers, fallbacks (coming in future sessions)  

---

## SECTION 3: Containerization as System Contract (15 minutes)

### Beyond Packaging: Containers as Operational Contracts

> "A Dockerfile is not just build instructions. It's a **contract** with your orchestrator about how your service behaves."

### The Three Levels of "Running"

```
Level 1: Process is alive
   $ docker ps
   STATUS: Up 12 seconds
   (Container exists, process hasn't crashed)

Level 2: Service is initialized
   $ curl http://localhost:8080/actuator/health
   {"status": "UP"}
   (Application started, Spring context loaded)

Level 3: Service is usable
   $ curl http://localhost:8080/actuator/health/readiness
   {"status": "UP", "components": {"db": {"status": "UP"}}}
   (Database connected, caches warmed, ready for traffic)
```

**Production Problem**: Docker and Kubernetes only see Level 1 by default.

### Code Snippet: Health Check in Dockerfile

**Naive Dockerfile (no health check)**:

```dockerfile
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app
COPY target/account-service.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]

# Problem: Docker thinks service is "running" when process starts,
# not when it's actually ready to accept traffic
```

**Production Dockerfile (with health check)**:

```dockerfile
FROM eclipse-temurin:21-jre-alpine

# Non-root user for security
RUN addgroup -S spring && adduser -S spring -G spring
USER spring:spring

WORKDIR /app
COPY --chown=spring:spring target/account-service.jar app.jar

EXPOSE 8080

# Health check: Docker actively monitors this endpoint
HEALTHCHECK --interval=10s --timeout=3s --start-period=40s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:8080/actuator/health || exit 1

ENTRYPOINT ["java", \
  "-XX:+UseContainerSupport", \
  "-XX:MaxRAMPercentage=75.0", \
  "-jar", "app.jar"]
```

**What changed?**
- `HEALTHCHECK` directive: Docker polls `/actuator/health` every 10s
- `--start-period=40s`: Allows Spring Boot 40s to fully initialize
- `--retries=3`: Marks unhealthy after 3 consecutive failures
- JVM flags: Container-aware memory settings (important for K8s later)

### Diagram 3: Container Health States

**Description for live drawing**:

```
Container Lifecycle with Health Checks:

  docker run
      ↓
  ┌──────────┐
  │ starting │ ← --start-period (0-40s, failures ignored)
  └──────────┘
      ↓ (after start-period)
  ┌──────────┐
  │ healthy  │ ← HEALTHCHECK passes
  └──────────┘
      ↓ (health check fails)
  ┌──────────┐
  │unhealthy │ ← After --retries failures
  └──────────┘
      ↓ (orchestrator action)
  ┌──────────┐
  │ restart  │ ← Docker/K8s restarts container
  └──────────┘

Without HEALTHCHECK:
  docker run → running (forever, even if service is broken)
```

### Real Failure Scenario: Database Connection Lost

**Scenario**:
```
1. account-service starts ✓
2. Connects to PostgreSQL ✓
3. Database container restarts (network blip, version upgrade)
4. account-service connection pool exhausted
5. Service returns 500 errors
6. Docker status: "Up 3 hours" (lying!)
7. Load balancer still sends traffic → users see errors
```

**With Health Check**:
```java
// application.yml
management:
  endpoint:
    health:
      probes:
        enabled: true
  health:
    db:
      enabled: true
    readinessState:
      enabled: true
```

```java
// Spring Boot automatically includes DB in readiness probe
// If DB connection fails → readiness = DOWN → HEALTHCHECK fails → container restarts
```

### Liveness vs Readiness (Critical Distinction for K8s)

```
┌────────────────────────────────────────────────────────────┐
│  Liveness Probe                                             │
│  Question: "Is the service broken beyond repair?"          │
│  Action:   Restart the container                           │
│  Example:  Deadlock, out of memory, infinite loop          │
│  Endpoint: /actuator/health/liveness                       │
└────────────────────────────────────────────────────────────┘

┌────────────────────────────────────────────────────────────┐
│  Readiness Probe                                            │
│  Question: "Can the service handle traffic right now?"     │
│  Action:   Remove from load balancer (don't restart)       │
│  Example:  Database temporarily unreachable, warming cache │
│  Endpoint: /actuator/health/readiness                      │
└────────────────────────────────────────────────────────────┘
```

**Why both?**
- **Liveness** prevents zombie containers (process alive but service dead)
- **Readiness** prevents traffic to slow/unhealthy instances (but allows recovery)

### Code Snippet: Configuring Health Probes

```yaml
# application.yml
management:
  endpoints:
    web:
      exposure:
        include: health,info,prometheus
  endpoint:
    health:
      show-details: when-authorized
      probes:
        enabled: true  # Enables /health/liveness and /health/readiness
  health:
    livenessState:
      enabled: true
    readinessState:
      enabled: true
    db:
      enabled: true  # Include DB check in readiness
```

**Behavior**:
- `/actuator/health/liveness` → Checks if Spring context is alive (rarely fails)
- `/actuator/health/readiness` → Checks DB connectivity, external dependencies
- In K8s: readiness failure → pod removed from Service endpoints (no traffic)
- In K8s: liveness failure → pod killed and restarted

### Diagram 4: Health Check Flow in Production

**Description for live drawing**:

```
Production Traffic Flow with Health Checks:

┌─────────────┐
│ Load        │
│ Balancer    │
└──────┬──────┘
       │
       ├──→ Pod 1 [readiness: ✓] → Receives traffic
       │
       ├──→ Pod 2 [readiness: ✗] → No traffic (DB connection lost)
       │                            (Still running, waiting to reconnect)
       │
       └──→ Pod 3 [liveness: ✗]  → Killed and restarting
                                    (Unrecoverable error)

Timeline of Pod 2:
T=0s:    Readiness ✓ → Handling requests
T=30s:   DB connection pool exhausted
T=31s:   Readiness probe fails → Removed from load balancer
T=32s:   No longer receives traffic (existing connections complete)
T=35s:   DB connection restored
T=36s:   Readiness probe succeeds → Added back to load balancer
T=37s:   Receives traffic again

No restart needed! Graceful recovery.
```

### Production Knobs Checklist (Rapid Fire)

When creating production Dockerfiles, always configure:

✅ **Health check interval**: 10-30s (balance between detection speed and overhead)  
✅ **Start period**: 40-60s for Spring Boot (JVM startup + DB schema migrations)  
✅ **Timeout**: 3-5s (probe shouldn't wait forever)  
✅ **Retries**: 3 (avoid false positives from transient network blips)  
✅ **Non-root user**: Security requirement (never run as root in prod)  
✅ **JVM memory**: `-XX:MaxRAMPercentage=75.0` (leave room for OS)  
✅ **Actuator security**: Don't expose all endpoints publicly  

### Transition to Section 4

> "Now we have containers that honestly report their health. But what happens when we start 5 of them at once? **They race**. And races cause flaky failures. That's where orchestration comes in."

---

## SECTION 4: Docker Compose as Local Orchestrator (20 minutes)

### The False Promise of `docker run`

**What most developers do**:

```bash
# Terminal 1
docker run -d --name postgres-db postgres:15

# Terminal 2
docker run -d --name account-service -p 8081:8080 account-service:latest

# Terminal 3
docker run -d --name fraud-service -p 8082:8080 fraud-service:latest

# Terminal 4
docker run -d --name transaction-service -p 8083:8080 transaction-service:latest

# Terminal 5
docker run -d --name composite-service -p 8080:8080 composite-service:latest
```

**What happens in production** (or even locally):

```
T=0s:  All containers start simultaneously
T=1s:  account-service tries to connect to postgres → postgres not ready yet
T=1s:  account-service crashes (connection refused)
T=2s:  postgres ready, but account-service already dead
T=3s:  composite-service calls account-service → connection refused
T=3s:  composite-service crashes (or hangs with retries)
```

**The problem**: **No dependency management. No startup order. Just chaos.**

### Docker Compose: Orchestration as Code

> "Docker Compose is not just a convenience for local dev. It's a **dependency graph engine** that models how production systems start."

**Key insight**: Even in Kubernetes (future session), you need to think about:
- Service dependencies (which services need what)
- Readiness gates (when is a service truly ready)
- Health-based routing (when should traffic flow)

Docker Compose teaches these concepts **before** K8s complexity.

### Diagram 5: Service Dependency Graph

**Description for live drawing**:

```
Dependency Graph (Topological Sort Order):

Level 0 (No dependencies):
┌──────────────┐    ┌──────────────┐
│ PostgreSQL   │    │    Redis     │
│   (DB)       │    │   (Cache)    │
└──────────────┘    └──────────────┘

Level 1 (Depends on Level 0):
┌──────────────┐    ┌──────────────┐    ┌──────────────┐
│   Account    │    │ Transaction  │    │    Fraud     │
│   Service    │    │   Service    │    │  Detection   │
│              │    │              │    │   Service    │
│ depends_on:  │    │ depends_on:  │    │ depends_on:  │
│  - postgres  │    │  - postgres  │    │  - postgres  │
└──────────────┘    └──────────────┘    │  - redis     │
                                         └──────────────┘

Level 2 (Depends on Level 1):
        ┌──────────────────────┐
        │  Composite Service   │
        │                      │
        │ depends_on:          │
        │  - account-service   │
        │  - transaction-svc   │
        │  - fraud-service     │
        └──────────────────────┘

Startup Flow:
1. Start postgres + redis
2. Wait until both are HEALTHY
3. Start account, transaction, fraud services
4. Wait until all three are HEALTHY
5. Start composite service
```

### Code Snippet: Naive Docker Compose (Broken)

```yaml
# docker-compose.yml (BROKEN - DO NOT USE)
version: '3.8'

services:
  postgres:
    image: postgres:15
    environment:
      POSTGRES_PASSWORD: secret
      POSTGRES_DB: fintech

  account-service:
    image: account-service:latest
    ports:
      - "8081:8080"
    depends_on:
      - postgres  # ← This only waits for container to START, not be READY

  composite-service:
    image: composite-service:latest
    ports:
      - "8080:8080"
    depends_on:
      - account-service  # ← Again, just waits for container to exist
```

**Why this fails**:
- `depends_on` without `condition: service_healthy` is **useless**
- It only waits for `docker ps` to show the container, not for the service to be ready
- Result: Race conditions, flaky startups, 50% success rate

### Code Snippet: Production Docker Compose (Correct)

```yaml
# docker-compose.yml (PRODUCTION-READY)
version: '3.8'

services:
  # ============================================
  # DATABASE LAYER
  # ============================================
  postgres:
    image: postgres:15-alpine
    environment:
      POSTGRES_PASSWORD: secret
      POSTGRES_DB: fintech
      POSTGRES_USER: fintech
    volumes:
      - postgres-data:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U fintech"]
      interval: 5s
      timeout: 3s
      retries: 5
      start_period: 10s
    networks:
      - fintech-network

  redis:
    image: redis:7-alpine
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 5s
      timeout: 3s
      retries: 5
    networks:
      - fintech-network

  # ============================================
  # CORE SERVICES (Depend on databases)
  # ============================================
  account-service:
    image: account-service:latest
    environment:
      SPRING_DATASOURCE_URL: jdbc:postgresql://postgres:5432/fintech
      SPRING_DATASOURCE_USERNAME: fintech
      SPRING_DATASOURCE_PASSWORD: secret
    depends_on:
      postgres:
        condition: service_healthy  # ← KEY: Wait for health check to pass
    healthcheck:
      test: ["CMD", "wget", "--no-verbose", "--tries=1", "--spider", "http://localhost:8080/actuator/health"]
      interval: 10s
      timeout: 5s
      retries: 3
      start_period: 40s
    networks:
      - fintech-network

  transaction-service:
    image: transaction-service:latest
    environment:
      SPRING_DATASOURCE_URL: jdbc:postgresql://postgres:5432/fintech
      SPRING_DATASOURCE_USERNAME: fintech
      SPRING_DATASOURCE_PASSWORD: secret
    depends_on:
      postgres:
        condition: service_healthy
    healthcheck:
      test: ["CMD", "wget", "--no-verbose", "--tries=1", "--spider", "http://localhost:8080/actuator/health"]
      interval: 10s
      timeout: 5s
      retries: 3
      start_period: 40s
    networks:
      - fintech-network

  fraud-detection-service:
    image: fraud-detection-service:latest
    environment:
      SPRING_DATASOURCE_URL: jdbc:postgresql://postgres:5432/fintech
      SPRING_REDIS_HOST: redis
      SPRING_REDIS_PORT: 6379
    depends_on:
      postgres:
        condition: service_healthy
      redis:
        condition: service_healthy
    healthcheck:
      test: ["CMD", "wget", "--no-verbose", "--tries=1", "--spider", "http://localhost:8080/actuator/health"]
      interval: 10s
      timeout: 5s
      retries: 3
      start_period: 40s
    networks:
      - fintech-network

  # ============================================
  # COMPOSITE SERVICE (Depends on core services)
  # ============================================
  composite-service:
    image: composite-service:latest
    ports:
      - "8080:8080"  # Only expose composite to host
    environment:
      ACCOUNT_SERVICE_URL: http://account-service:8080
      TRANSACTION_SERVICE_URL: http://transaction-service:8080
      FRAUD_SERVICE_URL: http://fraud-detection-service:8080
    depends_on:
      account-service:
        condition: service_healthy
      transaction-service:
        condition: service_healthy
      fraud-detection-service:
        condition: service_healthy
    healthcheck:
      test: ["CMD", "wget", "--no-verbose", "--tries=1", "--spider", "http://localhost:8080/actuator/health"]
      interval: 10s
      timeout: 5s
      retries: 3
      start_period: 40s
    networks:
      - fintech-network

# ============================================
# NETWORKS & VOLUMES
# ============================================
networks:
  fintech-network:
    driver: bridge

volumes:
  postgres-data:
```

### Critical Configuration Patterns Explained

**1. Health-Based Dependencies**:
```yaml
depends_on:
  postgres:
    condition: service_healthy  # Waits for HEALTHCHECK to pass
```
- **Without this**: Service starts immediately, crashes on DB connection error
- **With this**: Service waits until postgres returns healthy status

**2. Internal Network Communication**:
```yaml
networks:
  - fintech-network
```
```yaml
environment:
  ACCOUNT_SERVICE_URL: http://account-service:8080
  #                           ↑ DNS name = service name in compose
```
- Services communicate via **Docker DNS** (not localhost)
- No port conflicts (all services use port 8080 internally)
- Only composite-service exposes port to host (`ports: - "8080:8080"`)

**3. Start Period for Slow Services**:
```yaml
healthcheck:
  start_period: 40s  # Allow Spring Boot to fully initialize
```
- During `start_period`, failed health checks don't count
- Prevents premature "unhealthy" status during JVM warmup

### Diagram 6: Startup Timeline with Health Checks

**Description for live drawing**:

```
Timeline: docker-compose up

T=0s:
┌─────────────┐  ┌─────────────┐
│  postgres   │  │    redis    │  ← Start immediately
│  starting   │  │  starting   │
└─────────────┘  └─────────────┘

T=8s:
┌─────────────┐  ┌─────────────┐
│  postgres   │  │    redis    │  ← Health checks passing
│   HEALTHY   │  │   HEALTHY   │
└─────────────┘  └─────────────┘
         ↓              ↓
Now dependencies are satisfied, Level 1 services start:

T=9s:
┌─────────────┐  ┌─────────────┐  ┌─────────────┐
│  account    │  │ transaction │  │    fraud    │
│  starting   │  │  starting   │  │  starting   │
└─────────────┘  └─────────────┘  └─────────────┘

T=50s: (after start_period + health checks)
┌─────────────┐  ┌─────────────┐  ┌─────────────┐
│  account    │  │ transaction │  │    fraud    │
│   HEALTHY   │  │   HEALTHY   │  │   HEALTHY   │
└─────────────┘  └─────────────┘  └─────────────┘
                       ↓
Now composite service can start:

T=51s:
┌─────────────────┐
│   composite     │
│   starting      │
└─────────────────┘

T=90s:
┌─────────────────┐
│   composite     │
│    HEALTHY      │  ← System fully operational
└─────────────────┘

Total startup time: ~90 seconds
But 100% reliable, no race conditions
```

### Network Isolation and Port Exposure

**Key Production Pattern**:

```
Host Machine (Your Laptop or CI Server)
    ↓
Port 8080 exposed
    ↓
┌─────────────────────────────────────────────────┐
│  Docker Bridge Network: fintech-network         │
│                                                  │
│  composite-service:8080 (exposed to host)       │
│      ↓ internal calls                           │
│      ├──→ account-service:8080 (internal only)  │
│      ├──→ transaction-service:8080              │
│      └──→ fraud-detection-service:8080          │
│                                                  │
│  All services use port 8080 internally          │
│  No conflicts (isolated namespaces)             │
└─────────────────────────────────────────────────┘
```

**Why this matters**:
- In monolith: Multiple apps on localhost need different ports (8080, 8081, 8082...)
- In Docker network: Every service uses 8080 (its own namespace)
- Only expose what clients need (composite service)
- Matches AWS EKS pattern: Internal ClusterIP services + one LoadBalancer Ingress

### Failure Scenario: What Happens When a Service Dies?

**Test this live during demo**:

```bash
# Start the system
docker-compose up -d

# Wait for healthy status
docker-compose ps

# Kill the fraud detection service
docker-compose stop fraud-detection-service

# What happens to composite service?
curl http://localhost:8080/api/payments
# Result: 500 error or timeout (no circuit breaker yet)

# Restart fraud service
docker-compose start fraud-detection-service

# Wait for health check to pass (40s start period)
docker-compose ps  # Shows "healthy" after ~50s

# Retry the request
curl http://localhost:8080/api/payments
# Result: Success (service recovered)
```

**What we observe**:
- Composite service doesn't crash when dependency fails
- But it also doesn't gracefully degrade (returns error, not partial data)
- This motivates **circuit breakers** (Session 8 in the series)

### Diagram 7: Docker Compose vs Production Kubernetes

**Description for live drawing**:

```
┌─────────────────────────────────────────────────────────────┐
│  LOCAL DEVELOPMENT (Docker Compose)                         │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  docker-compose.yml                                         │
│      ↓                                                       │
│  depends_on: service_healthy                                │
│      ↓                                                       │
│  Health checks via HEALTHCHECK                              │
│      ↓                                                       │
│  Docker bridge network                                      │
│      ↓                                                       │
│  DNS: service-name resolves to container IP                 │
│                                                              │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│  PRODUCTION (AWS EKS / Kubernetes)                          │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  Deployment YAML (replicas, rolling updates)               │
│      ↓                                                       │
│  Readiness probes (same endpoints!)                         │
│      ↓                                                       │
│  Kubernetes Service (ClusterIP, LoadBalancer)               │
│      ↓                                                       │
│  DNS: service-name.namespace.svc.cluster.local             │
│      ↓                                                       │
│  AWS ALB Ingress Controller (external access)              │
│                                                              │
└─────────────────────────────────────────────────────────────┘

Key Insight: The SAME health check endpoints work in both!
  - Docker Compose: HEALTHCHECK in Dockerfile
  - Kubernetes: readinessProbe in Deployment

Same dependency thinking:
  - Compose: depends_on → sequential startup
  - K8s: Init containers + readiness gates
```

### Production Knobs Checklist (Docker Compose Edition)

When creating docker-compose.yml for CI/CD or local dev:

✅ **Always use `condition: service_healthy`** (not bare `depends_on`)  
✅ **Define health checks for ALL services** (even databases)  
✅ **Set appropriate `start_period`** (40-60s for Spring Boot, 10s for databases)  
✅ **Use bridge networks** (isolate services, enable DNS)  
✅ **Minimize exposed ports** (only what external clients need)  
✅ **Externalize configuration** (environment variables, not hardcoded URLs)  
✅ **Use volumes for persistence** (databases, logs)  
✅ **Test failure scenarios** (`docker-compose stop <service>`, then restart)  

### Advanced Pattern: Compose Profiles for Testing

```yaml
# docker-compose.yml (with profiles)
services:
  composite-service:
    # ... (same as before)
    profiles:
      - full-stack

  # Test-only services
  system-test-runner:
    image: maven:3.9-eclipse-temurin-21
    volumes:
      - ./system-tests:/tests
    command: mvn test
    depends_on:
      composite-service:
        condition: service_healthy
    profiles:
      - test
    networks:
      - fintech-network
```

**Usage**:
```bash
# Start just the services (no tests)
docker-compose --profile full-stack up

# Start services AND run tests
docker-compose --profile full-stack --profile test up --abort-on-container-exit
```

**Why this matters**:
- Separates "run system" from "test system"
- CI pipeline: `docker-compose --profile test up --exit-code-from system-test-runner`
- If tests fail, CI fails (exit code propagates)

### Transition to Section 5

> "We now have a system that starts reliably. But how do we **trust** it works correctly? Manual curl commands don't scale. We need **automated system tests** that validate cross-service behavior."

---

## SECTION 5: System-Level Testing Mindset (20 minutes)

### The Testing Pyramid Lie (for Microservices)

**Traditional Testing Pyramid**:
```
        /\
       /  \      Unit Tests (70%)
      /____\
     /      \    Integration Tests (20%)
    /________\
   /          \  System Tests (10%)
  /____________\
```

**Microservices Reality**:
```
Unit Tests (50%)        → Test individual components
    ↓
Integration Tests (30%) → Test service + database (e.g., Testcontainers)
    ↓
System Tests (20%)      → Test ALL services together
    ↑
    └── THIS is where distributed failures are discovered
```

### Why Unit and Integration Tests Lie in Distributed Systems

**Unit test says**: ✅ `PaymentProcessor.process()` returns success

**Integration test says**: ✅ Service connects to database and stores transaction

**System test discovers**: ❌ When fraud-detection-service is under load, composite-service times out, causing ALL payments to fail (even non-fraudulent ones)

**The gap**: Individual services work. The **interactions** fail.

### Diagram 8: What System Tests Catch

**Description for live drawing**:

```
┌─────────────────────────────────────────────────────────────┐
│  Test Type          │  What It Validates                     │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  Unit Test          │  Business logic in isolation          │
│  @Test              │  Mock external dependencies           │
│  ────────────       │  Fast (milliseconds)                  │
│                     │  ✗ Doesn't test network, timeouts     │
│                                                              │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  Integration Test   │  Service + Real Database              │
│  @SpringBootTest    │  Testcontainers PostgreSQL           │
│  + Testcontainers   │  Validates persistence layer          │
│  ────────────       │  ✗ Doesn't test other services        │
│                                                              │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  System Test        │  ALL services + orchestration         │
│  Docker Compose     │  Real service-to-service calls        │
│  + REST calls       │  Network latency, timeouts, retries   │
│  ────────────       │  Startup order, health checks         │
│                     │  Failure scenarios (service down)     │
│                     │  ✓ Production-like environment         │
│                                                              │
└─────────────────────────────────────────────────────────────┘

Examples of bugs ONLY system tests catch:
1. Service discovery: Wrong URL configuration
2. Timeout cascade: Fraud service slow → composite times out
3. Startup race: Composite starts before account-service ready
4. Data consistency: Account balance deducted but transaction fails
5. Network partitions: Service can't reach database
```

### System Test Architecture

**Goal**: Validate the system as a black box from the client's perspective

```
System Test Runner (JUnit + RestAssured)
       ↓
   HTTP calls to composite-service:8080
       ↓
┌─────────────────────────────────────────┐
│  Docker Compose Environment             │
│                                         │
│  ┌───────────────────┐                 │
│  │ composite-service │                 │
│  └────────┬──────────┘                 │
│           ↓                             │
│  ┌────────┴────────┐                   │
│  │ account-service │                   │
│  │ transaction-svc │                   │
│  │ fraud-service   │                   │
│  └─────────────────┘                   │
│           ↓                             │
│  ┌─────────────────┐                   │
│  │ PostgreSQL      │                   │
│  │ Redis           │                   │
│  └─────────────────┘                   │
│                                         │
└─────────────────────────────────────────┘
```

### Code Snippet: System Test Setup

**Maven Project Structure**:
```
fintech-platform/
├── account-service/
├── transaction-service/
├── fraud-detection-service/
├── composite-service/
├── docker-compose/
│   ├── docker-compose.yml
│   └── docker-compose-test.yml
└── system-tests/
    ├── pom.xml
    └── src/test/java/
        └── com/fintech/systemtest/
            ├── PaymentSystemTest.java
            └── HealthCheckSystemTest.java
```

**pom.xml** (system-tests module):
```xml
<dependencies>
    <!-- REST client for testing -->
    <dependency>
        <groupId>io.rest-assured</groupId>
        <artifactId>rest-assured</artifactId>
        <version>5.4.0</version>
        <scope>test</scope>
    </dependency>
    
    <!-- JUnit 5 -->
    <dependency>
        <groupId>org.junit.jupiter</groupId>
        <artifactId>junit-jupiter</artifactId>
        <version>5.10.1</version>
        <scope>test</scope>
    </dependency>
    
    <!-- JSON assertions -->
    <dependency>
        <groupId>org.assertj</groupId>
        <artifactId>assertj-core</artifactId>
        <version>3.24.2</version>
        <scope>test</scope>
    </dependency>
</dependencies>
```

### Code Snippet: Health Check System Test

```java
package com.fintech.systemtest;

import io.restassured.RestAssured;
import org.junit.jupiter.api.*;
import static io.restassured.RestAssured.*;
import static org.hamcrest.Matchers.*;

@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
class HealthCheckSystemTest {
    
    private static final String COMPOSITE_URL = 
        System.getenv().getOrDefault("COMPOSITE_URL", "http://localhost:8080");
    
    @BeforeAll
    static void setup() {
        RestAssured.baseURI = COMPOSITE_URL;
        RestAssured.enableLoggingOfRequestAndResponseIfValidationFails();
    }
    
    @Test
    @Order(1)
    @DisplayName("Composite service should be healthy")
    void compositeServiceHealthCheck() {
        given()
            .when()
                .get("/actuator/health")
            .then()
                .statusCode(200)
                .body("status", equalTo("UP"))
                .body("components.diskSpace.status", equalTo("UP"))
                .body("components.ping.status", equalTo("UP"));
    }
    
    @Test
    @Order(2)
    @DisplayName("Composite service readiness includes downstream services")
    void compositeReadinessCheck() {
        // In production, readiness should check if downstream services are reachable
        given()
            .when()
                .get("/actuator/health/readiness")
            .then()
                .statusCode(200)
                .body("status", equalTo("UP"));
    }
    
    @Test
    @Order(3)
    @DisplayName("All downstream services should be reachable")
    void downstreamServicesReachable() {
        // This test validates network connectivity, not just health
        // Composite service should have a diagnostic endpoint
        given()
            .when()
                .get("/actuator/info")
            .then()
                .statusCode(200)
                .body("downstream-services", notNullValue());
    }
}
```

### Code Snippet: End-to-End Payment Flow Test

```java
package com.fintech.systemtest;

import io.restassured.RestAssured;
import io.restassured.http.ContentType;
import org.junit.jupiter.api.*;
import static io.restassured.RestAssured.*;
import static org.hamcrest.Matchers.*;

@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
class PaymentSystemTest {
    
    private static final String COMPOSITE_URL = 
        System.getenv().getOrDefault("COMPOSITE_URL", "http://localhost:8080");
    
    private static String testAccountId;
    private static String testTransactionId;
    
    @BeforeAll
    static void setup() {
        RestAssured.baseURI = COMPOSITE_URL;
        RestAssured.enableLoggingOfRequestAndResponseIfValidationFails();
    }
    
    @Test
    @Order(1)
    @DisplayName("Create test account with initial balance")
    void createAccount() {
        testAccountId = 
            given()
                .contentType(ContentType.JSON)
                .body("""
                    {
                        "accountHolder": "John Doe",
                        "initialBalance": 1000.00,
                        "currency": "USD"
                    }
                    """)
            .when()
                .post("/api/accounts")
            .then()
                .statusCode(201)
                .body("accountId", notNullValue())
                .body("balance", equalTo(1000.00f))
                .body("status", equalTo("ACTIVE"))
                .extract()
                .path("accountId");
        
        System.out.println("Created test account: " + testAccountId);
    }
    
    @Test
    @Order(2)
    @DisplayName("Process payment with fraud check - should succeed")
    void processLegitimatePayment() {
        testTransactionId = 
            given()
                .contentType(ContentType.JSON)
                .body(String.format("""
                    {
                        "accountId": "%s",
                        "amount": 50.00,
                        "currency": "USD",
                        "recipient": "merchant-123",
                        "description": "Test purchase"
                    }
                    """, testAccountId))
            .when()
                .post("/api/payments")
            .then()
                .statusCode(200)
                .body("transactionId", notNullValue())
                .body("status", equalTo("COMPLETED"))
                .body("fraudScore", lessThan(0.3f))  // Low risk
                .body("accountBalance", equalTo(950.00f))  // 1000 - 50
                .time(lessThan(5000L))  // Should complete within 5 seconds
                .extract()
                .path("transactionId");
        
        System.out.println("Payment processed: " + testTransactionId);
    }
    
    @Test
    @Order(3)
    @DisplayName("Process suspicious payment - should be flagged")
    void processSuspiciousPayment() {
        given()
            .contentType(ContentType.JSON)
            .body(String.format("""
                {
                    "accountId": "%s",
                    "amount": 9999.00,
                    "currency": "USD",
                    "recipient": "unknown-merchant",
                    "description": "URGENT WIRE TRANSFER"
                }
                """, testAccountId))
        .when()
            .post("/api/payments")
        .then()
            .statusCode(202)  // Accepted but pending review
            .body("status", equalTo("PENDING_REVIEW"))
            .body("fraudScore", greaterThan(0.7f))  // High risk
            .body("reviewRequired", equalTo(true));
    }
    
    @Test
    @Order(4)
    @DisplayName("Verify payment history includes all transactions")
    void verifyPaymentHistory() {
        given()
            .pathParam("accountId", testAccountId)
        .when()
            .get("/api/accounts/{accountId}/transactions")
        .then()
            .statusCode(200)
            .body("transactions", hasSize(greaterThanOrEqualTo(2)))
            .body("transactions[0].transactionId", equalTo(testTransactionId));
    }
    
    @Test
    @Order(5)
    @DisplayName("Attempt payment with insufficient funds - should fail")
    void processPaymentInsufficientFunds() {
        given()
            .contentType(ContentType.JSON)
            .body(String.format("""
                {
                    "accountId": "%s",
                    "amount": 10000.00,
                    "currency": "USD",
                    "recipient": "merchant-456",
                    "description": "Large purchase"
                }
                """, testAccountId))
        .when()
            .post("/api/payments")
        .then()
            .statusCode(400)
            .body("error", equalTo("INSUFFICIENT_FUNDS"))
            .body("message", containsString("balance"));
    }
}
```

### Diagram 9: System Test Execution Flow

**Description for live drawing**:

```
CI/CD Pipeline: System Test Phase

┌─────────────────────────────────────────────────────────────┐
│  1. Build Phase (Maven/Gradle)                              │
│     mvn clean package → Creates Docker images                │
│                                                              │
│  2. Start System (Docker Compose)                           │
│     docker-compose -f docker-compose-test.yml up -d         │
│     ├── Start databases (postgres, redis)                   │
│     ├── Wait for health checks (10-15s)                     │
│     ├── Start services (account, txn, fraud)                │
│     ├── Wait for health checks (40-50s)                     │
│     └── Start composite service                             │
│                                                              │
│  3. Wait for System Ready                                   │
│     Retry loop: curl http://localhost:8080/actuator/health  │
│     Max wait: 120 seconds                                   │
│     If timeout → FAIL (system didn't start)                 │
│                                                              │
│  4. Seed Test Data (Optional)                               │
│     curl -X POST http://localhost:8080/api/accounts/seed    │
│     Creates known test accounts, transactions               │
│                                                              │
│  5. Run Tests (JUnit + RestAssured)                         │
│     mvn test -pl system-tests                               │
│     ├── Health checks                                       │
│     ├── Happy path (create account → payment → verify)      │
│     ├── Failure scenarios (insufficient funds, fraud)       │
│     └── Performance (response times < threshold)            │
│                                                              │
│  6. Collect Results                                         │
│     ├── Test report (JUnit XML)                             │
│     ├── Service logs (docker-compose logs)                  │
│     └── Metrics (if Prometheus enabled)                     │
│                                                              │
│  7. Cleanup                                                 │
│     docker-compose down --volumes                           │
│     (Always run, even if tests fail)                        │
│                                                              │
│  Exit Code:                                                 │
│     0 = All tests passed → Deploy to staging                │
│     Non-zero = Tests failed → Block deployment              │
└─────────────────────────────────────────────────────────────┘
```

### Test Data Strategy: Ephemeral vs Persistent

**For local development** (persistent data for debugging):
```yaml
# docker-compose.yml
volumes:
  postgres-data:  # Named volume, persists across restarts
```

**For CI/CD** (ephemeral data, clean slate every run):
```yaml
# docker-compose-test.yml
services:
  postgres:
    # No volumes - data lost when container stops
    # OR use tmpfs for speed
    tmpfs:
      - /var/lib/postgresql/data
```

**Why tmpfs?**
- Runs in memory (faster than disk)
- Automatically cleaned up
- Reduces CI pipeline time by 20-30%

### Wait Strategy: Polling Until Ready

**Bash script** (`wait-for-healthy.sh`):
```bash
#!/bin/bash
# Wait for Docker Compose services to be healthy

set -e

SERVICE_URL=${1:-http://localhost:8080/actuator/health}
MAX_WAIT=${2:-120}  # seconds

echo "Waiting for $SERVICE_URL to be healthy (max ${MAX_WAIT}s)..."

ELAPSED=0
while [ $ELAPSED -lt $MAX_WAIT ]; do
    if curl -f -s $SERVICE_URL > /dev/null 2>&1; then
        echo "✓ Service is healthy after ${ELAPSED}s"
        exit 0
    fi
    echo "Waiting... (${ELAPSED}s elapsed)"
    sleep 5
    ELAPSED=$((ELAPSED + 5))
done

echo "✗ Service did not become healthy within ${MAX_WAIT}s"
exit 1
```

**Use in CI**:
```yaml
# .github/workflows/system-test.yml (GitHub Actions example)
- name: Start services
  run: docker-compose -f docker-compose-test.yml up -d

- name: Wait for system ready
  run: ./wait-for-healthy.sh http://localhost:8080/actuator/health 120

- name: Run system tests
  run: mvn test -pl system-tests

- name: Stop services
  if: always()
  run: docker-compose -f docker-compose-test.yml down --volumes
```

### Production Anti-Patterns (Warn the Audience)

❌ **Using `sleep 60` instead of health checks**
```bash
docker-compose up -d
sleep 60  # Hope everything is ready
mvn test  # Flaky - 60s might not be enough
```

❌ **No cleanup after failures**
```bash
# If tests fail, containers keep running
# Next CI run fails because ports are in use
```

✅ **Always use `--exit-code-from` and cleanup**
```bash
docker-compose up --abort-on-container-exit --exit-code-from system-tests
docker-compose down --volumes || true  # Always cleanup
```

### Transition to Section 6

> "We now have automated tests that catch cross-service failures. But there's one more mindset shift: **expecting failure**. In distributed systems, failure is not exceptional. It's Tuesday."

---

## SECTION 6: Failure-Driven Thinking (10 minutes)

### The Monolith vs Microservices Failure Model

**Monolith**:
```
try {
    accountService.debit(accountId, amount);
    transactionService.record(txn);
    fraudService.score(txn);
} catch (Exception e) {
    // Failure = exception
    // Rollback transaction
    // Return error
}

Result: All-or-nothing (ACID transaction)
```

**Microservices**:
```
HTTP call → account-service (success)
HTTP call → fraud-service (timeout 10s)
HTTP call → transaction-service (never reached)

Result: Partial success (account debited, but no transaction record!)
```

**The problem**: **Distributed state with local transactions = eventual consistency hell**

### Diagram 10: Partial Failure Scenarios

**Description for live drawing**:

```
Scenario 1: Timeout Cascade
────────────────────────────────────────────────────────
Client → Composite (timeout: 15s)
              ↓
         Account Service (50ms) ✓
              ↓
         Fraud Service (timeout 10s) ✗
              ↓
         Transaction Service (never called) ⊘

Result: Client waits 10s, gets error
        Account debited but no transaction
        Data inconsistency!

Scenario 2: Service Down
────────────────────────────────────────────────────────
Client → Composite
              ↓
         Account Service ✓
              ↓
         Fraud Service (connection refused) ✗
              ↓
         Should we proceed without fraud check?

Decision:
- Option A: Fail entire request (strict)
- Option B: Default fraud score to 0.5, continue (resilient)
- Option C: Circuit breaker opens, skip fraud check for 30s

Scenario 3: Slow Database
────────────────────────────────────────────────────────
Client → Composite
              ↓
         Account Service
              ↓
         PostgreSQL (disk I/O bottleneck, queries taking 5s)
              ↓
         All requests slow
              ↓
         Composite thread pool exhausted

Result: Entire platform unavailable due to ONE slow database
```

### The Four Pillars of Resilience (Preview)

These will be covered in detail in future sessions, but system tests reveal **why** they're needed:

**1. Timeouts** (Prevent indefinite waiting)
```java
// Without timeout: Hangs forever if service is stuck
restTemplate.getForObject("http://fraud-service/score", FraudScore.class);

// With timeout: Fails fast after 2 seconds
RestTemplate restTemplate = new RestTemplateBuilder()
    .setConnectTimeout(Duration.ofSeconds(2))
    .setReadTimeout(Duration.ofSeconds(5))
    .build();
```

**2. Circuit Breakers** (Prevent cascade failures)
```
Normal state: All requests go through
       ↓
3 failures in 10s
       ↓
Circuit OPEN: Fast-fail for 30s (don't even try)
       ↓
After 30s: Allow 1 request (half-open)
       ↓
If success → Circuit CLOSED
If failure → Circuit OPEN again
```

**3. Bulkheads** (Isolate failures)
```
Without bulkhead:
┌────────────────────────────────────┐
│ Thread Pool: 200 threads           │
│ All shared between all operations  │
│                                    │
│ Fraud service slow → 200 threads  │
│ waiting → No threads for other    │
│ services                          │
└────────────────────────────────────┘

With bulkhead:
┌────────────────────────────────────┐
│ Fraud Service Pool: 50 threads    │
│ Account Service Pool: 50 threads  │
│ Transaction Pool: 50 threads      │
│ Other operations: 50 threads      │
│                                    │
│ Fraud slow → Only 50 threads      │
│ blocked, others unaffected        │
└────────────────────────────────────┘
```

**4. Fallbacks** (Degrade gracefully)
```java
try {
    FraudScore score = fraudService.checkFraud(txn);
} catch (Exception e) {
    // Fallback: Use cached score or default
    logger.warn("Fraud service unavailable, using default score");
    score = new FraudScore(0.5, "default");
}
// Continue with payment processing
```

### Chaos Engineering Mindset (for System Tests)

**Philosophy**: "If it can break, it will break. Test it before production."

**System test scenarios to add**:

1. **Kill a service mid-request**
```bash
# While test is running
docker-compose pause fraud-detection-service
# Test should handle gracefully (timeout + error response)
```

2. **Inject latency**
```bash
# Use Docker network emulation
docker-compose exec fraud-detection-service tc qdisc add dev eth0 root netem delay 5000ms
# Simulate slow network
```

3. **Simulate database connection loss**
```bash
docker-compose exec postgres pg_ctl stop -m fast
# Services should fail health checks, restart, reconnect
```

4. **Resource exhaustion**
```dockerfile
# Limit memory in docker-compose-test.yml
services:
  account-service:
    mem_limit: 256m
    # Service should handle OOM gracefully (JVM heap limits)
```

### Diagram 11: Resilience Patterns Hierarchy

**Description for live drawing**:

```
┌─────────────────────────────────────────────────────────────┐
│  Level 0: BASELINE (This Session)                           │
│  ────────────────────────────────────────────────────────── │
│  ✓ Health checks (liveness, readiness)                     │
│  ✓ Orchestrated startup (Docker Compose, K8s)              │
│  ✓ System tests (validate multi-service behavior)          │
│                                                              │
│  Limitation: Failures still cause user-facing errors        │
└─────────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────────┐
│  Level 1: TIMEOUTS (Session 8)                              │
│  ────────────────────────────────────────────────────────── │
│  ✓ Fail fast instead of hanging                            │
│  ✓ Predictable failure modes                               │
│                                                              │
│  Example: 5s timeout → return error instead of waiting 30s  │
└─────────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────────┐
│  Level 2: CIRCUIT BREAKERS (Session 8)                      │
│  ────────────────────────────────────────────────────────── │
│  ✓ Prevent cascade failures                                │
│  ✓ Fast-fail when downstream is broken                     │
│                                                              │
│  Example: After 3 failures, open circuit for 30s            │
└─────────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────────┐
│  Level 3: GATEWAY + SERVICE MESH (Sessions 13-14)           │
│  ────────────────────────────────────────────────────────── │
│  ✓ Centralized routing, retries, circuit breaking          │
│  ✓ Traffic shaping (canary, blue-green)                    │
│  ✓ Automatic mTLS, observability                           │
│                                                              │
│  Example: Istio retries 3x with exponential backoff         │
└─────────────────────────────────────────────────────────────┘

This session builds Level 0 - the foundation for everything else.
```

### What We've Achieved (Reflect with Audience)

**Before this session**:
- Services that start unpredictably
- No way to validate system behavior
- Failures discovered in production
- "Works on my machine" syndrome

**After this session**:
- ✅ Services start in dependency order
- ✅ Health checks prevent premature traffic
- ✅ Automated tests catch cross-service bugs
- ✅ Failure scenarios are documented and tested
- ✅ Mental model for resilience patterns

### Production Deployment Readiness Checklist

Before deploying to Kubernetes (next sessions), you need:

✅ **All services have health endpoints** (`/actuator/health`)  
✅ **Dockerfiles include HEALTHCHECK directives**  
✅ **Docker Compose orchestrates startup correctly**  
✅ **System tests pass reliably (no flaky tests)**  
✅ **Failure scenarios tested** (kill service, timeout, resource limits)  
✅ **Timeout configuration** (connect, read, write timeouts)  
✅ **Logging and correlation IDs** (for debugging distributed traces)  
✅ **Metrics exposed** (Prometheus format via `/actuator/prometheus`)  

**These are non-negotiable for production microservices.**

### The AWS/Kubernetes Connection (Forward-Looking)

**What we've built applies directly to cloud deployment**:

| Docker Compose                  | AWS EKS / Kubernetes              |
|---------------------------------|-----------------------------------|
| `depends_on: service_healthy`   | Init containers + readiness gates |
| `HEALTHCHECK` in Dockerfile     | `readinessProbe` in Deployment    |
| Docker network                  | Kubernetes Service (ClusterIP)    |
| Service name DNS                | `service.namespace.svc.cluster.local` |
| `ports: - "8080:8080"`          | LoadBalancer Service / Ingress    |
| docker-compose.yml              | Helm chart / Kustomize overlays   |
| System tests with Compose       | Smoke tests in staging cluster    |

**Same patterns, different orchestrator.** You're already thinking like a cloud engineer.

---

## SECTION 7: Closing & Forward Link (5 minutes)

### What We've Built: The Production Foundation

**Recap the journey** (show this visually on screen):

```
90 Minutes Ago:
  "I have 4 Spring Boot apps"
  
Now:
  ✓ A system with clear architectural boundaries
  ✓ Containers that honestly report their health
  ✓ Orchestration that respects dependencies
  ✓ Automated tests that catch distributed failures
  ✓ Mental models for resilience patterns
  
Most importantly:
  ✓ The ability to TRUST the system before deploying to production
```

### The Three Questions Answered

**Question 1**: "How do I know my services will start in the right order?"
- **Answer**: Health-based dependencies in Docker Compose (and K8s readiness gates)

**Question 2**: "How do I test that services work together?"
- **Answer**: System tests with Docker Compose as infrastructure

**Question 3**: "What happens when one service fails?"
- **Answer**: We've identified the failure modes; next sessions add resilience patterns

### Diagram 12: The Microservices Journey (Roadmap)

**Description for live drawing**:

```
┌─────────────────────────────────────────────────────────────┐
│                   MICROSERVICES MATURITY                     │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌──────────────────────────────────────┐                  │
│  │ TODAY: Foundation (Sessions 1-2)     │ ← WE ARE HERE    │
│  │ ✓ Bounded contexts                   │                  │
│  │ ✓ Containerization + health checks   │                  │
│  │ ✓ Orchestration (Docker Compose)     │                  │
│  │ ✓ System testing                     │                  │
│  └──────────────────────────────────────┘                  │
│           ↓                                                  │
│  ┌──────────────────────────────────────┐                  │
│  │ NEXT: API Gateway (Session 4-5)      │                  │
│  │ • Spring Cloud Gateway                │                  │
│  │ • Routing, rate limiting, auth       │                  │
│  │ • Single entry point for clients     │                  │
│  └──────────────────────────────────────┘                  │
│           ↓                                                  │
│  ┌──────────────────────────────────────┐                  │
│  │ THEN: Resilience (Session 8)         │                  │
│  │ • Resilience4j (circuit breaker)     │                  │
│  │ • Timeout, retry, bulkhead           │                  │
│  │ • Graceful degradation               │                  │
│  └──────────────────────────────────────┘                  │
│           ↓                                                  │
│  ┌──────────────────────────────────────┐                  │
│  │ THEN: Kubernetes Deployment (S5-7)   │                  │
│  │ • EKS cluster provisioning           │                  │
│  │ • Helm charts, ConfigMaps            │                  │
│  │ • Production-grade orchestration     │                  │
│  └──────────────────────────────────────┘                  │
│           ↓                                                  │
│  ┌──────────────────────────────────────┐                  │
│  │ FINALLY: Observability (S9-10)       │                  │
│  │ • Distributed tracing (Zipkin)       │                  │
│  │ • Centralized logging (EFK)          │                  │
│  │ • Metrics & alerting (Prometheus)    │                  │
│  └──────────────────────────────────────┘                  │
│           ↓                                                  │
│  ┌──────────────────────────────────────┐                  │
│  │ ADVANCED: Service Mesh (S13)         │                  │
│  │ • Istio for traffic management       │                  │
│  │ • mTLS, canary deployments           │                  │
│  │ • Zero-code observability            │                  │
│  └──────────────────────────────────────┘                  │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### Why This Foundation Matters

**Without today's foundation**:
- Gateway won't know if downstream services are ready → sends traffic to dead services
- Circuit breakers won't help → you won't know WHEN they should open
- Kubernetes deployments flap → pods restart forever due to missing health checks
- Observability drowns you in data → no context for what "normal" looks like
- Service mesh becomes magic you don't understand → you can't debug when it fails

**With today's foundation**:
- Gateway respects health status → traffic only to ready services
- Circuit breakers open when system tests show latency patterns
- Kubernetes uses the SAME health endpoints → seamless migration
- Observability shows deviations from baseline → meaningful alerts
- Service mesh augments your patterns → you understand what it's doing

### The Mental Shift

**Old mindset** (single-service developer):
```
"My service works in isolation"
"I wrote tests for my code"
"Production issues are ops problems"
```

**New mindset** (microservices engineer):
```
"My service is part of a system"
"I test interactions, not just logic"
"I design for failure, not just success"
```

### Homework/Practice Challenges

**Challenge 1: Add a new service**
- Create `notification-service` that sends payment confirmations
- Add to docker-compose.yml with proper dependencies
- Write system test: payment → notification sent
- Goal: Practice dependency management

**Challenge 2: Implement graceful degradation**
- Modify composite service: if fraud-service times out, use default score (0.5)
- Add system test: kill fraud-service mid-test → payment still succeeds with warning
- Goal: Practice fallback patterns (preview for circuit breakers)

**Challenge 3: Chaos engineering**
- Create `docker-compose-chaos.yml` with resource limits (memory, CPU)
- Run tests while randomly killing services every 30s
- Goal: Build confidence in system resilience

**Challenge 4: Measure startup time**
- Instrument docker-compose startup with timestamps
- Goal: < 60 seconds from `docker-compose up` to "all healthy"
- Optimize: parallel health checks, smaller base images
- Goal: Understand performance characteristics

### Recommended Reading (Before Next Session)

📚 **Microservices Patterns** by Chris Richardson (Chapter 3: Inter-process communication)  
📚 **Release It!** by Michael Nygard (Chapter 5: Stability patterns)  
📚 **Building Microservices** by Sam Newman (Chapter 11: Monitoring and observability)  
📚 **Kubernetes Patterns** by Bilgin Ibryam (Chapter 4: Health probes)

### Final Thought: Production is Not a Place, It's a Mindset

> "In microservices, you don't deploy code. You deploy a **system**. And systems fail in ways individual services never do. Today, we learned to think in systems."

**Thank you. See you in the next session where we tackle API Gateways and centralized routing.**

---

## Appendix: Quick Reference Commands

### Docker Compose Operations

```bash
# Start all services (detached mode)
docker-compose up -d

# View logs (follow mode)
docker-compose logs -f

# Check health status
docker-compose ps

# View logs for specific service
docker-compose logs -f composite-service

# Restart a single service
docker-compose restart account-service

# Rebuild and restart
docker-compose up -d --build

# Stop all services
docker-compose down

# Stop and remove volumes (clean slate)
docker-compose down --volumes

# Scale a service (multiple instances)
docker-compose up -d --scale transaction-service=3

# Execute command in running container
docker-compose exec account-service sh
```

### System Test Operations

```bash
# Run system tests
mvn test -pl system-tests

# Run specific test class
mvn test -pl system-tests -Dtest=PaymentSystemTest

# Run tests with verbose output
mvn test -pl system-tests -X

# Run tests and generate report
mvn verify -pl system-tests
# Report: system-tests/target/surefire-reports/
```

### Debugging Operations

```bash
# Check service health directly
curl http://localhost:8080/actuator/health | jq

# Check readiness
curl http://localhost:8080/actuator/health/readiness | jq

# View metrics
curl http://localhost:8080/actuator/prometheus

# Check Docker network
docker network inspect fintech-platform_fintech-network

# View container resource usage
docker stats

# View container logs with timestamps
docker-compose logs -f --timestamps

# Inspect container health check
docker inspect composite-service | jq '.[0].State.Health'
```

### Troubleshooting Common Issues

**Issue**: Service shows "unhealthy" status
```bash
# Check health check definition
docker inspect account-service | jq '.[0].Config.Healthcheck'

# View health check logs
docker inspect account-service | jq '.[0].State.Health.Log'

# Check if service is actually responding
docker-compose exec account-service wget -O- http://localhost:8080/actuator/health
```

**Issue**: Service can't connect to database
```bash
# Check if postgres is healthy
docker-compose ps postgres

# Check network connectivity
docker-compose exec account-service ping postgres

# View postgres logs
docker-compose logs postgres

# Check environment variables
docker-compose exec account-service env | grep SPRING_DATASOURCE
```

**Issue**: Tests fail intermittently
```bash
# Increase wait time in tests
export MAX_WAIT=180

# Check if services are actually healthy before tests run
./wait-for-healthy.sh http://localhost:8080/actuator/health 120

# Run tests with retries (Maven Surefire)
mvn test -pl system-tests -Dsurefire.rerunFailingTestsCount=2
```

---

## Appendix: Complete Code Repository Structure

For reference, here's the complete project structure built during this session:

```
fintech-platform/
├── README.md
├── docker-compose/
│   ├── docker-compose.yml              # Production-like orchestration
│   ├── docker-compose-test.yml         # CI/CD optimized (tmpfs, no volumes)
│   └── wait-for-healthy.sh             # Health check wait script
│
├── account-service/
│   ├── src/
│   │   └── main/
│   │       ├── java/com/fintech/account/
│   │       │   ├── AccountServiceApplication.java
│   │       │   ├── controller/AccountController.java
│   │       │   ├── service/AccountService.java
│   │       │   ├── repository/AccountRepository.java
│   │       │   └── model/Account.java
│   │       └── resources/
│   │           ├── application.yml
│   │           └── db/migration/V1__create_accounts.sql
│   ├── Dockerfile
│   └── pom.xml
│
├── transaction-service/
│   ├── src/
│   │   └── main/
│   │       ├── java/com/fintech/transaction/
│   │       │   ├── TransactionServiceApplication.java
│   │       │   ├── controller/TransactionController.java
│   │       │   ├── service/TransactionService.java
│   │       │   ├── repository/TransactionRepository.java
│   │       │   └── model/Transaction.java
│   │       └── resources/
│   │           ├── application.yml
│   │           └── db/migration/V1__create_transactions.sql
│   ├── Dockerfile
│   └── pom.xml
│
├── fraud-detection-service/
│   ├── src/
│   │   └── main/
│   │       ├── java/com/fintech/fraud/
│   │       │   ├── FraudDetectionApplication.java
│   │       │   ├── controller/FraudController.java
│   │       │   ├── service/FraudScoringService.java
│   │       │   └── model/FraudScore.java
│   │       └── resources/
│   │           └── application.yml
│   ├── Dockerfile
│   └── pom.xml
│
├── composite-service/
│   ├── src/
│   │   └── main/
│   │       ├── java/com/fintech/composite/
│   │       │   ├── CompositeServiceApplication.java
│   │       │   ├── controller/PaymentController.java
│   │       │   ├── service/PaymentOrchestrator.java
│   │       │   ├── client/
│   │       │   │   ├── AccountClient.java
│   │       │   │   ├── TransactionClient.java
│   │       │   │   └── FraudClient.java
│   │       │   └── model/
│   │       │       ├── PaymentRequest.java
│   │       │       └── PaymentResponse.java
│   │       └── resources/
│   │           └── application.yml
│   ├── Dockerfile
│   └── pom.xml
│
├── system-tests/
│   ├── src/test/java/com/fintech/systemtest/
│   │   ├── HealthCheckSystemTest.java
│   │   ├── PaymentSystemTest.java
│   │   └── FailureScenarioTest.java
│   └── pom.xml
│
├── .github/
│   └── workflows/
│       └── system-test.yml            # CI/CD pipeline
│
└── pom.xml                             # Parent POM
```

### Key Configuration Files

**Parent pom.xml** dependencies:
```xml
<properties>
    <spring-boot.version>3.2.1</spring-boot.version>
    <java.version>21</java.version>
</properties>

<dependencies>
    <!-- Spring Boot -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-web</artifactId>
    </dependency>
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-actuator</artifactId>
    </dependency>
    
    <!-- Observability -->
    <dependency>
        <groupId>io.micrometer</groupId>
        <artifactId>micrometer-registry-prometheus</artifactId>
    </dependency>
    
    <!-- Database -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-data-jpa</artifactId>
    </dependency>
    <dependency>
        <groupId>org.postgresql</groupId>
        <artifactId>postgresql</artifactId>
    </dependency>
    <dependency>
        <groupId>org.flywaydb</groupId>
        <artifactId>flyway-core</artifactId>
    </dependency>
</dependencies>
```

**application.yml** (common configuration):
```yaml
spring:
  application:
    name: ${SERVICE_NAME:account-service}
  
  datasource:
    url: ${SPRING_DATASOURCE_URL:jdbc:postgresql://localhost:5432/fintech}
    username: ${SPRING_DATASOURCE_USERNAME:fintech}
    password: ${SPRING_DATASOURCE_PASSWORD:secret}
    hikari:
      maximum-pool-size: 10
      minimum-idle: 2
      connection-timeout: 30000

  jpa:
    hibernate:
      ddl-auto: validate
    show-sql: false

management:
  endpoints:
    web:
      exposure:
        include: health,info,prometheus,metrics
      base-path: /actuator
  
  endpoint:
    health:
      show-details: when-authorized
      probes:
        enabled: true
  
  health:
    livenessState:
      enabled: true
    readinessState:
      enabled: true
    db:
      enabled: true

  metrics:
    export:
      prometheus:
        enabled: true

logging:
  level:
    root: INFO
    com.fintech: DEBUG
  pattern:
    console: "%d{yyyy-MM-dd HH:mm:ss} - %msg%n"
```

---

## Session Complete! 🎉

**What you've mastered**:
1. ✅ Microservices architectural thinking (bounded contexts, aggregation)
2. ✅ Production-grade containerization (health checks, multi-stage builds)
3. ✅ Orchestration patterns (dependency management, startup order)
4. ✅ System testing strategy (cross-service validation)
5. ✅ Failure-driven design (partial failures, resilience preview)

**Time investment**: 90 minutes  
**Production readiness**: Foundation complete ✓  
**Next step**: API Gateway & centralized configuration

---

**Repository**: All code samples available at [github.com/fintech-platform/microservices-foundation](https://github.com/fintech-platform/microservices-foundation) *(example link)*

**Questions?** Drop comments below or join our Discord: [discord.gg/microservices](https://discord.gg/microservices) *(example link)*

**Like & Subscribe** for the upcoming sessions! 🚀

---

## END OF STEP 5 - SESSION COMPLETE

**Final deliverable includes**:
✅ Section 7: Closing & Forward Link with roadmap  
✅ Diagram 12: Microservices maturity journey  
✅ Homework challenges for practice  
✅ Recommended reading list  
✅ Complete appendices:
  - Quick reference commands
  - Troubleshooting guide
  - Full repository structure  
  - Key configuration files

**Total content**: ~90 minutes of presentation-ready material  
**Total diagrams**: 12 diagrams (all described for live drawing)  
**Total code snippets**: Minimal, focused, production-quality  
**Narrative arc**: Complete journey from "single app" to "trusted system"

**The session is now ready for recording! 🎬**
