# 90-Minute YouTube Session: API Contracts & Cloud-Native Kubernetes Deployment

**Domain**: FinTech Transaction Platform  
**Audience**: 8+ years backend/platform engineers  
**Pre-requisites**: Session 1+2 (Containerization, Docker Compose, System Tests)  
**Focus**: Production API documentation, isolated testing, AWS EKS deployment

---

## Reference System: FinTech Transaction Platform (Evolution)

Building on Session 1+2, we now have:

**Existing Services** (Containerized + Orchestrated):
1. **account-service** - Account management and balance tracking (PostgreSQL)
2. **transaction-service** - Transaction processing and history (PostgreSQL)
3. **fraud-detection-service** - Real-time fraud scoring (Redis cache + PostgreSQL)
4. **transaction-composite-service** - Orchestration layer (aggregates account + transaction + fraud score)

**Infrastructure So Far**:
- ✅ Production Dockerfiles with health checks
- ✅ Docker Compose orchestration with health-based dependencies
- ✅ Automated system tests running in CI/CD

**What We're Adding This Session**:
- 🎯 **Machine-readable API contracts** (OpenAPI 3.1) for cross-service communication
- 🎯 **Isolated integration tests** with Testcontainers (faster, parallel-safe)
- 🎯 **AWS EKS Kubernetes cluster** provisioned with Terraform
- 🎯 **Kubernetes deployments** for all 4 services with health probes
- 🎯 **Service discovery** via Kubernetes DNS (no Eureka/Consul needed)

**Why This Progression?**
- **Local → Cloud**: Docker Compose taught orchestration concepts, now we apply them to Kubernetes
- **System tests → Integration tests**: Testcontainers enables faster, isolated tests for CI/CD
- **Implicit contracts → Explicit contracts**: OpenAPI documents expectations between services
- **Manual infra → IaC**: Terraform enables reproducible, version-controlled AWS infrastructure

---

## Session Timing Breakdown

| Section | Topic | Duration | Key Takeaways |
|---------|-------|----------|---------------|
| 1 | **Opening Context** | 5-7 min | Why API contracts matter (breaking changes in prod); why Testcontainers > H2; why K8s is inevitable |
| 2 | **OpenAPI: Machine-Readable Contracts** | 18-20 min | Generating OpenAPI specs with springdoc-openapi; client code generation; contract-first development |
| 3 | **Testcontainers: Real Database Testing** | 18-20 min | Integration tests with PostgreSQL/Redis containers; test isolation; parallel execution strategies |
| 4 | **AWS EKS Provisioning with Terraform** | 15-18 min | Infrastructure as Code; EKS cluster setup; IAM roles for service accounts (IRSA) |
| 5 | **Deploying to Kubernetes** | 20-22 min | K8s Deployments/Services/ConfigMaps; health probes; DNS-based service discovery |
| 6 | **Production Validation & Debugging** | 8-10 min | Smoke testing on EKS; debugging pod failures; cost optimization tips |
| 7 | **Closing & Forward Link** | 5 min | What we built; the gap (no ingress, no resilience); next session preview |

**Total**: ~90 minutes

---

## The Continuity Story: From Local to Cloud

```
Session 1+2: "I can orchestrate a system locally"
              ↓
              Docker Compose works great on my laptop
              But: No API contracts, H2 vs real DB in tests, no cloud deployment
              ↓
Session 3+4: "I can document APIs, test realistically, and deploy to Kubernetes"
              ↓
              OpenAPI contracts prevent breaking changes
              Testcontainers tests match production environments
              Kubernetes provides production-grade orchestration
              ↓
              But: No ingress routing, no circuit breakers, no tracing
              ↓
Session 5+6: "I can add edge routing and resilience patterns" (Coming Next)
```

---

## Learning Objectives (Senior Engineer Level)

By the end of this session, you will be able to:

### 🎯 **API Contract Management**
- Decide when to use code-first (springdoc) vs contract-first (spec-then-generate) OpenAPI
- Implement API versioning strategies (/v1, /v2) without breaking existing consumers
- Generate strongly-typed clients from OpenAPI specs to prevent incompatibilities
- Design backward-compatible schema evolution (additive changes only)

### 🎯 **Testing Strategy Trade-offs**
- Choose between H2, Testcontainers, and Docker Compose for different test scenarios
- Configure Testcontainers for parallel test execution without port conflicts
- Design integration tests that validate database-specific behavior (PostgreSQL JSON types, Redis TTL)
- Balance test speed vs production parity (when to use real databases)

### 🎯 **Infrastructure as Code**
- Provision AWS EKS clusters with Terraform (VPC, subnets, node groups)
- Configure IAM Roles for Service Accounts (IRSA) for pod-level AWS permissions
- Understand cost implications: EKS control plane ($72/month), worker nodes, data transfer
- Debug Terraform state conflicts and use S3 backend with state locking

### 🎯 **Kubernetes Deployment**
- Design Kubernetes Deployments with resource limits, replica counts, rolling update strategy
- Configure liveness/readiness probes based on Spring Boot Actuator endpoints
- Use ConfigMaps for environment-specific configuration (no hardcoded values)
- Leverage Kubernetes DNS for service discovery (no Eureka registration needed)

### 🎯 **Operational Troubleshooting**
- Debug pod CrashLoopBackOff: logs, describe, events
- Identify why pods can't pull images from ECR (IAM permissions, IRSA misconfiguration)
- Validate health probes are correctly configured (probe failures vs app failures)
- Estimate and optimize AWS costs (right-sizing nodes, spot instances)

---

## Key Architectural Decisions (What We're Choosing & Why)

### **1. OpenAPI: Code-First vs Contract-First**

We're using **code-first** (springdoc-openapi annotations):

**Pros**:
- OpenAPI spec always in sync with code (single source of truth)
- Faster iteration for internal services (no separate spec maintenance)
- Good for microservices where teams own both producer and consumer

**Cons**:
- Temptation to expose internal models directly (leaky abstractions)
- Harder to enforce contract stability (requires discipline)

**Alternative (Contract-First)**:
- Write OpenAPI spec first, generate server stubs
- Better for: public APIs, third-party consumers, strict governance
- Trade-off: More ceremony, risk of spec-code drift if not automated

🎯 **Decision Framework**: Use code-first for internal microservices in early stages; shift to contract-first for public APIs or when multiple teams consume your services.

---

### **2. Testcontainers vs Docker Compose for Integration Tests**

We're using **Testcontainers** for integration tests:

**Pros**:
- Isolated per test class (no shared state between tests)
- Parallel execution safe (dynamic port allocation)
- Better for CI/CD (no need to manage global docker-compose lifecycle)
- Works with existing JUnit/TestNG test runners

**Cons**:
- Slower than H2 in-memory (container startup overhead ~2-5s)
- Requires Docker installed on CI runners
- Higher memory usage (each test class spawns containers)

**When to still use Docker Compose**:
- System/E2E tests (full multi-service orchestration)
- Local development environments
- Smoke tests before production deployment

🎯 **Test Pyramid Strategy**:
- 70%: Unit tests (fast, H2 acceptable)
- 20%: Integration tests (Testcontainers, real DB)
- 10%: System tests (Docker Compose, full stack)

---

### **3. AWS EKS vs Self-Managed Kubernetes**

We're using **AWS EKS** (managed control plane):

**Pros**:
- AWS manages K8s version upgrades, etcd backups, control plane HA
- Integrates with AWS services (ALB, IAM, CloudWatch, X-Ray)
- IRSA (IAM roles for service accounts) provides pod-level AWS permissions
- Eliminates toil: no master node patching, no etcd maintenance

**Cons**:
- Cost: $0.10/hour ($72/month) per cluster control plane
- AWS-specific patterns (not portable to GCP/Azure without changes)
- Less control over control plane configuration

**Alternative (Self-Managed on EC2)**:
- Full control, potentially lower cost for large fleets
- Trade-off: Operational burden (upgrades, security patching, HA setup)

🎯 **Decision Framework**: Use EKS unless you have >100 nodes and a dedicated platform team. Managed services reduce operational overhead.

---

### **4. Kubernetes Service Discovery vs Eureka/Consul**

We're using **Kubernetes DNS** (built-in service discovery):

**How it works**:
- Each Kubernetes Service gets a DNS entry: `<service-name>.<namespace>.svc.cluster.local`
- Pods resolve service names via CoreDNS (cluster DNS)
- Example: `http://account-service:8080` (within same namespace)

**Why not Eureka/Consul?**:
- Kubernetes already provides service registry (no additional infrastructure)
- Healthier pods automatically added/removed from Service endpoints
- Simpler: no client libraries, no registration logic

**Trade-off**:
- Less flexible than Consul (no cross-cluster/cross-cloud discovery)
- K8s DNS only resolves to cluster IP (not individual pod IPs unless using headless service)

🎯 **When you'd still use Consul**: Multi-cloud deployments, hybrid cloud-on-prem, non-Kubernetes services need to discover K8s services.

---

## Production Mindset: What Still Won't Work (But We'll Fix Later)

Even after this session, the system is NOT production-ready. Here's what's missing:

❌ **No API Gateway/Ingress**: External clients can't reach services yet  
❌ **No Circuit Breakers**: Cascade failures still happen  
❌ **No Distributed Tracing**: Can't diagnose latency across services  
❌ **No Centralized Logging**: Logs scattered across pods  
❌ **No Persistent Volumes**: Database data lost on pod restart  
❌ **No TLS/mTLS**: Unencrypted inter-service communication  
❌ **No Autoscaling**: Fixed replica counts, no HPA  
❌ **No CI/CD Pipeline**: Manual image builds and deployments  

**This is intentional**. Each session layers one production capability. Trying to do everything at once leads to cognitive overload.

**Next sessions will address**:
- Session 5+6: Kubernetes Ingress (ALB), ConfigMaps, AWS Secrets Manager
- Session 7+8: Resilience4j circuit breakers, retries, timeouts
- Session 9: Distributed tracing (Micrometer Tracing + Zipkin)

---

## What Success Looks Like (End-of-Session Checkpoints)

✅ **API Contract Verification**
```bash
# OpenAPI spec accessible for each service
curl http://localhost:8080/v3/api-docs | jq

# Swagger UI available (local dev only, disabled in prod)
http://localhost:8080/swagger-ui.html

# Generated client compiles and makes successful requests
mvn clean verify -Pclient-integration-tests
```

✅ **Integration Tests with Real Databases**
```bash
# Run integration tests with Testcontainers
mvn test -Dtest=AccountServiceIntegrationTest

# Verify PostgreSQL container started, tests executed, container cleaned up
# Check logs for: "Creating container for image: postgres:15"
```

✅ **EKS Cluster Provisioned**
```bash
# Verify cluster accessible
kubectl get nodes

# Should see 2-3 worker nodes in Ready state
NAME                             STATUS   ROLES    AGE   VERSION
ip-10-0-1-123.ec2.internal       Ready    <none>   5m    v1.28.5-eks-xxx
ip-10-0-2-234.ec2.internal       Ready    <none>   5m    v1.28.5-eks-xxx
```

✅ **Services Deployed to Kubernetes**
```bash
# All pods running
kubectl get pods -n fintech

# Should see 4 services, each with 2 replicas (8 pods total)
NAME                                READY   STATUS    RESTARTS   AGE
account-service-7b8c4d9f-abc12      1/1     Running   0          2m
account-service-7b8c4d9f-def34      1/1     Running   0          2m
transaction-service-...             1/1     Running   0          2m
...
```

✅ **Service Discovery Working**
```bash
# Exec into one pod, test DNS resolution
kubectl exec -it account-service-7b8c4d9f-abc12 -n fintech -- sh
$ nslookup transaction-service
# Should resolve to cluster IP (e.g., 10.100.123.45)

# Test HTTP call to another service
$ curl http://transaction-service:8080/actuator/health
{"status":"UP"}
```

✅ **Health Probes Functional**
```bash
# Check probe configuration
kubectl describe pod account-service-7b8c4d9f-abc12 -n fintech | grep -A 5 "Liveness\|Readiness"

# Verify probes are passing
kubectl get pods -n fintech
# STATUS should be "Running", not "CrashLoopBackOff"
```

---

## SECTION 1: Opening Context (5-7 minutes)

### Narrative Hook

> "Your microservices are running in Docker Compose. Health checks are green. System tests are passing. You deploy to production. And then... **your mobile app breaks silently**."

### The Production Incident

**Timeline of a Real Failure**:

```
Monday 10:00 AM: Backend team deploys transaction-service v2.3
                 - Changed field: "amount" (string) → "amountCents" (integer)
                 - Reason: Better precision, avoid floating-point errors
                 - All backend tests passing ✅

Monday 10:15 AM: Mobile app v3.1 (still in production) makes API call
                 - Expects field: "amount" (string)
                 - Receives: "amountCents" (integer)
                 - JSON deserialization fails
                 - App shows: "Unable to load transaction history"

Monday 10:20 AM: Customer support flooded with complaints
                 - 5,000 users affected in 5 minutes
                 - No backend errors (service works fine)
                 - No alerts triggered (all health checks green)

Monday 10:35 AM: Incident declared, rollback initiated
                 - Root cause: Undocumented breaking change
                 - Cost: 35 minutes downtime, lost revenue, brand damage
```

**The Problem**: **API contracts lived in Slack messages, not in code.**

### The Gap Most Tutorials Miss

**What tutorials teach**:
- "Create a REST controller with `@GetMapping`"
- "Return a POJO, Jackson will serialize it to JSON"
- "Test with Postman or curl"

**What production demands**:
- **Machine-readable contracts**: Clients auto-generate code from specs
- **Backward compatibility validation**: CI fails on breaking changes
- **Schema evolution strategy**: Add optional fields, never remove/rename
- **Integration tests with real databases**: H2 hides PostgreSQL-specific bugs

### The Three Problems We're Solving Today

```
Problem 1: API Contract Drift
┌─────────────────────────────────────────────┐
│ Backend Code      Mobile App Expectation    │
│ ─────────────     ─────────────────────     │
│ "amountCents"  ≠  "amount"                  │
│ (integer)         (string)                  │
│                                             │
│ Result: Runtime deserialization failure    │
└─────────────────────────────────────────────┘

Solution: OpenAPI 3.1 spec as single source of truth
          Generated clients fail at compile-time, not runtime


Problem 2: Test Database Mismatch
┌─────────────────────────────────────────────┐
│ Integration Test  Production Database       │
│ ────────────────  ──────────────────────    │
│ H2 in-memory      PostgreSQL 15             │
│ - No JSONB type   - JSONB validation rules  │
│ - No constraints  - Foreign key enforcement │
│                                             │
│ Result: Tests pass, prod fails on deploy   │
└─────────────────────────────────────────────┘

Solution: Testcontainers with real PostgreSQL
          Tests use same DB engine as production


Problem 3: Manual Infrastructure Setup
┌─────────────────────────────────────────────┐
│ Developer Laptop  Production AWS            │
│ ────────────────  ───────────────────       │
│ Docker Compose    EKS cluster (manual AWS   │
│ (works great)     console clickops)         │
│                   - Configuration drift     │
│                   - Can't reproduce envs    │
│                                             │
│ Result: "Works on my machine" syndrome     │
└─────────────────────────────────────────────┘

Solution: Terraform IaC for AWS EKS
          Version-controlled, reproducible infra
```

### What This Session Will Build

By the end of 90 minutes, you will have:

✅ **OpenAPI 3.1 specs** auto-generated from Spring Boot controllers (`springdoc-openapi`)  
✅ **Generated Java clients** that catch incompatibilities at compile-time  
✅ **Integration tests** with Testcontainers PostgreSQL + Redis (no H2 mismatch)  
✅ **AWS EKS cluster** provisioned with Terraform (VPC, subnets, node groups, IRSA)  
✅ **4 microservices deployed** to Kubernetes with health probes and DNS-based discovery  

### Continuity from Session 1+2

**What we built**:
- 4 containerized services with health checks
- Docker Compose orchestration with health-based dependencies
- Automated system tests in Maven lifecycle

**What's still broken**:
- No API documentation (contracts are implicit)
- Integration tests use H2 (different from production PostgreSQL)
- Everything runs locally (no cloud deployment)

**Today's progression**:
```
Local orchestration → Cloud orchestration
Implicit contracts  → Explicit contracts
Fake databases      → Real databases (in tests)
```

### Transition to Section 2

> "Let's start where production failures start: with the contract between services. Not just documentation. A **machine-readable contract that prevents incompatible deployments**."

---

## SECTION 2: OpenAPI – Machine-Readable Contracts (18-20 minutes)

### Why This Matters in Production

**Real-World Failure Scenario**:

```
Production Environment (3 microservices):
┌─────────────────┐       ┌─────────────────┐       ┌─────────────────┐
│   Composite     │───────│   Account       │───────│   Transaction   │
│   Service       │       │   Service       │       │   Service       │
│   (v1.5)        │       │   (v2.0)        │       │   (v1.8)        │
└─────────────────┘       └─────────────────┘       └─────────────────┘

Deployment Event:
1. Account service v2.0 deployed (Friday 5 PM)
   - Changed: GET /accounts/{id} response
   - Before: {"accountId": "ACC123", "balance": "1500.50"}
   - After:  {"id": "ACC123", "balanceInCents": 150050}
   
2. Composite service v1.5 calls account service
   - Expects: "accountId" field
   - Receives: "id" field
   - NullPointerException → composite returns 500 error
   
3. All health checks still green (services are "healthy")
   - Health check only validates DB connectivity, not API compatibility
   
4. Result: 100% transaction failures for 2 hours (weekend on-call nightmare)
```

**Cost of NOT Having API Contracts**:
- 💸 **Revenue loss**: Transactions blocked during outage
- 🚨 **Incident response**: Weekend on-call, emergency rollback
- 👥 **Customer trust**: Support tickets, social media complaints
- 🕒 **Developer time**: Post-mortem, bug fixes, manual testing

**What OpenAPI Prevents**:
- Breaking changes caught in CI (before deployment)
- Generated clients fail at compile-time (not runtime)
- Schema validation at API gateway (reject invalid requests early)
- Living documentation auto-updates with code

---

### The Concept Explained: OpenAPI as Contract-First Development

**Mental Model**: Think of OpenAPI like a **legal contract between services**.

```
Traditional API Development (Implicit Contract):
Backend Dev: "I changed the field name, it's in the PR description"
Mobile Dev:  "I didn't see that, my app just broke in production"
Result:      Runtime failures, finger-pointing

OpenAPI Contract-First (Explicit Contract):
1. OpenAPI spec = legal contract (machine-readable)
2. Backend: Implements server from spec (or generates spec from code)
3. Mobile: Generates client from spec (compile-time type safety)
4. CI: Validates spec compatibility before deploy
Result: Breaking changes caught before production
```

**Two Approaches** (We'll use Code-First for this tutorial):

#### **Approach 1: Code-First** (springdoc-openapi)
```
Write Java code → Annotations → Runtime spec generation → Swagger UI
                                                        ↓
                                              Client code generation
```

**Pros**:
- Fast iteration, single source of truth (code)
- Good for internal microservices (same team owns producer + consumer)
- Auto-updates on every deployment

**Cons**:
- Temptation to expose internal models directly
- Requires discipline to maintain stability

#### **Approach 2: Contract-First** (OpenAPI spec → code generation)
```
Write OpenAPI YAML → Generate server stubs → Implement business logic
                   ↓
                   Generate client code
```

**Pros**:
- Forces API design discussion before coding
- Better for public APIs, third-party consumers
- Spec can be validated by non-developers (product managers, QA)

**Cons**:
- More ceremony, risk of spec-code drift
- Slower iteration (change spec, regenerate, implement)

🎯 **Decision Framework**:
- Use **code-first** for: Internal microservices, rapid prototyping, same team owns services
- Use **contract-first** for: Public APIs, third-party integrations, strict governance

---

### Diagram 1: OpenAPI Documentation Flow (Excalidraw-Friendly)

```
┌─────────────────────────────────────────────────────────────────┐
│  OpenAPI Code-First Flow (springdoc-openapi)                    │
│                                                                  │
│  Step 1: Annotate Controllers                                   │
│  ┌──────────────────────────────────────────┐                  │
│  │ @RestController                           │                  │
│  │ @Tag(name = "Accounts")                   │                  │
│  │ public class AccountController {          │                  │
│  │   @Operation(summary = "Get account")     │                  │
│  │   @GetMapping("/accounts/{id}")           │                  │
│  │   public AccountResponse getAccount(...)  │                  │
│  │ }                                          │                  │
│  └──────────────────────────────────────────┘                  │
│                       ↓                                          │
│  Step 2: Runtime Spec Generation                                │
│  ┌──────────────────────────────────────────┐                  │
│  │ springdoc-openapi inspects controllers    │                  │
│  │ at startup → generates OpenAPI 3.1 JSON   │                  │
│  │                                            │                  │
│  │ Available at: /v3/api-docs                │                  │
│  └──────────────────────────────────────────┘                  │
│                       ↓                                          │
│  Step 3: Human-Readable UI                                      │
│  ┌──────────────────────────────────────────┐                  │
│  │ Swagger UI: /swagger-ui.html              │                  │
│  │ [Try it out] buttons for testing          │                  │
│  │ (Disable in production!)                  │                  │
│  └──────────────────────────────────────────┘                  │
│                       ↓                                          │
│  Step 4: Client Code Generation                                 │
│  ┌──────────────────────────────────────────┐                  │
│  │ openapi-generator-maven-plugin            │                  │
│  │ Input:  /v3/api-docs JSON                 │                  │
│  │ Output: AccountServiceClient.java         │                  │
│  │                                            │                  │
│  │ Composite service uses generated client   │                  │
│  │ (compile-time type safety)                │                  │
│  └──────────────────────────────────────────┘                  │
└─────────────────────────────────────────────────────────────────┘

Failure Prevention:
┌────────────────────────────────────────────────────────────┐
│ Without OpenAPI:                                            │
│ Backend changes field → Mobile app breaks at runtime       │
│ Error: NullPointerException (field not found)              │
│ Detection time: After deploy (customer reports)            │
│                                                             │
│ With OpenAPI + Generated Clients:                          │
│ Backend changes field → CI regenerates client              │
│ Composite service: Compile error (method not found)        │
│ Detection time: During build (before deploy)               │
└────────────────────────────────────────────────────────────┘
```

---

### Code Example 1: BAD – Undocumented API (Naive Implementation)

**File**: `account-service/src/main/java/com/fintech/account/controller/AccountController.java`

```java
// BAD: No API documentation, implicit contract
@RestController
@RequestMapping("/api/accounts")
public class AccountController {
    
    @Autowired
    private AccountService accountService;
    
    // Problem 1: No operation description
    // Problem 2: No response schema documentation
    // Problem 3: No error response documentation
    @GetMapping("/{id}")
    public AccountResponse getAccount(@PathVariable String id) {
        return accountService.findById(id);
    }
    
    // Problem 4: What happens if account not found?
    // Problem 5: What validations are applied to 'id'?
    // Problem 6: Is this endpoint idempotent? Rate limited?
    
    // Consumers (mobile app, composite service) have to guess:
    // - What fields are in AccountResponse?
    // - Can fields be null?
    // - What HTTP status codes are returned?
    // - What does the error response look like?
}

// Internal model leaked as API response (anti-pattern)
public record AccountResponse(
    String accountId,
    String customerId,
    BigDecimal balance,
    String status,
    LocalDateTime createdAt
) {}

// What happens when we need to add a field?
// - Add "currency" field → breaking change? Optional?
// - Rename "accountId" to "id" → mobile app breaks
// - Change "balance" from BigDecimal to "balanceInCents" (long) → runtime error
```

**Why This Fails in Production**:
1. **No contract**: Consumers don't know what to expect
2. **Breaking changes undetected**: Field renames deploy silently
3. **No versioning strategy**: Can't evolve API without breaking clients
4. **No validation documentation**: Consumers send invalid data

---

### Code Example 2: GOOD – OpenAPI-Documented API (Production-Ready)

**File**: `account-service/src/main/java/com/fintech/account/controller/AccountController.java`

```java
// GOOD: Fully documented with OpenAPI annotations
@RestController
@RequestMapping("/api/v1/accounts") // Versioned path
@Tag(name = "Account Management", description = "Operations for managing customer accounts")
@Validated
public class AccountController {
    
    private final AccountService accountService;
    
    // Constructor injection (better for testing)
    public AccountController(AccountService accountService) {
        this.accountService = accountService;
    }
    
    @Operation(
        summary = "Retrieve account by ID",
        description = "Returns account details including balance and status. " +
                      "Requires valid account ID (format: ACC followed by 10 digits).",
        responses = {
            @ApiResponse(
                responseCode = "200",
                description = "Account found",
                content = @Content(
                    mediaType = "application/json",
                    schema = @Schema(implementation = AccountResponse.class),
                    examples = @ExampleObject(
                        name = "Active Account",
                        value = """
                            {
                              "accountId": "ACC1234567890",
                              "customerId": "CUST9876543210",
                              "balance": "1500.50",
                              "balanceInCents": 150050,
                              "currency": "USD",
                              "status": "ACTIVE",
                              "createdAt": "2026-01-15T10:30:00Z"
                            }
                            """
                    )
                )
            ),
            @ApiResponse(
                responseCode = "404",
                description = "Account not found",
                content = @Content(
                    mediaType = "application/json",
                    schema = @Schema(implementation = ErrorResponse.class),
                    examples = @ExampleObject(
                        value = """
                            {
                              "timestamp": "2026-02-18T14:23:45Z",
                              "status": 404,
                              "error": "Not Found",
                              "message": "Account ACC1234567890 not found",
                              "path": "/api/v1/accounts/ACC1234567890"
                            }
                            """
                    )
                )
            ),
            @ApiResponse(
                responseCode = "400",
                description = "Invalid account ID format",
                content = @Content(schema = @Schema(implementation = ErrorResponse.class))
            )
        }
    )
    @GetMapping("/{id}")
    public ResponseEntity<AccountResponse> getAccount(
        @Parameter(
            description = "Account ID (format: ACC + 10 digits)",
            example = "ACC1234567890",
            required = true
        )
        @PathVariable 
        @Pattern(regexp = "ACC\\d{10}", message = "Invalid account ID format")
        String id
    ) {
        AccountResponse response = accountService.findById(id);
        return ResponseEntity.ok(response);
    }
}

// API DTO (decoupled from internal model)
@Schema(description = "Account details response")
public record AccountResponse(
    @Schema(description = "Unique account identifier", example = "ACC1234567890")
    String accountId,
    
    @Schema(description = "Associated customer ID", example = "CUST9876543210")
    String customerId,
    
    @Schema(
        description = "Account balance (decimal string for precision)", 
        example = "1500.50",
        deprecated = true,
        deprecatedSince = "v1.1"
    )
    String balance,
    
    @Schema(
        description = "Account balance in cents (preferred over 'balance')", 
        example = "150050"
    )
    long balanceInCents,
    
    @Schema(description = "Currency code", example = "USD")
    String currency,
    
    @Schema(description = "Account status", example = "ACTIVE", allowableValues = {"ACTIVE", "SUSPENDED", "CLOSED"})
    String status,
    
    @Schema(description = "Account creation timestamp", example = "2026-01-15T10:30:00Z")
    LocalDateTime createdAt
) {}

// Separate error response model
@Schema(description = "Standard error response")
public record ErrorResponse(
    LocalDateTime timestamp,
    int status,
    String error,
    String message,
    String path
) {}
```

**What Changed** (Production Improvements):

1. ✅ **Versioned path**: `/api/v1/accounts` (can introduce v2 without breaking v1)
2. ✅ **Complete operation metadata**: Summary, description, all response codes
3. ✅ **Response examples**: Auto-generated Swagger UI shows realistic data
4. ✅ **Error responses documented**: Consumers know how to handle failures
5. ✅ **Field deprecation strategy**: Mark `balance` as deprecated, introduce `balanceInCents`
6. ✅ **Validation constraints**: `@Pattern` validates account ID format
7. ✅ **Separate DTOs**: API models decoupled from database entities

---

### Configuration: Enable springdoc-openapi

**File**: `account-service/pom.xml`

```xml
<dependencies>
    <!-- OpenAPI documentation generation -->
    <dependency>
        <groupId>org.springdoc</groupId>
        <artifactId>springdoc-openapi-starter-webmvc-ui</artifactId>
        <version>2.3.0</version>
    </dependency>
</dependencies>
```

**File**: `account-service/src/main/resources/application.yml`

```yaml
springdoc:
  api-docs:
    path: /v3/api-docs
    enabled: true
  swagger-ui:
    path: /swagger-ui.html
    enabled: ${SWAGGER_UI_ENABLED:false}  # Disabled in production
    tags-sorter: alpha
    operations-sorter: alpha
  default-consumes-media-type: application/json
  default-produces-media-type: application/json

spring:
  application:
    name: account-service
    version: @project.version@  # Pulled from pom.xml

# OpenAPI metadata
openapi:
  info:
    title: Account Service API
    version: 1.0.0
    description: |
      FinTech Transaction Platform - Account Management Service
      
      ## Authentication
      All endpoints require OAuth 2.0 Bearer token (except health checks).
      
      ## Rate Limiting
      - 100 requests per minute per account
      - 429 Too Many Requests returned when exceeded
      
      ## Versioning Strategy
      - URL path versioning (/v1, /v2)
      - v1 maintained for 12 months after v2 release
    contact:
      name: Platform Team
      email: platform@fintech.example.com
```

**Access the OpenAPI Spec**:
```bash
# JSON format (for client generation)
curl http://localhost:8081/v3/api-docs

# YAML format
curl http://localhost:8081/v3/api-docs.yaml

# Swagger UI (local development only)
http://localhost:8081/swagger-ui.html
```

---

### Client Code Generation

**File**: `transaction-composite-service/pom.xml`

```xml
<build>
    <plugins>
        <!-- Generate Java client from OpenAPI spec -->
        <plugin>
            <groupId>org.openapitools</groupId>
            <artifactId>openapi-generator-maven-plugin</artifactId>
            <version>7.2.0</version>
            <executions>
                <execution>
                    <id>generate-account-service-client</id>
                    <goals>
                        <goal>generate</goal>
                    </goals>
                    <configuration>
                        <!-- Fetch spec from running service -->
                        <inputSpec>http://account-service:8080/v3/api-docs</inputSpec>
                        <generatorName>java</generatorName>
                        <library>resttemplate</library>  <!-- or webclient for reactive -->
                        <output>${project.build.directory}/generated-sources/openapi</output>
                        <apiPackage>com.fintech.client.account.api</apiPackage>
                        <modelPackage>com.fintech.client.account.model</modelPackage>
                        <invokerPackage>com.fintech.client.account.invoker</invokerPackage>
                        <configOptions>
                            <dateLibrary>java8</dateLibrary>
                            <useJakartaEe>true</useJakartaEe>
                            <interfaceOnly>false</interfaceOnly>
                        </configOptions>
                    </configuration>
                </execution>
            </executions>
        </plugin>
    </plugins>
</build>
```

**Generated Client Usage**:

```java
// transaction-composite-service/src/main/java/com/fintech/composite/service/CompositeService.java
@Service
public class CompositeService {
    
    private final AccountServiceApi accountClient;
    
    public CompositeService(AccountServiceApi accountClient) {
        this.accountClient = accountClient;
    }
    
    public TransactionCompositeResponse getTransactionDetails(String transactionId) {
        // Generated client provides type-safe API calls
        AccountResponse account = accountClient.getAccount("ACC1234567890");
        
        // If account-service changes response schema, this fails at compile-time
        // Example: If "accountId" field is renamed to "id", compiler catches it
        String accountId = account.getAccountId();  // Compile error if field missing
        
        // Build composite response...
    }
}
```

**AI Prompt for Client Generation**:
```
Generate openapi-generator-maven-plugin configuration for:
- Input: http://account-service:8080/v3/api-docs
- Output package: com.fintech.client.account
- Library: resttemplate (Spring RestTemplate based)
- Use Jakarta EE annotations (not javax)
```

---

### Production Checkpoint: API Contract Evolution Scenario

**Scenario**: Adding a new optional field without breaking existing consumers

#### Initial State (v1.0)
```json
GET /api/v1/accounts/ACC1234567890
Response:
{
  "accountId": "ACC1234567890",
  "balance": "1500.50",
  "status": "ACTIVE"
}
```

#### Change Request
Product team wants to add "currency" field to support multi-currency accounts.

#### ❌ **Bad Evolution** (Breaking Change)
```java
// Version 1.1 - BREAKS EXISTING CONSUMERS
public record AccountResponse(
    String accountId,
    String balance,
    String currency,  // Required field added
    String status
) {}
```

**Why it breaks**:
- Existing mobile app v3.1 doesn't know about "currency"
- If field is required (non-null), old consumers' generated clients fail
- Deserialization might fail if client uses strict mode

#### ✅ **Good Evolution** (Backward Compatible)
```java
// Version 1.1 - BACKWARD COMPATIBLE
public record AccountResponse(
    String accountId,
    String balance,
    @Schema(description = "Currency code (defaults to USD if not specified)", 
            example = "USD", 
            nullable = true)
    String currency,  // Optional field (nullable)
    String status
) {
    // Provide default value for old consumers
    public AccountResponse {
        if (currency == null) {
            currency = "USD";
        }
    }
}
```

**Why it's safe**:
- Field is optional (nullable in schema)
- Defaults to "USD" if client doesn't send/expect it
- Old consumers ignore unknown fields (standard JSON behavior)
- New consumers can start using "currency" immediately

#### Validation Steps
```bash
# 1. Compare OpenAPI specs before/after change
docker run --rm -v $(pwd):/specs \
  openapitools/openapi-diff:2.1.0 \
  /specs/openapi-v1.0.json \
  /specs/openapi-v1.1.json

# Output should show:
# ✅ No breaking changes detected
# ℹ️  New optional field: currency (string, nullable)

# 2. Test with old client (should still work)
mvn test -Dtest=BackwardCompatibilityTest

# 3. Generate new client and verify compile
mvn clean generate-sources

# 4. Deploy canary (10% traffic) and monitor errors
kubectl set image deployment/account-service \
  account-service=account-service:v1.1 --record
kubectl rollout pause deployment/account-service
# Watch metrics for 15 minutes, then resume if no errors
```

---

### Diagram 2: Schema Evolution Strategy (Excalidraw-Friendly)

```
┌──────────────────────────────────────────────────────────────────┐
│  API Schema Evolution: Safe vs Breaking Changes                  │
│                                                                   │
│  ✅ SAFE (Backward Compatible)                                   │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │ • Add optional field (nullable: true)                       │ │
│  │ • Add new endpoint (e.g., POST /v1/accounts/bulk)          │ │
│  │ • Widen validation (e.g., max length 50 → 100)             │ │
│  │ • Add enum value (if clients don't validate exhaustively)  │ │
│  │ • Deprecate field (mark as deprecated, but still return)   │ │
│  └────────────────────────────────────────────────────────────┘ │
│                                                                   │
│  ❌ BREAKING (Requires New API Version)                          │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │ • Remove field (old clients expect it)                      │ │
│  │ • Rename field ("accountId" → "id")                        │ │
│  │ • Change field type ("balance": string → integer)          │ │
│  │ • Make optional field required (nullable: true → false)    │ │
│  │ • Tighten validation (max length 100 → 50)                 │ │
│  │ • Change endpoint behavior (GET now requires auth)         │ │
│  └────────────────────────────────────────────────────────────┘ │
│                                                                   │
│  Migration Strategy for Breaking Changes:                        │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │ 1. Introduce /v2 endpoint (keep /v1 unchanged)             │ │
│  │ 2. Announce deprecation (12-month sunset period)           │ │
│  │ 3. Monitor /v1 usage (track consumer migration)            │ │
│  │ 4. After 12 months: Return 410 Gone for /v1 requests       │ │
│  └────────────────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────────────┘
```

---

### Production Knobs Checklist: OpenAPI Configuration

✅ **Swagger UI disabled in production**: `SWAGGER_UI_ENABLED=false` (security risk if exposed)  
✅ **API versioning in URL path**: `/api/v1/accounts` (not header-based, easier to cache)  
✅ **All endpoints documented**: Every `@RestController` method has `@Operation`  
✅ **Response examples provided**: Makes generated docs more useful  
✅ **Error responses included**: 400, 401, 403, 404, 500 documented  
✅ **Validation constraints**: `@Pattern`, `@Size`, `@Min`, `@Max` included in schema  
✅ **Deprecation warnings**: Old fields marked with `@Schema(deprecated = true)`  
✅ **Contact info configured**: Team email/Slack channel in OpenAPI info section  

⚠️ **Common mistake**: Exposing Swagger UI in production (information disclosure vulnerability)  
⚠️ **Common mistake**: Not versioning APIs from day one (breaking changes inevitable)  
⚠️ **Common mistake**: Using internal models as API responses (leaky abstractions)  

📊 **Monitor**: OpenAPI spec size (>5MB suggests overexposed internal models)  
📊 **Monitor**: Deprecated endpoint usage (track consumers before removal)  

🔒 **Security**: Don't include sensitive data in OpenAPI examples (API keys, passwords, PII)  
🔒 **Security**: Rate-limit Swagger UI endpoint (prevents API enumeration attacks)  

---

### AI-Assisted Coding Plan: OpenAPI

#### AI-Generated (Low Risk)

**Prompt for AI**:
```
Generate OpenAPI annotations for this Spring Boot REST controller:

@RestController
public class AccountController {
    @GetMapping("/accounts/{id}")
    public AccountResponse getAccount(@PathVariable String id) { ... }
}

Requirements:
- Use @Operation with summary and description
- Document 200, 404, and 400 responses
- Include @Schema annotations on AccountResponse fields
- Add examples for success and error cases
```

**What AI typically generates well**:
- Basic `@Operation`, `@ApiResponse` scaffolding
- Standard HTTP status code documentation
- Simple `@Schema` descriptions

#### Human-Validated (High Risk)

**Why AI fails**:
- AI doesn't know your versioning strategy (URL path vs header vs accept header)
- AI generates generic examples, not domain-specific realistic data
- AI often forgets to document error response schemas
- AI doesn't understand backward compatibility implications

**Validation Checklist**:
- [ ] Verify all response codes include `content` with schema (not just description)
- [ ] Check examples use realistic business data (not "string", "123")
- [ ] Confirm deprecated fields marked correctly (with deprecation notice)
- [ ] Test generated client compiles and makes successful requests
- [ ] Validate spec with `openapi-generator validate -i openapi.json`

#### Manual Reasoning Required

**Decision: Code-First vs Contract-First**
- **Code-first** (springdoc): Internal microservices, rapid iteration
- **Contract-first** (spec -> generate): Public APIs, multiple consumer teams

**Decision: API Versioning Strategy**
- URL path (`/v1/accounts`): Easiest to implement, cache-friendly
- Header (`Accept: application/vnd.fintech.v1+json`): More RESTful, but complex
- Query param (`/accounts?version=1`): Anti-pattern, avoid

**Decision: Breaking Change Policy**
- Conservative: Never break, only add (forces /v2 for any removal)
- Pragmatic: 12-month deprecation period, then breaking change allowed

These decisions require understanding your organization's API governance and consumer landscape.

---

### Failure Modes & Debugging: OpenAPI

#### Failure 1: Generated Client Incompatible with Actual API

**Symptoms**:
```
Composite service logs:
com.fasterxml.jackson.databind.exc.UnrecognizedPropertyException: 
  Unrecognized field "balanceInCents" (class AccountResponse), 
  not marked as ignorable
```

**Root Cause**:
- OpenAPI spec outdated (generated before `balanceInCents` field added)
- Client regenerated from stale spec
- Runtime mismatch

**Debug Steps**:
1. Compare live API response with OpenAPI spec:
   ```bash
   # Fetch live spec
   curl http://account-service:8080/v3/api-docs > live-spec.json
   
   # Compare with version control
   diff live-spec.json src/main/resources/openapi.json
   ```

2. Validate generated client is using latest spec:
   ```bash
   mvn clean generate-sources
   # Check target/generated-sources/ timestamp
   ```

3. Test generated client against live service:
   ```java
   @Test
   void generatedClientMatchesLiveAPI() {
       AccountServiceClient client = new AccountServiceClient();
       AccountResponse response = client.getAccount("ACC1234567890");
       assertThat(response.getBalanceInCents()).isNotNull();
   }
   ```

**Fix**:
- Automate client regeneration in CI (every deploy triggers client rebuild)
- Add contract test: generated client → live API (integration test)
- Use spec versioning: Pin client to specific spec version (`openapi-v1.0.json`)

---

#### Failure 2: Swagger UI Exposed in Production

**Symptoms**:
```
Securly scan report:
HIGH: API documentation endpoint publicly accessible
URL: https://api.fintech.example.com/swagger-ui.html
Risk: Information disclosure (internal endpoints, schema details)
```

**Root Cause**:
- `SWAGGER_UI_ENABLED` not set to false in production environment
- Default spring profile enables Swagger UI

**Debug Steps**:
1. Check actuator endpoints exposure:
   ```bash
   curl https://api.fintech.example.com/actuator/mappings | \
     jq '.contexts.application.mappings.dispatcherServlets'
   ```

2. Verify environment variable:
   ```bash
   kubectl exec -it account-service-pod -- env | grep SWAGGER
   ```

**Fix**:
```yaml
# application-prod.yml
springdoc:
  swagger-ui:
    enabled: false  # Never enable in production
  api-docs:
    enabled: true   # Keep for internal doc generation, but secure endpoint
    
management:
  endpoints:
    web:
      exposure:
        exclude: mappings, env  # Don't expose internal mappings
```

**Prevention**:
- CI check: Fail build if Swagger UI enabled in prod profile
- API gateway: Block `/swagger-ui/**` paths in production
- Security scanning: Automated scan for documentation endpoints

---

## SECTION 3: Testcontainers – Real Database Testing (18-20 minutes)

### Why This Matters in Production

**Real-World Failure Scenario**:

```
Friday 4:00 PM: Deploy account-service v2.5 to production
Friday 4:15 PM: 100% transaction failures, alerts firing

Timeline:
1. Integration tests all passed (using H2 in-memory database) ✅
2. Deployed to production (PostgreSQL 15) ✅
3. POST /accounts endpoint returns 500 Internal Server Error ✗

Root Cause:
┌─────────────────────────────────────────────────────────────┐
│ Code uses PostgreSQL JSONB column for account metadata:     │
│                                                              │
│ CREATE TABLE accounts (                                     │
│   id VARCHAR(50) PRIMARY KEY,                               │
│   metadata JSONB NOT NULL  -- PostgreSQL-specific type     │
│ );                                                           │
│                                                              │
│ Integration test used H2:                                   │
│   - H2 doesn't have JSONB type                              │
│   - Test used VARCHAR fallback                              │
│   - No validation of JSON structure                         │
│   - Tests passed ✅ (but wrong behavior)                    │
│                                                              │
│ Production PostgreSQL:                                       │
│   - JSONB enforces valid JSON syntax                        │
│   - Service tried to insert invalid JSON: {metadata: null}  │
│   - PostgreSQL rejected: "invalid input syntax for type json"│
│   - Result: 100% of account creation requests failing       │
└─────────────────────────────────────────────────────────────┘

Cost:
- 15 minutes complete downtime (rollback)
- 237 failed account creations (business impact)
- Weekend on-call incident (Friday evening)
- Customer complaints, support burden
```

**Cost of NOT Testing with Real Databases**:
- 💸 **Production incidents**: Database-specific features fail unexpectedly
- 🐛 **Hidden bugs**: Constraints, triggers, indexes behave differently
- 🕒 **Developer time**: Debugging production-only issues
- 🔥 **Emergency rollbacks**: Failed deploys discovered after release

**What Testcontainers Prevents**:
- Database dialect mismatch (H2 vs PostgreSQL vs MySQL)
- Schema migration failures (Flyway/Liquibase not tested)
- Constraint violations (foreign keys, unique indexes)
- Database-specific features (JSONB, arrays, full-text search)

---

### The Concept Explained: Testcontainers vs Traditional Testing

**Mental Model**: Think of Testcontainers as **"Docker Compose for each test class"**.

```
Traditional Integration Testing (H2):
┌─────────────────────────────────────────┐
│ JUnit Test                              │
│   ↓                                     │
│ H2 In-Memory Database                   │
│ - Fast (no container startup)           │
│ - Not the same DB as production         │
│ - Missing features (arrays, JSONB)      │
│ - Different SQL dialects                │
└─────────────────────────────────────────┘
Result: Fast tests, but production surprises

Testcontainers Integration Testing:
┌─────────────────────────────────────────┐
│ JUnit Test                              │
│   ↓                                     │
│ @Container PostgreSQL                   │
│ - Real PostgreSQL 15 container          │
│ - Same database as production           │
│ - Automatic startup + cleanup           │
│ - Isolated per test class               │
└─────────────────────────────────────────┘
Result: Slower tests, but production confidence
```

**Trade-offs**: When to use what?

| Test Type | Database | Speed | Production Parity | Use When |
|-----------|----------|-------|-------------------|----------|
| **Unit Tests** | None (mocks) | ⚡⚡⚡ <1ms | N/A | Pure business logic, no DB |
| **Integration (H2)** | H2 in-memory | ⚡⚡ ~50ms | ⚠️ Low | Simple CRUD, standard SQL only |
| **Integration (Testcontainers)** | Real DB container | ⚡ ~2-5s | ✅ High | DB-specific features, schema migrations |
| **System Tests** | Docker Compose | 🐌 ~30s+ | ✅✅ Very High | Full multi-service orchestration |

🎯 **Decision Framework**:
- Use **Testcontainers** for: Repository layer tests, schema migrations, database-specific queries
- Use **H2** for: Simple tests where SQL is generic (but prefer Testcontainers if unsure)
- Use **Docker Compose** for: End-to-end scenarios involving multiple services

---

### Diagram 3: Test Strategy Pyramid (Excalidraw-Friendly)

```
┌────────────────────────────────────────────────────────────────┐
│  Test Pyramid for Microservices                                │
│                                                                 │
│                      ▲                                          │
│                     ╱ ╲        System Tests (10%)              │
│                    ╱   ╲       Docker Compose                  │
│                   ╱ E2E ╲      - Full stack                    │
│                  ╱───────╲     - 30-60s startup                │
│                 ╱         ╲    - Flaky (network, timing)       │
│                ╱───────────╲                                    │
│               ╱             ╲  Integration Tests (20%)          │
│              ╱ Testcontainers╲ - Real databases                │
│             ╱   PostgreSQL   ╲  - 2-5s per test class          │
│            ╱      Redis      ╱  - Isolated, parallel-safe      │
│           ╱─────────────────╱                                   │
│          ╱                 ╱   Unit Tests (70%)                 │
│         ╱      Mocks      ╱    - No external dependencies      │
│        ╱    Business     ╱     - <1ms per test                 │
│       ╱      Logic      ╱      - Fast feedback                 │
│      ╱─────────────────╱                                        │
│     ╱                 ╱                                          │
│    └─────────────────┘                                          │
│                                                                 │
│  Why This Balance?                                              │
│  • Unit tests: Fast feedback during development                │
│  • Integration tests: Catch DB-specific issues before deploy   │
│  • System tests: Validate cross-service contracts              │
│                                                                 │
│  Anti-Pattern: Inverted Pyramid                                │
│      ▼ Too many E2E tests = slow CI, flaky builds              │
│     ╱╲                                                          │
│    ╱  ╲  ← Don't do this (30min CI builds)                     │
│   ╱────╲                                                        │
│  ╱──────╲                                                       │
└────────────────────────────────────────────────────────────────┘
```

---

### Code Example 1: BAD – H2 In-Memory Database (Naive Testing)

**File**: `account-service/src/test/java/com/fintech/account/repository/AccountRepositoryTest.java`

```java
// BAD: Using H2 in-memory database (doesn't match production PostgreSQL)
@SpringBootTest
@ActiveProfiles("test")
class AccountRepositoryTest {
    
    @Autowired
    private AccountRepository accountRepository;
    
    @Test
    void shouldSaveAccountWithMetadata() {
        // Problem 1: H2 doesn't have JSONB type
        // In production, this column is JSONB (PostgreSQL-specific)
        Account account = new Account(
            "ACC1234567890",
            "CUST9876543210",
            150050L,
            "{\"riskLevel\": \"low\", \"tags\": [\"vip\"]}"  // Stored as VARCHAR in H2
        );
        
        Account saved = accountRepository.save(account);
        
        // Problem 2: H2 doesn't validate JSON syntax
        // This test passes even with invalid JSON:
        account.setMetadata("{invalid json}");  // Production would reject this
        accountRepository.save(account);  // No error in H2, fails in PostgreSQL
    }
    
    @Test
    void shouldQueryAccountsByJsonField() {
        // Problem 3: PostgreSQL JSON operators don't work in H2
        // Production query: SELECT * FROM accounts WHERE metadata->>'riskLevel' = 'high'
        // H2 doesn't support ->> operator, test uses different query
        
        List<Account> highRiskAccounts = accountRepository.findByMetadataRiskLevel("high");
        // Test passes with simple LIKE query in H2
        // Production fails because actual implementation uses PostgreSQL JSON operators
    }
}

// application-test.yml (using H2)
spring:
  datasource:
    url: jdbc:h2:mem:testdb
    driver-class-name: org.h2.Driver
  jpa:
    database-platform: org.hibernate.dialect.H2Dialect
    # Problem 4: Schema generated for H2, not PostgreSQL
    # Missing constraints, indexes, triggers that exist in production
```

**Why This Fails**:
1. **Type mismatch**: H2 uses VARCHAR for JSONB columns
2. **No validation**: Invalid JSON accepted in tests, rejected in prod
3. **Missing operators**: PostgreSQL JSON operators (`->`, `->>`) don't exist in H2
4. **Schema differences**: Constraints/indexes not tested
5. **False confidence**: All tests green, production breaks

---

### Code Example 2: GOOD – Testcontainers with Real PostgreSQL (Production-Ready)

**File**: `account-service/pom.xml`

```xml
<dependencies>
    <!-- Testcontainers -->
    <dependency>
        <groupId>org.testcontainers</groupId>
        <artifactId>testcontainers</artifactId>
        <version>1.19.3</version>
        <scope>test</scope>
    </dependency>
    <dependency>
        <groupId>org.testcontainers</groupId>
        <artifactId>postgresql</artifactId>
        <version>1.19.3</version>
        <scope>test</scope>
    </dependency>
    <dependency>
        <groupId>org.testcontainers</groupId>
        <artifactId>junit-jupiter</artifactId>
        <version>1.19.3</version>
        <scope>test</scope>
    </dependency>
</dependencies>
```

**File**: `account-service/src/test/java/com/fintech/account/repository/AccountRepositoryTest.java`

```java
// GOOD: Using real PostgreSQL via Testcontainers
@SpringBootTest
@Testcontainers
class AccountRepositoryTest {
    
    // PostgreSQL container shared across all tests in this class
    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>("postgres:15-alpine")
        .withDatabaseName("account_test")
        .withUsername("test")
        .withPassword("test")
        .withInitScript("schema.sql");  // Run migrations before tests
    
    // Configure Spring to use Testcontainers database
    @DynamicPropertySource
    static void configureProperties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", postgres::getUsername);
        registry.add("spring.datasource.password", postgres::getPassword);
    }
    
    @Autowired
    private AccountRepository accountRepository;
    
    @Test
    void shouldSaveAccountWithJsonbMetadata() {
        // Benefit 1: Real PostgreSQL JSONB type
        Account account = new Account(
            "ACC1234567890",
            "CUST9876543210",
            150050L,
            "{\"riskLevel\": \"low\", \"tags\": [\"vip\"]}"
        );
        
        Account saved = accountRepository.save(account);
        assertThat(saved.getId()).isEqualTo("ACC1234567890");
        
        // Benefit 2: PostgreSQL validates JSON syntax
        account.setMetadata("{invalid json}");
        assertThatThrownBy(() -> accountRepository.save(account))
            .isInstanceOf(DataIntegrityViolationException.class)
            .hasMessageContaining("invalid input syntax for type json");
    }
    
    @Test
    void shouldQueryAccountsByJsonbField() {
        // Benefit 3: Test actual PostgreSQL JSON operators
        Account lowRisk = new Account("ACC001", "CUST001", 100000L, 
            "{\"riskLevel\": \"low\"}");
        Account highRisk = new Account("ACC002", "CUST002", 500000L, 
            "{\"riskLevel\": \"high\"}");
        
        accountRepository.saveAll(List.of(lowRisk, highRisk));
        
        // Uses real PostgreSQL query: WHERE metadata->>'riskLevel' = ?
        List<Account> highRiskAccounts = accountRepository.findByMetadataRiskLevel("high");
        
        assertThat(highRiskAccounts)
            .hasSize(1)
            .extracting(Account::getId)
            .containsExactly("ACC002");
    }
    
    @Test
    void shouldEnforceUniqueConstraint() {
        // Benefit 4: Database constraints tested
        Account account1 = new Account("ACC1234567890", "CUST001", 100000L, "{}");
        accountRepository.save(account1);
        
        // Try to save duplicate ID
        Account account2 = new Account("ACC1234567890", "CUST002", 200000L, "{}");
        assertThatThrownBy(() -> accountRepository.save(account2))
            .isInstanceOf(DataIntegrityViolationException.class)
            .hasMessageContaining("duplicate key value");
    }
    
    @AfterEach
    void cleanup() {
        // Clean data between tests (container reused)
        accountRepository.deleteAll();
    }
}
```

**What Changed** (Production Improvements):

1. ✅ **Real PostgreSQL**: Same database engine as production (PostgreSQL 15)
2. ✅ **JSONB validation**: Invalid JSON causes test failures (matches prod behavior)
3. ✅ **JSON operators**: Can test `->>`, `@>`, `?` operators
4. ✅ **Schema migrations**: `withInitScript()` runs Flyway/Liquibase migrations
5. ✅ **Constraints tested**: Unique indexes, foreign keys, check constraints
6. ✅ **Automatic cleanup**: Container stops after test class completes
7. ✅ **Dynamic configuration**: `@DynamicPropertySource` injects container URLs

---

### Advanced Pattern: Singleton Containers (Faster Test Execution)

**Problem**: Starting a container for each test class is slow (2-5s overhead per class).

**Solution**: Reuse a single container across multiple test classes.

**File**: `account-service/src/test/java/com/fintech/account/AbstractIntegrationTest.java`

```java
// Base class for all integration tests (singleton container pattern)
@SpringBootTest
@Testcontainers
public abstract class AbstractIntegrationTest {
    
    // Singleton container: starts once, shared across all test classes
    private static final PostgreSQLContainer<?> postgres;
    
    static {
        postgres = new PostgreSQLContainer<>("postgres:15-alpine")
            .withDatabaseName("integration_test")
            .withUsername("test")
            .withPassword("test")
            .withReuse(true);  // Reuse between Maven executions (local dev)
        
        postgres.start();
    }
    
    @DynamicPropertySource
    static void configureProperties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", postgres::getUsername);
        registry.add("spring.datasource.password", postgres::getPassword);
    }
    
    @Autowired
    protected JdbcTemplate jdbcTemplate;
    
    @AfterEach
    void cleanupDatabase() {
        // Truncate tables instead of restarting container
        jdbcTemplate.execute("TRUNCATE TABLE accounts CASCADE");
        jdbcTemplate.execute("TRUNCATE TABLE transactions CASCADE");
    }
}

// Usage in test classes
class AccountRepositoryTest extends AbstractIntegrationTest {
    @Autowired
    private AccountRepository accountRepository;
    
    @Test
    void shouldSaveAccount() {
        // Container already running (no startup overhead)
        Account account = new Account("ACC001", "CUST001", 100000L, "{}");
        accountRepository.save(account);
    }
}

class AccountServiceTest extends AbstractIntegrationTest {
    @Autowired
    private AccountService accountService;
    
    @Test
    void shouldTransferFunds() {
        // Same container, different test class (fast)
        accountService.createAccount("ACC001", "CUST001");
    }
}
```

**Performance Impact**:

```
Without Singleton (each test class starts container):
AccountRepositoryTest:      5.2s (3s startup + 2.2s tests)
AccountServiceTest:         4.8s (3s startup + 1.8s tests)
TransactionRepositoryTest:  5.5s (3s startup + 2.5s tests)
Total:                      15.5s

With Singleton (container starts once):
Container startup:          3.0s (once)
AccountRepositoryTest:      2.2s (no startup)
AccountServiceTest:         1.8s (no startup)
TransactionRepositoryTest:  2.5s (no startup)
Total:                      9.5s (39% faster)
```

---

### Testing Redis with Testcontainers

**File**: `fraud-detection-service/src/test/java/com/fintech/fraud/cache/FraudScoreCacheTest.java`

```java
@SpringBootTest
@Testcontainers
class FraudScoreCacheTest {
    
    @Container
    static GenericContainer<?> redis = new GenericContainer<>("redis:7-alpine")
        .withExposedPorts(6379)
        .withCommand("redis-server", "--requirepass", "testpass");
    
    @DynamicPropertySource
    static void configureRedis(DynamicPropertyRegistry registry) {
        registry.add("spring.data.redis.host", redis::getHost);
        registry.add("spring.data.redis.port", redis::getFirstMappedPort);
        registry.add("spring.data.redis.password", () -> "testpass");
    }
    
    @Autowired
    private FraudScoreCache fraudScoreCache;
    
    @Autowired
    private RedisTemplate<String, String> redisTemplate;
    
    @Test
    void shouldCacheFraudScore() {
        // Store fraud score in Redis
        fraudScoreCache.put("ACC1234567890", new FraudScore(0.25, "LOW"));
        
        // Verify stored in Redis with TTL
        String key = "fraud:score:ACC1234567890";
        String cachedValue = redisTemplate.opsForValue().get(key);
        assertThat(cachedValue).isNotNull();
        
        // Verify TTL set correctly (5 minutes)
        Long ttl = redisTemplate.getExpire(key, TimeUnit.SECONDS);
        assertThat(ttl).isBetween(290L, 300L);  // ~5 minutes
    }
    
    @Test
    void shouldEvictExpiredScores() throws InterruptedException {
        // Set short TTL for test
        fraudScoreCache.putWithTtl("ACC001", new FraudScore(0.8, "HIGH"), 1);
        
        // Verify cached
        assertThat(fraudScoreCache.get("ACC001")).isPresent();
        
        // Wait for expiration
        Thread.sleep(1100);
        
        // Verify evicted
        assertThat(fraudScoreCache.get("ACC001")).isEmpty();
    }
}
```

**Why Test Redis**:
- **TTL behavior**: Verify cache expiration works correctly
- **Serialization**: Ensure objects serialize/deserialize properly
- **Eviction policies**: Test LRU, maxmemory-policy behavior
- **Lua scripts**: Validate custom Redis scripts

---

### Diagram 4: Testcontainers Lifecycle (Excalidraw-Friendly)

```
┌──────────────────────────────────────────────────────────────┐
│  Testcontainers Lifecycle (Per Test Class)                   │
│                                                               │
│  1. Test Class Initialization                                │
│     @Testcontainers detected                                 │
│     ↓                                                         │
│  2. Container Startup (before any tests)                     │
│     ┌─────────────────────────────────────┐                 │
│     │ docker pull postgres:15-alpine       │  (~5s if cached)│
│     │ docker run -p <random>:5432 postgres │                 │
│     │ Wait for PostgreSQL to be ready      │  (~2s)          │
│     └─────────────────────────────────────┘                 │
│     ↓                                                         │
│  3. Run Init Scripts (optional)                              │
│     ┌─────────────────────────────────────┐                 │
│     │ Execute schema.sql                   │                 │
│     │ Run Flyway/Liquibase migrations      │                 │
│     └─────────────────────────────────────┘                 │
│     ↓                                                         │
│  4. Spring Context Initialization                            │
│     ┌─────────────────────────────────────┐                 │
│     │ @DynamicPropertySource injects       │                 │
│     │ container JDBC URL to Spring         │                 │
│     │ DataSource connects to container     │                 │
│     └─────────────────────────────────────┘                 │
│     ↓                                                         │
│  5. Execute Tests                                            │
│     ┌─────────────────────────────────────┐                 │
│     │ @Test method 1 (uses container)     │                 │
│     │ @AfterEach cleanup (TRUNCATE)        │                 │
│     │ @Test method 2 (uses container)      │                 │
│     │ @AfterEach cleanup (TRUNCATE)        │                 │
│     └─────────────────────────────────────┘                 │
│     ↓                                                         │
│  6. Container Shutdown (after all tests)                     │
│     ┌─────────────────────────────────────┐                 │
│     │ docker stop <container-id>           │                 │
│     │ docker rm <container-id>             │                 │
│     │ Automatic cleanup (no orphans)       │                 │
│     └─────────────────────────────────────┘                 │
│                                                               │
│  Parallel Execution (multiple test classes):                 │
│  ┌────────────┐  ┌────────────┐  ┌────────────┐            │
│  │ Container  │  │ Container  │  │ Container  │            │
│  │ Port: 32768│  │ Port: 32769│  │ Port: 32770│            │
│  │ Test A     │  │ Test B     │  │ Test C     │            │
│  └────────────┘  └────────────┘  └────────────┘            │
│  No port conflicts (dynamic allocation)                      │
└──────────────────────────────────────────────────────────────┘
```

---

### Production Checkpoint: Database-Specific Feature Testing

**Scenario**: Fraud detection service uses PostgreSQL array type for tracking suspicious patterns.

#### Production Schema
```sql
CREATE TABLE fraud_alerts (
    id SERIAL PRIMARY KEY,
    account_id VARCHAR(50) NOT NULL,
    suspicious_patterns TEXT[] NOT NULL,  -- PostgreSQL array
    alert_timestamp TIMESTAMP DEFAULT NOW()
);

-- Query: Find accounts with specific pattern
SELECT account_id 
FROM fraud_alerts 
WHERE 'RAPID_TRANSACTIONS' = ANY(suspicious_patterns);
```

#### Test with Testcontainers

```java
@SpringBootTest
@Testcontainers
class FraudAlertRepositoryTest extends AbstractIntegrationTest {
    
    @Autowired
    private FraudAlertRepository fraudAlertRepository;
    
    @Test
    void shouldStoreAndQueryArrayFields() {
        // Store fraud alert with multiple patterns
        FraudAlert alert = new FraudAlert(
            "ACC1234567890",
            new String[]{"RAPID_TRANSACTIONS", "UNUSUAL_LOCATION", "HIGH_VALUE"}
        );
        
        fraudAlertRepository.save(alert);
        
        // Query using PostgreSQL array operator
        List<FraudAlert> alerts = fraudAlertRepository
            .findByPatternContains("RAPID_TRANSACTIONS");
        
        assertThat(alerts)
            .hasSize(1)
            .first()
            .extracting(FraudAlert::getAccountId)
            .isEqualTo("ACC1234567890");
    }
    
    @Test
    void shouldHandleEmptyArrays() {
        // Edge case: empty array
        FraudAlert alert = new FraudAlert("ACC001", new String[]{});
        FraudAlert saved = fraudAlertRepository.save(alert);
        
        assertThat(saved.getSuspiciousPatterns()).isEmpty();
    }
}
```

**Why This Works**:
- ✅ Real PostgreSQL array type (H2 doesn't support arrays)
- ✅ `ANY()` operator tested (PostgreSQL-specific)
- ✅ Array constraints validated (not null, size limits)

---

### Production Knobs Checklist: Testcontainers Configuration

✅ **Container image versions pinned**: `postgres:15-alpine` (not `postgres:latest`)  
✅ **Singleton pattern for speed**: Reuse container across test classes (local dev)  
✅ **Init scripts included**: Flyway/Liquibase migrations run before tests  
✅ **Cleanup between tests**: `@AfterEach` truncates tables (not drop/recreate)  
✅ **Parallel execution enabled**: Maven Surefire configured for parallel tests  
✅ **CI optimization**: Use Testcontainers Cloud for faster image pulls  
✅ **Resource limits**: Set container memory limits to avoid OOM on CI runners  

⚠️ **Common mistake**: Not cleaning data between tests (test order dependency)  
⚠️ **Common mistake**: Using `postgres:latest` (breaks when new version releases)  
⚠️ **Common mistake**: Starting new container per test method (too slow)  

📊 **Monitor**: Test execution time (should be <30s for all integration tests)  
📊 **Monitor**: Container startup failures in CI (network issues, Docker unavailable)  

🔒 **Security**: Don't commit real credentials to test init scripts  
🔒 **Security**: Use weak passwords in tests (`test`/`test` is fine for ephemeral containers)  

---

### AI-Assisted Coding Plan: Testcontainers

#### AI-Generated (Low Risk)

**Prompt for AI**:
```
Generate Testcontainers setup for Spring Boot integration test:

Requirements:
- PostgreSQL 15 container
- @DynamicPropertySource to inject connection details
- @AfterEach cleanup method
- Test for AccountRepository.save() and findById()
```

**What AI typically generates well**:
- Basic `@Container` annotation usage
- `@DynamicPropertySource` boilerplate
- Simple CRUD test methods

#### Human-Validated (High Risk)

**Why AI fails**:
- AI often uses `postgres:latest` instead of pinned versions
- AI forgets `@Testcontainers` class-level annotation
- AI doesn't implement singleton pattern (each test class starts container)
- AI doesn doesn't configure parallel execution settings

**Validation Checklist**:
- [ ] Verify container image version pinned (`postgres:15-alpine`, not `latest`)
- [ ] Check `@Testcontainers` annotation present on test class
- [ ] Confirm cleanup strategy (`@AfterEach` truncates tables)
- [ ] Test parallel execution doesn't cause port conflicts
- [ ] Validate init scripts run correctly (schema exists)
- [ ] Measure test execution time (optimize if >5s per class)

#### Manual Reasoning Required

**Decision: Singleton vs Per-Class Containers**
- **Singleton**: Faster (container reused), but tests must clean data properly
- **Per-class**: Slower (container per class), but better isolation
- **Trade-off**: Local dev (singleton for speed) vs CI (per-class for reliability)

**Decision: When to Use H2 vs Testcontainers**
- **H2**: Simple CRUD, no DB-specific features, need max speed
- **Testcontainers**: Schema migrations, constraints, DB-specific types (JSONB, arrays)
- **Both**: Use H2 for unit-like tests, Testcontainers for true integration tests

**Decision: Test Data Management**
- **Truncate**: Fast cleanup, preserves schema
- **Drop/recreate**: Slower, tests schema creation
- **Transaction rollback**: Fastest, but doesn't test commit behavior

These decisions require understanding your test execution environment and database feature usage.

---

### Failure Modes & Debugging: Testcontainers

#### Failure 1: Container Startup Timeout on CI

**Symptoms**:
```
Test execution failed:
org.testcontainers.containers.ContainerLaunchException: 
  Timed out waiting for container port to open (localhost port 32768 should be listening)
  
Build failed after 2 minutes (CI timeout)
```

**Root Cause**:
- CI runner has slow Docker (resource-constrained VM)
- Image pull takes too long (no cache)
- Container startup exceeds default 60s timeout

**Debug Steps**:
1. Check CI runner Docker resource limits:
   ```bash
   docker info | grep -i "cpus\|memory"
   # If <2 CPUs or < 4GB RAM, increase resources
   ```

2. Verify image available locally:
   ```bash
   docker images | grep postgres
   # If empty, first test pulls image (slow)
   ```

3. Increase startup timeout:
   ```java
   @Container
   static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>("postgres:15-alpine")
       .withStartupTimeout(Duration.ofMinutes(3));  // Increase from default 60s
   ```

**Fix**:
```yaml
# GitHub Actions: Pre-pull images before tests
- name: Pull Docker images
  run: docker pull postgres:15-alpine
  
- name: Run tests
  run: mvn verify
```

**Prevention**:
- Use Testcontainers Cloud (managed registry, faster pulls)
- Cache Docker images in CI pipeline
- Use smaller base images (`alpine` variants)

---

#### Failure 2: Tests Pass Locally, Fail in CI (Port Conflicts)

**Symptoms**:
```
Local: All tests pass ✅
CI:    AccountRepositoryTest failed
       Caused by: java.net.BindException: Address already in use
```

**Root Cause**:
- CI runs tests in parallel (Maven Surefire `-T` flag)
- Multiple test classes try to bind to same port
- Testcontainers not using dynamic port allocation

**Debug Steps**:
1. Check CI parallel execution:
   ```bash
   # CI pipeline logs show:
   mvn verify -T 4  # 4 parallel threads
   ```

2. Verify dynamic ports:
   ```java
   @Test
   void debugContainerPort() {
       System.out.println("Container port: " + postgres.getFirstMappedPort());
       // Should print random port (32768-65535), not fixed 5432
   }
   ```

**Fix**:
```java
// DON'T expose fixed ports
@Container
static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>("postgres:15-alpine")
    .withExposedPorts(5432);  // ✅ Uses dynamic host port

// DON'T do this:
// .setPortBindings(List.of("5432:5432"));  // ❌ Fixed port, fails in parallel
```

**Prevention**:
- Always use dynamic ports (Testcontainers default)
- Test parallel execution locally: `mvn verify -T 4`
- Configure Surefire for isolation:
  ```xml
  <plugin>
      <artifactId>maven-surefire-plugin</artifactId>
      <configuration>
          <parallel>classes</parallel>
          <threadCount>4</threadCount>
          <reuseForks>false</reuseForks>  <!-- Isolate test JVMs -->
      </configuration>
  </plugin>
  ```

---

## SECTION 4: AWS EKS Provisioning with Terraform (15-18 minutes)

### Why This Matters in Production

**Real-World Failure Scenario**:

```
Monday Morning: New engineer joins team
Task: Set up staging environment for testing

Manual AWS Console Setup (6 hours):
1. Create VPC (30 min) - missed subnet CIDR ranges
2. Create subnets (45 min) - forgot to enable auto-assign public IP
3. Create Internet Gateway (15 min) - forgot to attach to VPC
4. Create NAT Gateway (30 min) - wrong subnet, had to recreate
5. Create EKS cluster (90 min) - wrong Kubernetes version, security groups misconfigured
6. Create node groups (120 min) - wrong instance type, nodes can't join cluster
7. Debugging (90 min) - IAM roles missing policies, logs scattered across CloudTrail

Result:
- 6 hours wasted on clickops
- Configuration not documented (can't reproduce)
- Different from production (staging drift)
- Security groups overly permissive (debugging in a hurry)

Tuesday: Senior engineer fixes with Terraform (30 minutes)
- terraform apply → entire environment provisioned
- Configuration version-controlled in Git
- Identical to production (no drift)
- Proper least-privilege IAM roles
```

**Cost of NOT Using Infrastructure as Code**:
- 🕒 **Manual toil**: Hours spent on repetitive setup tasks
- 🐛 **Configuration drift**: Dev, staging, prod environments differ
- 📝 **Tribal knowledge**: "How did we configure that?" (Slack archaeology)
- 🔥 **Disaster recovery**: Can't rebuild environment after AWS outage
- 💸 **Cost overruns**: Forgotten resources (orphaned NAT Gateways, ELBs)

**What Terraform Provides**:
- Version-controlled infrastructure (Git history of all changes)
- Reproducible environments (terraform apply = identical setup)
- Change preview (terraform plan shows what will change)
- State management (knows what's already deployed)
- Collaboration (team reviews Terraform PRs)

---

### The Concept Explained: Infrastructure as Code vs ClickOps

**Mental Model**: Think of Terraform like **"Git for cloud infrastructure"**.

```
Traditional Manual Setup (ClickOps):
Engineer → AWS Console → Click buttons → Resources created
   ↓
No documentation, can't reproduce, prone to mistakes

Infrastructure as Code (Terraform):
Engineer → Write .tf files → terraform apply → Resources created
   ↓
Version controlled, reproducible, reviewable in PRs
```

**Terraform Workflow**:

```
1. Write Configuration (.tf files)
   ├── Define desired state (EKS cluster, VPC, subnets)
   └── Variables for environment-specific values

2. Initialize (terraform init)
   ├── Download AWS provider plugin
   └── Set up backend (S3 for state storage)

3. Plan (terraform plan)
   ├── Compare desired state vs actual AWS state
   ├── Show what will be created/modified/destroyed
   └── No changes made yet (dry-run)

4. Apply (terraform apply)
   ├── Execute planned changes
   ├── Create/update AWS resources
   └── Store state in S3 (for team collaboration)

5. Iterate
   ├── Update .tf files (add node group, change instance type)
   ├── terraform plan → review changes
   └── terraform apply → apply changes
```

**Why Terraform Over AWS CloudFormation?**

| Feature | Terraform | CloudFormation |
|---------|-----------|----------------|
| **Multi-cloud** | ✅ AWS, GCP, Azure, K8s | ❌ AWS only |
| **State management** | ✅ S3 backend, locking | ❌ Implicit (can't inspect) |
| **Plan preview** | ✅ terraform plan | ⚠️ Change sets (clunky) |
| **Modules** | ✅ Rich ecosystem | ⚠️ Limited, verbose YAML |
| **Learning curve** | ⚡ HCL (simple) | 🐌 YAML/JSON (verbose) |
| **AWS integration** | ⚡ Fast updates | ✅✅ Day-1 AWS features |

🎯 **Decision**: Use Terraform for multi-cloud, modular IaC. Use CloudFormation only if deeply integrated with AWS-specific services (CDK, SAM).

---

### Diagram 5: AWS EKS Architecture (Excalidraw-Friendly)

```
┌────────────────────────────────────────────────────────────────────┐
│  AWS EKS Cluster Architecture (Multi-AZ)                            │
│                                                                     │
│  ┌──────────────────────────────────────────────────────────────┐ │
│  │  VPC: 10.0.0.0/16                                             │ │
│  │  ┌────────────────┐  ┌────────────────┐  ┌────────────────┐ │ │
│  │  │ Availability   │  │ Availability   │  │ Availability   │ │ │
│  │  │ Zone A         │  │ Zone B         │  │ Zone C         │ │ │
│  │  │                │  │                │  │                │ │ │
│  │  │ ┌────────────┐ │  │ ┌────────────┐ │  │ ┌────────────┐ │ │ │
│  │  │ │Public      │ │  │ │Public      │ │  │ │Public      │ │ │ │
│  │  │ │10.0.1.0/24 │ │  │ │10.0.2.0/24 │ │  │ │10.0.3.0/24 │ │ │ │
│  │  │ │            │ │  │ │            │ │  │ │            │ │ │ │
│  │  │ │ [ALB]      │ │  │ │ [NAT GW]   │ │  │ │ [NAT GW]   │ │ │ │
│  │  │ └────────────┘ │  │ └────────────┘ │  │ └────────────┘ │ │ │
│  │  │       ↓        │  │       ↓        │  │       ↓        │ │ │
│  │  │ ┌────────────┐ │  │ ┌────────────┐ │  │ ┌────────────┐ │ │ │
│  │  │ │Private     │ │  │ │Private     │ │  │ │Private     │ │ │ │
│  │  │ │10.0.4.0/24 │ │  │ │10.0.5.0/24 │ │  │ │10.0.6.0/24 │ │ │ │
│  │  │ │            │ │  │ │            │ │  │ │            │ │ │ │
│  │  │ │ EKS Worker │ │  │ │ EKS Worker │ │  │ │ EKS Worker │ │ │ │
│  │  │ │ Nodes      │ │  │ │ Nodes      │ │  │ │ Nodes      │ │ │ │
│  │  │ │ [Pods]     │ │  │ │ [Pods]     │ │  │ │ [Pods]     │ │ │ │
│  │  │ └────────────┘ │  │ └────────────┘ │  │ └────────────┘ │ │ │
│  │  └────────────────┘  └────────────────┘  └────────────────┘ │ │
│  └──────────────────────────────────────────────────────────────┘ │
│                                                                     │
│  ┌──────────────────────────────────────────────────────────────┐ │
│  │  EKS Control Plane (AWS Managed)                             │ │
│  │  - API Server                                                 │ │
│  │  - etcd (distributed key-value store)                        │ │
│  │  - Scheduler                                                  │ │
│  │  - Controller Manager                                         │ │
│  └──────────────────────────────────────────────────────────────┘ │
│                                                                     │
│  External Access:                                                  │
│  Internet → ALB → Kubernetes Ingress → Service → Pods             │
│                                                                     │
│  Pod-to-AWS Service:                                               │
│  Pod → IRSA (IAM role) → S3/RDS/Secrets Manager                   │
└────────────────────────────────────────────────────────────────────┘

Key Components:
┌────────────────────────────────────────────────────────────────┐
│ Public Subnets (10.0.1-3.0/24):                                │
│ - Internet-facing resources (ALB, NAT Gateway)                 │
│ - Has route to Internet Gateway                                │
│                                                                 │
│ Private Subnets (10.0.4-6.0/24):                               │
│ - EKS worker nodes, pods                                       │
│ - No direct internet access                                    │
│ - Routes through NAT Gateway for outbound                      │
│                                                                 │
│ EKS Control Plane:                                              │
│ - Managed by AWS (no EC2 costs)                                │
│ - High availability (multi-AZ)                                 │
│ - Automatic K8s version upgrades                               │
│ - Cost: $0.10/hour ($72/month)                                 │
│                                                                 │
│ Worker Nodes:                                                   │
│ - EC2 instances running pods                                   │
│ - Managed node groups (auto-scaling, patching)                 │
│ - Cost: EC2 pricing (t3.medium = $0.0416/hour)                │
└────────────────────────────────────────────────────────────────┘
```

---

### Code Example 1: BAD – Manual AWS Console Setup (ClickOps)

**The Problem**: No code to show (that's the problem!).

**What gets created manually** (and forgotten):

```
Resources created in AWS Console (not documented):
1. VPC: vpc-0a1b2c3d (CIDR: 10.0.0.0/16)
   - Where? Who knows (search CloudTrail?)
   - Tags? Maybe some, maybe not
   - Drift? Dev VPC is 10.1.0.0/16, staging is 172.16.0.0/16

2. Subnets: 6 subnets across 3 AZs
   - Which are public? Which are private? (check route tables)
   - Is auto-assign public IP enabled? (forgotten on subnet 3)

3. Internet Gateway: igw-xyz123
   - Attached to VPC? (yes, but only discovered after debugging)

4. NAT Gateways: 2 gateways (expensive!)
   - In AZ A and B, but not C (inconsistency)
   - Elastic IPs allocated (forgotten, costs $3.60/month each)

5. EKS Cluster: fintech-prod
   - Kubernetes version? (1.27, should be 1.28)
   - Control plane logging? (disabled, can't debug)
   - VPC CNI plugin version? (outdated)

6. IAM Roles: 5 roles created
   - Which ones are used? (orphaned roles accumulate)
   - Policies attached? Over-permissive (debugging in production)

Total time: 6 hours
Reproducibility: Zero (can't recreate)
Documentation: "Ask Sarah, she set it up"
```

**Why This Fails**:
1. **No version control**: Can't see what changed, when, by whom
2. **Configuration drift**: Each environment slightly different
3. **Disaster recovery**: Can't rebuild if region fails
4. **Security**: Overly permissive (fixed later, maybe)
5. **Cost**: Forgotten resources (orphaned EIPs, unused volumes)

---

### Code Example 2: GOOD – Terraform Infrastructure as Code (Production-Ready)

**File Structure**:
```
aws/terraform/
├── main.tf              # Main orchestration
├── variables.tf         # Input variables
├── outputs.tf           # Output values (cluster endpoint, etc.)
├── vpc.tf               # VPC, subnets, NAT gateways
├── eks.tf               # EKS cluster, node groups
├── iam.tf               # IAM roles, policies, IRSA
├── terraform.tfvars     # Development values (not committed)
└── backend.tf           # S3 state backend configuration
```

**File**: `aws/terraform/backend.tf`

```hcl
# Terraform state stored in S3 (team collaboration)
terraform {
  required_version = ">= 1.6.0"
  
  backend "s3" {
    bucket         = "fintech-terraform-state"
    key            = "eks/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-state-lock"  # Prevents concurrent applies
  }
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
  
  default_tags {
    tags = {
      Environment = var.environment
      Project     = "fintech-platform"
      ManagedBy   = "terraform"
      CostCenter  = "engineering"
    }
  }
}
```

**File**: `aws/terraform/variables.tf`

```hcl
variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
  default     = "fintech-eks-cluster"
}

variable "cluster_version" {
  description = "Kubernetes version"
  type        = string
  default     = "1.28"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "node_instance_types" {
  description = "EC2 instance types for worker nodes"
  type        = list(string)
  default     = ["t3.medium"]
}

variable "node_desired_size" {
  description = "Desired number of worker nodes"
  type        = number
  default     = 2
}

variable "node_min_size" {
  description = "Minimum number of worker nodes"
  type        = number
  default     = 1
}

variable "node_max_size" {
  description = "Maximum number of worker nodes"
  type        = number
  default     = 4
}
```

**File**: `aws/terraform/vpc.tf`

```hcl
# VPC with public and private subnets across 3 AZs
data "aws_availability_zones" "available" {
  state = "available"
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.0"

  name = "${var.cluster_name}-vpc"
  cidr = var.vpc_cidr

  azs             = slice(data.aws_availability_zones.available.names, 0, 3)
  private_subnets = ["10.0.4.0/24", "10.0.5.0/24", "10.0.6.0/24"]
  public_subnets  = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]

  # NAT Gateways for private subnet internet access
  enable_nat_gateway   = true
  single_nat_gateway   = var.environment == "dev" ? true : false  # Cost optimization
  enable_dns_hostnames = true
  enable_dns_support   = true

  # EKS-specific tags (required for AWS Load Balancer Controller)
  public_subnet_tags = {
    "kubernetes.io/role/elb"                    = "1"
    "kubernetes.io/cluster/${var.cluster_name}" = "shared"
  }

  private_subnet_tags = {
    "kubernetes.io/role/internal-elb"           = "1"
    "kubernetes.io/cluster/${var.cluster_name}" = "shared"
  }
  
  tags = {
    Environment = var.environment
  }
}
```

**File**: `aws/terraform/eks.tf`

```hcl
# EKS Cluster
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 19.0"

  cluster_name    = var.cluster_name
  cluster_version = var.cluster_version

  # Networking
  vpc_id                   = module.vpc.vpc_id
  subnet_ids               = module.vpc.private_subnets
  cluster_endpoint_public_access = true  # For demo; use VPN in production

  # Control plane logging (essential for debugging)
  cluster_enabled_log_types = [
    "api",
    "audit",
    "authenticator",
    "controllerManager",
    "scheduler"
  ]

  # EKS Managed Node Group
  eks_managed_node_groups = {
    general = {
      name           = "${var.cluster_name}-node-group"
      instance_types = var.node_instance_types
      
      min_size     = var.node_min_size
      max_size     = var.node_max_size
      desired_size = var.node_desired_size

      # Launch template
      use_custom_launch_template = false
      disk_size                  = 50  # GB per node

      # IAM role for worker nodes
      iam_role_attach_cni_policy = true
      
      labels = {
        Environment = var.environment
        WorkloadType = "general"
      }
      
      tags = {
        "k8s.io/cluster-autoscaler/${var.cluster_name}" = "owned"
        "k8s.io/cluster-autoscaler/enabled"             = "true"
      }
    }
  }

  # OIDC provider for IRSA (IAM Roles for Service Accounts)
  enable_irsa = true

  tags = {
    Environment = var.environment
  }
}

# AWS Load Balancer Controller (for Kubernetes Ingress)
resource "helm_release" "aws_load_balancer_controller" {
  name       = "aws-load-balancer-controller"
  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller"
  namespace  = "kube-system"
  version    = "1.6.2"

  set {
    name  = "clusterName"
    value = var.cluster_name
  }

  set {
    name  = "serviceAccount.create"
    value = "true"
  }

  set {
    name  = "serviceAccount.name"
    value = "aws-load-balancer-controller"
  }

  set {
    name  = "serviceAccount.annotations.eks\\.amazonaws\\.com/role-arn"
    value = aws_iam_role.aws_load_balancer_controller.arn
  }

  depends_on = [module.eks]
}
```

**File**: `aws/terraform/iam.tf`

```hcl
# IAM role for AWS Load Balancer Controller (IRSA)
data "aws_iam_policy_document" "aws_load_balancer_controller_assume_role" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    
    principals {
      type        = "Federated"
      identifiers = [module.eks.oidc_provider_arn]
    }
    
    condition {
      test     = "StringEquals"
      variable = "${replace(module.eks.oidc_provider, "https://", "")}:sub"
      values   = ["system:serviceaccount:kube-system:aws-load-balancer-controller"]
    }
  }
}

resource "aws_iam_role" "aws_load_balancer_controller" {
  name               = "${var.cluster_name}-alb-controller"
  assume_role_policy = data.aws_iam_policy_document.aws_load_balancer_controller_assume_role.json
}

# Attach AWS managed policy for ALB controller
resource "aws_iam_role_policy_attachment" "aws_load_balancer_controller" {
  role       = aws_iam_role.aws_load_balancer_controller.name
  policy_arn = "arn:aws:iam::aws:policy/ElasticLoadBalancingFullAccess"  # Production: use least-privilege custom policy
}

# IAM role for application pods to access AWS Secrets Manager
resource "aws_iam_role" "app_secrets_reader" {
  name = "${var.cluster_name}-app-secrets-reader"
  
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRoleWithWebIdentity"
      Effect = "Allow"
      Principal = {
        Federated = module.eks.oidc_provider_arn
      }
      Condition = {
        StringEquals = {
          "${replace(module.eks.oidc_provider, "https://", "")}:sub" = "system:serviceaccount:fintech:account-service"
        }
      }
    }]
  })
}

resource "aws_iam_policy" "secrets_reader" {
  name = "${var.cluster_name}-secrets-reader"
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "secretsmanager:GetSecretValue",
        "secretsmanager:DescribeSecret"
      ]
      Resource = "arn:aws:secretsmanager:${var.aws_region}:*:secret:fintech/*"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "app_secrets_reader" {
  role       = aws_iam_role.app_secrets_reader.name
  policy_arn = aws_iam_policy.secrets_reader.arn
}
```

**File**: `aws/terraform/outputs.tf`

```hcl
output "cluster_id" {
  description = "EKS cluster ID"
  value       = module.eks.cluster_id
}

output "cluster_endpoint" {
  description = "Endpoint for EKS control plane"
  value       = module.eks.cluster_endpoint
}

output "cluster_security_group_id" {
  description = "Security group ID attached to the EKS cluster"
  value       = module.eks.cluster_security_group_id
}

output "cluster_oidc_issuer_url" {
  description = "OIDC provider URL for IRSA"
  value       = module.eks.oidc_provider
}

output "kubeconfig_command" {
  description = "Command to update kubeconfig"
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${var.cluster_name}"
}
```

**What Changed** (Production Improvements):

1. ✅ **Version controlled**: All infrastructure in Git
2. ✅ **Reproducible**: `terraform apply` creates identical environments
3. ✅ **Modular**: Uses community-maintained modules (vpc, eks)
4. ✅ **Multi-AZ**: High availability across 3 availability zones
5. ✅ **Cost optimized**: Single NAT gateway in dev, 3 in prod
6. ✅ **IRSA configured**: Pod-level IAM permissions (not node-wide)
7. ✅ **Control plane logs**: Enabled for debugging
8. ✅ **State management**: S3 backend with DynamoDB locking
9. ✅ **Default tags**: All resources tagged (cost tracking, compliance)

---

### Deploying the Infrastructure

**Step 1: Initialize Terraform**

```bash
cd aws/terraform

# Download providers, initialize state backend
terraform init

# Output:
# Initializing modules...
# Initializing the backend (S3)...
# Terraform has been successfully initialized!
```

**Step 2: Validate Configuration**

```bash
# Check syntax
terraform validate

# Format code (standard style)
terraform fmt -recursive

# Lint with tflint (install: brew install tflint)
tflint
```

**Step 3: Plan Changes**

```bash
# Preview what will be created
terraform plan -var="environment=dev" -out=tfplan

# Output shows:
# Plan: 52 to add, 0 to change, 0 to destroy.
#
# Resources to create:
# + aws_vpc.main
# + aws_subnet.public[0-2]
# + aws_subnet.private[0-2]
# + aws_eks_cluster.main
# + aws_eks_node_group.general
# + aws_iam_role.eks_cluster
# + ...52 total resources
```

** 4: Apply Changes**

```bash
# Create infrastructure (takes ~15 minutes)
terraform apply tfplan

# EKS cluster provisioning timeline:
# - VPC + subnets: 2 minutes
# - NAT gateways + IGW: 3 minutes
# - EKS control plane: 10 minutes
# - Node group: 5 minutes
# Total: ~20 minutes

# Output:
# Apply complete! Resources: 52 added, 0 changed, 0 destroyed.
#
# Outputs:
# cluster_endpoint = "https://ABC123.gr7.us-east-1.eks.amazonaws.com"
# cluster_id = "fintech-eks-cluster"
# kubeconfig_command = "aws eks update-kubeconfig --region us-east-1 --name fintech-eks-cluster"
```

**Step 5: Configure kubectl**

```bash
# Update kubeconfig to access cluster
aws eks update-kubeconfig --region us-east-1 --name fintech-eks-cluster

# Verify access
kubectl get nodes

# Output:
# NAME                           STATUS   ROLES    AGE   VERSION
# ip-10-0-4-123.ec2.internal     Ready    <none>   5m    v1.28.5-eks-abc123
# ip-10-0-5-234.ec2.internal     Ready    <none>   5m    v1.28.5-eks-abc123

# Check AWS Load Balancer Controller installed
kubectl get deployment -n kube-system aws-load-balancer-controller

# Output:
# NAME                           READY   UP-TO-DATE   AVAILABLE   AGE
# aws-load-balancer-controller   2/2     2            2           3m
```

---

### Diagram 6: Terraform Workflow (Excalidraw-Friendly)

```
┌─────────────────────────────────────────────────────────────────┐
│  Terraform Workflow: Developer to Production                    │
│                                                                  │
│  Step 1: Developer writes .tf files                             │
│  ┌──────────────────────────────────────┐                      │
│  │ eks.tf, vpc.tf, iam.tf               │                      │
│  │ Defines desired infrastructure       │                      │
│  └──────────────────────────────────────┘                      │
│                   ↓                                              │
│  Step 2: terraform init                                         │
│  ┌──────────────────────────────────────┐                      │
│  │ Download AWS provider plugin          │                      │
│  │ Initialize S3 backend for state       │                      │
│  └──────────────────────────────────────┘                      │
│                   ↓                                              │
│  Step 3: terraform plan                                         │
│  ┌──────────────────────────────────────┐                      │
│  │ Compare desired vs actual state       │                      │
│  │ Generate execution plan               │                      │
│  │ Output: "+52 to add, ~0 to change"   │                      │
│  └──────────────────────────────────────┘                      │
│                   ↓                                              │
│  Step 4: Code Review (Pull Request)                             │
│  ┌──────────────────────────────────────┐                      │
│  │ Team reviews terraform plan output    │                      │
│  │ Check: IAM roles least-privilege?     │                      │
│  │ Check: Cost impact acceptable?        │                      │
│  │ Check: Security groups restrictive?   │                      │
│  └──────────────────────────────────────┘                      │
│                   ↓                                              │
│  Step 5: terraform apply (after approval)                       │
│  ┌──────────────────────────────────────┐                      │
│  │ Execute changes against AWS           │                      │
│  │ Create VPC, EKS, node groups, IAM     │                      │
│  │ Update state file in S3               │                      │
│  └──────────────────────────────────────┘                      │
│                   ↓                                              │
│  Step 6: Infrastructure Ready                                   │
│  ┌──────────────────────────────────────┐                      │
│  │ EKS cluster accessible via kubectl    │                      │
│  │ kubectl get nodes → 2 nodes Ready     │                      │
│  └──────────────────────────────────────┘                      │
│                                                                  │
│  Making Changes:                                                 │
│  ┌──────────────────────────────────────┐                      │
│  │ Update variables.tf:                  │                      │
│  │ node_desired_size = 2 → 3             │                      │
│  └──────────────────────────────────────┘                      │
│                   ↓                                              │
│  terraform plan → Shows "+1 node to add"                        │
│  terraform apply → Adds 3rd node                                │
│                                                                  │
│  Destroying (cleanup):                                           │
│  terraform destroy → Deletes all resources (use with caution!)  │
└─────────────────────────────────────────────────────────────────┘
```

---

### Production Checkpoint: Cost Estimation & Optimization

**Scenario**: Estimate monthly AWS costs for EKS cluster

#### Cost Breakdown (us-east-1, as of February 2026)

```
EKS Control Plane:
  $0.10/hour × 730 hours/month = $73/month (fixed)

Worker Nodes (2 × t3.medium):
  $0.0416/hour/instance × 2 instances × 730 hours = $60.74/month

NAT Gateways (3 AZs, production):
  $0.045/hour × 3 gateways × 730 hours = $98.55/month
  Data processing: $0.045/GB (estimate 100GB/month) = $4.50/month

EBS Volumes (50GB per node × 2 nodes):
  $0.10/GB/month × 100GB = $10/month

Application Load Balancer (when provisioned):
  $0.0225/hour × 730 hours = $16.43/month
  LCU costs: ~$15/month (depends on traffic)

CloudWatch Logs (control plane + app logs):
  Ingestion: $0.50/GB (estimate 50GB/month) = $25/month
  Storage: $0.03/GB/month (retained 30 days) = $1.50/month

──────────────────────────────────────────────────
TOTAL (Development): ~$305/month

Production optimizations to add:
+ RDS PostgreSQL (db.t4g.medium): +$65/month
+ ElastiCache Redis (cache.t4g.micro): +$15/month
+ Data transfer out: +$50/month (estimate)
──────────────────────────────────────────────────
TOTAL (Production): ~$435/month
```

#### Cost Optimization Strategies

**Development Environment**:
```hcl
# Single NAT gateway (not HA, saves $197/month)
variable "single_nat_gateway" {
  default = true  # Dev only
}

# Smaller instance types
variable "node_instance_types" {
  default = ["t3.small"]  # $0.0208/hour (50% cheaper)
}

# Fewer nodes
variable "node_desired_size" {
  default = 1  # Minimum for dev
}

# Spot instances (70% discount)
eks_managed_node_groups = {
  spot = {
    instance_types = ["t3.medium", "t3a.medium"]
    capacity_type  = "SPOT"  # vs "ON_DEMAND"
  }
}

# Stop cluster nights/weekends (saves 60%)
# Use AWS Instance Scheduler or EKS node group scaling to 0
```

**Production Environment**:
```hcl
# Multi-AZ NAT (high availability, higher cost)
variable "single_nat_gateway" {
  default = false  # 3 NAT gateways
}

# Right-sized instances (monitor CPU/memory usage)
variable "node_instance_types" {
  default = ["t3.medium"]  # or m5.large for higher traffic
}

# Cluster Autoscaler (scale based on load)
variable "node_min_size" {
  default = 2  # Minimum for HA
}
variable "node_max_size" {
  default = 10  # Scale up during traffic spikes
}

# Reserved Instances (40% discount for 1-year commitment)
# Purchase through AWS Console after workload stabilizes
```

**Monitoring Costs**:
```bash
# AWS Cost Explorer (check actual spend)
aws ce get-cost-and-usage \
  --time-period Start=2026-02-01,End=2026-02-19 \
  --granularity DAILY \
  --metrics BlendedCost \
  --group-by Type=SERVICE

# Set billing alerts
aws cloudwatch put-metric-alarm \
  --alarm-name eks-cost-alert \
  --alarm-description "Alert if EKS costs exceed $500/month" \
  --metric-name EstimatedCharges \
  --threshold 500
```

---

### Production Knobs Checklist: EKS Configuration

✅ **Terraform state in S3**: With DynamoDB locking (prevents concurrent applies)  
✅ **EKS version pinned**: `cluster_version = "1.28"` (not "latest")  
✅ **Control plane logs enabled**: All 5 log types (api, audit, authenticator, etc.)  
✅ **IRSA configured**: OIDC provider enabled for pod-level IAM  
✅ **Multi-AZ deployment**: Subnets and node groups across 3 AZs  
✅ **Private subnets for nodes**: Pods not directly exposed to internet  
✅ **NAT gateways for outbound**: Nodes can pull images, access AWS APIs  
✅ **Resource tagging**: Environment, project, cost center tags on all resources  

⚠️ **Common mistake**: Exposing EKS API publicly (use VPN or bastion in production)  
⚠️ **Common mistake**: Overly permissive security groups (allow only required ports)  
⚠️ **Common mistake**: Not enabling control plane logs (can't debug issues)  

📊 **Monitor**: Node CPU/memory utilization (right-size instances)  
📊 **Monitor**: Pod pending state (insufficient node capacity)  
📊 **Monitor**: AWS costs (EC2, NAT gateway, data transfer)  

🔒 **Security**: Restrict kubectl access (IAM roles, not long-lived credentials)  
🔒 **Security**: Enable Pod Security Standards (restrict privileged pods)  
🔒 **Security**: Rotate node groups regularly (patch security vulnerabilities)  

---

### AI-Assisted Coding Plan: Terraform

#### AI-Generated (Low Risk)

**Prompt for AI**:
```
Generate Terraform configuration for AWS EKS cluster:

Requirements:
- VPC with public and private subnets in 3 AZs
- EKS cluster Kubernetes 1.28
- Managed node group with t3.medium instances
- OIDC provider for IRSA
- S3 backend for state storage
```

**What AI typically generates well**:
- Basic VPC module usage
- EKS cluster resource definition
- IAM role boilerplate

#### Human-Validated (High Risk)

**Why AI fails**:
- AI often uses deprecated modules or outdated versions
- AI forgets EKS-specific subnet tags (breaks ALB controller)
- AI generates overly permissive IAM policies
- AI doesn't configure Terraform backend (state management)
- AI uses insecure defaults (public EKS endpoint, no logs)

**Validation Checklist**:
- [ ] Verify module versions pinned (`version = "~> 5.0"`, not `version = "latest"`)
- [ ] Check subnet tags include `kubernetes.io/role/elb` (required for ALB)
- [ ] Confirm IAM policies follow least privilege (not `*` permissions)
- [ ] Validate S3 backend configured with encryption + locking
- [ ] Test `terraform plan` output (no unexpected destroys)
- [ ] Estimate costs before apply (use Infracost or AWS calculator)

#### Manual Reasoning Required

**Decision: Single NAT Gateway vs Multi-AZ**
- **Single**: Cheaper ($33/month), not highly available
- **Multi-AZ**: Expensive ($99/month), survives AZ failure
- **Trade-off**: Use single for dev, multi-AZ for prod

**Decision: Public vs Private EKS API Endpoint**
- **Public**: Easy access from anywhere (developer laptops)
- **Private**: Requires VPN/bastion, more secure
- **Hybrid**: Public with IP whitelist (compromise)

**Decision: Managed Node Groups vs Self-Managed**
- **Managed**: AWS handles updates, simpler, slightly more expensive
- **Self-managed**: Full control, more complex, cost optimized
- **Trade-off**: Use managed unless you need exotic instance types

These decisions require understanding your organization's security posture, budget constraints, and operational maturity.

---

### Failure Modes & Debugging: Terraform + EKS

#### Failure 1: Terraform State Lock Conflict

**Symptoms**:
```
Error: Error acquiring the state lock

Error message: ConditionalCheckFailedException: The conditional request failed
```

**Root Cause**:
- Two engineers run `terraform apply` simultaneously
- DynamoDB state lock prevents concurrent modifications
- Previous apply crashed, lock not released

**Debug Steps**:
1. Check who holds the lock:
   ```bash
   aws dynamodb get-item \
     --table-name terraform-state-lock \
     --key '{"LockID":{"S":"fintech-terraform-state/eks/terraform.tfstate-md5"}}'
   ```

2. Wait for other apply to finish (recommended)

3. Force unlock (dangerous, only if apply crashed):
   ```bash
   terraform force-unlock <LOCK_ID>
   # Only use if you're certain no other process is running
   ```

**Fix**:
- Implement CI/CD pipeline for Terraform (only one apply at a time)
- Use Terraform Cloud/Enterprise for better state management
- Communicate with team before manual applies

**Prevention**:
```hcl
# backend.tf - Configure lock timeout
terraform {
  backend "s3" {
    # ... other config ...
    dynamodb_table = "terraform-state-lock"
    lock_timeout   = "10m"  # Fail fast if lock held too long
  }
}
```

---

#### Failure 2: EKS Nodes Can't Join Cluster

**Symptoms**:
```
kubectl get nodes
# No nodes listed (or nodes in NotReady state)

# EKS Console shows:
# Node group status: "Create failed"
# Error: "Instances failed to join the cluster"
```

**Root Cause**:
- Node IAM role missing required policies
- Security group doesn't allow control plane → node communication
- Nodes can't reach EKS API endpoint (network misconfiguration)

**Debug Steps**:
1. Check node IAM role has required policies:
   ```bash
   aws iam list-attached-role-policies \
     --role-name fintech-eks-cluster-node-group-role
   
   # Should include:
   # - AmazonEKSWorkerNodePolicy
   # - AmazonEC2ContainerRegistryReadOnly
   # - AmazonEKS_CNI_Policy
   ```

2. Verify nodes can reach EKS API:
   ```bash
   # SSH to node (if possible) or check CloudWatch logs
   curl -k https://<EKS_CLUSTER_ENDPOINT>
   # Should return 403 (forbidden, but reachable)
   ```

3. Check security group rules:
   ```bash
   aws ec2 describe-security-groups \
     --group-ids <CLUSTER_SECURITY_GROUP_ID>
   
   # Should allow:
   # - Ingress: 443 from node security group
   # - Ingress: 10250 from cluster security group (kubelet)
   ```

**Fix**:
```hcl
# eks.tf - Ensure IAM policies attached
eks_managed_node_groups = {
  general = {
    iam_role_attach_cni_policy = true  # Required for pod networking
    # ...
  }
}
```

**Prevention**:
- Use official Terraform EKS module (handles security groups correctly)
- Always test with `terraform plan` before apply
- Monitor node group creation in EKS console during apply

---

## SECTION 5: Kubernetes Deployment & Service Discovery (20-22 minutes)

### Why This Matters in Production

**Real-World Failure Scenario**:

```
Black Friday 2025: FinTech platform under peak load
3:47 PM EST: Transaction service v2.1.5 deployed to production

Manual deployment process:
$ kubectl set image deployment/transaction-service app=transaction-service:v2.1.5
deployment.apps/transaction-service image updated

Minutes 0-2: Deployment rolling out
- New pods starting alongside old pods
- Some pods crash immediately (CrashLoopBackOff)

Minutes 2-5: Monitoring alerts
- Error rate spikes to 45%
- Customer complaints flood support channels
- Transaction failures: "Database connection refused"

Minutes 5-10: Debugging under pressure
- kubectl logs shows: "Connection to localhost:5432 refused"
- Root cause: DATABASE_HOST env var not set in new deployment
- Old config lost during manual kubectl set image

Minutes 10-15: Emergency rollback
- kubectl rollout undo deployment/transaction-service
- Service recovers, but 5,000 failed transactions
- Revenue impact: $47,000 in failed purchases
- Customer trust: Damaged

Post-mortem findings:
1. No version-controlled deployment manifests (tribal knowledge)
2. No health checks (unhealthy pods received traffic)
3. No ConfigMaps (config hardcoded in commands)
4. No readiness probes (pods received traffic before startup)
5. No deployment strategy (no gradual rollout)
```

**Cost of NOT Using Declarative Kubernetes**:
- 🐛 **Configuration drift**: Each deployment slightly different
- 🔥 **Zero documentation**: kubectl commands lost in Slack history
- ⚡ **No rollback**: Can't recreate previous state
- 📊 **No review process**: No PR reviews for deployment config
- 🚨 **Downtime**: Unhealthy pods receive production traffic

**What Kubernetes Manifests Provide**:
- Version-controlled deployments (Git history of all changes)
- Declarative desired state (YAML defines "what", not "how")
- Health checks (liveness/readiness probes)
- Zero-downtime deployments (rolling updates)
- Service discovery (DNS-based, no hardcoded IPs)
- Configuration management (ConfigMaps, Secrets)

---

### The Concept Explained: Imperative vs Declarative Deployments

**Mental Model**: Think of Kubernetes like **"Git for infrastructure state"**.

```
Imperative (Manual kubectl commands):
Engineer → kubectl run, kubectl expose → Pods/Services created
   ↓
Not reproducible, not version-controlled, error-prone

Declarative (YAML manifests):
Engineer → Write YAML → kubectl apply → Desired state achieved
   ↓
Version controlled, reproducible, auditable
```

**Kubernetes Core Concepts**:

```
Pod: Smallest deployable unit
├── 1+ containers (usually 1 in microservices)
├── Shared network namespace (localhost between containers)
├── Ephemeral (can be killed/rescheduled anytime)
└── Has IP address (changes on restart)

Deployment: Manages ReplicaSets, enables rolling updates
├── Desired replica count (3 pods for high availability)
├── Update strategy (RollingUpdate, Recreate)
├── Revision history (for rollbacks)
└── Self-healing (recreates crashed pods)

Service: Stable endpoint for pods (DNS name + virtual IP)
├── Selector matches pod labels
├── Load balances across healthy pods
├── DNS name: <service-name>.<namespace>.svc.cluster.local
└── Types: ClusterIP (internal), LoadBalancer (external)

ConfigMap: Configuration as key-value pairs
├── Injected as environment variables
├── Mounted as files (for complex config)
├── Separate from container image (same image, different config)
└── Can be updated without rebuilding images

Secret: Sensitive data (passwords, API keys)
├── Base64 encoded (not encrypted by default!)
├── Use AWS Secrets Manager + External Secrets Operator for production
└── Can be mounted as files or env vars
```

---

### Diagram 7: Kubernetes Service Discovery (Excalidraw-Friendly)

```
┌────────────────────────────────────────────────────────────────────┐
│  Kubernetes DNS-Based Service Discovery (No Eureka/Consul)         │
│                                                                     │
│  User Request Flow:                                                 │
│  ┌──────────┐         ┌──────────────────────────────────────┐   │
│  │ Internet │────────>│ AWS Application Load Balancer         │   │
│  └──────────┘         │ (Provisioned by Ingress Controller)   │   │
│                        └──────────────────────────────────────┘   │
│                                       ↓                             │
│                        ┌──────────────────────────────────────┐   │
│                        │ Kubernetes Ingress                    │   │
│                        │ Rules: /api/transactions → svc        │   │
│                        └──────────────────────────────────────┘   │
│                                       ↓                             │
│  ┌───────────────────────────────────────────────────────────────┐│
│  │ transaction-composite-service (Pod)                            ││
│  │ ┌─────────────────────────────────────────────────────────┐  ││
│  │ │ Spring Boot App                                          │  ││
│  │ │                                                           │  ││
│  │ │ Calls downstream services via DNS:                       │  ││
│  │ │                                                           │  ││
│  │ │ accountClient.getAccount(id):                            │  ││
│  │ │   → http://account-service:8080/accounts/ABC123         │  ││
│  │ │      (DNS resolves to Service ClusterIP: 10.100.50.1)   │  ││
│  │ │                                                           │  ││
│  │ │ fraudClient.checkTransaction(txn):                       │  ││
│  │ │   → http://fraud-detection:8080/fraud/check             │  ││
│  │ │      (DNS resolves to Service ClusterIP: 10.100.60.1)   │  ││
│  │ └─────────────────────────────────────────────────────────┘  ││
│  └───────────────────────────────────────────────────────────────┘│
│                                       ↓                             │
│  ┌───────────────────────────────────────────────────────────────┐│
│  │ Kubernetes Service: account-service                            ││
│  │ - Type: ClusterIP (internal only)                              ││
│  │ - Virtual IP: 10.100.50.1 (stable, never changes)             ││
│  │ - DNS: account-service.fintech.svc.cluster.local              ││
│  │ - Selector: app=account-service                                ││
│  │ - Load balances to healthy pods (readiness probe)              ││
│  └───────────────────────────────────────────────────────────────┘│
│                                       ↓                             │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │ Pods (3 replicas for high availability)                     │  │
│  │ ┌─────────────┐  ┌─────────────┐  ┌─────────────┐          │  │
│  │ │ Pod 1       │  │ Pod 2       │  │ Pod 3       │          │  │
│  │ │ IP: 10.0.4.5│  │ IP: 10.0.5.8│  │ IP: 10.0.6.3│          │  │
│  │ │ Ready ✅     │  │ Ready ✅     │  │ Not Ready ❌│          │  │
│  │ │ Receives    │  │ Receives    │  │ No traffic  │          │  │
│  │ │ traffic     │  │ traffic     │  │ (starting)  │          │  │
│  │ └─────────────┘  └─────────────┘  └─────────────┘          │  │
│  └─────────────────────────────────────────────────────────────┘  │
│                                                                     │
│  Key Insights:                                                      │
│  1. Service DNS names are stable (never change)                    │
│  2. Pod IPs are ephemeral (change on restart/reschedule)           │
│  3. Service load balances only to Ready pods (health checks)       │
│  4. No client-side load balancing needed (Kubernetes handles it)   │
│  5. No service registry (Eureka) needed (DNS built-in)             │
└────────────────────────────────────────────────────────────────────┘
```

**Why DNS-Based Discovery is Better Than Eureka**:

| Feature | Kubernetes DNS | Spring Cloud Eureka |
|---------|----------------|---------------------|
| **Setup** | ✅ Built-in (zero config) | ❌ Separate service to deploy |
| **Maintenance** | ✅ Zero (Kubernetes manages) | ❌ Eureka cluster, HA setup |
| **Client complexity** | ✅ Simple HTTP (no SDK) | ❌ Eureka client library |
| **Language agnostic** | ✅ Any language | ❌ Java-centric |
| **Failure modes** | ✅ Pods not in DNS if down | ⚠️ Stale cache, self-preservation |
| **Cloud native** | ✅ Standard in K8s | ❌ Spring-specific |

---

### Code Example 1: BAD – Imperative kubectl Commands (ClickOps)

**The Problem**: No code to show (manual commands, not documented).

**What gets run manually** (and forgotten):

```bash
# Terminal history (not version-controlled, not reproducible)

# Create deployment (where did this command come from?)
kubectl create deployment account-service \
  --image=fintech/account-service:v1.2.3 \
  --replicas=3

# Expose as service (what port? protocol?)
kubectl expose deployment account-service --port=8080

# Update image (lost track of version)
kubectl set image deployment/account-service app=account-service:v1.2.4

# Set environment variable (not documented)
kubectl set env deployment/account-service DATABASE_HOST=postgres.fintech.svc.cluster.local

# Scale replicas (why 5? who decided?)
kubectl scale deployment account-service --replicas=5

# Rollback after failure (which revision?)
kubectl rollout undo deployment/account-service

# Create configmap (what's in it?)
kubectl create configmap app-config --from-literal=LOG_LEVEL=DEBUG

# Result:
# - Configuration scattered across terminal history
# - No git history (can't see what changed, when, by whom)
# - Can't reproduce (how to rebuild from scratch?)
# - No review process (no PR approvals)
```

**Why This Fails**:
1. **Not reproducible**: Can't recreate exact configuration
2. **No version control**: Lost track of changes
3. **No review**: Changes applied directly to production
4. **Configuration drift**: Dev, staging, prod environments differ
5. **Disaster recovery**: Can't rebuild after cluster failure

---

### Code Example 2: GOOD – Declarative Kubernetes Manifests (Production-Ready)

**File Structure**:
```
k8s/
├── namespace.yaml
├── configmap.yaml
├── secret.yaml (encrypted via sealed-secrets or external-secrets)
├── account-service/
│   ├── deployment.yaml
│   ├── service.yaml
│   └── kustomization.yaml
├── transaction-service/
│   ├── deployment.yaml
│   ├── service.yaml
│   └── kustomization.yaml
└── fraud-detection/
    ├── deployment.yaml
    ├── service.yaml
    └── kustomization.yaml
```

**File**: `k8s/namespace.yaml`

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: fintech
  labels:
    name: fintech
    environment: production
```

**File**: `k8s/configmap.yaml`

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: app-config
  namespace: fintech
data:
  # Application configuration (non-sensitive)
  LOG_LEVEL: "INFO"
  SPRING_PROFILES_ACTIVE: "production"
  
  # Database connection pool
  SPRING_DATASOURCE_HIKARI_MAXIMUM_POOL_SIZE: "20"
  SPRING_DATASOURCE_HIKARI_MINIMUM_IDLE: "5"
  SPRING_DATASOURCE_HIKARI_CONNECTION_TIMEOUT: "30000"
  
  # Micrometer tracing
  MANAGEMENT_TRACING_SAMPLING_PROBABILITY: "0.1"  # 10% sampling
  MANAGEMENT_METRICS_EXPORT_PROMETHEUS_ENABLED: "true"
  
  # Service URLs (Kubernetes DNS)
  ACCOUNT_SERVICE_URL: "http://account-service.fintech.svc.cluster.local:8080"
  FRAUD_SERVICE_URL: "http://fraud-detection.fintech.svc.cluster.local:8080"
  TRANSACTION_SERVICE_URL: "http://transaction-service.fintech.svc.cluster.local:8080"
```

**File**: `k8s/account-service/deployment.yaml`

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: account-service
  namespace: fintech
  labels:
    app: account-service
    version: v1.2.5
spec:
  replicas: 3  # High availability
  
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxUnavailable: 1  # At least 2 pods always running
      maxSurge: 1        # Max 4 pods during rollout
  
  selector:
    matchLabels:
      app: account-service
  
  template:
    metadata:
      labels:
        app: account-service
        version: v1.2.5
      annotations:
        prometheus.io/scrape: "true"
        prometheus.io/port: "8080"
        prometheus.io/path: "/actuator/prometheus"
    
    spec:
      serviceAccountName: account-service  # For IRSA (AWS IAM)
      
      containers:
      - name: app
        image: 123456789012.dkr.ecr.us-east-1.amazonaws.com/account-service:v1.2.5
        imagePullPolicy: IfNotPresent
        
        ports:
        - name: http
          containerPort: 8080
          protocol: TCP
        
        env:
        - name: SPRING_PROFILES_ACTIVE
          valueFrom:
            configMapKeyRef:
              name: app-config
              key: SPRING_PROFILES_ACTIVE
        
        - name: DATABASE_HOST
          value: "postgres.fintech.svc.cluster.local"
        
        - name: DATABASE_PORT
          value: "5432"
        
        - name: DATABASE_NAME
          value: "accounts"
        
        - name: DATABASE_USERNAME
          valueFrom:
            secretKeyRef:
              name: postgres-credentials
              key: username
        
        - name: DATABASE_PASSWORD
          valueFrom:
            secretKeyRef:
              name: postgres-credentials
              key: password
        
        - name: REDIS_HOST
          value: "redis.fintech.svc.cluster.local"
        
        - name: REDIS_PORT
          value: "6379"
        
        # Java container optimizations
        - name: JAVA_TOOL_OPTIONS
          value: "-XX:+UseContainerSupport -XX:MaxRAMPercentage=75.0 -XX:+UseG1GC"
        
        envFrom:
        - configMapRef:
            name: app-config
        
        resources:
          requests:
            memory: "512Mi"
            cpu: "250m"      # 0.25 CPU cores
          limits:
            memory: "1Gi"
            cpu: "1000m"     # 1 CPU core
        
        # Liveness probe: Is the app alive? (restart if fails)
        livenessProbe:
          httpGet:
            path: /actuator/health/liveness
            port: 8080
          initialDelaySeconds: 60   # Wait 60s for app startup
          periodSeconds: 10         # Check every 10s
          timeoutSeconds: 5         # 5s timeout
          failureThreshold: 3       # Restart after 3 failures
        
        # Readiness probe: Can the app serve traffic? (remove from Service if fails)
        readinessProbe:
          httpGet:
            path: /actuator/health/readiness
            port: 8080
          initialDelaySeconds: 30   # Check after 30s
          periodSeconds: 5          # Check every 5s
          timeoutSeconds: 3         # 3s timeout
          failureThreshold: 3       # Remove from Service after 3 failures
          successThreshold: 1       # Add back after 1 success
        
        # Startup probe: Has the app finished starting? (gives more time than liveness)
        startupProbe:
          httpGet:
            path: /actuator/health/liveness
            port: 8080
          initialDelaySeconds: 0
          periodSeconds: 5
          timeoutSeconds: 3
          failureThreshold: 30      # 30 * 5s = 150s max startup time
        
        volumeMounts:
        - name: tmp
          mountPath: /tmp
      
      volumes:
      - name: tmp
        emptyDir: {}
      
      # Security context
      securityContext:
        runAsNonRoot: true
        runAsUser: 1000
        fsGroup: 1000
      
      # Pod disruption budget (prevent taking down too many pods)
      # Defined separately, but logically related
```

**File**: `k8s/account-service/service.yaml`

```yaml
apiVersion: v1
kind: Service
metadata:
  name: account-service
  namespace: fintech
  labels:
    app: account-service
spec:
  type: ClusterIP  # Internal only (not exposed to internet)
  selector:
    app: account-service
  ports:
  - name: http
    port: 8080         # Service port (what callers use)
    targetPort: 8080   # Pod port (container port)
    protocol: TCP
  
  # Session affinity (optional, for stateful services)
  # sessionAffinity: ClientIP
```

**File**: `k8s/account-service/poddisruptionbudget.yaml`

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: account-service-pdb
  namespace: fintech
spec:
  minAvailable: 2  # Always keep at least 2 pods running
  selector:
    matchLabels:
      app: account-service
  
  # Alternative: maxUnavailable: 1 (at most 1 pod down)
```

**Spring Boot Health Endpoint Configuration**:

**File**: `account-service/src/main/resources/application.yml`

```yaml
management:
  endpoints:
    web:
      exposure:
        include: health,info,prometheus,metrics
  
  endpoint:
    health:
      probes:
        enabled: true  # Enable liveness/readiness endpoints
      show-details: when-authorized
  
  health:
    livenessState:
      enabled: true
    readinessState:
      enabled: true
  
  # Readiness checks
  readinessstate:
    indicator:
      # Include database connectivity in readiness
      include: db,redis
  
  # Liveness checks
  livenessstate:
    indicator:
      # Don't include database in liveness (avoid restart loops)
      exclude: db

spring:
  lifecycle:
    timeout-per-shutdown-phase: 30s  # Graceful shutdown
  
  datasource:
    url: jdbc:postgresql://${DATABASE_HOST}:${DATABASE_PORT}/${DATABASE_NAME}
    username: ${DATABASE_USERNAME}
    password: ${DATABASE_PASSWORD}
```

**Deploying**:

```bash
# Apply all manifests
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/account-service/

# Watch rollout
kubectl rollout status deployment/account-service -n fintech

# Output:
# Waiting for deployment "account-service" rollout to finish: 1 of 3 updated replicas are available...
# Waiting for deployment "account-service" rollout to finish: 2 of 3 updated replicas are available...
# deployment "account-service" successfully rolled out

# Verify pods running
kubectl get pods -n fintech -l app=account-service

# Output:
# NAME                               READY   STATUS    RESTARTS   AGE
# account-service-7d9f8b6c5d-8xk2p   1/1     Running   0          2m
# account-service-7d9f8b6c5d-9vl3q   1/1     Running   0          2m
# account-service-7d9f8b6c5d-k4m8r   1/1     Running   0          2m

# Check service endpoints
kubectl get endpoints account-service -n fintech

# Output:
# NAME              ENDPOINTS                                      AGE
# account-service   10.0.4.5:8080,10.0.5.8:8080,10.0.6.3:8080     2m

# Test DNS resolution from another pod
kubectl run -it --rm debug --image=busybox -n fintech -- nslookup account-service

# Output:
# Server:    10.100.0.10
# Address 1: 10.100.0.10 kube-dns.kube-system.svc.cluster.local
#
# Name:      account-service
# Address 1: 10.100.50.1 account-service.fintech.svc.cluster.local
```

**What Changed** (Production Improvements):

1. ✅ **Version controlled**: All manifests in Git (PR reviews required)
2. ✅ **Declarative**: `kubectl apply` idempotent (safe to rerun)
3. ✅ **Health checks**: Liveness (restart), readiness (traffic), startup (grace)
4. ✅ **Rolling updates**: Zero downtime (maxUnavailable: 1)
5. ✅ **Resource limits**: CPU/memory requests and limits (prevent node exhaustion)
6. ✅ **ConfigMap injection**: Configuration separate from image
7. ✅ **Secrets management**: Database credentials from Secrets
8. ✅ **Service discovery**: DNS-based (no hardcoded IPs)
9. ✅ **Pod disruption budget**: Prevent too many pods down during maintenance

---

### Diagram 8: Kubernetes Rolling Update (Excalidraw-Friendly)

```
┌────────────────────────────────────────────────────────────────────┐
│  Rolling Update Strategy (Zero Downtime)                            │
│                                                                     │
│  Initial State: 3 replicas running v1.2.4                           │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐                │
│  │ Pod 1       │  │ Pod 2       │  │ Pod 3       │                │
│  │ v1.2.4      │  │ v1.2.4      │  │ v1.2.4      │                │
│  │ Ready ✅     │  │ Ready ✅     │  │ Ready ✅     │                │
│  └─────────────┘  └─────────────┘  └─────────────┘                │
│         ↑                 ↑                 ↑                        │
│         └─────────────────┴─────────────────┘                      │
│              Service routes traffic here                            │
│                                                                     │
│  ────────────────────────────────────────────────────────────────  │
│  Step 1: Create new pod with v1.2.5                                 │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌──────────┐ │
│  │ Pod 1       │  │ Pod 2       │  │ Pod 3       │  │ Pod 4    │ │
│  │ v1.2.4      │  │ v1.2.4      │  │ v1.2.4      │  │ v1.2.5   │ │
│  │ Ready ✅     │  │ Ready ✅     │  │ Ready ✅     │  │ Starting │ │
│  └─────────────┘  └─────────────┘  └─────────────┘  └──────────┘ │
│         ↑                 ↑                 ↑              ❌        │
│         └─────────────────┴─────────────────┘     No traffic yet  │
│                                                                     │
│  ────────────────────────────────────────────────────────────────  │
│  Step 2: Wait for readiness probe (Pod 4 now Ready)                │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌──────────┐ │
│  │ Pod 1       │  │ Pod 2       │  │ Pod 3       │  │ Pod 4    │ │
│  │ v1.2.4      │  │ v1.2.4      │  │ v1.2.4      │  │ v1.2.5   │ │
│  │ Ready ✅     │  │ Ready ✅     │  │ Ready ✅     │  │ Ready ✅  │ │
│  └─────────────┘  └─────────────┘  └─────────────┘  └──────────┘ │
│         ↑                 ↑                 ↑              ↑        │
│         └─────────────────┴─────────────────┴──────────────┘      │
│                  Service routes to all 4 pods                      │
│                                                                     │
│  ────────────────────────────────────────────────────────────────  │
│  Step 3: Terminate Pod 1 (old version)                             │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌──────────┐ │
│  │ Pod 1       │  │ Pod 2       │  │ Pod 3       │  │ Pod 4    │ │
│  │ v1.2.4      │  │ v1.2.4      │  │ v1.2.4      │  │ v1.2.5   │ │
│  │ Terminating │  │ Ready ✅     │  │ Ready ✅     │  │ Ready ✅  │ │
│  └─────────────┘  └─────────────┘  └─────────────┘  └──────────┘ │
│         ❌                ↑                 ↑              ↑        │
│    No traffic      └─────────────────┴──────────────┘            │
│                                                                     │
│  ────────────────────────────────────────────────────────────────  │
│  Step 4-5: Repeat (create Pod 5, wait, terminate Pod 2)            │
│  ┌─────────────┐  ┌─────────────┐  ┌──────────┐                  │
│  │ Pod 3       │  │ Pod 4       │  │ Pod 5    │                  │
│  │ v1.2.4      │  │ v1.2.5      │  │ v1.2.5   │                  │
│  │ Ready ✅     │  │ Ready ✅     │  │ Ready ✅  │                  │
│  └─────────────┘  └─────────────┘  └──────────┘                  │
│         ↑                 ↑              ↑                          │
│         └─────────────────┴──────────────┘                        │
│                                                                     │
│  ────────────────────────────────────────────────────────────────  │
│  Final State: All 3 replicas running v1.2.5                         │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐                │
│  │ Pod 4       │  │ Pod 5       │  │ Pod 6       │                │
│  │ v1.2.5      │  │ v1.2.5      │  │ v1.2.5      │                │
│  │ Ready ✅     │  │ Ready ✅     │  │ Ready ✅     │                │
│  └─────────────┘  └─────────────┘  └─────────────┘                │
│         ↑                 ↑                 ↑                        │
│         └─────────────────┴─────────────────┘                      │
│              Zero downtime achieved!                                │
│                                                                     │
│  Key Configuration (deployment.yaml):                               │
│  strategy:                                                          │
│    rollingUpdate:                                                   │
│      maxUnavailable: 1  ← At least 2 pods always serving traffic   │
│      maxSurge: 1        ← At most 4 pods during rollout            │
└────────────────────────────────────────────────────────────────────┘
```

---

### Production Checkpoint: Service-to-Service Communication

**Scenario**: Transaction-composite-service calls account-service

**Step 1: Configure RestClient with Service DNS Name**

```java
@Configuration
public class RestClientConfig {
    
    @Bean
    public RestClient accountServiceClient(
            @Value("${account.service.url}") String baseUrl) {
        
        return RestClient.builder()
                .baseUrl(baseUrl)  // http://account-service.fintech.svc.cluster.local:8080
                .requestInterceptor((request, body, execution) -> {
                    // Add tracing headers (Micrometer propagation)
                    return execution.execute(request, body);
                })
                .build();
    }
}
```

**Step 2: Use RestClient in Service**

```java
@Service
public class TransactionCompositeService {
    
    private final RestClient accountServiceClient;
    
    public TransactionCompositeService(RestClient accountServiceClient) {
        this.accountServiceClient = accountServiceClient;
    }
    
    public TransactionResponse createTransaction(TransactionRequest request) {
        // Call account-service via Kubernetes DNS
        AccountResponse account = accountServiceClient.get()
                .uri("/accounts/{id}", request.accountId())
                .retrieve()
                .body(AccountResponse.class);
        
        // Validate account balance, create transaction, etc.
        // ...
        
        return new TransactionResponse(/* ... */);
    }
}
```

**Step 3: ConfigMap Configuration**

```yaml
# k8s/configmap.yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: app-config
  namespace: fintech
data:
  # Service URLs use Kubernetes DNS (format: <service-name>.<namespace>.svc.cluster.local)
  ACCOUNT_SERVICE_URL: "http://account-service.fintech.svc.cluster.local:8080"
  FRAUD_SERVICE_URL: "http://fraud-detection.fintech.svc.cluster.local:8080"
  
  # Can also use short form (within same namespace)
  # ACCOUNT_SERVICE_URL: "http://account-service:8080"
```

**What Happens Under the Hood**:

```
1. Application makes request:
   GET http://account-service.fintech.svc.cluster.local:8080/accounts/ABC123

2. Kubernetes DNS resolves:
   account-service.fintech.svc.cluster.local → 10.100.50.1 (Service ClusterIP)

3. Service load balances to healthy pod:
   10.100.50.1 → 10.0.4.5:8080 (Pod IP, selected via round-robin)

4. Pod responds, traffic flows back

5. Next request load balances to different pod:
   10.100.50.1 → 10.0.5.8:8080 (different Pod IP)
```

**Production Considerations**:

✅ **Use Service DNS names**: Never hardcode Pod IPs (they change)  
✅ **Include namespace in DNS**: `account-service.fintech.svc.cluster.local` (explicit)  
✅ **Configure timeouts**: RestClient with read/connect timeouts  
✅ **Add retries**: Use Resilience4j (covered in Session 5+6)  
✅ **Trace requests**: Micrometer tracing propagates across services  

---

### Production Knobs Checklist: Kubernetes Deployments

✅ **Replicas ≥ 3**: High availability (survives pod/node failures)  
✅ **Resource requests/limits**: CPU and memory (prevents node exhaustion)  
✅ **Liveness probe**: Restarts unhealthy containers  
✅ **Readiness probe**: Removes unready pods from Service  
✅ **Startup probe**: Gives slow apps time to start (150s+)  
✅ **Rolling update strategy**: maxUnavailable: 1 (zero downtime)  
✅ **PodDisruptionBudget**: Protect against draining all pods  
✅ **Service type ClusterIP**: Internal services (not LoadBalancer)  
✅ **ConfigMap for config**: Separate code from configuration  
✅ **Secrets for credentials**: Never hardcode passwords  

⚠️ **Common mistake**: No readiness probe (unhealthy pods receive traffic)  
⚠️ **Common mistake**: Resource limits too low (pods OOMKilled)  
⚠️ **Common mistake**: Liveness probe includes DB check (restart loops)  
⚠️ **Common mistake**: Hardcoded IPs instead of DNS names  

📊 **Monitor**: Pod restart count (high = app instability)  
📊 **Monitor**: Pod CPU/memory usage (right-size requests/limits)  
📊 **Monitor**: Deployment rollout duration (should be < 5 minutes)  

🔒 **Security**: Run as non-root user (securityContext.runAsUser)  
🔒 **Security**: Read-only root filesystem (where possible)  
🔒 **Security**: Use IRSA for AWS permissions (not access keys)  

---

### AI-Assisted Coding Plan: Kubernetes Manifests

#### AI-Generated (Low Risk)

**Prompt for AI**:
```
Generate Kubernetes Deployment and Service manifests for a Spring Boot microservice:

Requirements:
- Service name: account-service
- Container image: account-service:v1.2.5
- Port 8080
- 3 replicas
- Health checks on /actuator/health
- ConfigMap for environment variables
- Resource requests: 512Mi memory, 250m CPU
```

**What AI typically generates well**:
- Basic Deployment structure
- Service with ClusterIP
- Simple health probes
- Resource requests/limits

#### Human-Validated (High Risk)

**Why AI fails**:
- AI forgets startup probe (liveness probe kills slow-starting apps)
- AI uses incorrect health check paths (/health vs /actuator/health/liveness)
- AI sets resource limits too low (causes OOMKilled)
- AI forgets rollingUpdate strategy (all pods restart at once)
- AI doesn't configure graceful shutdown
- AI uses Secrets as plain text (should use external-secrets-operator)

**Validation Checklist**:
- [ ] Verify 3 probes: liveness, readiness, startup (not just liveness)
- [ ] Check health paths match Spring Boot Actuator endpoints
- [ ] Confirm resource requests < limits (requests for scheduling, limits for enforcement)
- [ ] Test rolling update: `kubectl rollout restart` should be zero-downtime
- [ ] Validate graceful shutdown: `kubectl delete pod` waits for SIGTERM
- [ ] Load test: Does app handle production traffic with these resources?

#### Manual Reasoning Required

**Decision: Readiness vs Liveness Probe Content**
- **Readiness**: Should include database connectivity (don't route traffic if DB down)
- **Liveness**: Should NOT include database (avoid restart loop if DB temporarily down)
- **Trade-off**: Liveness checks only app health, readiness checks dependencies

**Decision: Resource Requests vs Limits**
- **Requests = Limits**: Guaranteed QoS (best for production critical services)
- **Requests < Limits**: Burstable QoS (cheaper, can use idle node capacity)
- **No limits**: Best-effort (not recommended for production)

**Decision: Rolling Update Speed**
- **Fast**: maxUnavailable: 33%, maxSurge: 100% (risky, faster rollout)
- **Safe**: maxUnavailable: 0, maxSurge: 1 (slower, zero unavailability)
- **Balanced**: maxUnavailable: 1, maxSurge: 1 (recommended for 3+ replicas)

These decisions require understanding your app's startup time, traffic patterns, and tolerance for risk.

---

### Failure Modes & Debugging: Kubernetes Pods

#### Failure 1: CrashLoopBackOff (Pod Keeps Restarting)

**Symptoms**:
```bash
kubectl get pods -n fintech

# Output:
# NAME                               READY   STATUS             RESTARTS   AGE
# account-service-7d9f8b6c5d-8xk2p   0/1     CrashLoopBackOff   5          3m
```

**Root Cause Options**:
1. App crashes on startup (exception in main method)
2. Liveness probe fails immediately
3. OOMKilled (out of memory)
4. Missing environment variable
5. Can't connect to database

**Debug Steps**:

1. Check pod logs:
   ```bash
   kubectl logs account-service-7d9f8b6c5d-8xk2p -n fintech
   
   # Output:
   # Error: Could not find or load main class com.fintech.AccountServiceApplication
   # Caused by: java.lang.ClassNotFoundException: com.fintech.AccountServiceApplication
   ```

2. Check previous container logs (if restarted):
   ```bash
   kubectl logs account-service-7d9f8b6c5d-8xk2p -n fintech --previous
   
   # Output:
   # Exception in thread "main" java.lang.OutOfMemoryError: Java heap space
   ```

3. Describe pod for events:
   ```bash
   kubectl describe pod account-service-7d9f8b6c5d-8xk2p -n fintech
   
   # Events:
   # Warning  BackOff    3m   kubelet   Back-off restarting failed container
   # Warning  Failed     2m   kubelet   Error: OOMKilled
   ```

4. Check resource limits:
   ```bash
   kubectl get pod account-service-7d9f8b6c5d-8xk2p -n fintech -o jsonpath='{.spec.containers[0].resources}'
   
   # Output:
   # {"limits":{"cpu":"1","memory":"512Mi"},"requests":{"cpu":"250m","memory":"512Mi"}}
   ```

**Fix for OOMKilled**:
```yaml
# deployment.yaml - Increase memory limit
resources:
  requests:
    memory: "1Gi"   # Was 512Mi
    cpu: "250m"
  limits:
    memory: "2Gi"   # Was 512Mi (doubled)
    cpu: "1000m"

# Also tune JVM:
env:
- name: JAVA_TOOL_OPTIONS
  value: "-XX:MaxRAMPercentage=75.0 -XX:+UseContainerSupport"
```

**Fix for Missing Class**:
```dockerfile
# Dockerfile - Ensure JAR built correctly
FROM eclipse-temurin:21-jre-alpine
ARG JAR_FILE=target/*.jar
COPY ${JAR_FILE} app.jar
ENTRYPOINT ["java", "-jar", "/app.jar"]
```

**Prevention**:
- Test image locally: `docker run account-service:v1.2.5`
- Load test with realistic traffic (find memory requirements)
- Set resource limits based on actual usage (not guesses)
- Monitor resource usage in production (kubectl top pods)

---

#### Failure 2: ImagePullBackOff (Can't Pull Container Image)

**Symptoms**:
```bash
kubectl get pods -n fintech

# Output:
# NAME                               READY   STATUS             RESTARTS   AGE
# account-service-7d9f8b6c5d-8xk2p   0/1     ImagePullBackOff   0          2m
```

**Root Cause Options**:
1. Image doesn't exist in registry
2. Image tag typo in deployment.yaml
3. No permission to pull from private registry (ECR authentication)
4. Registry is down or unreachable

**Debug Steps**:

1. Describe pod:
   ```bash
   kubectl describe pod account-service-7d9f8b6c5d-8xk2p -n fintech
   
   # Events:
   # Warning  Failed     2m   kubelet   Failed to pull image "123456789012.dkr.ecr.us-east-1.amazonaws.com/account-service:v1.2.5"
   # Warning  Failed     2m   kubelet   Error: ErrImagePull
   # Normal   BackOff    1m   kubelet   Back-off pulling image "..."
   ```

2. Check image exists in ECR:
   ```bash
   aws ecr describe-images \
     --repository-name account-service \
     --image-ids imageTag=v1.2.5 \
     --region us-east-1
   
   # Output:
   # An error occurred (ImageNotFoundException) when calling the DescribeImages operation
   ```

3. Check ECR authentication:
   ```bash
   # Verify EKS node role has ECR pull permissions
   aws iam get-role-policy \
     --role-name fintech-eks-cluster-node-group-role \
     --policy-name ECR-Read
   ```

**Fix for Missing Image**:
```bash
# Build and push image to ECR
docker build -t account-service:v1.2.5 .

# Authenticate to ECR
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin 123456789012.dkr.ecr.us-east-1.amazonaws.com

# Tag and push
docker tag account-service:v1.2.5 123456789012.dkr.ecr.us-east-1.amazonaws.com/account-service:v1.2.5
docker push 123456789012.dkr.ecr.us-east-1.amazonaws.com/account-service:v1.2.5
```

**Fix for ECR Permissions**:
```hcl
# terraform/iam.tf - Attach ECR policy to node role
resource "aws_iam_role_policy_attachment" "node_ecr_policy" {
  role       = module.eks.eks_managed_node_groups["general"].iam_role_name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}
```

**Prevention**:
- Use CI/CD pipeline to build/push images (GitHub Actions, GitLab CI)
- Tag images with Git SHA (traceable): `v1.2.5-abc123def`
- Verify image exists before deploying: `docker pull <image>`
- Monitor ECR authentication expiry (refresh tokens)

---

## SECTION 6: Production Validation & Closing (13-15 minutes)

### Production Validation Checklist

**After deploying to EKS, validate systematically**:

#### 1. Infrastructure Validation (Terraform)

```bash
# Verify EKS cluster accessible
aws eks update-kubeconfig --region us-east-1 --name fintech-eks-cluster
kubectl cluster-info

# Output:
# Kubernetes control plane is running at https://ABC123.gr7.us-east-1.eks.amazonaws.com
# CoreDNS is running at https://ABC123.gr7.us-east-1.eks.amazonaws.com/api/v1/namespaces/kube-system/services/kube-dns:dns/proxy

# Check nodes healthy
kubectl get nodes

# Output (all should be Ready):
# NAME                         STATUS   ROLES    AGE   VERSION
# ip-10-0-4-123.ec2.internal   Ready    <none>   15m   v1.28.5-eks-abc123
# ip-10-0-5-234.ec2.internal   Ready    <none>   15m   v1.28.5-eks-abc123

# Verify AWS Load Balancer Controller running
kubectl get deployment -n kube-system aws-load-balancer-controller

# Check CoreDNS (service discovery won't work without it)
kubectl get pods -n kube-system -l k8s-app=kube-dns
```

#### 2. Application Deployment Validation

```bash
# Check all pods running
kubectl get pods -n fintech

# Expected output (all Running):
# NAME                                         READY   STATUS    RESTARTS   AGE
# account-service-7d9f8b6c5d-8xk2p             1/1     Running   0          5m
# account-service-7d9f8b6c5d-9vl3q             1/1     Running   0          5m
# account-service-7d9f8b6c5d-k4m8r             1/1     Running   0          5m
# transaction-service-6f8d7c5b4a-3nm9p         1/1     Running   0          5m
# fraud-detection-5g9e8d6c2b-7pl4k             1/1     Running   0          5m

# Check Services have endpoints
kubectl get endpoints -n fintech

# Each service should have 3 pod IPs:
# NAME                  ENDPOINTS                                     AGE
# account-service       10.0.4.5:8080,10.0.5.8:8080,10.0.6.3:8080    5m
# transaction-service   10.0.4.6:8080,10.0.5.9:8080,10.0.6.4:8080    5m

# Check logs for startup errors
kubectl logs -n fintech -l app=account-service --tail=50

# Should see:
# Started AccountServiceApplication in 45.234 seconds
```

#### 3. Service Discovery Validation

```bash
# Test DNS resolution from a debug pod
kubectl run -it --rm debug --image=busybox -n fintech -- sh

# Inside pod:
nslookup account-service
# Should resolve to Service ClusterIP

wget -O- http://account-service:8080/actuator/health
# Should return: {"status":"UP"}

exit
```

#### 4. Health Check Validation

```bash
# Check readiness probe status
kubectl get pods -n fintech -l app=account-service -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.status.conditions[?(@.type=="Ready")].status}{"\n"}{end}'

# Output (all should be True):
# account-service-7d9f8b6c5d-8xk2p   True
# account-service-7d9f8b6c5d-9vl3q   True
# account-service-7d9f8b6c5d-k4m8r   True

# Test health endpoint directly
kubectl port-forward -n fintech svc/account-service 8080:8080

# In another terminal:
curl http://localhost:8080/actuator/health/liveness
# {"status":"UP"}

curl http://localhost:8080/actuator/health/readiness
# {"status":"UP","components":{"db":{"status":"UP"},"redis":{"status":"UP"}}}
```

#### 5. API Contract Validation (OpenAPI)

```bash
# Access OpenAPI spec
kubectl port-forward -n fintech svc/account-service 8080:8080

curl http://localhost:8080/v3/api-docs | jq .

# Verify Swagger UI accessible
open http://localhost:8080/swagger-ui.html

# Test an endpoint
curl http://localhost:8080/accounts/ACC1234567890
# Should return account JSON
```

#### 6. Resource Usage Validation

```bash
# Check pod resource usage
kubectl top pods -n fintech

# Output:
# NAME                                         CPU(cores)   MEMORY(bytes)
# account-service-7d9f8b6c5d-8xk2p             150m         650Mi
# transaction-service-6f8d7c5b4a-3nm9p         200m         800Mi

# Compare to limits (should be well below)
# If consistently near limits, increase resource allocations

# Check node resource usage
kubectl top nodes

# Output:
# NAME                         CPU(cores)   CPU%   MEMORY(bytes)   MEMORY%
# ip-10-0-4-123.ec2.internal   450m         22%    2.5Gi           40%
```

#### 7. End-to-End API Test

```bash
# Create test transaction (via composite service)
kubectl port-forward -n fintech svc/transaction-composite-service 8080:8080

curl -X POST http://localhost:8080/api/transactions \
  -H "Content-Type: application/json" \
  -d '{
    "accountId": "ACC1234567890",
    "amount": 100.00,
    "currency": "USD",
    "description": "Test transaction"
  }'

# Expected response:
# {
#   "transactionId": "TXN9876543210",
#   "status": "APPROVED",
#   "accountBalance": 1500.00
# }

# Verify in logs (distributed tracing)
kubectl logs -n fintech -l app=transaction-composite-service --tail=20
kubectl logs -n fintech -l app=account-service --tail=20
kubectl logs -n fintech -l app=fraud-detection --tail=20

# Should see correlated trace IDs across all services
```

---

### What We've Accomplished (Session Recap - 90 minutes)

**Opening Context (5-7 minutes)**:
- Production incident: Trust gap in microservices (PROD ≠ TEST)
- Cost of inconsistent contracts, H2 vs PostgreSQL, manual deployments

**Section 1: OpenAPI Machine-Readable Contracts (18-20 minutes)**:
✅ Code-first vs contract-first OpenAPI generation  
✅ Client code generation (openapi-generator, type safety)  
✅ Schema evolution strategies (versioning, non-breaking changes)  
✅ Production knobs: Examples, validation, error responses  
✅ Failure modes: Contract drift, breaking changes  

**Section 2: Testcontainers for Real Database Testing (18-20 minutes)**:
✅ H2 mismatch dangers (JSONB, arrays, stored procedures)  
✅ Testcontainers with PostgreSQL + Redis  
✅ Singleton pattern (39% faster test execution)  
✅ CI/CD optimization (parallel execution, Docker layer caching)  
✅ Failure modes: Container startup timeout, port conflicts  

**Section 3: AWS EKS Provisioning with Terraform (15-18 minutes)**:
✅ Infrastructure as Code vs manual AWS Console (ClickOps)  
✅ Complete Terraform setup (VPC, EKS, IAM, IRSA)  
✅ Multi-AZ high availability architecture  
✅ Cost estimation and optimization strategies  
✅ Failure modes: State lock conflicts, node join failures  

**Section 4: Kubernetes Deployment & Service Discovery (20-22 minutes)**:
✅ Declarative manifests vs imperative kubectl  
✅ DNS-based service discovery (no Eureka needed)  
✅ Health probes (liveness, readiness, startup)  
✅ Rolling updates (zero-downtime deployments)  
✅ ConfigMaps and Secrets management  
✅ Failure modes: CrashLoopBackOff, ImagePullBackOff  

**Section 5: Production Validation (8-10 minutes)**:
✅ Systematic validation checklist (infrastructure → app → APIs)  
✅ Health check testing  
✅ Resource usage monitoring  
✅ End-to-end transaction verification  

---

### Key Takeaways (What Senior Engineers Should Remember)

1. **Contracts are critical**: OpenAPI specs prevent integration failures
   - Code-first for rapid iteration, contract-first for stable APIs
   - Generate clients automatically (never manually sync)

2. **Test with real databases**: H2 is NOT PostgreSQL
   - Testcontainers singleton pattern (fast tests, real behavior)
   - Validate PostgreSQL-specific features (JSONB, arrays, CTEs)

3. **Infrastructure as Code is non-negotiable**:
   - Terraform for reproducible, version-controlled infrastructure
   - Never manually provision production (ClickOps leads to drift)

4. **Kubernetes is the orchestrator, not the application**:
   - Declarative manifests in Git (kubectl apply, not kubectl run)
   - DNS-based service discovery (no client-side load balancing)
   - Health probes prevent unhealthy pods from receiving traffic

5. **Production validation is systematic**:
   - Test each layer (infrastructure → pods → services → APIs)
   - Monitor resource usage (right-size before load hits)
   - End-to-end tests verify complete system integration

---

### What We Didn't Cover (Preview of Next Sessions)

**Session 5+6: Ingress, Resilience & Observability (Next 90 min)**:
- **Kubernetes Ingress**: AWS ALB Ingress Controller, path-based routing
- **Resilience4j**: Circuit breakers, rate limiters, retries, bulkheads
- **Distributed Tracing**: Micrometer Tracing, Zipkin, trace propagation
- **Metrics**: Prometheus, Grafana dashboards, RED method
- **Logging**: Structured logging, CloudWatch Logs Insights

**Session 7+8: Security & Advanced Patterns**:
- **OAuth 2.0 / JWT**: Spring Security with Keycloak
- **Secrets Management**: External Secrets Operator, AWS Secrets Manager
- **Service Mesh**: Istio basics (mTLS, traffic splitting)
- **GitOps**: ArgoCD for declarative deployments

**Session 9+10: Event-Driven Architecture**:
- **Kafka/SNS+SQS**: Asynchronous communication patterns
- **Transactional Outbox**: Reliable event publishing
- **Saga Pattern**: Distributed transactions across microservices
- **CQRS**: Command Query Responsibility Segregation

---

### Resources & Further Reading

**Official Documentation**:
- Spring Boot 3.2+ Docs: https://docs.spring.io/spring-boot/docs/current/reference/html/
- OpenAPI Specification 3.1: https://spec.openapis.org/oas/v3.1.0
- Testcontainers: https://testcontainers.com/
- Terraform AWS Provider: https://registry.terraform.io/providers/hashicorp/aws/latest/docs
- Kubernetes Documentation: https://kubernetes.io/docs/

**Books (2026-Relevant)**:
- *Microservices Patterns* by Chris Richardson (event-driven, sagas)
- *Production Kubernetes* by Josh Rosso et al. (operations, security)
- *Terraform: Up & Running* by Yevgeniy Brikman (3rd edition)

**GitHub Repositories** (for reference implementations):
- Spring Petclinic Microservices: https://github.com/spring-petclinic/spring-petclinic-microservices
- AWS EKS Blueprints: https://github.com/aws-ia/terraform-aws-eks-blueprints

**Tools to Explore**:
- **k9s**: Terminal-based Kubernetes dashboard (`brew install k9s`)
- **Lens**: Kubernetes IDE (https://k8slens.dev/)
- **Infracost**: Terraform cost estimation (https://www.infracost.io/)
- **kubectx/kubens**: Fast Kubernetes context/namespace switching

---

### Closing Thoughts

**What makes this different from 2020-era Spring Cloud?**

| Legacy (2020) | Modern (2026) |
|---------------|---------------|
| Eureka for service discovery | Kubernetes DNS (built-in) |
| Spring Cloud Config | Kubernetes ConfigMaps |
| Hystrix circuit breaker | Resilience4j (Hystrix deprecated) |
| Sleuth + Zipkin | Micrometer Tracing (OpenTelemetry) |
| Manual Docker Compose | Kubernetes orchestrated containers |
| Zuul API Gateway | Kubernetes Ingress + Spring Cloud Gateway |

**The AI-Era Mindset**:
- AI generates boilerplate (Dockerfiles, YAML manifests)
- Humans validate trade-offs (resource limits, health probe tuning)
- Humans reason about failure modes (what breaks under load?)
- Humans architect resilience (circuit breakers, retries, timeouts)

**Production-Ready Microservices Require**:
✅ Machine-readable contracts (OpenAPI)  
✅ Real database testing (Testcontainers)  
✅ Reproducible infrastructure (Terraform)  
✅ Orchestrated deployments (Kubernetes)  
✅ Systematic validation (health checks, resource usage, APIs)  

**Your Challenge**: Take ONE concept from today, implement it in your project this week.
- Generate OpenAPI spec for your REST API
- Add Testcontainers to one integration test
- Write Terraform for a VPC
- Convert one kubectl command to a YAML manifest
- Add readiness/liveness probes to your Deployment

Small steps, consistently applied, lead to production-ready systems.

---

**Next Session**: Kubernetes Ingress, Resilience4j Circuit Breakers, and Distributed Tracing with Micrometer. See you in Session 5+6!

---

## End of Session 3+4 Combined (90 minutes)

**Total Content Breakdown**:
- Opening: 5-7 minutes
- OpenAPI: 18-20 minutes
- Testcontainers: 18-20 minutes
- AWS EKS Terraform: 15-18 minutes
- Kubernetes Deployment: 20-22 minutes
- Validation & Closing: 13-15 minutes
- **Total: ~90 minutes**






