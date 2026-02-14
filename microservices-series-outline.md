# Microservices with Spring Boot 3 & Spring Cloud - Series Outline Blueprint

---

## A) SERIES NORTH STAR

### Why This Series Matters for Senior Engineers

Modern production systems demand more than fluency in Spring Boot REST APIs and database access. As a senior or principal engineer, you're accountable for *system-level* resilience, observability, deployment automation, and operational excellence across distributed microservice landscapes. This series bridges the gap between building isolated Spring Boot applications and operating a production-grade microservices ecosystem with Spring Cloud and Kubernetes. You'll learn to reason about failure modes, design for graceful degradation, implement distributed tracing and centralized logging, automate system-level testing, and make informed tradeoffs between Spring Cloud runtime patterns and Kubernetes-native primitives. By the end, you'll architect, deploy, and operate resilient microservice systems that survive partial failures, scale horizontally, provide deep observability, and support zero-downtime deployments with service meshes—skills that define principal-level engineering impact.

### Skills Outcomes (Mapped to Real-World Responsibilities)

**Resilience Engineering**
- Design circuit breakers, bulkheads, and retry policies with Resilience4j for real failure scenarios
- Implement cascading failure prevention across service call chains
- Configure health probes (liveness/readiness) for safe rolling updates and autoscaling decisions
- Inject faults systematically (chaos engineering mindset) to validate system behavior under degradation

**Observability & Operational Excellence**
- Implement distributed tracing with Micrometer Tracing + Zipkin to diagnose latency across 10+ microservices
- Build centralized logging pipelines (EFK) with structured logs and correlation IDs for incident response
- Design Prometheus metrics + Grafana dashboards for SLIs (latency, error rate, saturation) and alerting
- Use circuit breaker state metrics to trigger operational alerts before user impact

**Cloud-Native Delivery & Deployment**
- Containerize microservices with layered Docker images optimized for build caching and security scanning
- Automate system-level integration tests with Docker Compose + Testcontainers for CI/CD pipelines
- Deploy microservices to Kubernetes with Helm charts, managing ConfigMaps, Secrets, resource limits, and HPA
- Implement blue-green and canary deployment strategies using Istio traffic routing

**Architectural Decision-Making**
- Evaluate Spring Cloud Gateway vs Kubernetes Ingress + service mesh for edge routing and security
- Decide when to use Spring Cloud Config Server vs Kubernetes ConfigMaps/Secrets for configuration management
- Choose between synchronous REST calls vs asynchronous event-driven patterns for inter-service communication
- Assess GraalVM native compilation tradeoffs (startup time, memory footprint) for cost optimization vs development velocity

**Service Mesh & Advanced Traffic Management**
- Configure Istio sidecars for automatic mTLS, retry policies, and timeout enforcement without code changes
- Implement progressive traffic shifting for safe rollouts with real-time error rate monitoring
- Use Istio's observability features (service graph, telemetry) to replace custom instrumentation
- Debug service mesh configuration issues (virtual services, destination rules) using `istioctl` and Kiali

---

## B) REFERENCE SYSTEM & REPO STRATEGY

### Reference Microservice System: "ProductCatalog Platform"

**System Overview**
A cloud-native e-commerce product catalog platform on AWS EKS demonstrating real-world microservices patterns. The system evolves from Docker Compose local development through AWS Kubernetes deployment to full service mesh observability with Istio.

**Core Microservices (Baseline)**
1. **product-service** - Product catalog management (Amazon RDS PostgreSQL or DocumentDB)
2. **recommendation-service** - Product recommendations engine (uses product-service)
3. **review-service** - Customer reviews and ratings (Amazon RDS PostgreSQL)
4. **product-composite-service** - Aggregation layer (calls product/recommendation/review)

**Infrastructure Components (AWS-Native)**
5. **AWS Application Load Balancer (ALB)** - Edge routing via Kubernetes Ingress Controller
6. **Kubernetes Services** - Service discovery (DNS-based, no Eureka needed)
7. **AWS Systems Manager Parameter Store / Secrets Manager** - Centralized secrets (integrated with K8s)
8. **auth-server** - OAuth2 authorization server (deployed to EKS)

**Event-Driven Extensions (Mid-Series)**
9. **product-events-processor** - Amazon MSK (Kafka) consumer for async product updates
10. **notification-service** - Amazon SNS/SQS for email/webhook notifications

**Why This System?**
- Demonstrates synchronous (REST) and asynchronous (Kafka/SNS) patterns on AWS
- Requires data consistency strategies across multiple databases (saga pattern opportunity)
- Aggregation pattern in composite service shows cascade failure scenarios
- Realistic for resilience patterns (circuit breakers, timeouts, bulkheads at app level)
- Complex enough for distributed tracing value demonstration (AWS X-Ray + Zipkin)
- Uses AWS managed services (EKS, RDS, MSK) for production realism
- Kubernetes-native patterns (Service discovery, Ingress, ConfigMaps) from the start

### Repository & Branch Strategy

**Repo Structure**
```
spring-microservices-aws-2026/
├── product-service/
├── recommendation-service/
├── review-service/
├── product-composite-service/
├── auth-server/
├── product-events-processor/
├── notification-service/
├── docker-compose/
│   ├── docker-compose.yml
│   ├── docker-compose-kafka.yml
│   ├── docker-compose-monitoring.yml
│   └── system-tests/
├── kubernetes/
│   ├── base/
│   ├── overlays/
│   │   ├── local/ (Minikube)
│   │   ├── dev/ (EKS dev cluster)
│   │   └── prod/ (EKS prod cluster)
│   ├── helm-charts/
│   └── ingress/
├── aws/
│   ├── terraform/ (EKS cluster, RDS, MSK setup)
│   ├── parameter-store/ (config templates)
│   └── iam/ (service account roles)
├── istio/
│   ├── gateway/
│   ├── virtual-services/
│   └── policies/
└── README.md
```

**Branch Strategy for Episodes**
- `main` - Always contains latest completed episode
- `episode-XX-baseline` - Tagged checkpoint for each episode start state
- `episode-XX-complete` - Tagged checkpoint for each episode end state

**Episode Progression Branches**
- `episode-01-baseline` - Bare Spring Boot services, Docker, basic tests
- `episode-02-complete` - Docker Compose orchestration + automated tests
- `episode-03-complete` - OpenAPI docs + Testcontainers integration
- `episode-04-complete` - AWS account setup + EKS cluster provisioning (Terraform)
- `episode-05-complete` - Kubernetes deployment (local Minikube first, then EKS)
- `episode-06-complete` - Kubernetes Ingress with AWS ALB Controller
- `episode-07-complete` - ConfigMaps + AWS Secrets Manager integration
- `episode-08-complete` - Resilience4j circuit breakers + retry + bulkhead
- `episode-09-complete` - AWS X-Ray + Zipkin distributed tracing
- `episode-10-complete` - Reactive microservices (WebFlux + reactive drivers)
- `episode-11-complete` - Event-driven with Amazon MSK (Kafka) + saga pattern
- `episode-12-complete` - Helm charts + environment-specific overlays (Kustomize)
- `episode-13-complete` - Istio service mesh + mTLS + traffic management
- `episode-14-complete` - Centralized logging (EFK on EKS + CloudWatch integration)
- `episode-15-complete` - Monitoring (Prometheus/Grafana + CloudWatch Container Insights)
- `episode-16-complete` - Native compilation with GraalVM + AWS Lambda (optional)

### AI Coding Assistant Strategy

**Safe AI Usage Guardrails**

**AI-Appropriate Tasks** (Low Risk)
- Generate Spring Boot service scaffolding (`@SpringBootApplication`, `pom.xml` dependencies)
- Create REST controller boilerplate with standard CRUD operations
- Generate Dockerfile multi-stage builds from template patterns
- Create Kubernetes YAML manifests (Deployment/Service/ConfigMap) from specs
- Generate OpenAPI annotations for existing endpoints
- Create Helm chart templates from existing K8s manifests
- Generate Prometheus metric annotations
- Create basic integration test structures

**Human-Required Tasks** (High Risk - AI often gets wrong)
- Circuit breaker configuration parameters (timeout/threshold tuning)
- Resilience4j annotation placement for distributed call chains
- Docker Compose service dependency ordering (`depends_on` with health checks)
- Kafka consumer group semantics and partition strategy
- Spring Cloud Gateway predicate/filter ordering and precedence
- Kubernetes resource limits and requests (requires load testing data)
- Istio VirtualService weight distribution for canary routing
- Prometheus alert expressions and threshold tuning
- Database transaction boundaries in saga patterns
- Security filter chain ordering in Spring Security

**AI Prompt Templates**

*For Service Scaffolding*
```
Create a Spring Boot 3.2 microservice with:
- Maven build with spring-boot-starter-web, actuator, micrometer
- @RestController with GET /api/products returning List<Product>
- Product record with id, name, price
- Health endpoint enabled
- Prometheus metrics enabled
```

*For Dockerfile Generation*
```
Create a multi-stage Dockerfile for Spring Boot 3.2:
- Stage 1: Maven build with dependency caching layer
- Stage 2: Extract JAR layers
- Stage 3: Runtime with eclipse-temurin:21-jre-alpine
- Use Spring Boot layered JAR structure
- Non-root user
- Health check on /actuator/health
```

**AI Output Validation Checklist**

After AI generates code, manually verify:

1. **Dependencies** - Check for version conflicts, unnecessary starters, Spring Boot 3.x compatibility
2. **Configuration** - Validate property names (AI often uses deprecated Spring 2.x properties)
3. **Error Handling** - AI rarely includes proper exception handling; add `@ControllerAdvice`
4. **Security** - Check for exposed actuator endpoints, missing CORS config, hardcoded secrets
5. **Observability** - Verify trace context propagation headers, correlation IDs, structured logging
6. **Resource Management** - Check connection pool configs, timeout values, retry limits
7. **Docker** - Validate layer ordering, cache efficiency, security (non-root user, minimal base image)
8. **Kubernetes** - Check probe configs, resource limits, replica counts, PodDisruptionBudgets
9. **Tests** - AI tests often miss edge cases; validate negative scenarios, timeouts, circuit breaker states

**Review Workflow**
1. Generate code with AI assistant
2. Run static analysis (`mvn verify`, `docker lint`)
3. Execute unit tests + integration tests
4. Smoke test in Docker Compose environment
5. Review with checklist before commit
6. Tag commit with episode checkpoint

---

## C) SESSION-BY-SESSION BLUEPRINT

### Session 1: Building the Microservices Baseline & Containerization

**Why This Matters in Production**
A production microservices landscape starts with containerization. Without proper Docker layering, multi-stage builds, and health checks, you'll face slow CI/CD pipelines, bloated images, and unreliable deployments.

**Learning Objectives**
- Architect a multi-service system with clear bounded contexts and inter-service communication contracts
- Build production-grade Dockerfiles with layer caching optimization and security hardening
- Implement container health checks that integrate with orchestration platforms
- Design service-to-service REST communication with proper timeout and error handling
- Structure Spring Boot services for 12-factor app principles (externalized config, stateless processes)

**Key Concepts (Microservices-Specific)**
- Bounded context separation: product vs recommendation vs review domains
- Composite/aggregation pattern for API composition layer
- Docker layered JAR optimization for Spring Boot (dependencies, snapshot-dependencies, spring-boot-loader, application)
- Multi-stage builds: Maven build stage separated from runtime stage
- Container health checks vs Spring Boot actuator health endpoints
- Distroless/minimal base images for reduced attack surface

**Demo Milestones**
1. Scaffold 4 core services (product, recommendation, review, composite) with AI-generated boilerplate
2. Manually implement composite service aggregation logic with RestTemplate (intentionally blocking for later contrast)
3. Build production Dockerfiles with layer extraction and non-root user
4. Create docker-compose.yml with PostgreSQL (simulating RDS locally)
5. Verify health checks with `docker inspect` and actuator endpoints
6. Run end-to-end smoke test: POST product → GET composite endpoint returns aggregated data

**Excalidraw Diagram Frames**
1. **System Context Diagram** - 4 core services + composite + databases, arrows showing sync HTTP calls (AWS cloud backdrop)
2. **Docker Layer Optimization** - Side-by-side comparison: naive Dockerfile (1 layer) vs optimized (4 layers) with cache hit visualization
3. **Composite Service Call Chain** - Sequence diagram: composite → product/recommendation/review with timing annotations
4. **Health Check Flow** - Docker health check → actuator endpoint → database connectivity check chain

**Failure Modes & Debugging Focus**
- **Composite service timeout**: One downstream service slow → entire request blocks → cascade to other clients
  - Debug: Add request logging with timestamps, observe thread pool exhaustion
- **Database connection exhaustion**: Services start but can't connect to DB after container restart
  - Debug: Check `docker-compose` network configuration, validate DB readiness before app starts
- **Docker layer cache miss**: Changed source code invalidates dependency layer → full rebuild
  - Debug: Review Dockerfile COPY order, ensure dependencies copied before application code

**Production Knobs Checklist**
- [ ] Dockerfile: Non-root user configured (UID 1001+)
- [ ] Dockerfile: Health check interval/timeout/retries defined
- [ ] application.yml: HTTP client timeouts (connect: 2s, read: 5s)
- [ ] application.yml: Database connection pool size (max: 10, min: 2)
- [ ] application.yml: Actuator health check includes DB connectivity
- [ ] docker-compose: Service dependencies with health check conditions
- [ ] docker-compose: Resource limits (memory: 512m, cpus: 0.5)

**AI-Assisted Coding Plan**
- **AI Generates**: Service scaffolding, Entity/Repository boilerplate, Dockerfile templates, docker-compose base structure
- **Human Validates**: Dockerfile layer ordering, health check endpoints working, composite service aggregation logic correct, timeout values reasonable
- **Manual Reasoning**: Bounded context separation, REST contract design between services, error propagation strategy

**Homework/Extension PR**
Implement circuit breaker pattern manually (without Resilience4j) in composite service: if recommendation-service fails 3 times in 10s, skip recommendations and return partial response for 30s. Track state in AtomicInteger. This forces understanding of state management before using libraries.

---

### Session 2: Orchestrating the Landscape with Docker Compose & Automated System Tests

**Why This Matters in Production**
System-level integration tests catch failures that unit tests miss—service discovery issues, network timeouts, database schema mismatches. Automated Docker Compose tests are the foundation of reliable CI/CD pipelines.

**Learning Objectives**
- Design multi-container orchestration with proper startup ordering and health-based dependencies
- Build automated system tests using Docker Compose as test infrastructure
- Implement wait strategies for service readiness (vs naive sleep-based delays)
- Create repeatable test environments with database seeding and cleanup
- Integrate system tests into Maven build lifecycle for CI/CD gating

**Key Concepts (Microservices-Specific)**
- Service dependency graph: databases must be ready before apps
- Health check-based depends_on (vs simple depends_on that only waits for container start)
- Docker Compose profiles for different test scenarios (full stack vs subset)
- Bridge networks vs host networking for inter-container communication
- Idempotent database initialization scripts for repeatable tests

**Demo Milestones**
1. Refactor docker-compose.yml with health checks on all services
2. Create docker-compose-test.yml with ephemeral databases (tmpfs volumes)
3. Build JUnit system test harness that starts/stops Compose environment
4. Implement wait-for-healthy utility (bash script or Java-based) to replace sleep
5. Seed test data in databases via init scripts
6. Run full CRUD workflow test: create product → post review → verify composite returns both
7. Integrate system tests in Maven failsafe plugin, run with `mvn verify`

**Excalidraw Diagram Frames**
1. **Service Startup Dependency Graph** - DAG showing databases → services, with health check gates
2. **Test Execution Timeline** - Sequence: docker-compose up → wait-for-healthy → seed data → run tests → docker-compose down
3. **Network Isolation Diagram** - Docker bridge network with services, showing port exposure vs internal communication
4. **CI/CD Pipeline Integration** - GitHub Actions workflow: build → unit test → system test (docker-compose) → publish

**Failure Modes & Debugging Focus**
- **Flaky tests due to race conditions**: Service reports healthy but not actually ready to serve traffic
  - Debug: Implement custom readiness probe that validates database connectivity, not just actuator "UP"
- **Database schema version mismatch**: Migration scripts not applied before tests run
  - Debug: Add explicit wait for Flyway/Liquibase migration completion before test execution
- **Port conflicts on CI runners**: Docker Compose uses hardcoded ports that conflict with parallel builds
  - Debug: Use dynamic port allocation with `ports: ["8080"]` (random host port) or Docker Compose --project-name isolation

**Production Knobs Checklist**
- [ ] docker-compose: All services have health checks defined
- [ ] docker-compose: depends_on uses `condition: service_healthy`
- [ ] docker-compose: Test profile with ephemeral volumes (no persistence)
- [ ] System tests: Configurable base URL for local vs CI environments
- [ ] System tests: Parallel execution disabled (services share ports)
- [ ] CI pipeline: docker-compose down --volumes on failure (cleanup)
- [ ] Database init scripts: Idempotent (DROP IF EXISTS, INSERT IGNORE)

**AI-Assisted Coding Plan**
- **AI Generates**: docker-compose health check configs, JUnit test class structure, Maven failsafe plugin configuration
- **Human Validates**: depends_on graph matches actual service dependencies, health check endpoints return correct status, test assertions cover failure scenarios
- **Manual Reasoning**: Test data design (what scenarios to cover), wait strategy tuning (how long is reasonable), cleanup strategy (destructive vs incremental)

**Homework/Extension PR**
Add contract testing between composite and core services: define OpenAPI specs for product/review/recommendation APIs, generate client stubs with openapi-generator, validate composite service uses generated clients correctly. This introduces API contract thinking before OpenAPI documentation in Session 3.

---

### Session 3: API Documentation with OpenAPI & Testcontainers Integration

**Why This Matters in Production**
Undocumented APIs create friction for consumers and hide contract changes that break integrations. Testcontainers enable real database testing without Docker Compose complexity, critical for isolated integration tests in CI.

**Learning Objectives**
- Generate production-quality OpenAPI 3 specifications with springdoc-openapi
- Document complex request/response schemas including validation constraints
- Use OpenAPI specs for client code generation and contract validation
- Integrate Testcontainers for isolated integration tests with real databases
- Design testability into microservices (constructor injection, interface-based repos)

**Key Concepts (Microservices-Specific)**
- OpenAPI as contract-first development tool in distributed systems
- Schema evolution strategies (backward compatibility, version negotiation)
- Testcontainers vs Docker Compose: trade-offs for different test levels
- Test pyramid in microservices: unit tests (fast) vs integration tests (Testcontainers) vs system tests (Compose)
- Database test data management: Testcontainers with framework-specific modules (PostgreSQL/MySQL)

**Demo Milestones**
1. Add springdoc-openapi dependency and annotate REST controllers with `@Operation`, `@ApiResponse`
2. Document request/response schemas with examples and validation rules
3. Access /v3/api-docs and /swagger-ui.html, verify accuracy
4. Generate Java client for product-service using openapi-generator Maven plugin
5. Refactor composite service to use generated client instead of RestTemplate
6. Replace H2-based integration tests with Testcontainers PostgreSQL
7. Run integration tests in parallel using Testcontainers singleton pattern

**Excalidraw Diagram Frames**
1. **OpenAPI Documentation Flow** - Source code annotations → runtime generation → Swagger UI → client code generation
2. **Test Strategy Pyramid** - Unit tests (70%), integration tests with Testcontainers (20%), system tests with Compose (10%)
3. **Testcontainers Lifecycle** - JUnit @Container → Docker container start → test execution → auto-cleanup
4. **Schema Evolution Scenarios** - Side-by-side: backward compatible change (add optional field) vs breaking change (rename field)

**Failure Modes & Debugging Focus**
- **OpenAPI docs out of sync with code**: Manual spec changes not reflected in implementation
  - Debug: Use code-first generation, avoid manual spec writing; add contract tests that validate spec against running service
- **Testcontainers slow on CI**: Pulling images on every test run adds 2-3 minutes
  - Debug: Use Testcontainers cloud or self-hosted Testcontainers registry with cached images
- **Generated client incompatible with actual API**: Field type mismatch (string vs integer)
  - Debug: Add integration test that uses generated client against real service, not mocked responses

**Production Knobs Checklist**
- [ ] springdoc: Production environment disables swagger-ui (security)
- [ ] OpenAPI spec: All endpoints have operation IDs (for client generation)
- [ ] OpenAPI spec: Response schemas include error responses (4xx, 5xx)
- [ ] Testcontainers: Reusable containers enabled for local dev speed
- [ ] Integration tests: Timeout configuration for slow container startup
- [ ] Generated client: Timeout and retry configuration externalized
- [ ] API versioning: URL path versioning strategy defined (e.g., /v1/products)

**AI-Assisted Coding Plan**
- **AI Generates**: OpenAPI annotations on existing endpoints, openapi-generator plugin config, Testcontainers setup boilerplate
- **Human Validates**: OpenAPI examples match actual data formats, generated client compiles and has correct method signatures, Testcontainers tests actually use database (not in-memory fallback)
- **Manual Reasoning**: API versioning strategy, schema evolution policy, which tests should use Testcontainers vs mocks

**Homework/Extension PR**
Implement API versioning: create /v2/products endpoint with enhanced response (adds "inventory" field), maintain backward-compatible /v1/products, use content negotiation or URL versioning. Document version strategy in OpenAPI. This forces thinking about contract evolution before breaking production consumers.

---

### Session 4: AWS Foundation – EKS Cluster Provisioning with Terraform

**Why This Matters in Production**
Manual cloud infrastructure setup leads to configuration drift and inability to reproduce environments. Infrastructure as Code (IaC) with Terraform enables version-controlled, reproducible AWS EKS clusters with proper networking, IAM, and security.

**Learning Objectives**
- Provision production-grade EKS cluster with Terraform
- Configure VPC, subnets, security groups for multi-AZ deployment
- Set up IAM roles for service accounts (IRSA) for pod-level AWS permissions
- Deploy AWS Load Balancer Controller for Kubernetes Ingress integration
- Understand EKS networking: pod networking (CNI), service types, ingress

**Key Concepts (Microservices-Specific)**
- EKS vs self-managed Kubernetes: control plane managed by AWS
- VPC design for EKS: public subnets (load balancers), private subnets (pods)
- IAM Roles for Service Accounts (IRSA): pod-level permissions without node-wide IAM
- EKS add-ons: CoreDNS, kube-proxy, VPC CNI plugin
- AWS Load Balancer Controller: creates ALB/NLB from Kubernetes Ingress resources
- Cost management: EKS control plane ($0.10/hour), worker nodes (EC2 pricing)

**Demo Milestones**
1. Create Terraform module for EKS cluster: VPC, subnets, EKS control plane, node groups
2. Configure OIDC provider for IRSA (IAM roles for pods)
3. Deploy AWS Load Balancer Controller via Helm (will be used in Session 6)
4. Set up kubeconfig: `aws eks update-kubeconfig --name product-catalog-cluster`
5. Deploy simple nginx to verify cluster: `kubectl run nginx --image=nginx --port=80`
6. Create sample Ingress resource, verify ALB created in AWS console
7. Configure EKS cluster autoscaler for node scaling
8. Set up Terraform state backend in S3 with state locking (DynamoDB)

**Excalidraw Diagram Frames**
1. **EKS Architecture** - AWS VPC with public/private subnets across 3 AZs, EKS control plane (managed), worker nodes in private subnets, ALB in public subnet
2. **IRSA Flow** - Pod → uses service account → assumes IAM role → accesses AWS service (S3, RDS, Secrets Manager)
3. **Terraform Workflow** - terraform plan → review changes → terraform apply → EKS cluster provisioned → kubeconfig generated
4. **AWS Load Balancer Controller** - Kubernetes Ingress resource created → controller watches → provisions ALB → routes traffic to services

**Failure Modes & Debugging Focus**
- **EKS nodes can't join cluster**: IAM role missing permissions for node registration
  - Debug: Check node IAM role has `AmazonEKSWorkerNodePolicy`, `AmazonEC2ContainerRegistryReadOnly`, verify security groups allow kubelet communication
- **Pods can't pull ECR images**: IRSA misconfigured or missing ECR permissions
  - Debug: Verify OIDC provider created, check service account annotation with role ARN, test `aws sts get-caller-identity` from pod
- **Terraform state conflicts**: Multiple developers running terraform apply simultaneously
  - Debug: Use S3+DynamoDB state backend with locking, enforce `terraform plan` in PR reviews before apply

**Production Knobs Checklist**
- [ ] EKS: Kubernetes version (stay within 2 versions of latest)
- [ ] EKS: Control plane logging enabled (CloudWatch Logs for audit/authenticator)
- [ ] Node groups: Instance types (t3.medium min for dev, m5.large for prod)
- [ ] Node groups: Desired/min/max capacity with cluster autoscaler
- [ ] VPC: NAT Gateways for private subnet internet access (cost consideration)
- [ ] Security groups: Least privilege (only required ports open)
- [ ] IRSA: Least privilege IAM policies per service account
- [ ] Terraform: Remote state with encryption and versioning

**AI-Assisted Coding Plan**
- **AI Generates**: Terraform module scaffolding for EKS, VPC configuration, IAM policies, Load Balancer Controller Helm values
- **Human Validates**: Terraform plan output makes sense (no unintended deletions), security groups follow least privilege, IAM policies minimal, cost estimates reasonable
- **Manual Reasoning**: VPC CIDR sizing for pod IPs, node instance type selection (cost vs performance), multi-AZ strategy, disaster recovery plan

**Homework/Extension PR**
Implement multi-environment strategy: create Terraform workspaces for dev/staging/prod, parameterize cluster size (dev: 2 nodes, prod: 6 nodes), configure separate VPCs per environment. Add cost tagging for chargeback. This forces thinking about environment promotion and cost allocation.

---

### Session 5: Kubernetes Deployment – From Local Minikube to AWS EKS

**Why This Matters in Production**
Kubernetes abstracts infrastructure differences between local dev (Minikube), staging, and production (EKS). Proper deployment manifests (Deployments, Services, probes) enable self-healing, rolling updates, and horizontal scaling.

**Learning Objectives**
- Deploy microservices to Kubernetes (Minikube for local testing, then EKS)
- Create Deployments, Services, and health probes for production readiness
- Implement liveness and readiness probes for safe rolling updates
- Understand Kubernetes-native service discovery (DNS-based)
- Configure resource requests/limits for proper scheduling and QoS

**Key Concepts (Microservices-Specific)**
- Deployment vs Pod: declarative desired state vs actual running instances
- Service types: ClusterIP (internal), NodePort (testing), LoadBalancer (AWS ELB/NLB)
- Kubernetes DNS-based service discovery: product-service.default.svc.cluster.local (no Eureka needed!)
- Liveness probe (restart if unhealthy) vs readiness probe (remove from load balancing)
- Resource requests (scheduling) vs limits (enforcement with QoS classes)
- Rolling update strategy: maxSurge, maxUnavailable for zero-downtime deployments

**Demo Milestones**
1. Install Minikube locally, verify cluster access with `kubectl cluster-info`
2. Create Deployment YAML for product-service: replica count 2, resource limits, health probes
3. Create Service YAML: ClusterIP for internal services
4. Deploy all services to Minikube: `kubectl apply -f kubernetes/`
5. Verify service discovery: exec into composite-service pod, `curl http://product-service`
6. Test rolling update: change product-service image tag → apply → watch pods rolling (old → new)
7. Test liveness probe: exec into pod, kill Java process → Kubernetes restarts pod automatically
8. Deploy same manifests to EKS: change Service type to LoadBalancer for external access
9. Verify EKS deployment: `kubectl get svc` shows AWS ELB external IP

**Excalidraw Diagram Frames**
1. **Kubernetes Architecture** - Control plane (API server, scheduler, etcd) + worker nodes (kubelet, kube-proxy, pods)
2. **Service Discovery** - ClusterIP Service with label selector → backend Pods, DNS resolution (product-service → 10.100.200.50)
3. **Rolling Update Flow** - Timeline: Deployment updated → new ReplicaSet created → new pods start → readiness probe passes → old pods terminate
4. **Health Probes** - Liveness (restart if failing) vs Readiness (remove from Service endpoints), showing traffic routing changes

**Failure Modes & Debugging Focus**
- **Pods crash looping**: Liveness probe fails immediately on startup (app needs more time)
  - Debug: Add initialDelaySeconds to liveness probe (30-60s for Spring Boot startup), separate readiness probe with shorter delay
- **Service unavailable during rolling update**: New pods receive traffic before app is ready
  - Debug: Configure readiness probe to check /actuator/health, ensure probe period < startup time, set maxUnavailable=0 in rolling update strategy
- **Service discovery not working**: Pods can't resolve service name DNS
  - Debug: Check CoreDNS pods running (`kubectl get pods -n kube-system`), verify Service selector matches Pod labels, test DNS with `nslookup product-service`

**Production Knobs Checklist**
- [ ] Deployment: Replica count (min 2 for high availability across AZs)
- [ ] Deployment: Resource requests (CPU: 500m, memory: 512Mi) and limits (CPU: 1000m, memory: 1Gi)
- [ ] Deployment: Rolling update strategy (maxSurge: 1, maxUnavailable: 0 for zero-downtime)
- [ ] Liveness probe: HTTP /actuator/health/liveness, initialDelay: 60s, period: 10s, failureThreshold: 3
- [ ] Readiness probe: HTTP /actuator/health/readiness, initialDelay: 30s, period: 5s, failureThreshold: 3
- [ ] Service: Session affinity for stateful apps (none for stateless)
- [ ] Pod: Security context (non-root user, read-only root filesystem)
- [ ] Namespace: Resource quotas to prevent runaway pods

**AI-Assisted Coding Plan**
- **AI Generates**: Deployment YAML template, Service YAML, probe configurations, resource limit calculations
- **Human Validates**: Resource limits match load testing results, probe endpoints actually exist and return correct status, rolling update doesn't cause downtime (test with continuous traffic)
- **Manual Reasoning**: Replica count based on capacity planning, probe thresholds based on app startup time, rolling update strategy for criticality

**Homework/Extension PR**
Implement Horizontal Pod Autoscaler (HPA): scale product-service 2-10 replicas based on CPU > 70%. Load test with hey/wrk, observe scaling behavior. Add custom metrics (requests/sec) using Prometheus adapter for more accurate scaling. This introduces autoscaling thinking before full observability stack.

---

### Session 6: Kubernetes Ingress with AWS Application Load Balancer

**Why This Matters in Production**
Exposing individual microservices with LoadBalancer Services creates N×ELBs (cost: $16/month each). Ingress with AWS ALB provides a single entry point for HTTP routing, TLS termination, path-based routing, and WAF integration - all at the infrastructure level.

**Learning Objectives**
- Configure Kubernetes Ingress for path-based routing to microservices
- Integrate AWS Application Load Balancer (ALB) via AWS Load Balancer Controller
- Implement TLS termination at the load balancer with AWS Certificate Manager (ACM)
- Configure health checks and target group settings for proper load balancing
- Secure backend services by making them ClusterIP-only (no public exposure)

**Key Concepts (Microservices-Specific)**
- Ingress as edge routing layer (replaces Spring Cloud Gateway for basic routing)
- AWS ALB vs NLB: Layer 7 (HTTP/HTTPS) vs Layer 4 (TCP/UDP)
- Path-based routing: /api/products → product-service, /api/reviews → review-service
- TLS termination at ALB: ACM certificates, encrypted traffic from client to ALB only
- Target group settings: deregistration delay, health check thresholds
- Ingress annotations for AWS-specific config (load balancer type, certificate ARN)

**Demo Milestones**
1. Request ACM certificate for domain (e.g., api.productcatalog.com) via AWS console
2. Create Ingress resource with AWS-specific annotations: alb.ingress.kubernetes.io/scheme: internet-facing
3. Configure path-based routing rules: /api/products → product-service:8080
4. Add TLS configuration in Ingress: specify ACM certificate ARN
5. Apply Ingress: kubectl apply -f ingress.yaml
6. Observe ALB creation in AWS console: verify target groups created, health checks configured
7. Update Route 53 DNS to point api.productcatalog.com to ALB DNS name
8. Test external access: curl https://api.productcatalog.com/api/products (TLS encrypted)
9. Change services to ClusterIP type (remove public access), verify only accessible via Ingress

**Excalidraw Diagram Frames**
1. **Ingress Architecture** - Internet → Route 53 → ALB (TLS termination) → Ingress controller → ClusterIP Services → Pods
2. **Path-Based Routing** - ALB listener rules: /api/products/* → target group 1, /api/reviews/* → target group 2
3. **TLS Termination Flow** - Client (HTTPS) → ALB (terminates TLS, validates ACM cert) → HTTP to backend pods
4. **Health Check Propagation** - ALB target health (based on K8s readiness probe) → unhealthy targets removed from routing

**Failure Modes & Debugging Focus**
- **ALB not created**: Ingress resource created but no ALB in AWS console
  - Debug: Check AWS Load Balancer Controller pod logs (`kubectl logs -n kube-system -l app.kubernetes.io/name=aws-load-balancer-controller`), verify IRSA permissions for EC2/ELB APIs
- **502 Bad Gateway from ALB**: ALB can't reach backend pods
  - Debug: Check target group health in AWS console, verify security groups allow ALB → node communication, check readiness probes passing
- **TLS certificate invalid**: Browser shows cert error despite valid ACM cert
  - Debug: Verify Ingress annotation `alb.ingress.kubernetes.io/certificate-arn` matches ACM cert ARN, check cert covers domain (*.productcatalog.com vs api.productcatalog.com)

**Production Knobs Checklist**
- [ ] Ingress: Load balancer scheme (internet-facing vs internal)
- [ ] Ingress: Certificate ARN for TLS (from ACM)
- [ ] Ingress: Target type (ip mode for better pod-level distribution)
- [ ] Ingress: Health check path (/actuator/health), healthy threshold, interval
- [ ] ALB: Deregistration delay (default 300s, reduce to 30s for faster deployments)
- [ ] ALB: Access logs enabled (S3 bucket for audit/troubleshooting)
- [ ] Security groups: ALB → node port range (30000-32767), pods → allow from ALB SG
- [ ] WAF: AWS WAF integration for DDoS/SQL injection protection (optional)

**AI-Assisted Coding Plan**
- **AI Generates**: Ingress YAML with AWS annotations, ACM certificate request CLI commands, security group rules
- **Human Validates**: Path routing actually works (test each path), TLS cert valid (no browser warnings), health checks configured correctly (check AWS console)
- **Manual Reasoning**: Which paths should be public vs internal, TLS termination point (ALB vs end-to-end encryption), health check thresholds

**Homework/Extension PR**
Implement canary routing at Ingress level: deploy product-service-v2, configure Ingress with action annotations to split traffic 90% v1 / 10% v2. Use AWS ALB target group weights. Monitor error rate per version with CloudWatch. This previews traffic management before Istio VirtualServices.

---

### Session 7: Configuration Management – Kubernetes ConfigMaps & AWS Secrets Manager

**Why This Matters in Production**
Hardcoded configuration in Docker images requires rebuilds for env changes. Kubernetes ConfigMaps enable environment-specific config, while AWS Secrets Manager provides encryption at rest, automatic rotation, and audit trails for sensitive data—no Config Server needed!

**Learning Objectives**
- Externalize application configuration to Kubernetes ConfigMaps
- Integrate AWS Secrets Manager for sensitive data (DB passwords, API keys)
- Use External Secrets Operator to sync AWS secrets into Kubernetes Secrets
- Implement configuration updates with rolling pod restarts (immutable ConfigMaps pattern)
- Design configuration hierarchy (base → environment-specific overlays with Kustomize)

**Key Concepts (Microservices-Specific)**
- ConfigMaps for non-sensitive config: feature flags, timeouts, URLs
- AWS Secrets Manager: encryption with KMS, automatic rotation, versioning
- External Secrets Operator: Kubernetes controller that syncs external secrets to native K8s Secrets
- ConfigMap update strategies: mutable (requires pod restart) vs immutable (forces new ConfigMap, declarative)
- Kustomize overlays for environment-specific configuration (dev/staging/prod)
- IRSA for pod-level access to AWS Secrets Manager (no hardcoded AWS credentials)

**Demo Milestones**
1. Create ConfigMap from application.yml: `kubectl create configmap product-config --from-file=application.yml`
2. Mount ConfigMap in Deployment as volume: `volumeMounts` + `volumes` sections
3. Verify service reads config: exec into pod, `cat /etc/config/application.yml`
4. Store DB password in AWS Secrets Manager via console or CLI
5. Deploy External Secrets Operator to EKS via Helm
6. Create ExternalSecret resource: specifies AWS Secrets Manager secret ARN, target K8s Secret name
7. Mount K8s Secret in Deployment as environment variables: `envFrom: secretRef`
8. Test secret rotation: update value in AWS Secrets Manager → observe ExternalSecret sync → pod restart with new value
9. Implement Kustomize overlays: base/ with shared config, overlays/dev/ and overlays/prod/ with env-specific overrides

**Excalidraw Diagram Frames**
1. **Configuration Architecture** - ConfigMaps (non-sensitive) + AWS Secrets Manager (sensitive) → External Secrets Operator → K8s Secrets → mounted in pods
2. **External Secrets Operator Flow** - ExternalSecret resource → operator polls AWS Secrets Manager → creates/updates K8s Secret → pod restart triggers
3. **Kustomize Overlays** - base/ (shared manifests) → overlays/dev/ (2 replicas, small resources) vs overlays/prod/ (10 replicas, large resources)
4. **Secret Rotation** - AWS Secrets Manager rotation Lambda → new secret version → ESO detects change → updates K8s Secret → rolling pod restart

**Failure Modes & Debugging Focus**
- **Pods can't access AWS Secrets Manager**: IRSA misconfigured
  - Debug: Check External Secrets Operator service account has IRSA annotation, verify IAM role policy allows `secretsmanager:GetSecretValue`, test `aws secretsmanager get-secret-value` from pod
- **Config changes not applied**: ConfigMap updated but pods still use old values
  - Debug: Pods don't auto-restart on ConfigMap change; add checksum annotation to Deployment spec to force restart, or use `kubectl rollout restart deployment/product-service`
- **Secret value empty in pod**: ExternalSecret created but K8s Secret not populated
  - Debug: Check ExternalSecret status (`kubectl describe externalsecret`), verify AWS secret ARN correct, check ESO controller logs

**Production Knobs Checklist**
- [ ] ConfigMaps: Immutable flag (true for declarative updates)
- [ ] ConfigMaps: Checksum annotation in Deployment for automatic restarts on change
- [ ] AWS Secrets Manager: Encryption with customer KMS key (vs default AWS key)
- [ ] AWS Secrets Manager: Automatic rotation enabled (Lambda rotation function)
- [ ] External Secrets Operator: Refresh interval (default 1h, reduce for faster sync)
- [ ] External Secrets Operator: IRSA configured for least privilege
- [ ] Kustomize: Environment-specific overlays (dev/staging/prod)
- [ ] Pod security: Secrets mounted as files with restrictive permissions (0400)

**AI-Assisted Coding Plan**
- **AI Generates**: ConfigMap YAML from existing application.yml, ExternalSecret resource template, Kustomize base/overlay structure
- **Human Validates**: ConfigMap mounting works (exec into pod, verify files), secrets actually pulled from AWS (check K8s Secret values), Kustomize overlays produce correct output (`kustomize build overlays/prod`)
- **Manual Reasoning**: What config should be in ConfigMap vs Secret, secret rotation frequency, environment-specific overrides strategy

**Homework/Extension PR**
Implement A/B testing via ConfigMap feature flags: add `features.newRecommendationAlgorithm=true` in ConfigMap, check flag in code to enable new logic. Deploy 2 versions of recommendation-service with different ConfigMaps (v1: false, v2: true). Use Ingress annotations to route 50% traffic to each. This introduces feature flag thinking before full LaunchDarkly-style systems.

---

**Why This Matters in Production**
A production microservices landscape starts with containerization. Without proper Docker layering, multi-stage builds, and health checks, you'll face slow CI/CD pipelines, bloated images, and unreliable deployments.

**Learning Objectives**
- Architect a multi-service system with clear bounded contexts and inter-service communication contracts
- Build production-grade Dockerfiles with layer caching optimization and security hardening
- Implement container health checks that integrate with orchestration platforms
- Design service-to-service REST communication with proper timeout and error handling
- Structure Spring Boot services for 12-factor app principles (externalized config, stateless processes)

**Key Concepts (Microservices-Specific)**
- Bounded context separation: product vs recommendation vs review domains
- Composite/aggregation pattern for API composition layer
- Docker layered JAR optimization for Spring Boot (dependencies, snapshot-dependencies, spring-boot-loader, application)
- Multi-stage builds: Maven build stage separated from runtime stage
- Container health checks vs Spring Boot actuator health endpoints
- Distroless/minimal base images for reduced attack surface

**Demo Milestones**
1. Scaffold 4 core services (product, recommendation, review, composite) with AI-generated boilerplate
2. Manually implement composite service aggregation logic with RestTemplate (intentionally blocking for later contrast)
3. Build production Dockerfiles with layer extraction and non-root user
4. Create docker-compose.yml with MongoDB and MySQL services
5. Verify health checks with `docker inspect` and actuator endpoints
6. Run end-to-end smoke test: POST product → GET composite endpoint returns aggregated data

**Excalidraw Diagram Frames**
1. **System Context Diagram** - 4 core services + composite + databases, arrows showing sync HTTP calls
2. **Docker Layer Optimization** - Side-by-side comparison: naive Dockerfile (1 layer) vs optimized (4 layers) with cache hit visualization
3. **Composite Service Call Chain** - Sequence diagram: composite → product/recommendation/review with timing annotations
4. **Health Check Flow** - Docker health check → actuator endpoint → database connectivity check chain

**Failure Modes & Debugging Focus**
- **Composite service timeout**: One downstream service slow → entire request blocks → cascade to other clients
  - Debug: Add request logging with timestamps, observe thread pool exhaustion
- **Database connection exhaustion**: Services start but can't connect to DB after container restart
  - Debug: Check `docker-compose` network configuration, validate DB readiness before app starts
- **Docker layer cache miss**: Changed source code invalidates dependency layer → full rebuild
  - Debug: Review Dockerfile COPY order, ensure dependencies copied before application code

**Production Knobs Checklist**
- [ ] Dockerfile: Non-root user configured (UID 1001+)
- [ ] Dockerfile: Health check interval/timeout/retries defined
- [ ] application.yml: HTTP client timeouts (connect: 2s, read: 5s)
- [ ] application.yml: Database connection pool size (max: 10, min: 2)
- [ ] application.yml: Actuator health check includes DB connectivity
- [ ] docker-compose: Service dependencies with health check conditions
- [ ] docker-compose: Resource limits (memory: 512m, cpus: 0.5)

**AI-Assisted Coding Plan**
- **AI Generates**: Service scaffolding, Entity/Repository boilerplate, Dockerfile templates, docker-compose base structure
- **Human Validates**: Dockerfile layer ordering, health check endpoints working, composite service aggregation logic correct, timeout values reasonable
- **Manual Reasoning**: Bounded context separation, REST contract design between services, error propagation strategy

**Homework/Extension PR**
Implement circuit breaker pattern manually (without Resilience4j) in composite service: if recommendation-service fails 3 times in 10s, skip recommendations and return partial response for 30s. Track state in AtomicInteger. This forces understanding of state management before using libraries.

---

### Session 2: Orchestrating the Landscape with Docker Compose & Automated System Tests

**Why This Matters in Production**
System-level integration tests catch failures that unit tests miss—service discovery issues, network timeouts, database schema mismatches. Automated Docker Compose tests are the foundation of reliable CI/CD pipelines.

**Learning Objectives**
- Design multi-container orchestration with proper startup ordering and health-based dependencies
- Build automated system tests using Docker Compose as test infrastructure
- Implement wait strategies for service readiness (vs naive sleep-based delays)
- Create repeatable test environments with database seeding and cleanup
- Integrate system tests into Maven build lifecycle for CI/CD gating

**Key Concepts (Microservices-Specific)**
- Service dependency graph: databases must be ready before apps, eureka before clients (future-proofing)
- Health check-based depends_on (vs simple depends_on that only waits for container start)
- Docker Compose profiles for different test scenarios (full stack vs subset)
- Bridge networks vs host networking for inter-container communication
- Idempotent database initialization scripts for repeatable tests

**Demo Milestones**
1. Refactor docker-compose.yml with health checks on all services
2. Create docker-compose-test.yml with ephemeral databases (tmpfs volumes)
3. Build JUnit system test harness that starts/stops Compose environment
4. Implement wait-for-healthy utility (bash script or Java-based) to replace sleep
5. Seed test data in databases via init scripts
6. Run full CRUD workflow test: create product → post review → verify composite returns both
7. Integrate system tests in Maven failsafe plugin, run with `mvn verify`

**Excalidraw Diagram Frames**
1. **Service Startup Dependency Graph** - DAG showing databases → services → gateway, with health check gates
2. **Test Execution Timeline** - Sequence: docker-compose up → wait-for-healthy → seed data → run tests → docker-compose down
3. **Network Isolation Diagram** - Docker bridge network with services, showing port exposure vs internal communication
4. **CI/CD Pipeline Integration** - GitHub Actions workflow: build → unit test → system test (docker-compose) → publish

**Failure Modes & Debugging Focus**
- **Flaky tests due to race conditions**: Service reports healthy but not actually ready to serve traffic
  - Debug: Implement custom readiness probe that validates database connectivity, not just actuator "UP"
- **Database schema version mismatch**: Migration scripts not applied before tests run
  - Debug: Add explicit wait for Flyway/Liquibase migration completion before test execution
- **Port conflicts on CI runners**: Docker Compose uses hardcoded ports that conflict with parallel builds
  - Debug: Use dynamic port allocation with `ports: ["8080"]` (random host port) or Docker Compose --project-name isolation

**Production Knobs Checklist**
- [ ] docker-compose: All services have health checks defined
- [ ] docker-compose: depends_on uses `condition: service_healthy`
- [ ] docker-compose: Test profile with ephemeral volumes (no persistence)
- [ ] System tests: Configurable base URL for local vs CI environments
- [ ] System tests: Parallel execution disabled (services share ports)
- [ ] CI pipeline: docker-compose down --volumes on failure (cleanup)
- [ ] Database init scripts: Idempotent (DROP IF EXISTS, INSERT IGNORE)

**AI-Assisted Coding Plan**
- **AI Generates**: docker-compose health check configs, JUnit test class structure, Maven failsafe plugin configuration
- **Human Validates**: depends_on graph matches actual service dependencies, health check endpoints return correct status, test assertions cover failure scenarios
- **Manual Reasoning**: Test data design (what scenarios to cover), wait strategy tuning (how long is reasonable), cleanup strategy (destructive vs incremental)

**Homework/Extension PR**
Add contract testing between composite and core services: define OpenAPI specs for product/review/recommendation APIs, generate client stubs with openapi-generator, validate composite service uses generated clients correctly. This introduces API contract thinking before full Spring Cloud Contract.

---

### Session 3: API Documentation with OpenAPI & Testcontainers Integration

**Why This Matters in Production**
Undocumented APIs create friction for consumers and hide contract changes that break integrations. Testcontainers enable real database testing without Docker Compose complexity, critical for isolated integration tests in CI.

**Learning Objectives**
- Generate production-quality OpenAPI 3 specifications with springdoc-openapi
- Document complex request/response schemas including validation constraints
- Use OpenAPI specs for client code generation and contract validation
- Integrate Testcontainers for isolated integration tests with real databases
- Design testability into microservices (constructor injection, interface-based repos)

**Key Concepts (Microservices-Specific)**
- OpenAPI as contract-first development tool in distributed systems
- Schema evolution strategies (backward compatibility, version negotiation)
- Testcontainers vs Docker Compose: trade-offs for different test levels
- Test pyramid in microservices: unit tests (fast) vs integration tests (Testcontainers) vs system tests (Compose)
- Database test data management: Testcontainers with framework-specific modules (MongoDB/MySQL)

**Demo Milestones**
1. Add springdoc-openapi dependency and annotate REST controllers with `@Operation`, `@ApiResponse`
2. Document request/response schemas with examples and validation rules
3. Access /v3/api-docs and /swagger-ui.html, verify accuracy
4. Generate Java client for product-service using openapi-generator Maven plugin
5. Refactor composite service to use generated client instead of RestTemplate
6. Replace H2-based integration tests with Testcontainers MongoDB and MySQL
7. Run integration tests in parallel using Testcontainers singleton pattern

**Excalidraw Diagram Frames**
1. **OpenAPI Documentation Flow** - Source code annotations → runtime generation → Swagger UI → client code generation
2. **Test Strategy Pyramid** - Unit tests (70%), integration tests with Testcontainers (20%), system tests with Compose (10%)
3. **Testcontainers Lifecycle** - JUnit @Container → Docker container start → test execution → auto-cleanup
4. **Schema Evolution Scenarios** - Side-by-side: backward compatible change (add optional field) vs breaking change (rename field)

**Failure Modes & Debugging Focus**
- **OpenAPI docs out of sync with code**: Manual spec changes not reflected in implementation
  - Debug: Use code-first generation, avoid manual spec writing; add contract tests that validate spec against running service
- **Testcontainers slow on CI**: Pulling images on every test run adds 2-3 minutes
  - Debug: Use Testcontainers cloud or self-hosted Testcontainers registry with cached images
- **Generated client incompatible with actual API**: Field type mismatch (string vs integer)
  - Debug: Add integration test that uses generated client against real service, not mocked responses

**Production Knobs Checklist**
- [ ] springdoc: Production environment disables swagger-ui (security)
- [ ] OpenAPI spec: All endpoints have operation IDs (for client generation)
- [ ] OpenAPI spec: Response schemas include error responses (4xx, 5xx)
- [ ] Testcontainers: Reusable containers enabled for local dev speed
- [ ] Integration tests: Timeout configuration for slow container startup
- [ ] Generated client: Timeout and retry configuration externalized
- [ ] API versioning: URL path versioning strategy defined (e.g., /v1/products)

**AI-Assisted Coding Plan**
- **AI Generates**: OpenAPI annotations on existing endpoints, openapi-generator plugin config, Testcontainers setup boilerplate
- **Human Validates**: OpenAPI examples match actual data formats, generated client compiles and has correct method signatures, Testcontainers tests actually use database (not in-memory fallback)
- **Manual Reasoning**: API versioning strategy, schema evolution policy, which tests should use Testcontainers vs mocks

**Homework/Extension PR**
Implement API versioning: create /v2/products endpoint with enhanced response (adds "inventory" field), maintain backward-compatible /v1/products, use content negotiation or URL versioning. Document version strategy in OpenAPI. This forces thinking about contract evolution before breaking production consumers.

---

### Session 4: Service Discovery with Eureka – Dynamic Registration & Lookup

**Why This Matters in Production**
Hardcoded service URLs break when instances scale horizontally or move across availability zones. Service discovery enables dynamic routing, load balancing, and zero-downtime deployments through gradual instance replacement.

**Learning Objectives**
- Implement Netflix Eureka for service registry and discovery
- Configure client-side load balancing with Spring Cloud LoadBalancer
- Handle service instance failure and deregistration with heartbeat mechanisms
- Design for discovery-aware inter-service communication with logical service names
- Understand self-preservation mode and its production implications

**Key Concepts (Microservices-Specific)**
- Service registry pattern: central vs peer-to-peer discovery
- Client-side load balancing (Ribbon/LoadBalancer) vs server-side (L4/L7 proxies)
- Eureka self-preservation mode: false positives vs availability tradeoff
- Instance metadata for zone-aware routing (future Kubernetes analogy)
- Discovery-first architecture: services register at startup, deregister at shutdown

**Demo Milestones**
1. Create eureka-server Spring Boot app with @EnableEurekaServer
2. Configure core services as Eureka clients with spring-cloud-starter-netflix-eureka-client
3. Replace hardcoded URLs in composite service with logical service names (e.g., http://product-service)
4. Configure RestTemplate with @LoadBalanced for client-side routing
5. Verify service registration in Eureka dashboard (http://eureka:8761)
6. Test instance failure: kill one product-service instance, verify composite continues working with remaining instances
7. Update docker-compose to launch 2 replicas of product-service, verify load distribution

**Excalidraw Diagram Frames**
1. **Service Discovery Flow** - Sequence: service startup → register with Eureka → heartbeat → client fetch registry → load-balanced call
2. **Client-Side Load Balancing** - Composite service with local registry cache → round-robin selection → direct HTTP call to chosen instance
3. **Failure Detection Timeline** - Instance stops → missed heartbeats → Eureka marks OUT_OF_SERVICE → clients refresh registry
4. **Self-Preservation Mode** - Split-brain scenario: network partition → Eureka suspects mass failure → freezes registry to prevent cascade

**Failure Modes & Debugging Focus**
- **Stale service registry**: Client calls dead instance for 90+ seconds after failure
  - Debug: Tune registry-fetch-interval-seconds (default 30s) and lease-renewal-interval-in-seconds (default 30s) to 5-10s for faster detection
- **Eureka self-preservation triggered**: Network hiccup causes all services to appear down, Eureka refuses to deregister
  - Debug: Check Eureka dashboard for "EMERGENCY! SELF-PRESERVATION MODE ACTIVATED" warning, tune heartbeat thresholds or disable in test environments
- **Composite service stuck on one instance**: Load balancing not working despite multiple instances registered
  - Debug: Verify @LoadBalanced annotation on RestTemplate, check RestTemplate is Spring-managed bean (not new RestTemplate())

**Production Knobs Checklist**
- [ ] Eureka server: Self-preservation disabled in test, tuned threshold in production (0.85 default)
- [ ] Eureka server: Peer replication for high availability (multi-node cluster)
- [ ] Eureka client: Lease renewal interval (heartbeat): 30s default, 10s for faster detection
- [ ] Eureka client: Registry fetch interval: 30s default, 10s for faster updates
- [ ] Eureka client: Initial registration retry: backoff strategy configured
- [ ] LoadBalancer: Retry configuration (retries on failure, not on timeout)
- [ ] Docker Compose: Eureka dependency for all services with health check

**AI-Assisted Coding Plan**
- **AI Generates**: Eureka server application, Eureka client configuration in application.yml, @LoadBalanced RestTemplate bean
- **Human Validates**: Service names match across registration and lookup, health check endpoint registered correctly, load balancing actually distributes requests
- **Manual Reasoning**: Heartbeat interval tuning (tradeoff: fast detection vs network overhead), self-preservation threshold for production, zone-aware routing strategy

**Homework/Extension PR**
Implement zone-aware load balancing: assign services to availability zones using Eureka metadata (zone=us-east-1a), configure LoadBalancer to prefer same-zone instances. Test failure scenario: kill all same-zone instances, verify cross-zone failover. This prepares thinking for Kubernetes multi-zone deployments.

---

### Session 5: API Gateway with Spring Cloud Gateway – Routing, Filtering & Security

**Why This Matters in Production**
Exposing individual microservices to clients creates N×M integration complexity and security sprawl. An API gateway provides a single entry point for authentication, rate limiting, request routing, and protocol translation.

**Learning Objectives**
- Build Spring Cloud Gateway as edge service with predicate-based routing
- Implement gateway filters for cross-cutting concerns (logging, auth, rate limiting)
- Secure backend services by making them non-publicly accessible (internal-only networking)
- Configure OAuth2 token relay from gateway to downstream services
- Design for gateway resilience with circuit breakers and fallback responses

**Key Concepts (Microservices-Specific)**
- Gateway pattern: edge routing vs service mesh sidecar routing (preview for Istio)
- Predicate-based routing (path, header, query param predicates) vs static configuration
- Filter chains: pre-filters (modify request) vs post-filters (modify response)
- Token relay pattern: gateway validates OAuth2 token, propagates to backend services
- Gateway as policy enforcement point (PEP): rate limiting, CORS, security headers

**Demo Milestones**
1. Create edge-gateway service with spring-cloud-starter-gateway
2. Configure routes for composite service: /api/products/** → http://product-composite-service
3. Add RequestRateLimiter filter with Redis backend: 10 requests/min per user
4. Implement custom logging filter that logs request ID and duration
5. Configure OAuth2 resource server on gateway, integrate with auth-server from Session 7
6. Add token relay to forward JWT to composite service
7. Update docker-compose networking: backend services only accessible from gateway (no published ports)
8. Test: external client → gateway (enforces rate limit + auth) → composite → core services

**Excalidraw Diagram Frames**
1. **Gateway Request Flow** - Request → predicates (match route) → pre-filters (auth, rate limit) → downstream service → post-filters (add headers) → response
2. **Token Relay Pattern** - Client sends JWT → gateway validates → gateway adds Authorization header → downstream services validate same token
3. **Network Security Topology** - Docker network diagram: gateway exposed on host (8080), all backend services on internal bridge network only
4. **Filter Chain Execution Order** - Ordered list showing filter precedence: rate limit (order -1) → auth (0) → logging (1) → route (100)

**Failure Modes & Debugging Focus**
- **Gateway becomes single point of failure**: All traffic blocked when gateway crashes
  - Debug: Add circuit breaker in gateway itself for downstream services, return fallback response (e.g., cached data or degraded function)
- **Rate limiter state lost on gateway restart**: Redis unavailable causes all requests to fail
  - Debug: Configure rate limiter to fail open (allow requests) when Redis is down, add health check for Redis dependency
- **Token relay breaks**: Backend services reject requests with 401 despite valid token at gateway
  - Debug: Verify token propagation in logs (check Authorization header), ensure backend services have same JWT validation config as gateway

**Production Knobs Checklist**
- [ ] Gateway routes: Timeout per route (connect: 2s, response: 30s)
- [ ] Gateway routes: Circuit breaker per route (failure threshold: 50%, slow call: 5s)
- [ ] Rate limiter: Redis persistence configuration for rate limit state
- [ ] Rate limiter: Fallback behavior when Redis unavailable (fail open vs closed)
- [ ] Security: CORS configuration (allowed origins, methods, headers)
- [ ] Security: Security headers filter (HSTS, X-Frame-Options, CSP)
- [ ] Observability: Request ID generation and propagation to downstream services
- [ ] Resource limits: Gateway JVM heap size (higher than backend services due to buffering)

**AI-Assisted Coding Plan**
- **AI Generates**: Gateway route configurations in application.yml, filter bean definitions, rate limiter Redis config
- **Human Validates**: Route predicate precedence (more specific routes before wildcards), filter ordering correct, token relay works end-to-end
- **Manual Reasoning**: Which filters should fail open vs closed, rate limit thresholds based on capacity, circuit breaker threshold tuning

**Homework/Extension PR**
Implement canary routing: add version-based routing predicate (header "X-Service-Version: v2" → product-composite-service-v2, default → v1). Deploy two versions side-by-side, gradually shift traffic 10% → 50% → 100% to v2 by changing gateway config. This previews Istio VirtualService weight-based routing in Session 13.

---

### Session 6: Centralized Configuration with Config Server – Git-Backed Dynamic Config

**Why This Matters in Production**
Hardcoded configuration in application.yml requires rebuilds and redeployments for environment changes. Centralized config enables runtime updates, environment-specific overrides, and audit trails via Git history.

**Learning Objectives**
- Deploy Spring Cloud Config Server with Git backend for versioned configuration
- Externalize service configuration to environment-specific YAML files in Git repo
- Implement dynamic configuration refresh without restarting services
- Secure sensitive config with encryption (symmetric and asymmetric keys)
- Design configuration hierarchy (application-default → service-specific → profile-specific)

**Key Concepts (Microservices-Specific)**
- Config server as single source of truth for distributed system configuration
- Git-backed config: version control, rollback capability, audit trail
- Configuration profiles for environment promotion (dev → staging → prod)
- Refresh scope: runtime config updates without service restart (via /actuator/refresh)
- Encryption at rest and in transit for secrets (database passwords, API keys)

**Demo Milestones**
1. Create config-server with spring-cloud-config-server dependency
2. Set up Git repository (local or GitHub) with config files: product-service.yml, composite-service.yml, application.yml (shared)
3. Configure core services as config clients with spring-cloud-starter-config
4. Move database URLs, timeouts, feature flags from service application.yml to Git config repo
5. Implement @RefreshScope on configuration beans for runtime updates
6. Encrypt sensitive properties using /encrypt endpoint with symmetric key
7. Test config refresh: change timeout value in Git → commit → POST /actuator/refresh → verify new value without restart
8. Configure profile-specific properties: product-service-dev.yml vs product-service-prod.yml

**Excalidraw Diagram Frames**
1. **Config Server Architecture** - Services → config-server → Git repo, showing config fetch at startup and refresh on demand
2. **Configuration Hierarchy** - Layered diagram: application.yml (base) → service.yml (overrides) → service-{profile}.yml (environment-specific)
3. **Dynamic Refresh Flow** - Sequence: Git commit → webhook (optional) → POST /actuator/refresh → config-server fetch → service reloads @RefreshScope beans
4. **Encryption Flow** - Plaintext config → /encrypt endpoint → {cipher}encrypted → Git → config-server decrypts → service receives plaintext

**Failure Modes & Debugging Focus**
- **Service fails to start when config-server is down**: Tight coupling prevents independent deployment
  - Debug: Configure fail-fast: false for local dev, keep fail-fast: true in production; add retry/backoff configuration
- **Config refresh doesn't update service behavior**: @RefreshScope not applied to correct beans
  - Debug: Use @RefreshScope on @ConfigurationProperties classes, not on @Service classes directly; verify /actuator/refresh returns non-empty changed keys
- **Encryption key mismatch**: Config server encrypts with one key, but services can't decrypt
  - Debug: Ensure encrypt.key property matches across config-server and clients; use asymmetric keys for key rotation scenarios

**Production Knobs Checklist**
- [ ] Config server: Git repo authentication (SSH keys or personal access token)
- [ ] Config server: Search paths pattern for multi-repo scenarios (e.g., {application}/{profile})
- [ ] Config clients: Fail-fast enabled (fail startup if config unavailable)
- [ ] Config clients: Retry configuration (max-attempts: 6, backoff: exponential)
- [ ] Config refresh: Spring Cloud Bus for broadcast refresh (optional, requires message broker)
- [ ] Encryption: Symmetric key storage (environment variable, not in Git)
- [ ] Encryption: Asymmetric key pair for production (public key in config-server, private key secured)
- [ ] Monitoring: Config server health endpoint exposed via actuator

**AI-Assisted Coding Plan**
- **AI Generates**: Config server application setup, Git repo structure, config client bootstrap.yml, encryption configuration
- **Human Validates**: Config hierarchy precedence matches expectations (test with conflicting values), encryption/decryption works end-to-end, refresh actually updates runtime behavior
- **Manual Reasoning**: What config should be centralized vs local, encryption strategy (which secrets to encrypt), profile naming convention

**Homework/Extension PR**
Implement config change auditing: add Git webhook that triggers notification (Slack/email) when production config changes, include commit author and changed files. Add approval gate (GitHub PR + required reviews) before merging to config repo main branch. This introduces operational safety thinking before Kubernetes RBAC for ConfigMaps.

---

### Session 7: Resilience Patterns with Resilience4j – Circuit Breakers, Retries & Bulkheads

**Why This Matters in Production**
Cascading failures destroy distributed systems: one slow service causes thread exhaustion in callers, propagating outages system-wide. Resilience patterns isolate failures, prevent resource exhaustion, and enable graceful degradation.

**Learning Objectives**
- Implement circuit breaker pattern to prevent cascading failures
- Configure retry policies with exponential backoff for transient failures
- Apply bulkhead pattern to isolate thread pools for different downstream dependencies
- Design fallback strategies for degraded functionality vs complete failure
- Monitor resilience metrics (circuit state, retry attempts, bulkhead usage) with Actuator

**Key Concepts (Microservices-Specific)**
- Circuit breaker states: CLOSED (normal) → OPEN (failing fast) → HALF_OPEN (testing recovery)
- Failure rate vs slow call rate thresholds for circuit opening
- Retry vs circuit breaker: when to use each (transient vs sustained failures)
- Bulkhead pattern: thread pool isolation prevents one slow dependency from exhausting all threads
- Time limiter: complement to circuit breaker for async operations

**Demo Milestones**
1. Add resilience4j-spring-boot3 dependencies to composite service
2. Annotate product-service call with @CircuitBreaker(name = "product", fallbackMethod = "getProductFallback")
3. Configure circuit breaker in application.yml: failure threshold 50%, wait duration 10s, sliding window 10 calls
4. Implement fallback method that returns cached data or reduced response
5. Add @Retry to recommendation-service call: max 3 attempts, exponential backoff
6. Apply @Bulkhead to review-service call: max concurrent calls 5
7. Test failure scenarios: kill product-service → circuit opens → fallback response → restart → circuit half-open → circuit closes
8. Expose Resilience4j metrics via actuator, verify in Prometheus format

**Excalidraw Diagram Frames**
1. **Circuit Breaker State Machine** - CLOSED → threshold breached → OPEN → wait duration → HALF_OPEN → success → CLOSED (or fail → OPEN)
2. **Cascading Failure Prevention** - Without circuit breaker: slow service → caller threads blocked → caller's callers blocked (chain). With circuit breaker: failure isolated, fast fail returns
3. **Bulkhead Pattern** - Thread pool diagram: separate pools for product/recommendation/review calls, one overloaded pool doesn't affect others
4. **Retry with Backoff Timeline** - Attempt 1 (0ms) → fail → wait 100ms → Attempt 2 → fail → wait 200ms → Attempt 3 → fail → throw exception

**Failure Modes & Debugging Focus**
- **Circuit stuck OPEN after recovery**: Service recovered but circuit not closing
  - Debug: Check HALF_OPEN permitted calls (default 10), ensure enough traffic to test recovery; verify success threshold (default 100%) isn't too strict
- **Retry storm**: All instances retry simultaneously, overwhelming recovered service
  - Debug: Add jitter to retry backoff (randomize delay), reduce max attempts, implement exponential backoff with multiplier > 1
- **Fallback returns stale/incorrect data**: Cached fallback data doesn't match current state
  - Debug: Add cache TTL, return "partial data" indicator in response, set cache expiry based on business SLA

**Production Knobs Checklist**
- [ ] Circuit breaker: Failure rate threshold (50% default, tune per service)
- [ ] Circuit breaker: Slow call rate threshold (e.g., calls > 5s count as slow)
- [ ] Circuit breaker: Minimum number of calls before calculation (10 default)
- [ ] Circuit breaker: Wait duration in OPEN state (10-60s based on recovery time)
- [ ] Retry: Max attempts (3 default, reduce for non-idempotent operations)
- [ ] Retry: Backoff multiplier (2x default) and max delay (5-10s)
- [ ] Bulkhead: Max concurrent calls per dependency (10-50 based on capacity)
- [ ] Actuator: Resilience4j metrics exposed for monitoring

**AI-Assisted Coding Plan**
- **AI Generates**: Resilience4j annotations on service methods, application.yml configuration blocks, fallback method signatures
- **Human Validates**: Fallback logic actually provides useful degraded functionality, retry policy is idempotent-safe, circuit breaker thresholds match observed failure patterns
- **Manual Reasoning**: Which operations need circuit breakers (external calls, yes; internal logic, no), fallback strategy per endpoint (cached data vs error response), bulkhead sizing based on capacity planning

**Homework/Extension PR**
Implement saga pattern for distributed transactions: create order in order-service → deduct inventory in product-service → charge payment in payment-service. Use compensation logic (refund payment, restore inventory) when steps fail. Add circuit breakers around each saga step. This forces thinking about distributed consistency before event-driven sagas in Session 10.

---

### Session 8: Application Resilience with Resilience4j – Circuit Breakers, Retries & Bulkheads

**Why This Matters in Production**
Cascading failures destroy distributed systems: one slow service causes thread exhaustion in callers, propagating outages system-wide. Application-level resilience patterns (circuit breakers, retries, bulkheads) isolate failures, prevent resource exhaustion, and enable graceful degradation—essential before adding infrastructure-level policies with Istio later.

**Learning Objectives**
- Implement circuit breaker pattern to prevent cascading failures across service call chains
- Configure retry policies with exponential backoff and jitter for transient failures
- Apply bulkhead pattern to isolate thread pools for different downstream dependencies
- Design fallback strategies for degraded functionality vs complete failure
- Monitor resilience metrics with Actuator + CloudWatch for operational alerting

**Key Concepts (Microservices-Specific)**
- Circuit breaker states: CLOSED (normal) → OPEN (failing fast) → HALF_OPEN (testing recovery)
- Failure rate vs slow call rate thresholds for circuit opening
- Retry vs circuit breaker: when to use each (transient vs sustained failures)
- Bulkhead pattern: thread pool isolation prevents one slow dependency from exhausting all threads
- Time limiter: complement to circuit breaker for async operations
- CloudWatch custom metrics for circuit breaker state transitions

**Demo Milestones**
1. Add resilience4j-spring-boot3 dependencies to composite service
2. Annotate product-service call with `@CircuitBreaker(name = "product", fallbackMethod = "getProductFallback")`
3. Configure circuit breaker in application.yml: failure threshold 50%, wait duration 10s, sliding window 10 calls
4. Implement fallback method that returns cached data or reduced response
5. Add `@Retry` to recommendation-service call: max 3 attempts, exponential backoff with jitter
6. Apply `@Bulkhead` to review-service call: max concurrent calls 5
7. Test failure scenarios: kill product-service → circuit opens → fallback response → restart → circuit half-open → circuit closes
8. Expose Resilience4j metrics via actuator, configure CloudWatch agent to send custom metrics
9. Create CloudWatch dashboard showing circuit breaker states per service

**Excalidraw Diagram Frames**
1. **Circuit Breaker State Machine** - CLOSED → threshold breached → OPEN → wait duration → HALF_OPEN → success → CLOSED (or fail → OPEN)
2. **Cascading Failure Prevention** - Without circuit breaker: slow service → caller threads blocked → caller's callers blocked (chain). With circuit breaker: failure isolated, fast fail returns
3. **Bulkhead Pattern** - Thread pool diagram: separate pools for product/recommendation/review calls, one overloaded pool doesn't affect others
4. **CloudWatch Metrics Integration** - Resilience4j → Micrometer → CloudWatch Agent → CloudWatch Metrics (circuit state, retry count, bulkhead usage)

**Failure Modes & Debugging Focus**
- **Circuit stuck OPEN after recovery**: Service recovered but circuit not closing
  - Debug: Check HALF_OPEN permitted calls (default 10), ensure enough traffic to test recovery; verify success threshold (default 100%) isn't too strict
- **Retry storm**: All instances retry simultaneously, overwhelming recovered service
  - Debug: Add jitter to retry backoff (randomize delay), reduce max attempts, implement exponential backoff with multiplier > 1
- **Fallback returns stale/incorrect data**: Cached fallback data doesn't match current state
  - Debug: Add cache TTL with AWS ElastiCache (Redis), return "partial data" indicator in response, set cache expiry based on business SLA

**Production Knobs Checklist**
- [ ] Circuit breaker: Failure rate threshold (50% default, tune per service)
- [ ] Circuit breaker: Slow call rate threshold (e.g., calls > 5s count as slow)
- [ ] Circuit breaker: Minimum number of calls before calculation (10 default)
- [ ] Circuit breaker: Wait duration in OPEN state (10-60s based on recovery time)
- [ ] Retry: Max attempts (3 default, reduce for non-idempotent operations)
- [ ] Retry: Backoff multiplier (2x default) with jitter, max delay (5-10s)
- [ ] Bulkhead: Max concurrent calls per dependency (10-50 based on capacity)
- [ ] CloudWatch: Custom metrics for circuit breaker state (0=CLOSED, 1=HALF_OPEN, 2=OPEN)
- [ ] CloudWatch: Alarms for circuit breaker OPEN state > 5 minutes

**AI-Assisted Coding Plan**
- **AI Generates**: Resilience4j annotations on service methods, application.yml configuration blocks, fallback method signatures, CloudWatch agent config
- **Human Validates**: Fallback logic actually provides useful degraded functionality, retry policy is idempotent-safe, circuit breaker thresholds match observed failure patterns, CloudWatch metrics appear correctly
- **Manual Reasoning**: Which operations need circuit breakers (external calls, yes; internal logic, no), fallback strategy per endpoint (cached data vs error response), bulkhead sizing based on capacity planning

**Homework/Extension PR**
Implement saga pattern for distributed transactions: create order in order-service → deduct inventory in product-service → charge payment in payment-service. Use compensation logic (refund payment, restore inventory) when steps fail. Add circuit breakers around each saga step. Track saga state in DynamoDB. This forces thinking about distributed consistency before event-driven sagas in Session 11.

---

### Session 9: Distributed Tracing with AWS X-Ray & Zipkin

**Why This Matters in Production**
Debugging latency issues across 10+ microservices is impossible without distributed tracing. A single user request spanning multiple services needs correlated trace IDs, span timing, and dependency visualization to identify bottlenecks. AWS X-Ray integrates natively with AWS services (ALB, EKS, RDS) while Zipkin provides detailed developer-friendly views.

**Learning Objectives**
- Implement distributed tracing with AWS X-Ray SDK and Spring Boot integration
- Configure Zipkin server for detailed trace collection and visualization
- Propagate trace context across synchronous HTTP calls and asynchronous message queues
- Correlate logs with trace IDs for unified incident response
- Analyze trace data to identify latency hotspots and service dependencies

**Key Concepts (Microservices-Specific)**
- Trace vs span vs segment: AWS X-Ray terminology vs OpenTelemetry standard
- Trace context propagation: X-Ray trace header (X-Amzn-Trace-Id) vs W3C Trace Context
- AWS X-Ray vs Zipkin: AWS console integration vs developer-friendly UI (use both!)
- Sampling strategies: always (dev), probability-based (prod 1-10%), rate-limiting
- X-Ray service map: auto-generated with response times, error rates, ALB/EKS/RDS nodes
- Span annotations: tags for metadata (http.method, error flag), logs for events

**Demo Milestones**
1. Add AWS X-Ray SDK dependencies to all services: `spring-cloud-starter-aws-xray`
2. Configure X-Ray daemon as DaemonSet in EKS (runs on every node, collects traces)
3. Add IRSA permissions for X-Ray daemon to call `xray:PutTraceSegments` API
4. Make composite service request, observe in X-Ray console: trace with 4 segments (composite → product → recommendation → review)
5. Deploy Zipkin server in EKS with RDS PostgreSQL backend for persistent storage
6. Configure dual tracing: send to both X-Ray and Zipkin using Micrometer Tracing bridge
7. Add custom span annotations: `@NewSpan`, `@SpanTag` for business context (userId, productId)
8. Configure trace ID propagation in logs: modify logback.xml to include `%X{traceId}` in pattern
9. Test async tracing: add MSK Kafka event, verify span continues across message publish/consume
10. Compare X-Ray service map (shows ALB, EKS, RDS overhead) vs Zipkin detailed view (app-level timings)

**Excalidraw Diagram Frames**
1. **Trace Anatomy** - Single trace with nested spans: composite (parent) → product (child) → RDS query (grandchild), showing start time, duration
2. **Dual Tracing Architecture** - Services → X-Ray daemon (UDP) → X-Ray API, and → Zipkin collector (HTTP/Kafka) → Zipkin backend (RDS)
3. **AWS X-Ray Service Map** - Auto-generated graph: ALB → EKS nodes → composite-service → product/recommendation/review services → RDS instances, with response times and error rates
4. **Trace Context Propagation** - HTTP headers: X-Amzn-Trace-Id + traceparent propagated via RestClient → downstream service extracts → creates child span

**Failure Modes & Debugging Focus**
- **Broken trace propagation**: Child spans not linked to parent, appears as separate traces in X-Ray
  - Debug: Verify RestClient/WebClient is Spring-managed (auto-instrumented), check for manual HTTP clients that bypass instrumentation, verify X-Ray SDK active
- **X-Ray daemon can't send traces**: Traces collected locally but not appearing in AWS console
  - Debug: Check X-Ray daemon logs (`kubectl logs -n kube-system daemonset/xray-daemon`), verify IRSA permissions for `xray:PutTraceSegments`, check VPC endpoints if using private subnets
- **High overhead from dual tracing**: Latency increases 10-15% due to X-Ray + Zipkin collection
  - Debug: Reduce sampling rate (10% in prod), use async Zipkin reporter (non-blocking), disable X-Ray subsegments for non-critical operations

**Production Knobs Checklist**
- [ ] Sampling rate: 100% dev, 1-10% production (adjust based on traffic volume)
- [ ] X-Ray daemon: Resource limits (CPU: 50m, memory: 128Mi per node)
- [ ] X-Ray: Subsegment creation for database calls, HTTP clients (enabled)
- [ ] Zipkin: RDS PostgreSQL backend with retention policy (7-30 days)
- [ ] Zipkin reporter: Async HTTP sender with buffer size (1000 spans default)
- [ ] Custom spans: Business-critical operations annotated (payment, checkout, order placement)
- [ ] Log correlation: traceId included in all log statements via MDC
- [ ] CloudWatch: X-Ray Insights enabled for anomaly detection (latency spikes, error rate)
- [ ] Performance: Verify tracing overhead < 5% (benchmark before/after)

**AI-Assisted Coding Plan**
- **AI Generates**: X-Ray SDK dependencies, X-Ray daemon DaemonSet YAML, Zipkin deployment manifests with RDS backend, logback.xml pattern with traceId
- **Human Validates**: Trace context propagates through all service calls, custom span annotations appear in both X-Ray and Zipkin, log traceId matches both UIs, service map accurate
- **Manual Reasoning**: What operations deserve custom spans (not every method), sampling strategy per environment (cost vs visibility), X-Ray vs Zipkin for different use cases (ops vs dev)

**Homework/Extension PR**
Implement trace-based alerting: create CloudWatch alarm on X-Ray insights (error rate spike or latency anomaly > P95 baseline). Build Lambda function that queries Zipkin API for traces with duration > 10s, sends alert to Slack with traceId link for investigation. Add dashboard comparing X-Ray cost vs observability value. This introduces proactive monitoring with AWS-native tooling.

---

### Session 10: Reactive Microservices Evolution – Non-Blocking I/O at Scale

**Why This Matters in Production**
Traditional blocking I/O wastes threads waiting for slow database or downstream service responses. Reactive microservices handle 10x more concurrent requests with fewer resources, critical for high-traffic services or AWS cost optimization (fewer EKS nodes = lower EC2 costs).

**Learning Objectives**
- Refactor blocking services to reactive using Spring WebFlux and Reactor
- Replace RestTemplate with WebClient for non-blocking HTTP calls
- Integrate reactive Spring Data repositories (R2DBC for PostgreSQL RDS)
- Handle backpressure in reactive streams to prevent memory exhaustion
- Calculate AWS cost savings: reactive services require 50% less memory/CPU

**Key Concepts (Microservices-Specific)**
- Reactive manifesto: responsive, resilient, elastic, message-driven
- Event loop model vs thread-per-request: resource utilization comparison (8 threads vs 100 threads for same throughput)
- Backpressure propagation across service boundaries (HTTP/2, Kafka)
- Reactive composition: Mono.zip for parallel calls, flatMap for sequential chaining
- R2DBC for reactive SQL access with RDS PostgreSQL (vs blocking JDBC)
- Debugging reactive stack traces (reactor.core.publisher.Hooks.onOperatorDebug)

**Demo Milestones**
1. Refactor product-service to Spring WebFlux: replace `@RestController` with reactive handlers
2. Migrate PostgreSQL repository from JPA to R2DBCRepository (reactive SQL)
3. Refactor composite service: replace RestTemplate with WebClient.Builder
4. Implement parallel aggregation with Mono.zip: call product/recommendation/review concurrently, combine responses
5. Add reactive circuit breaker: ReactiveCircuitBreaker from Resilience4j
6. Load test comparison: blocking composite (100 threads, 200 RPS) vs reactive (event loop, 1000+ RPS on same resources)
7. Handle backpressure scenario: slow consumer (review-service) → backpressure signals → composite service buffers/drops requests
8. Deploy reactive services to EKS: reduce memory requests from 512Mi to 256Mi per pod
9. Calculate cost savings: 50% memory reduction = 2x pod density = fewer EC2 nodes

**Excalidraw Diagram Frames**
1. **Blocking vs Reactive Threading** - Side-by-side: Thread-per-request (100 threads for 200 concurrent requests) vs Event Loop (8 threads for 1000 requests)
2. **Reactive Composition in Composite Service** - Mono.zip diagram: 3 parallel WebClient calls → combine results → return Mono<ProductAggregate>
3. **Backpressure Flow** - Slow downstream service → limited buffering → backpressure signal propagates → ALB returns 503 instead of queuing infinitely
4. **AWS Cost Optimization** - EKS cluster: 10 blocking services (5GB total, 10 x t3.medium nodes) vs 10 reactive services (2.5GB total, 5 x t3.medium nodes) = $500/month savings

**Failure Modes & Debugging Focus**
- **Blocking calls in reactive pipeline**: Thread exhaustion despite WebFlux (e.g., JDBC blocks threads)
  - Debug: Use blockhound library to detect blocking calls, replace JDBC with R2DBC, wrap unavoidable blocking (S3 SDK) with subscribeOn(Schedulers.boundedElastic())
- **Uncontrolled buffering**: Memory grows unbounded when downstream can't keep up
  - Debug: Add buffer limits with overflow strategy (BufferOverflowStrategy.DROP_LATEST), implement reactive rate limiting with Redis
- **Opaque stack traces**: Error stack trace shows only reactive operators, not application code
  - Debug: Enable Hooks.onOperatorDebug() in dev (10% performance cost), use Reactor context for request metadata, add custom checkpoint operators

**Production Knobs Checklist**
- [ ] WebClient: Connection pool size (max connections per host, default 500)
- [ ] WebClient: Timeout configuration (response timeout 30s, read timeout 10s)
- [ ] R2DBC: Connection pool size (smaller than JDBC: 10-20 vs 50-100)
- [ ] R2DBC: RDS PostgreSQL endpoint (use read replicas for queries)
- [ ] Reactive circuit breaker: Same threshold tuning as blocking version
- [ ] Backpressure: Buffer size limits (1000 items default → configure based on memory)
- [ ] Scheduler: boundedElastic size for blocking operations (default 10x CPU cores)
- [ ] K8s resources: Reduce memory limits (reactive uses less: 256Mi vs 512Mi)
- [ ] Monitoring: Reactor metrics (active subscriptions, pending tasks) via CloudWatch

**AI-Assisted Coding Plan**
- **AI Generates**: WebFlux controller signatures with Mono/Flux, WebClient bean configuration, R2DBC repository interfaces, blockhound configuration
- **Human Validates**: Blocking calls eliminated (verified with blockhound), parallel aggregation actually runs concurrently (check X-Ray span timings), backpressure handling works under load
- **Manual Reasoning**: Which services benefit from reactive (high I/O wait: composite, recommendation) vs which don't (CPU-bound: image processing), error handling strategy in reactive pipelines, backpressure strategy per endpoint

**Homework/Extension PR**
Implement streaming responses: create /api/products/stream endpoint that returns Flux<Product> with Server-Sent Events (SSE). Load test: compare traditional pagination (10 requests for 100 products) vs streaming (1 connection for 100 products). Measure memory usage and latency. Calculate AWS cost savings: fewer EKS nodes for same throughput. Build business case presentation: reactive adoption ROI analysis.

---

### Session 11: Event-Driven Architecture with Amazon MSK (Kafka) & Saga Pattern

**Why This Matters in Production**
Synchronous REST calls create tight coupling and cascade failures. Event-driven architecture enables asynchronous workflows, temporal decoupling, and eventual consistency for distributed transactions across service boundaries. Amazon MSK provides fully managed Kafka with automated patching, scaling, and AWS integration.

**Learning Objectives**
- Design event-driven workflows with Amazon MSK (Managed Kafka) for inter-service communication
- Implement choreography-based saga pattern for distributed transactions
- Handle eventual consistency with compensation logic (rollback alternatives)
- Ensure exactly-once processing semantics with Kafka transactions and idempotency
- Monitor Kafka consumer lag with CloudWatch and MSK metrics

**Key Concepts (Microservices-Specific)**
- Event-driven vs request-driven: temporal decoupling, resilience to downstream failures
- Saga pattern: choreography (event-driven) vs orchestration (Step Functions)
- Amazon MSK vs self-managed Kafka: automated ops, CloudWatch integration, IAM authentication via IRSA
- Kafka consumer groups for scalable event processing (partition assignment)
- Idempotency: handling duplicate events (Kafka at-least-once delivery)
- Event sourcing vs change data capture (CDC with DynamoDB Streams or RDS Binlog)
- Dead letter topics for poison messages that fail processing repeatedly

**Demo Milestones**
1. Provision Amazon MSK cluster via Terraform: 3 brokers across 3 AZs, kafka.t3.small instance type
2. Configure MSK IAM authentication (no plaintext passwords, uses IRSA for EKS pods)
3. Create ServiceAccount with IRSA annotation: `eks.amazonaws.com/role-arn: arn:aws:iam::ACCOUNT:role/msk-producer-role`
4. Create ProductEvent domain event: ProductCreated, ProductUpdated, ProductDeleted
5. Refactor product-service to publish events on POST/PUT/DELETE operations
6. Implement product-events-processor service: consumes ProductEvents, updates read model in DynamoDB or RDS
7. Add notification-service: consumes ProductEvents, sends via Amazon SNS/SES
8. Implement saga: CreateOrder event → ReserveInventory → ProcessPayment → FulfillOrder (or compensation chain on failure)
9. Configure Kafka consumer with error handling: retry with backoff → dead letter topic after 3 failures
10. Test eventual consistency: create product → briefly unavailable in read model → eventually appears (sub-second)
11. Monitor in CloudWatch: consumer lag, message throughput, error rates via MSK metrics

**Excalidraw Diagram Frames**
1. **Event-Driven Flow** - Product-service → MSK topic (ProductEvents) → multiple consumers (events-processor in Fargate, notification-service via SNS) in parallel
2. **Saga Choreography** - Order-service emits OrderCreated → Inventory-service consumes → emits InventoryReserved → Payment-service consumes → emits PaymentProcessed → Order-service consumes → completes saga
3. **Compensation Flow** - Payment fails → emit PaymentFailed → Inventory-service consumes → releases reserved inventory (compensation via DynamoDB conditional update)
4. **MSK Architecture with IRSA** - EKS pods with ServiceAccount → assume IAM role → authenticate to MSK → produce/consume events

**Failure Modes & Debugging Focus**
- **Consumer lag growing unbounded**: Processor can't keep up with event production rate
  - Debug: Scale consumers (add MSK partitions + K8s HPA for consumer pods), optimize processing (batch DynamoDB writes with BatchWriteItem), add backpressure (rate limit producers)
- **Duplicate event processing**: Consumer crashes after processing but before committing offset
  - Debug: Make processing idempotent (DynamoDB conditional writes with event ID, track processed IDs in ElastiCache Redis with TTL), use Kafka transactions for exactly-once
- **Saga stuck in intermediate state**: Payment succeeds but fulfillment never triggered
  - Debug: Add saga state tracking in DynamoDB with TTL for alerts, timeout-based compensation trigger (Lambda scheduled job), implement saga coordinator pattern with Step Functions

**Production Knobs Checklist**
- [ ] MSK: Instance type and broker count (kafka.t3.small dev, kafka.m5.large prod, min 3 brokers)
- [ ] MSK: Storage per broker (100GB+ EBS), auto-scaling storage enabled
- [ ] MSK: IAM authentication enabled (no SASL/SCRAM plaintext passwords)
- [ ] MSK topic: Partition count based on max consumer parallelism (start with 3-6)
- [ ] MSK topic: Replication factor 3 (for durability across AZs)
- [ ] Kafka producer: Acks=all for guaranteed durability, retries=MAX_INT
- [ ] Kafka consumer: enable.auto.commit=false (manual commit after processing)
- [ ] Kafka consumer: max.poll.records (batch size, default 500, tune based on processing time)
- [ ] Dead letter topic: Retention policy (7-30 days), CloudWatch alarm on message count > 100
- [ ] CloudWatch: Consumer lag alerts (alert if lag > 1000 messages or growing for > 10 min)
- [ ] Idempotency: Event ID stored in DynamoDB with TTL for deduplication (7 days retention)

**AI-Assisted Coding Plan**
- **AI Generates**: Kafka producer/consumer configuration with IAM auth, event class structures, MSK Terraform module, DLT config, ServiceAccount with IRSA
- **Human Validates**: Events actually published to MSK (check with kafka-console-consumer), consumer processes events in order, compensation logic works in failure scenarios, IAM auth working
- **Manual Reasoning**: Event schema design (what fields to include, versioning strategy), saga workflow design (choreography vs orchestration with Step Functions), idempotency strategy per event type

**Homework/Extension PR**
Implement event versioning: create ProductCreatedV2 event with additional fields (inventory count, category), deploy both V1 and V2 consumers simultaneously, verify backward compatibility. Add AWS Glue Schema Registry for Avro-based schema evolution with MSK integration. Configure schema validation on producer side. This forces thinking about event contract evolution before breaking production consumers.

---

### Session 12: Helm Charts & Kustomize for Multi-Environment AWS EKS Deployment

**Why This Matters in Production**
Raw YAML manifests become unmaintainable across AWS environments (dev/staging/prod EKS clusters). Helm provides templating and versioning while Kustomize offers declarative overlays for environment-specific configuration. AWS-native secrets integration (Secrets Manager, Parameter Store) eliminates plaintext credentials in ConfigMaps.

**Learning Objectives**
- Package microservices as Helm charts with parameterized configuration for EKS deployment
- Use Kustomize overlays for environment-specific patches (dev/staging/prod EKS clusters)
- Integrate AWS Secrets Manager via External Secrets Operator with IRSA
- Configure environment-specific AWS resource references (RDS endpoints, MSK clusters per environment)
- Implement GitOps-ready structure with values separated from templates

**Key Concepts (Microservices-Specific)**
- Helm chart structure: templates, values.yaml, Chart.yaml with AWS-specific parameters
- Kustomize overlays: base/ + overlays/dev/ + overlays/prod/ for environment patching
- External Secrets Operator: syncs AWS Secrets Manager → Kubernetes Secrets with IRSA authentication
- AWS-specific Helm values: EKS cluster name, VPC ID, RDS endpoint, MSK bootstrap servers per environment
- Config update strategies: immutable ConfigMaps with rolling restart vs dynamic refresh with Spring Cloud Kubernetes
- Helm release versioning for rollback capability with AWS-tagged resources

**Demo Milestones**
1. Create Helm chart for product-service with AWS-specific values: `RDS_ENDPOINT`, `MSK_BOOTSTRAP_SERVERS`, `AWS_REGION`
2. Template Deployment with IRSA ServiceAccount: `eks.amazonaws.com/role-arn` annotation for AWS permissions
3. Install External Secrets Operator in EKS: `helm install external-secrets external-secrets/external-secrets`
4. Create ExternalSecret resource: sync AWS Secrets Manager secret to Kubernetes Secret
5. Mount AWS secrets in Deployment: reference Kubernetes Secret created by External Secrets Operator
6. Create Kustomize base: common manifests (deployment, service, hpa) shared across environments
7. Create Kustomize overlays: overlays/dev/kustomization.yaml patches for dev EKS cluster (RDS dev endpoint, 1 replica)
8. Create overlays/prod/kustomization.yaml: prod EKS cluster patches (RDS prod endpoint, 5 replicas, PodDisruptionBudget)
9. Deploy dev with Kustomize: `kubectl apply -k overlays/dev` → targets dev EKS cluster, uses dev RDS
10. Deploy prod with Helm: `helm install product-service ./chart -f values-prod.yaml` → targets prod EKS, uses prod AWS resources
11. Test secret rotation: update secret in AWS Secrets Manager → External Secrets syncs within 30s → rolling restart updates pods

**Excalidraw Diagram Frames**
1. **Helm + Kustomize Strategy** - Helm for templating + versioning, Kustomize for environment-specific overlays (complementary, not competing)
2. **AWS Multi-Environment Architecture** - Dev EKS cluster (dev VPC, RDS dev, MSK dev) vs Prod EKS cluster (prod VPC, RDS prod, MSK prod), same Helm chart with different values
3. **External Secrets Operator Flow** - EKS pod with IRSA → assumes IAM role → reads AWS Secrets Manager → External Secrets Operator syncs → creates Kubernetes Secret → mounted in pod
4. **GitOps Directory Structure** - base/ (common), overlays/dev/ (dev patches), overlays/prod/ (prod patches), helm-charts/ (versioned charts)

**Failure Modes & Debugging Focus**
- **External Secrets Operator can't read Secrets Manager**: ExternalSecret shows "SecretSyncFailed"
  - Debug: Check IRSA role permissions (`secretsmanager:GetSecretValue`), verify ServiceAccount annotation, check VPC endpoints if using private subnets without NAT
- **Kustomize overlay not applying**: Expected patches not reflected in deployed resources
  - Debug: Run `kubectl kustomize overlays/dev` to preview output, verify patch paths match base resources, check indentation in YAML
- **Helm upgrade fails with AWS resource not found**: RDS endpoint in values-prod.yaml points to non-existent instance
  - Debug: Validate AWS resource ARNs before Helm install, use Terraform outputs to populate Helm values, add pre-upgrade hooks to validate AWS resources

**Production Knobs Checklist**
- [ ] Helm chart: AWS region parameter (matches EKS cluster region)
- [ ] Helm chart: Environment-specific RDS endpoints (dev-db.xxx.rds.amazonaws.com vs prod-db.xxx.rds.amazonaws.com)
- [ ] Helm chart: MSK bootstrap servers per environment (comma-separated list)
- [ ] External Secrets Operator: Refresh interval (default 1h, reduce to 5min for dev, keep 1h for prod)
- [ ] External Secrets Operator: IRSA role with least-privilege permissions (only specific secret ARNs)
- [ ] Kustomize overlays: Replica count per environment (dev: 1, prod: 5+)
- [ ] Kustomize overlays: Resource limits per environment (dev: 256Mi, prod: 512Mi)
- [ ] Kustomize overlays: PodDisruptionBudget for prod only (minAvailable: 50%)
- [ ] ConfigMap: Environment-aware AWS service discovery (e.g., CloudWatch log group name includes environment)
- [ ] Helm hooks: pre-upgrade job to validate AWS connectivity (RDS reachable, MSK topics exist)

**AI-Assisted Coding Plan**
- **AI Generates**: Helm chart templates with AWS placeholders, Kustomize base + overlays structure, ExternalSecret manifests with IRSA annotations, Terraform outputs → Helm values mapping script
- **Human Validates**: Helm template renders correctly (`helm template --debug`), Kustomize preview matches expectations, External Secrets actually syncs from AWS Secrets Manager, pods can connect to AWS resources (RDS, MSK)
- **Manual Reasoning**: Which configuration belongs in Helm values (AWS resource ARNs) vs ConfigMaps (app config) vs Secrets Manager (credentials), Kustomize vs Helm decision per team preference, secret rotation strategy

**Homework/Extension PR**
Implement multi-region EKS deployment: create Helm chart + Kustomize overlays for us-east-1 and us-west-2 EKS clusters. Use Route 53 weighted routing to split traffic 50/50 between regions. Add RDS read replicas in secondary region for low-latency reads. Configure MSK multi-region replication (MirrorMaker 2). Test failover: kill primary region → traffic shifts to secondary → validate data consistency. This introduces disaster recovery thinking with AWS multi-region architecture.

---

### Session 13: Service Mesh with Istio on AWS EKS – mTLS, Traffic Management & ALB Integration

**Why This Matters in Production**
Implementing resilience, security, and observability in every service creates code duplication and deployment coupling. Istio's sidecar pattern externalizes these concerns to infrastructure, enabling policy enforcement without code changes. On AWS EKS, Istio complements ALB Ingress for advanced traffic routing while mTLS secures pod-to-pod communication across VPC subnets.

**Learning Objectives**
- Deploy Istio service mesh to AWS EKS cluster with sidecar injection and AWS VPC CNI considerations
- Configure automatic mTLS for service-to-service communication without code changes
- Integrate Istio Gateway with AWS ALB Ingress Controller for edge routing
- Implement traffic management with VirtualServices and DestinationRules (canary deployments on EKS)
- Apply resilience patterns via Istio DestinationRules (circuit breaker, timeout, retry) as alternative to Resilience4j
- Monitor Istio telemetry with AWS X-Ray integration and CloudWatch metrics

**Key Concepts (Microservices-Specific)**
- Sidecar proxy pattern: Envoy proxies intercept all traffic, enforce policies with AWS VPC CNI awareness
- Control plane (istiod) vs data plane (Envoy proxies) resource consumption on EKS worker nodes
- mTLS encryption between pods across EKS subnets with automatic certificate rotation
- Traffic splitting for canary deployments (90% v1, 10% v2) on production EKS clusters
- Fault injection for chaos engineering (delay, abort requests to simulate AWS AZ failures)
- Istio Gateway + AWS ALB integration: Istio handles east-west (internal) traffic, ALB handles north-south (internet-facing)

**Demo Milestones**
1. Install Istio to AWS EKS: `eksctl utils associate-iam-oidc-provider`, then `istioctl install --set profile=default --set values.global.proxy.resources.requests.cpu=50m`
2. Enable sidecar injection: `kubectl label namespace default istio-injection=enabled`
3. Redeploy services: `kubectl rollout restart deployment` → observe Envoy sidecars injected (2 containers per pod)
4. Verify mTLS with strict mode: create PeerAuthentication with STRICT mTLS, test with `istioctl proxy-config secret`
5. Configure Istio Gateway with ALB integration: Gateway resource + ALB Ingress annotation for internet-facing traffic
6. Create VirtualService for routing: ALB → Istio Gateway (port 80) → internal services with Envoy mTLS
7. Implement canary deployment on EKS: deploy product-service-v2, create VirtualService with 90/10 weight split across EKS node groups
8. Add DestinationRule with circuit breaker: consecutive errors threshold 5, ejection time 30s, verify with `kubectl describe destinationrule`
9. Inject faults to simulate AWS issues: add delay (2s) to 10% of requests, abort 5% with HTTP 503 to simulate AZ failure
10. Compare Resilience4j (app-level) vs Istio policies (mesh-level): keep Resilience4j for business logic retries, use Istio for infrastructure failures
11. Enable AWS X-Ray integration: configure Istio telemetry to send traces to X-Ray daemon running as DaemonSet
12. Explore Kiali dashboard: service graph with EKS node distribution, traffic metrics, mutual TLS status validation

**Excalidraw Diagram Frames**
1. **Istio on AWS EKS Architecture** - Control plane (istiod on EKS worker nodes) pushing config to data plane (Envoy sidecars), AWS VPC CNI manages pod IPs
2. **North-South vs East-West Traffic** - Internet → Route 53 → ALB (north-south) → Istio Gateway → Envoy sidecars with mTLS (east-west) → services across EKS subnets
3. **mTLS Flow Across VPC Subnets** - Client pod (subnet A) → client Envoy (encrypt) → AWS VPC routing → server Envoy (subnet B, decrypt) → server pod, certificates auto-issued by Istio CA
4. **Canary Deployment with EKS Node Groups** - VirtualService routes 90% traffic to stable node group (v1), 10% to canary node group (v2), monitor with CloudWatch metrics
5. **Fault Injection for AWS Resilience Testing** - VirtualService injects delay/abort to simulate AZ failure, observe circuit breaker behavior and CloudWatch alarms

**Failure Modes & Debugging Focus**
- **Sidecar not injected on EKS**: Pods don't have Envoy proxy despite namespace labeled
  - Debug: Check istio-injection label on namespace, verify Istio control plane running (`kubectl get pods -n istio-system`), redeploy pods (not just restart), check EKS worker node capacity (Envoy increases pod resource consumption)
- **mTLS STRICT mode breaks communication**: Services can't communicate after enabling STRICT PeerAuthentication
  - Debug: Verify all pods have Envoy sidecars (mixed Istio/non-Istio pods fail with STRICT), check certificates issued with `istioctl proxy-config secret`, ensure VPC security groups allow pod-to-pod traffic on mTLS ports
- **Traffic split not working on EKS**: All traffic going to v1 despite VirtualService 50/50 split
  - Debug: Verify DestinationRule subsets match EKS pod labels, check VirtualService applies to correct host, use Kiali to visualize routing, verify EKS node groups have sufficient capacity for both versions
- **ALB + Istio Gateway integration failure**: ALB health checks fail, pods marked unhealthy
  - Debug: Configure Istio Gateway health check port (15021), add ALB Ingress annotation for health check path, verify security groups allow ALB → EKS pod traffic on gateway port

**Production Knobs Checklist**
- [ ] Istio profile: Minimal for EKS production (default profile, not demo which includes addons)
- [ ] Sidecar resources on EKS: CPU request 50m, memory 128Mi per sidecar (multiply by pod count for EKS capacity planning)
- [ ] EKS worker node sizing: Account for Envoy overhead (each pod gets +128Mi memory), use t3.large minimum for Istio workloads
- [ ] mTLS: STRICT mode in production EKS, PERMISSIVE during migration from ALB-only
- [ ] VirtualService: Timeout per route (30s default, reduce for real-time APIs)
- [ ] DestinationRule: Circuit breaker thresholds (consecutive errors: 5, ejection time: 30s, review per service)
- [ ] DestinationRule: Connection pool limits (max connections per host: 100, tune for RDS/MSK connection pooling)
- [ ] Istio Gateway + ALB: Use ALB for internet-facing traffic with AWS WAF, Istio Gateway for internal mesh routing only
- [ ] AWS X-Ray integration: Enable via Istio telemetry config, send traces to X-Ray daemon DaemonSet with IRSA
- [ ] CloudWatch: Export Istio Envoy metrics (connections, requests, latency) via CloudWatch agent
- [ ] Telemetry: Sample rate for tracing (1-10% in production to reduce X-Ray costs)

**AI-Assisted Coding Plan**
- **AI Generates**: VirtualService YAML, DestinationRule YAML, Gateway + ALB Ingress YAML, Istio EKS installation script with eksctl, AWS X-Ray telemetry config
- **Human Validates**: Traffic routing actually splits as configured (test with curl loops from EKS pods), circuit breaker opens on failures (check Envoy stats), mTLS enforced across EKS subnets (verify with `istioctl proxy-config secret` and Kiali), ALB health checks pass
- **Manual Reasoning**: Canary rollout percentage schedule on production EKS (10% → 25% → 50% → 100% over days), circuit breaker thresholds based on service SLA and AWS resource limits, which policies to enforce at Istio mesh level (infrastructure failures, timeouts) vs app level with Resilience4j (business logic retries, bulkheads)

**Homework/Extension PR**
Implement progressive delivery on AWS EKS: automate canary analysis with Flagger (Istio + CloudWatch integration). Deploy new version → Flagger gradually shifts traffic (10% → 50% → 100%) while monitoring CloudWatch metrics (error rate, latency P95). Automatic rollback if metrics degrade. Add CloudWatch Insights queries for success criteria (e.g., error rate < 1%, latency < 500ms). Integrate with AWS SNS for deployment notifications. This shows GitOps-style deployment automation with AWS-native monitoring.

---

### Session 14: Hybrid Logging with EFK Stack + AWS CloudWatch – Structured Logs & Multi-Tenant Observability

**Why This Matters in Production**
Debugging incidents across 10+ microservices on AWS EKS requires unified log aggregation. AWS CloudWatch Logs provide native AWS integration with compliance-ready retention, while EFK stack offers powerful search and developer-friendly Kibana UI. A hybrid approach leverages both: CloudWatch for compliance and alerting, EFK for deep log analysis.

**Learning Objectives**
- Deploy EFK stack (Elasticsearch, Fluentd, Kibana) to AWS EKS for developer log analysis
- Configure Fluentd to send logs to both Elasticsearch and AWS CloudWatch Logs simultaneously
- Implement structured JSON logging in Spring Boot with Logback encoder including AWS metadata
- Correlate logs with AWS X-Ray traces using traceId in CloudWatch Insights queries
- Build Kibana dashboards for developer analysis + CloudWatch dashboards for operational monitoring
- Manage log volume costs: EFK for 7-day dev analysis, CloudWatch for 30-90 day compliance retention

**Key Concepts (Microservices-Specific)**
- Hybrid logging architecture: pods → Fluentd DaemonSet → Elasticsearch (developer search) + CloudWatch Logs (compliance/alerting)
- Structured logging: JSON format with AWS metadata (cluster name, namespace, pod name, EKS node ID)
- Log correlation: traceId from Micrometer Tracing + AWS X-Ray propagated to MDC, searchable in both Kibana and CloudWatch Insights
- CloudWatch Log Groups: per-service log groups with different retention policies (dev: 7 days, prod: 90 days)
- Cost optimization: EFK for short-term analysis (cheaper storage), CloudWatch for long-term compliance (S3 archival)
- CloudWatch Insights queries: SQL-like syntax for log analysis, alerting, and anomaly detection

**Demo Milestones**
1. Deploy Elasticsearch as StatefulSet with AWS EBS persistent volumes
2. Configure Fluentd DaemonSet with dual output: Elasticsearch + CloudWatch Logs (requires IRSA permissions)
3. Create CloudWatch Log Groups per service: `/aws/eks/product-catalog/product-service`, `/aws/eks/product-catalog/composite-service`
4. Add IRSA permissions to Fluentd ServiceAccount: `logs:CreateLogGroup`, `logs:CreateLogStream`, `logs:PutLogEvents`
5. Deploy Kibana with Elasticsearch backend, expose via ALB Ingress with AWS Cognito authentication (secured)
6. Configure Spring Boot services to output JSON logs with AWS metadata: cluster name, namespace, pod name in logback-spring.xml
7. Add traceId from AWS X-Ray to MDC: appears in both Kibana and CloudWatch Insights
8. Generate traffic → observe logs in Kibana: search by traceId, filter by service
9. Test CloudWatch Insights query: `fields @timestamp, @message, traceId | filter service = "product-service" | filter level = "ERROR" | stats count() by bin(5m)`
10. Create Kibana dashboard for developers: error rate per service, latency histogram, full-text search
11. Create CloudWatch dashboard for operations: metric filters for error count, CloudWatch Alarms on error rate spike
12. Configure log retention: Elasticsearch ILM policy (7 days for dev, 14 days for prod), CloudWatch retention (90 days prod for compliance)
13. Simulate error scenario: throw exception → correlate across both Kibana (detailed logs) and CloudWatch (metric alarm triggers)
14. Calculate cost comparison: Elasticsearch on EKS (~$200/month for 3-node cluster) vs CloudWatch Logs (~$0.50/GB ingestion + $0.03/GB storage)

**Excalidraw Diagram Frames**
1. **Hybrid Logging Architecture** - EKS pods → Fluentd DaemonSet → Elasticsearch (developer search) + CloudWatch Logs (compliance/alerting) simultaneously
2. **Structured Log Format with AWS Metadata** - JSON log line: timestamp, level, service, traceId (X-Ray), cluster name, namespace, pod name, node ID, message
3. **Log Correlation Flow** - Single AWS X-Ray trace → filter Kibana by traceId (detailed logs) OR CloudWatch Insights by traceId (aggregate metrics) → see all related logs
4. **Cost-Optimized Retention Strategy** - Elasticsearch: 7-14 days (developer analysis, cheap), CloudWatch: 90 days (compliance, S3 archival available), comparison chart showing cost per GB
5. **Developer vs Operations Workflows** - Developers use Kibana (full-text search, complex queries), Operations use CloudWatch (alarms, dashboards, AWS console integration)

**Failure Modes & Debugging Focus**
- **Elasticsearch cluster out of memory on EKS**: Too many log fields indexed, heap exhaustion, EBS volume full
  - Debug: Configure field mapping limits, disable indexing for verbose fields (only store), tune JVM heap size (50% of pod memory), monitor EBS volume usage with CloudWatch, consider using Amazon OpenSearch Service (managed Elasticsearch) instead
- **Fluentd can't send to CloudWatch Logs**: IRSA permissions denied, throttling errors from CloudWatch API
  - Debug: Verify IRSA role trust policy allows EKS service account, check IAM role permissions for `logs:PutLogEvents`, increase Fluentd concurrent workers, monitor CloudWatch throttle metrics, consider upgrading to Fluent Bit (lighter weight)
- **Logs missing traceId from AWS X-Ray**: Some requests don't have traceId in log statements
  - Debug: Verify Micrometer Tracing + AWS X-Ray SDK enabled, check MDC context propagation in reactive/async operations, ensure X-Ray daemon receiving traces, verify trace sampling isn't dropping requests
- **High CloudWatch Logs costs**: Ingesting 100GB+/day from verbose logging
  - Debug: Reduce log verbosity (ERROR/WARN only in prod), filter out health check logs in Fluentd config, use CloudWatch Logs Insights to identify noisy services, implement log sampling (10% for DEBUG logs)

**Production Knobs Checklist**
- [ ] Elasticsearch on EKS: Cluster size (3+ nodes for HA), heap size (50% of pod memory, max 32GB)
- [ ] Elasticsearch: EBS gp3 volumes (3000 IOPS baseline, more cost-effective than gp2)
- [ ] Elasticsearch: ILM policy (7-14 days retention for dev analysis)
- [ ] Fluentd: IRSA ServiceAccount with `logs:CreateLogGroup`, `logs:PutLogEvents` permissions
- [ ] Fluentd: Dual output config (Elasticsearch + CloudWatch Logs), buffer size per output
- [ ] CloudWatch Log Groups: Per-service groups with environment prefix `/aws/eks/CLUSTER/SERVICE`
- [ ] CloudWatch: Retention policy (90 days prod for compliance, 7 days dev for cost savings)
- [ ] CloudWatch Metric Filters: Extract error counts, latency metrics from log patterns for alarms
- [ ] Spring Boot: JSON logging with AWS metadata (cluster, namespace, pod), traceId from X-Ray
- [ ] Spring Boot: Log level per environment (DEBUG in dev, INFO in prod)
- [ ] Kibana: Expose via ALB with AWS Cognito authentication (secured), index pattern for EKS logs
- [ ] CloudWatch Logs Insights: Saved queries for common investigations (error rate, trace lookup)

**AI-Assisted Coding Plan**
- **AI Generates**: EFK + CloudWatch dual-output Fluentd config, IRSA ServiceAccount YAML, logback-spring.xml with AWS metadata fields, CloudWatch Log Group Terraform definitions, CloudWatch Insights sample queries
- **Human Validates**: JSON logs appear in both Elasticsearch and CloudWatch, traceId searchable in Kibana and CloudWatch Insights, IRSA permissions working (no access denied errors), log correlation works with AWS X-Ray traces, Kibana accessible via ALB with authentication
- **Manual Reasoning**: Which logs go to both systems vs CloudWatch-only (compliance logs), log retention strategy per environment (cost vs auditability), Elasticsearch sizing for expected log volume, when to use Amazon OpenSearch Service (managed) vs self-hosted Elasticsearch on EKS

**Homework/Extension PR**
Implement hybrid log alerting: create CloudWatch Metric Filter to extract error rate from logs → CloudWatch Alarm triggers on > 10 errors/min → SNS topic → Lambda function queries Kibana/Elasticsearch for detailed context → posts to Slack with traceIds and log context. Add CloudWatch Logs Insights query to find top 10 error messages per service. Compare cost: CloudWatch Logs alerting (~$0.50/alarm) vs Elasticsearch Watcher (included in cluster cost). This introduces AWS-native alerting with enrichment from EFK stack.

---

### Session 15: Hybrid Monitoring with Prometheus/Grafana + AWS CloudWatch Container Insights

**Why This Matters in Production**
Logs tell you *what* happened after the fact. Metrics tell you *how* the system is performing in real-time. AWS EKS teams face a choice: Prometheus/Grafana (open-source, powerful querying, portable) vs CloudWatch Container Insights (AWS-native, auto-scaling metrics, no self-hosting). A hybrid approach leverages both: Prometheus for application metrics + custom dashboards, CloudWatch for infrastructure metrics + AWS integration.

**Learning Objectives**
- Deploy Prometheus to EKS for scraping application metrics from Spring Boot microservices
- Enable AWS CloudWatch Container Insights for EKS cluster and node-level metrics
- Configure Grafana with dual data sources: Prometheus + CloudWatch for unified dashboards
- Implement custom business metrics with Micrometer (counters, gauges, timers) exported to both systems
- Create alerting: Prometheus Alertmanager for application SLOs, CloudWatch Alarms for AWS resource thresholds
- Compare cost and capabilities: Prometheus storage costs vs CloudWatch API costs

**Key Concepts (Microservices-Specific)**
- Pull-based metrics (Prometheus scrapes `/actuator/prometheus`) vs push-based (CloudWatch agent)
- Metric types: counter, gauge, histogram, summary (Prometheus) vs standard/custom metrics (CloudWatch)
- PromQL vs CloudWatch Metrics Insights: query languages for aggregations
- CloudWatch Container Insights: automatic CPU, memory, network, disk metrics per pod/node/cluster
- Dual metric export: Micrometer supports both Prometheus and CloudWatch backends simultaneously
- SLI/SLO tracking: Prometheus for fine-grained percentiles (P95, P99), CloudWatch for operational alerts
- Cost comparison: Prometheus storage (~$50/month for 15-day retention) vs CloudWatch (~$0.30/metric/month)

**Demo Milestones**
1. Enable AWS CloudWatch Container Insights on EKS: `eksctl utils update-cluster-logging --enable-types=all`, install CloudWatch agent + Fluent Bit as DaemonSet
2. Verify Container Insights in AWS Console: cluster CPU/memory, pod-level metrics, node performance
3. Deploy Prometheus to EKS with persistent storage (EBS gp3 volume): `helm install prometheus prometheus-community/prometheus`
4. Configure Prometheus ServiceMonitor for service discovery: scrape pods with `prometheus.io/scrape: "true"` annotation
5. Add Prometheus scrape configs for Spring Boot: `/actuator/prometheus` endpoint on all services
6. Deploy Grafana, add dual data sources: Prometheus (application metrics) + CloudWatch (Container Insights)
7. Import pre-built dashboards: Spring Boot Statistics (ID 10280) + CloudWatch Container Insights dashboard
8. Verify both metric sources: Prometheus shows HTTP request rate, CloudWatch shows EKS node CPU and pod memory
9. Add custom business metric with dual export: MeterRegistry counter for `products_created_total`, configure Micrometer to send to both Prometheus and CloudWatch
10. Create unified Grafana dashboard: products created/hour (Prometheus), EKS pod autoscaling events (CloudWatch), error rate per service (Prometheus)
11. Configure Prometheus alerting rule: error rate > 1% for 5 minutes, route to Alertmanager → SNS topic
12. Configure CloudWatch Alarm: pod memory > 80% for 10 minutes, SNS topic → PagerDuty
13. Test alerts: trigger errors → Prometheus alert fires → SNS → Slack; simulate memory leak → CloudWatch alarm fires → PagerDuty
14. Add circuit breaker metrics: Resilience4j exposes circuit state to Prometheus, visualize in Grafana with thresholds
15. Compare costs: calculate Prometheus storage costs (EBS $0.08/GB + EC2 for server) vs CloudWatch custom metrics ($0.30/metric/month)

**Excalidraw Diagram Frames**
1. **Hybrid Monitoring Architecture** - EKS pods expose metrics → Prometheus scrapes (application metrics) + CloudWatch agent pushes (infrastructure metrics) → Grafana queries both for unified view
2. **Dual Data Source Flow** - Grafana dashboard queries Prometheus (HTTP latency, business metrics) AND CloudWatch (pod CPU, autoscaling events) simultaneously, merged in single visualization
3. **PromQL vs CloudWatch Insights** - Side-by-side comparison: Prometheus histogram_quantile(0.95, ...) for P95 latency vs CloudWatch PERCENTILE(http_duration, 95) syntax
4. **Alerting Comparison** - Application SLO breach: Prometheus rule → Alertmanager → SNS; Infrastructure threshold: CloudWatch Alarm → SNS → PagerDuty
5. **Cost Breakdown** - Bar chart: Prometheus on EKS (EBS storage + EC2 compute = ~$80/month) vs CloudWatch custom metrics (10 metrics x $0.30 = $3/month for standard, but $100+/month for high-cardinality business metrics)

**Failure Modes & Debugging Focus**
- **Prometheus storage full on EKS**: TSDB disk space exhausted, can't scrape new metrics, EBS volume at capacity
  - Debug: Configure retention policy (default 15 days, reduce to 7 for cost savings), resize EBS volume (requires pod restart), tune scrape interval (15s → 30s), enable EBS volume monitoring in CloudWatch
- **CloudWatch Container Insights not showing pod metrics**: Agent running but no data in console
  - Debug: Verify IRSA permissions for CloudWatch agent (`cloudwatch:PutMetricData`), check FluentBit logs for errors, ensure VPC endpoints configured for private subnets, verify Container Insights enabled at cluster level in eksctl
- **Grafana can't query CloudWatch**: "Unable to call AWS API" error
  - Debug: Add IRSA to Grafana ServiceAccount with `cloudwatch:GetMetricStatistics` permission, verify AWS region matches EKS cluster, check security groups allow egress to CloudWatch API endpoints
- **High CloudWatch costs from custom metrics**: $500+/month from high-cardinality metrics
  - Debug: Reduce metric dimensions (avoid pod name in labels, use service name only), use Prometheus for high-cardinality business metrics, send only SLO-critical metrics to CloudWatch, aggregate before publishing
- **Alert flapping on HPA events**: Pod count changes trigger false alerts
  - Debug: Adjust alert threshold duration (5min → 10min window), use CloudWatch Anomaly Detection instead of static thresholds, add EKS autoscaling events to alert context

**Production Knobs Checklist**
- [ ] Prometheus on EKS: Scrape interval (15s dev, 30s prod for cost efficiency)
- [ ] Prometheus: Retention period (7-15 days based on EBS cost tolerance)
- [ ] Prometheus: EBS gp3 volume size (100GB minimum, monitor usage with CloudWatch)
- [ ] Prometheus: Resource limits (CPU 1000m, memory 2Gi for ~100 services)
- [ ] CloudWatch Container Insights: Enabled at EKS cluster level (FluentBit agents)
- [ ] CloudWatch agent: IRSA with `cloudwatch:PutMetricData` permission
- [ ] CloudWatch custom metrics: Selective export (SLO-critical metrics only, not all traces)
- [ ] CloudWatch retention: Same as log groups (90 days prod, 7 days dev)
- [ ] Micrometer dual export: Enable both Prometheus and CloudWatch registries in Spring Boot
- [ ] Alerting: Prometheus for application SLOs (error rate, latency percentiles)
- [ ] Alerting: CloudWatch for infrastructure (pod memory > 80%, node disk full)
- [ ] Alertmanager + SNS: Route critical alerts to PagerDuty, warnings to Slack
- [ ] Grafana: Dual data sources configured (Prometheus + CloudWatch with IRSA)
- [ ] Grafana: Dashboard refresh rate (30s for prod, 10s for incident response)
- [ ] Cost monitoring: Track Prometheus EBS costs + CloudWatch custom metric costs monthly

**AI-Assisted Coding Plan**
- **AI Generates**: Prometheus Helm values with EKS scrape configs, CloudWatch Container Insights DaemonSet YAML, Grafana datasource YAML with IRSA for CloudWatch, unified dashboard JSON querying both sources, Micrometer CloudWatch config in application.yml, Alertmanager + SNS integration config
- **Human Validates**: Prometheus scrapes all Spring Boot endpoints (check targets page), CloudWatch Container Insights shows pod/node metrics in AWS console, Grafana dashboard successfully queries both Prometheus and CloudWatch (no "unable to call API" errors), alerts fire correctly (test Prometheus rule + CloudWatch alarm), IRSA permissions working for both FluentBit and Grafana
- **Manual Reasoning**: Which metrics export to CloudWatch (high costs for high-cardinality) vs keep in Prometheus only, SLI selection based on business SLOs (error rate, latency percentiles), alert routing strategy (application vs infrastructure), cost-benefit analysis (Prometheus self-hosted vs CloudWatch managed), dashboard audience (developers use Prometheus-heavy, operations use CloudWatch-heavy)

**Homework/Extension PR**
Implement SLO-based alerting with AWS integration: define 99.9% availability SLO (43 minutes downtime/month). Track error budget burn rate with PromQL in Prometheus. Create CloudWatch dashboard showing SLO compliance with AWS Lambda function that queries Prometheus API and publishes SLO metrics to CloudWatch for executive reporting. Alert when burning budget too fast: Prometheus rule fires → SNS topic → Lambda enriches with EKS context (pod count, node health) → posts to Slack with cost impact estimation. Add cost analysis: compare Prometheus ($80/month EBS+EC2) vs Amazon Managed Service for Prometheus ($150/month but no ops burden). This introduces SRE thinking with AWS economics.

---

### Session 16: Production Incident Response & Chaos Engineering on AWS EKS

**Why This Matters in Production**
Systems fail in production—not if, but when. Senior engineers must respond rapidly using observability data (CloudWatch, X-Ray, Prometheus, Kibana) gathered in Sessions 8-15. Proactive chaos engineering with AWS Fault Injection Simulator (FIS) validates resilience before customer-facing outages occur, reducing MTTR from hours to minutes.

**Learning Objectives**
- Build incident response runbooks using the full observability stack (CloudWatch, X-Ray, Kibana, Grafana)
- Execute chaos experiments with AWS Fault Injection Simulator to validate resilience patterns
- Correlate multi-source data: logs (Kibana + CloudWatch), traces (X-Ray), metrics (Prometheus + CloudWatch)
- Simulate real AWS failure scenarios: pod termination, AZ outage, RDS connection exhaustion, MSK broker failure
- Conduct blameless postmortems with root cause analysis using trace/log correlation
- Measure and improve MTTR (Mean Time To Recovery) using observability-driven debugging

**Key Concepts (Microservices-Specific)**
- Incident response workflow: detect (alerting) → triage (metrics) → investigate (logs + traces) → mitigate → postmortem
- Chaos engineering principles: proactively inject faults to discover weaknesses before production incidents
- AWS Fault Injection Simulator (FIS): managed service for controlled chaos experiments (pod termination, network latency, AZ failure)
- Observability correlation: traceId links CloudWatch Logs + X-Ray traces + Kibana logs for unified investigation
- Runbook-driven response: documented procedures per failure mode (pod crash, database down, circuit breaker open)
- SLO-based incident severity: P0 (SLO breach, user impact) vs P2 (warning threshold, no user impact yet)
- Blameless postmortems: focus on system gaps, not individual blame; document timeline with evidence

**Demo Milestones**
1. Create incident response runbook template: severity classification, escalation path, investigation checklist using AWS observability tools
2. Deploy AWS FIS experiment template: terminate random EKS pod in production namespace, observe self-healing
3. Simulate Scenario 1 - Pod Crash: FIS terminates product-service pod → CloudWatch Alarm fires → investigate with kubectl logs + Kibana traceId search → validate HPA scales replacement
4. Simulate Scenario 2 - Database Connection Exhaustion: Inject high load to RDS PostgreSQL → connection pool exhausted → Resilience4j circuit breaker opens → CloudWatch RDS metrics show max connections → investigate with X-Ray service map showing slow DB queries
5. Simulate Scenario 3 - AZ Outage: FIS disables subnet in us-east-1a → pods in that AZ become unreachable → EKS reschedules to healthy AZs → ALB health checks remove unhealthy targets → validate zero downtime
6. Simulate Scenario 4 - MSK Kafka Broker Failure: FIS terminates MSK broker → consumer lag increases in CloudWatch → saga pattern retries with exponential backoff → broker auto-recovers → lag drains
7. Simulate Scenario 5 - Istio Sidecar Crash: Kill Envoy sidecar in composite-service pod → mTLS fails → Kubernetes restarts sidecar → traffic resumes
8. Build unified incident dashboard in Grafana: panel 1 (Prometheus error rate spike), panel 2 (CloudWatch Container Insights pod restarts), panel 3 (X-Ray error traces), panel 4 (Kibana log widget with traceId filter)
9. Practice incident investigation workflow: receive PagerDuty alert → check Grafana dashboard → identify failing service → query CloudWatch Logs Insights for errors → find traceId → open X-Ray trace → identify root cause (RDS timeout) → mitigate (scale read replica)
10. Conduct blameless postmortem: document incident timeline with screenshots from CloudWatch/X-Ray/Kibana, root cause (missing RDS connection timeout config), action items (add timeout in Spring Boot application.yml, add RDS connection CloudWatch alarm)
11. Automate chaos schedule: FIS runs weekly pod termination test in staging EKS cluster, results published to CloudWatch dashboard for SRE review

**Excalidraw Diagram Frames**
1. **Incident Response Workflow** - Timeline: Alert fires (CloudWatch/Prometheus) → On-call receives PagerDuty → Checks Grafana dashboard → Investigates with Kibana + X-Ray → Identifies root cause → Applies mitigation → Monitors recovery → Postmortem
2. **Observability Correlation** - Unified view: traceId from alert → queries CloudWatch Logs → links to X-Ray trace → links to Kibana logs → links to Prometheus metrics, all showing same request failure
3. **AWS FIS Experiment** - FIS starts experiment → injects fault (terminate pod, network latency, CPU stress) → EKS control plane responds → observability tools capture impact → validate recovery time
4. **Multi-Source Investigation Dashboard** - Grafana dashboard with 4 panels: Prometheus (application metrics), CloudWatch (infrastructure), X-Ray (distributed trace), Kibana (logs with traceId filter)
5. **Chaos Engineering Maturity Model** - Level 1: Manual fault injection → Level 2: Automated FIS experiments in staging → Level 3: Continuous chaos in production with GameDays → Level 4: Autonomous remediation

**Failure Modes & Debugging Focus**
- **Alert fatigue from false positives**: Too many low-severity alerts desensitize on-call engineers
  - Debug: Tune alert thresholds based on SLO (error rate > 1% for 10 min, not 5 min), add alert inhibition rules in Alertmanager (don't alert on individual pod crashes if HPA recovers), use CloudWatch Anomaly Detection for dynamic baselines
- **Unable to correlate incident across tools**: Found error in Prometheus but can't find corresponding logs/traces
  - Debug: Verify traceId propagation from Micrometer → CloudWatch Logs → X-Ray, add traceId to alert payload (Prometheus alerting rule includes label), create Grafana dashboard linking to Kibana/X-Ray with traceId variable
- **FIS experiment causes production outage**: Chaos experiment more disruptive than expected, SLO breach
  - Debug: Always start FIS experiments in non-prod (staging EKS), use FIS stop conditions (halt if CloudWatch Alarm fires), set experiment duration limits (5 min max), schedule during low-traffic windows
- **Postmortem lacks actionable items**: Team agrees on root cause but no concrete prevention steps
  - Debug: Template postmortems with mandatory sections (timeline, root cause, detection gap, remediation, prevention action items with owners + dates), track action item completion in JIRA/GitHub Issues

**Production Knobs Checklist**
- [ ] Runbook library: Per-service runbooks (product-service-incident-response.md) with AWS tool links
- [ ] Incident severity: P0 (SLO breach), P1 (degraded, no SLO breach yet), P2 (warning threshold)
- [ ] On-call rotation: PagerDuty integration with CloudWatch Alarms + Prometheus Alertmanager
- [ ] Escalation policy: P0 → page immediately, P1 → page after 10 min, P2 → Slack notification only
- [ ] AWS FIS: Experiment templates for common failures (pod termination, network latency, CPU stress)
- [ ] FIS stop conditions: Halt experiment if CloudWatch Alarm fires (e.g., error rate > 5%)
- [ ] FIS IAM permissions: Least-privilege role for FIS to interact with EKS, EC2, RDS (scoped to non-prod)
- [ ] Chaos schedule: Weekly automated FIS experiments in staging, monthly GameDay in prod (controlled)
- [ ] Incident dashboard: Grafana dashboard URL in runbook, bookmarked by on-call engineers
- [ ] Postmortem template: Google Docs template with timeline, root cause, action items sections
- [ ] MTTR tracking: CloudWatch dashboard showing mean time to recovery per incident type

**AI-Assisted Coding Plan**
- **AI Generates**: FIS experiment template JSON for pod termination, runbook Markdown template with AWS tool CLI commands (aws logs tail, kubectl logs, istioctl proxy-status), Grafana incident dashboard JSON with multi-source panels, CloudWatch Logs Insights queries for common errors
- **Human Validates**: FIS experiment stops when CloudWatch Alarm fires (stop condition works), runbook procedures actually resolve incident (test in staging), observability correlation works (traceId links CloudWatch → X-Ray → Kibana), Grafana dashboard shows relevant data during incident simulation
- **Manual Reasoning**: Which failure scenarios to prioritize for chaos experiments (high-impact, low-observability gaps), runbook decision tree (if pod crash, check HPA; if DB slow, check RDS CloudWatch), incident severity classification per business impact, action item prioritization in postmortems (fix root cause vs improve detection)

**Homework/Extension PR**
Implement automated incident response: build AWS Lambda function triggered by CloudWatch Alarm (error rate > 5%) that automatically gathers diagnostic data: queries CloudWatch Logs Insights for recent errors, calls X-Ray API for failing traces, queries Prometheus for metric spike, generates incident report with all evidence, posts to Slack with traceId links. Add FIS experiment that tests this automation: inject fault → alarm fires → Lambda runs → verify diagnostic report accuracy. Extend with auto-remediation: if RDS connection pool exhausted, Lambda triggers ECS task to restart connection-heavy pods. This introduces autonomous operations thinking.

---

**APPENDIX: Sample Incident Runbook for Product-Service (AWS EKS)**

**Incident**: Product-Service Returning 500 Errors (P0 - SLO Breach)

**Detection**: CloudWatch Alarm "ProductService-ErrorRate-High" or Prometheus alert "ProductServiceErrorRateCritical" pages on-call via PagerDuty

**Immediate Actions** (Target: 5 minutes to triage)
1. Open Grafana Incident Dashboard: https://grafana.example.com/d/incident
2. Check error rate panel (Prometheus query: `rate(http_server_requests_seconds_count{status="5xx", service="product-service"}[5m])`). Is error rate > 5%?
3. Check CloudWatch Container Insights: Are product-service pods crashing? (`kubectl get pods -n production | grep product-service`)
4. Check X-Ray service map: Is product-service showing errors to downstream dependencies (RDS, MSK)?

**Investigation** (Target: 10 minutes to root cause)
5. Get recent error logs from CloudWatch Logs Insights:
   ```sql
   fields @timestamp, @message, traceId
   | filter service = "product-service" and level = "ERROR"
   | sort @timestamp desc
   | limit 20
   ```
6. Copy traceId from most recent error, open in X-Ray: https://console.aws.amazon.com/xray/home?region=us-east-1#/traces/{traceId}
7. Analyze X-Ray trace: Which segment is failing? RDS query timeout? MSK publish failure? Downstream service 503?
8. If RDS issue: Check RDS CloudWatch metrics (max connections, CPU, IOPS) at https://console.aws.amazon.com/rds
9. If MSK issue: Check MSK CloudWatch metrics (broker CPU, consumer lag) + verify broker health

**Common Root Causes & Mitigations**
- **RDS connection pool exhausted**: Scale read replica, increase connection pool size in application.yml, restart pods with new config
- **MSK consumer lag spike**: MSK broker recovering from failure, increase consumer parallelism (add partitions + scale HPA)
- **Circuit breaker stuck OPEN**: Downstream service recovered but circuit not closing, manually reset via Actuator endpoint: `curl -X POST https://product-service/actuator/circuitbreakers/product-to-recommendation/reset`
- **Pod OOMKilled**: Memory leak, check heap dump in CloudWatch Logs, increase memory limit in Helm values, deploy fix

**Validation** (Target: Confirm recovery within 15 minutes)
10. Monitor error rate in Grafana: Has it returned to < 0.1%?
11. Check CloudWatch Alarm: Has it resolved (green status)?
12. Verify user impact: Check synthetic monitor in CloudWatch Synthetics or run manual test

**Postmortem** (Within 24 hours)
13. Create postmortem doc from template: https://docs.google.com/document/d/postmortem-template
14. Document timeline with screenshots from CloudWatch, X-Ray, Kibana
15. Root cause analysis: Why did circuit breaker not prevent cascade? Why did alert take 5 minutes?
16. Action items: Add RDS connection CloudWatch alarm (preventive), reduce alert delay to 2 minutes (faster detection), add chaos experiment to test this failure mode monthly

---

## D) NATURAL PROGRESSION RULES

### Dependency Graph (Must-Watch Prerequisites)

**Foundation Track (Required for All)**
- Session 1 (Docker Baseline) → ALL subsequent sessions
- Session 2 (Docker Compose + System Tests) → Sessions 3-16
- Session 3 (OpenAPI + Testcontainers + PostgreSQL) → Sessions 4-11 (API contracts + data persistence patterns)

**AWS EKS Infrastructure Track**
- Session 4 (AWS EKS Provisioning with Terraform) → Sessions 5-16 (all require EKS cluster)
- Session 5 (Kubernetes Deployment to EKS) → Sessions 6-13 (K8s primitives)
- Session 6 (ALB Ingress Controller) → Session 13 (Istio Gateway replaces ALB for internal routing)
- Session 7 (ConfigMaps + AWS Secrets Manager) → Session 12 (Helm/Kustomize for config management)

**Application Resilience Track**
- Session 8 (Resilience4j) → Session 9 (observe circuit breaker in traces), Session 13 (compare app-level vs Istio policies), Session 16 (chaos testing)
- Session 9 (AWS X-Ray + Zipkin Tracing) → Session 14 (log correlation with traceId), Session 16 (incident investigation)
- Session 10 (Reactive + R2DBC + RDS) → Session 11 (reactive Kafka consumers with MSK)

**Event-Driven Architecture Track**
- Session 11 (Amazon MSK + Saga Pattern) → Session 16 (test MSK failure scenarios with chaos)

**Multi-Environment Deployment Track**
- Session 12 (Helm + Kustomize + External Secrets) → Sessions 13-16 (deploy to multiple EKS environments)
- Session 13 (Istio Service Mesh on EKS) → Session 16 (test mTLS failure modes)

**Observability & Operations Track**
- Session 14 (EFK + CloudWatch Logs) → Session 15 (logs + metrics for full observability), Session 16 (log analysis during incidents)
- Session 15 (Prometheus/Grafana + CloudWatch Container Insights) → Session 16 (unified incident dashboard)
- Session 16 (Incident Response + Chaos Engineering) → Capstone (requires all observability tools)

### Learning Path Options

**Path 1: Sequential AWS-Native Journey** (Recommended for all teams, 2026 best practices)
Sessions 1 → 2 → 3 → 4 → 5 → 6 → 7 → 8 → 9 → 10 → 11 → 12 → 13 → 14 → 15 → 16
*Rationale*: Complete AWS/EKS-native path from containers to production operations. Builds infrastructure (EKS) early, then layers applications, observability, and chaos engineering. No Spring Cloud dependencies.

**Path 2: Observability-First** (For SRE/operations-focused teams new to microservices)
Sessions 1 → 2 → 3 → 4 → 5 → 9 (tracing) → 14 (logging) → 15 (metrics) → 8 (resilience) → 10 (reactive) → 11 (events) → 12 → 13 → 16
*Rationale*: Establish full observability stack early (X-Ray, CloudWatch, EFK, Prometheus) before adding architectural complexity. Investigate every change with telemetry.

**Path 3: Application-First, Infrastructure Later** (For teams with existing container experience)
Sessions 1 → 2 → 3 → 8 (resilience) → 9 (tracing) → 10 (reactive) → 11 (events) → 4 (EKS) → 5 → 6 → 7 → 12 → 13 → 14 → 15 → 16
*Rationale*: Build robust application-level patterns (circuit breakers, tracing, reactive, event-driven) in Docker Compose first, then migrate to EKS with proven patterns. Good for learning application architecture before cloud complexity.

**Path 4: Fast Track to Production** (Time-constrained teams, minimal viable observability)
Sessions 1 → 2 → 3 → 4 → 5 → 6 → 7 → 8 → 9 → 14 (logs) → 15 (metrics) → 16 (incident response)
*Rationale*: Skip reactive (Session 10), events (Session 11), Helm (Session 12), and Istio (Session 13). Deploy blocking services to EKS with ALB Ingress, establish basic observability, prepare for incidents. Add advanced patterns later as needed.

### Session Grouping for Multi-Week Curriculum

**Week 1: Foundation & Containerization** (Sessions 1-3)
Docker baseline, compose orchestration, system tests, API contracts with OpenAPI, Testcontainers with PostgreSQL

**Week 2: AWS EKS Infrastructure Setup** (Sessions 4-7)
Terraform EKS provisioning, Kubernetes deployment, ALB Ingress Controller, ConfigMaps + AWS Secrets Manager with IRSA

**Week 3: Application Resilience & Tracing** (Sessions 8-9)
Resilience4j (circuit breakers, retries, bulkheads), AWS X-Ray + Zipkin dual tracing, CloudWatch metrics integration

**Week 4: Reactive & Event-Driven Architecture** (Sessions 10-11)
WebFlux + R2DBC with RDS PostgreSQL (cost optimization), Amazon MSK + Kafka sagas, eventual consistency patterns

**Week 5: Multi-Environment Deployment** (Sessions 12-13)
Helm charts + Kustomize overlays, External Secrets Operator, Istio service mesh with ALB integration, mTLS on EKS

**Week 6: Observability Stack** (Sessions 14-15)
EFK + CloudWatch Logs hybrid logging, Prometheus/Grafana + CloudWatch Container Insights, unified dashboards

**Week 7: Production Operations** (Session 16 + Capstone)
Incident response runbooks, AWS FIS chaos engineering, blameless postmortems, MTTR optimization, capstone project integration

### Partial Viewing Paths

**Minimal AWS Production Path** (Time-constrained teams, 8 sessions)
Sessions 1 → 2 → 3 → 4 → 5 → 6 → 14 → 15
*Outcome*: Dockerized services → EKS with ALB → ConfigMaps + Secrets Manager → CloudWatch Logs → CloudWatch Container Insights. Skip reactive, events, Helm, Istio.

**Event-Driven Architecture Focus** (For async-heavy systems, 9 sessions)
Sessions 1 → 2 → 3 → 9 (tracing) → 10 (reactive) → 11 (MSK + saga) → 14 (log correlation) → 15 (monitoring) → 16 (chaos test MSK)
*Outcome*: Event-driven with WebFlux, Amazon MSK, eventual consistency, full observability for debugging async flows

**Observability Deep Dive** (For SRE teams, 10 sessions)
Sessions 1 → 2 → 3 → 4 → 5 → 9 (X-Ray + Zipkin) → 14 (EFK + CloudWatch) → 15 (Prometheus + Container Insights) → 16 (incident response)
*Outcome*: Full observability stack on AWS EKS with chaos engineering validation, minimal application complexity

**Service Mesh & Security Focus** (For compliance-heavy teams, 11 sessions)
Sessions 1 → 2 → 3 → 4 → 5 → 6 → 7 (Secrets Manager) → 12 (External Secrets) → 13 (Istio mTLS) → 15 (monitoring) → 16 (security incident testing)
*Outcome*: Zero-trust architecture with Istio mTLS, AWS Secrets Manager rotation, encrypted ConfigMaps, policy-driven security

---

## E) NON-GOALS / AVOIDED TOPICS

### Explicitly Excluded (Already Covered in Prior Sessions)

**Basic Spring Boot Concepts**
- IoC/DI fundamentals, component scanning, bean lifecycle
- `@SpringBootApplication`, `@Configuration`, `@Bean` basics
- Maven project structure, Spring Initializr usage
- Basic REST controller mapping (`@RestController`, `@GetMapping`)
- Request/response handling (`@PathVariable`, `@RequestBody`)
- Basic exception handling with `@ControllerAdvice`

**Data Access Fundamentals**
- JDBC/JdbcTemplate basics
- Spring Data repository pattern
- Basic entity mapping (`@Table`, `@Id`)
- MongoDB/Cassandra basics with Spring Data

**Security Basics**
- Spring Security filter chain fundamentals
- UserDetailsService, PasswordEncoder
- Form-based authentication
- Method security with `@PreAuthorize`

**OAuth2 Fundamentals**
- OAuth2 grant types (authorization code, client credentials)
- JWT structure (header, payload, signature)
- Resource server vs client basics
- Basic token validation

**Messaging Basics**
- JMS, RabbitMQ, Kafka fundamentals
- Message producers with templates
- Message consumers with `@Listener` annotations

**Reactive Basics**
- Mono vs Flux, reactive operators
- Backpressure concepts
- WebFlux controllers
- WebClient basics

**Actuator Basics**
- Health endpoints (liveness/readiness)
- Metrics with Micrometer
- Prometheus endpoint exposure

### Topics Intentionally Omitted (Not in Scope)

**Spring Cloud Netflix & config-first patterns** (Replaced with AWS/K8s-native)
- Spring Cloud Eureka (replaced with Kubernetes Services DNS-based discovery in Session 5)
- Spring Cloud Gateway (replaced with ALB Ingress Controller in Session 6, Istio Gateway in Session 13)
- Spring Cloud Config Server (replaced with ConfigMaps + AWS Secrets Manager in Session 7)
- Ribbon client-side load balancing (Kubernetes Services provide this natively)
- Hystrix (deprecated, replaced with Resilience4j in Session 8)
- Spring Cloud Sleuth (replaced with Micrometer Tracing + AWS X-Ray in Session 9)
*Rationale*: These Spring Cloud components are legacy patterns for 2026. AWS EKS + Kubernetes + Istio provide equivalent capabilities with better integration, no additional services to maintain, and industry-standard portability.

**Database-Specific Details**
- JPA/Hibernate advanced features (focus is Spring Data JDBC + R2DBC from prior sessions)
- Database schema migration tools in depth (Flyway/Liquibase) — mentioned briefly only
- Query optimization, indexing strategies (RDS Performance Insights mentioned but not tutorial)
- Sharding and partitioning strategies (conceptual mention only, Aurora Serverless for auto-scaling)

**Advanced Security Topics**
- SAML, LDAP integration (assume OAuth2/OIDC from prior sessions)
- Multi-factor authentication (AWS Cognito mentioned for Kibana auth, not detailed)
- OAuth2 introspection endpoints (token validation covered in prior sessions)
- API key management systems (AWS Secrets Manager for secrets, not API key rotation workflows)
- AWS IAM policy design in depth (IRSA permissions shown in examples, not comprehensive IAM tutorial)

**Testing Beyond System Tests**
- Contract testing with Pact or Spring Cloud Contract (mentioned in homework only)
- Chaos engineering tools beyond AWS FIS (Chaos Mesh, Litmus mentioned but not detailed)
- Load testing frameworks (K6, Gatling, Locust mentioned for benchmarks but not tutorial)
- Performance testing tools (JMeter, Gatling) — load testing mentioned but not tutorial
- Chaos engineering tools (Chaos Monkey) — fault injection concepts only
- End-to-end testing with Selenium/Cypress

**DevOps Tooling**
- CI/CD pipeline configuration (GitHub Actions, Jenkins) — CI integration mentioned but not full setup
- GitOps with ArgoCD/Flux — deployment automation concepts only
- Infrastructure as Code (Terraform, CloudFormation) — K8s manifests only
- Secret management tools (HashiCorp Vault) — sealed-secrets mentioned, not full Vault setup

**AWS Services Not Covered**
- ECS/Fargate (focus is EKS, not alternative container orchestration)
- AWS App Mesh (use Istio for service mesh, not AWS proprietary)
- AWS Step Functions for saga orchestration (use choreography-based sagas with MSK)
- AWS Lambda for microservices (mentioned in Session 16 auto-remediation but not primary deployment target)
- Amazon MQ (use Amazon MSK for messaging, not managed ActiveMQ/RabbitMQ)
- AWS API Gateway (use ALB Ingress + Istio Gateway, not managed API Gateway service)

**Advanced Kubernetes Topics**
- Multi-region EKS with cluster federation (mentioned in homework, not detailed)
- Custom Resource Definitions (CRDs) and operators (External Secrets Operator used but not CRD development)
- Advanced networking (NetworkPolicies mentioned with Istio, not deep CNI tutorial)
- StatefulSets beyond examples (Elasticsearch, Prometheus shown but not StatefulSet patterns tutorial)
- Kubernetes security hardening (Pod Security Standards mentioned, not comprehensive hardening guide)
- EKS managed node groups vs self-managed (use managed node groups, not detailed comparison)

**Service Mesh Advanced Topics**
- Multi-cluster Istio service mesh across regions
- Ambient mesh (sidecar-less Istio, future pattern not covered for 2026)
- Istio multi-tenancy and namespace isolation (basic isolation shown, not comprehensive)

**Cost Optimization Beyond Basics**
- GraalVM native compilation (removed from Session 16, mentioned as optional only)
- AWS Graviton ARM instances for EKS (mentioned for cost savings but not migration tutorial)
- Spot instances with node interruption handling (mentioned but not detailed setup)
- Reserved Instances vs Savings Plans analysis (high-level mention only)
- Service mesh interface (SMI) abstraction
- Advanced traffic management (mirroring, shadowing at scale)

**Cost & Performance Optimization**
- Detailed JVM tuning (GC algorithms, heap sizing) — basic resource limits only
- Application performance monitoring (APM) tools (New Relic, Datadog)
- Cost allocation and chargeback strategies
- Capacity planning models

**Data Management Patterns**
- CQRS (Command Query Responsibility Segregation) in depth
- Event sourcing with Axon/EventStore — conceptual only in Session 10
- Distributed transactions with 2PC/3PC
- Data lake/warehouse integration

---

## F) MILESTONE CAPSTONES

### Capstone 1: Fully Automated Docker Compose System Test Harness (After Session 3)

**Deliverable**: Complete CI/CD-ready test framework
- Docker Compose orchestrates 10 services (4 core + 4 infra + 2 databases)
- Health check-based startup orchestration (no race conditions)
- JUnit system test suite with 20+ scenarios covering:
  - CRUD workflows across aggregated services
  - Error propagation and partial failure handling
  - API contract validation using OpenAPI-generated clients
- Testcontainers integration tests for each service (parallel executable)
- Maven integration: `mvn verify` runs all tests in <5 minutes
- Database seeding scripts (idempotent) for repeatable test data

**Validation Criteria** (Public Demo Showcase)
- Run `mvn verify` from scratch → all tests pass without manual intervention
- Kill random service during test → appropriate error response, not cascading failure
- Change API contract (add required field) → contract test fails (catches breaking change)
- Run tests in parallel on GitHub Actions (CI demonstration)

**Skills Demonstrated**
- System-level testing architecture
- Service orchestration and dependency management
- Test automation for microservices
- Contract-first API development

---

### Capstone 2: Spring Cloud Secured Gateway with Full Observability (After Session 8)

**Deliverable**: Production-ready Spring Cloud ecosystem
- Spring Cloud Gateway with:
  - Predicate-based routing to 4 backend services
  - OAuth2 token relay from auth-server
  - Rate limiting (Redis-backed) per user
  - Circuit breaker per route with fallback responses
- Eureka service registry with 2-node cluster (high availability)
- Config Server with Git backend (environment-specific profiles loaded)
- Resilience4j policies on all inter-service calls:
  - Circuit breakers with 50% failure threshold
  - Retry with exponential backoff
  - Bulkhead with thread pool isolation
- Distributed tracing with Zipkin:
  - End-to-end traces across 5+ services
  - Custom span annotations for business events
  - Log correlation with traceId in all statements

**Validation Criteria** (Public Demo Showcase)
- Load test: 1000 concurrent users → gateway enforces rate limits, no crashes
- Failure injection: kill product-service → circuit opens within 10s → fallback response returned → composite service continues functioning
- Trace analysis: View single user request in Zipkin spanning composite → product → recommendation → review with latency breakdown
- Config update: Change timeout in Git → POST /actuator/refresh → new timeout applied without service restart
- Security test: Invalid JWT → 401 at gateway, no backend services receive request

**Skills Demonstrated**
- Edge routing and security enforcement
- Resilience engineering (cascade failure prevention)
- Distributed tracing and troubleshooting
- Dynamic configuration management

---

### Capstone 3: Kubernetes Production Deployment with Istio Canary Rollout (After Session 13)

**Deliverable**: Cloud-native microservices platform
- All services deployed to Kubernetes (Minikube or cloud cluster)
- Helm umbrella chart managing all deployments:
  - Environment-specific values files (dev/staging/prod)
  - ConfigMaps for configuration (replaces Config Server)
  - Secrets for sensitive data (sealed-secrets pattern)
  - Liveness and readiness probes configured for safe rolling updates
- Istio service mesh with:
  - Automatic mTLS between all services (STRICT mode)
  - Istio Gateway replacing Spring Cloud Gateway
  - Circuit breakers and retries enforced by DestinationRules (no code changes)
  - Canary deployment: product-service-v2 receiving 10% traffic
- Service discovery via Kubernetes DNS (replaced Eureka)
- Horizontal Pod Autoscaler (HPA) on composite service: scale 2-5 replicas based on CPU

**Validation Criteria** (Public Demo Showcase)
- Canary rollout: 10% traffic to v2 → monitor error rate in Grafana → gradually shift 50% → 100% over 30 minutes
- mTLS verification: tcpdump shows encrypted traffic between pods, Kiali shows lock icons
- Failure resilience: Delete 2/3 product-service pods → HPA scales up → requests continue succeeding
- Zero-downtime update: helm upgrade with new image → rolling update triggered → readiness probe prevents premature traffic
- Policy enforcement: Inject 500ms delay to 10% of requests via Istio fault injection → observe timeout handling

**Skills Demonstrated**
- Kubernetes deployment and orchestration
- Service mesh traffic management
- Canary deployment strategies
- Infrastructure as code with Helm

---

### Capstone 4: Full Observability Stack with SLO-Based Alerting (After Session 15)

**Deliverable**: Production-grade observability platform
- EFK stack (Elasticsearch, Fluentd, Kibana):
  - Centralized logs from all 10 services
  - Structured JSON logging with traceId correlation
  - Kibana dashboards: error rate by service, latency histogram, log search by traceId
  - ILM policy: 30-day retention with hot/warm/cold tiers
- Prometheus + Grafana:
  - Prometheus scraping metrics from all services (/actuator/prometheus)
  - Grafana dashboards: JVM metrics, HTTP request rates, circuit breaker states, database connection pools
  - Custom business metrics: products created/hour, recommendations served, order completion rate
- Alerting rules (Prometheus Alertmanager):
  - Error rate > 1% for 5 minutes → Slack alert
  - Latency P95 > 500ms for 10 minutes → PagerDuty alert
  - Circuit breaker OPEN for any service → Slack warning
  - Elasticsearch disk usage > 80% → Slack critical
- SLO tracking dashboard:
  - Monthly availability: 99.9% target (43 minutes downtime allowed)
  - Error budget burn rate: alert when 10% budget consumed in 1 hour

**Validation Criteria** (Public Demo Showcase)
- Log correlation: Trigger error in product-service → search Kibana by traceId → see full request flow across 4 services with timestamps
- Metrics dashboard: Live Grafana showing real-time request rate, P95 latency, error rate per service
- Alert demonstration: Inject errors to breach 1% threshold → Prometheus fires alert → Slack receives notification with runbook link
- SLO compliance: Review last 30 days, calculate actual uptime (99.95%), show remaining error budget
- Incident response: Given alert → jump to Grafana dashboard → identify slow service → jump to Kibana for error logs → correlate via traceId

**Skills Demonstrated**
- Full-stack observability (logs, metrics, traces)
- Proactive monitoring and alerting
- SLO/SLI-based reliability engineering
- Incident response workflow

---

### Capstone 5 (Optional): Cost-Optimized Serverless Microservices (After Session 16)

**Deliverable**: GraalVM native-compiled microservices for cost optimization
- All services compiled to native images:
  - Startup time: <100ms (vs 15s JVM)
  - Memory footprint: 80MB (vs 512MB JVM)
  - Docker images: 150MB (vs 300MB JVM)
- Kubernetes deployment comparison:
  - JVM: 10 services × 3 replicas × 512MB = 15GB cluster memory
  - Native: 10 services × 3 replicas × 80MB = 2.4GB cluster memory
  - Cost savings: 6x node density increase (fewer EC2/GKE nodes)
- CI/CD pipeline integration:
  - Native build in GitHub Actions: 8 minutes (cached GraalVM artifacts)
  - Automated testing: All system tests pass with native images
- Performance benchmarking:
  - Cold start: Native 10x faster (FaaS use case)
  - Throughput: Native 95% of JVM performance (acceptable tradeoff)
  - Latency P95: Native within 10% of JVM

**Validation Criteria** (Public Demo Showcase)
- Side-by-side deployment: JVM pods vs native pods in same cluster → show memory usage with `kubectl top pods`
- Cost analysis spreadsheet: Calculate monthly AWS costs for JVM ($450) vs native ($75) for 10 services (80% savings)
- Load test: 1000 RPS for 10 minutes → native handles load with 1/5 the memory
- Build time comparison: JVM Maven build 30s → native build 8 minutes (show CI pipeline logs)
- Decision matrix: When to use native (stateless, I/O-bound, cost-sensitive) vs JVM (CPU-intensive, reflection-heavy)

**Skills Demonstrated**
- Native compilation with GraalVM
- Cost optimization and capacity planning
- Build/deploy tradeoff analysis
- Business case for technical decisions

---

## SERIES COMPLETION CHECKLIST

By the end of this series, learners will have:

**Technical Artifacts**
- [ ] GitHub repository with 16 branches (episode checkpoints)
- [ ] Complete microservices landscape with 10 services
- [ ] Production-ready Kubernetes Helm charts
- [ ] Istio service mesh configuration
- [ ] Full observability stack (EFK + Prometheus/Grafana)
- [ ] CI/CD pipeline configuration
- [ ] Native-compiled microservices (optional)

**Architectural Decisions**
- [ ] When to use Spring Cloud vs Kubernetes-native primitives
- [ ] Synchronous REST vs asynchronous event-driven patterns
- [ ] Circuit breaker threshold tuning methodology
- [ ] Service mesh policy placement (gateway vs sidecar vs app code)
- [ ] Log aggregation strategy (structured JSON, correlation)
- [ ] Metrics-driven SLO definition and tracking
- [ ] Native compilation tradeoff analysis

**Operational Capabilities**
- [ ] Debug latency issues with distributed tracing
- [ ] Respond to incidents with log/metric correlation
- [ ] Implement canary deployments with traffic shifting
- [ ] Tune circuit breakers based on production behavior
- [ ] Configure Kubernetes probes for zero-downtime updates
- [ ] Set up alerting for SLA violations
- [ ] Optimize cloud costs with resource right-sizing

**Communication Skills**
- [ ] Explain microservices tradeoffs to non-technical stakeholders
- [ ] Write runbooks for common operational scenarios
- [ ] Document architectural decisions with ADRs
- [ ] Present cost-benefit analysis for technical choices

---

**END OF SERIES OUTLINE BLUEPRINT**

*This blueprint is ready for session-by-session lesson plan generation. Each session can now be expanded into a full 60-75 minute lesson with detailed scripts, code examples, and Excalidraw diagram specifications.*

---

**Document Version**: 1.0  
**Created**: February 15, 2026  
**Target Audience**: Mid-Senior to Principal Engineers (6+ years experience)  
**Estimated Series Length**: 16 sessions × 70 minutes = 18.5 hours total content  
**Recommended Viewing Schedule**: 2 sessions/week over 8 weeks, or self-paced

---
