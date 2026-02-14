# Spring Boot Actuator: Production-Ready Monitoring for Senior Engineers

**Target Audience:** 8+ year senior engineers preparing for interviews + system design  
**Environment:** Non-K8s (VMs, ECS, bare Docker, local dev)  
**Spring Boot Version:** 3.3+ (2026 best practices)  
**Deployment Patterns:** Load-balanced instances, traditional infrastructure  
**Monitoring Stack:** Prometheus + Grafana (standalone, no operators)

---

## 🎯 What You'll Master

By the end of this document, you'll be able to:

1. **Design production-grade health checks** that detect real failures (not just "process is alive")
2. **Instrument applications with metrics** that survive interview scrutiny and production incidents
3. **Build standalone monitoring stacks** (Prometheus + Grafana) without K8s complexity
4. **Create custom actuator endpoints** for business-critical operational insights
5. **Answer senior-level interview questions** about Spring Boot internals and observability

---

## 🚫 What We're NOT Covering (Kubernetes Stuff)

- Helm charts, ServiceMonitor CRDs
- NetworkPolicy, PodSecurityPolicy
- Kubernetes probes configuration (YAML manifests)
- Prometheus Operator, kube-prometheus-stack
- Cluster-level deployment strategies

**Focus Instead:** Traditional infrastructure where you SSH into boxes, deploy to ECS, run Docker containers, and use load balancers.

---

## 📖 Document Structure

```
┌─────────────────────────────────────────────────────────────┐
│  STEP 1: Core Actuator Fundamentals (Production Mindset)   │
│  └─ War story + Architecture + Essential endpoints          │
│                                                             │
│  STEP 2: Health Checks for Real Infrastructure             │
│  └─ Custom indicators + Load balancer integration          │
│                                                             │
│  STEP 3: Metrics, Micrometer & Prometheus (Bare Metal)     │
│  └─ RED metrics + Grafana dashboards + PromQL              │
│                                                             │
│  STEP 4: Custom Endpoints + Interview Deep Dive            │
│  └─ @Endpoint annotation + AutoConfiguration internals     │
└─────────────────────────────────────────────────────────────┘
```

---

# STEP 1: Core Actuator Fundamentals + Production Mindset

> **YouTube Timer:** 20-25 minutes  
> **Narration Tone:** Energetic, storytelling, technical depth

---

## 1.1 The War Story: Why Actuator Matters (Point to Your Screen!)

**[OPEN ON THIS STORY - READ SLOWLY WITH EMOTION]**

> It's 3:17 AM on Black Friday. Your phone explodes with PagerDuty alerts. The API gateway shows 500 errors. You SSH into the production box. The Java process? **Still running**. JVM heap? **Fine**. CPU? **12%**. 
>
> You check the database. Connection refused. The RDS instance hit max connections an hour ago. But your app? Still "healthy" according to the load balancer. **It was routing traffic to a zombie process**.
>
> The fix? Three lines of code in a custom health indicator. The damage? $2.3M in lost sales. The board meeting? Not fun.
>
> **This is why we don't skip Actuator.**

**[PAUSE - LET THIS SINK IN]**

---

## 1.2 The Problem With Traditional Monitoring

### Legacy Approach (What Seniors Grew Up With)

```
┌──────────────────────────────────────────────────┐
│  Load Balancer Health Check                      │
│  ├─ TCP port 8080 open? ✅                       │
│  └─ HTTP 200 on /ping? ✅                        │
│                                                  │
│  Reality:                                        │
│  ├─ Database: DOWN ❌                            │
│  ├─ Redis: Connection pool exhausted ❌          │
│  ├─ S3: Credentials expired ❌                   │
│  └─ App: "Healthy" and routing traffic 🤡       │
└──────────────────────────────────────────────────┘
```

**The Gap:** Process health ≠ Application health

---

### Modern Approach (Spring Boot Actuator 2026)

```mermaid
sequenceDiagram
    participant LB as Load Balancer
    participant App as Spring Boot App
    participant DB as PostgreSQL
    participant Redis as Redis Cache
    participant S3 as S3 Storage
    
    LB->>App: GET /actuator/health/readiness
    App->>DB: Check connection pool
    DB-->>App: Connection pool: 95/100 ✅
    App->>Redis: PING
    Redis-->>App: PONG ✅
    App->>S3: HEAD bucket
    S3-->>App: 403 Forbidden ❌
    App-->>LB: 503 Service Unavailable
    LB->>LB: Remove from pool
    Note over LB: Traffic routed to healthy instances
```

**[POINT TO EACH ARROW AND NARRATE]**

"See this? The load balancer doesn't just check if the port is open. It asks Spring Boot, 'Are ALL your dependencies healthy?' And Spring Boot **actually verifies** by testing the database, Redis, S3. When S3 credentials expire, the health check returns 503, and the load balancer stops sending traffic. This is the difference between a good engineer and a great one."

---

## 1.3 Spring Boot Actuator Architecture (The 10,000 Foot View)

### What IS Actuator?

**Definition:** A production-ready feature set that exposes operational endpoints for monitoring, health checks, and management.

**Think of it as:** Your application's control panel that's exposed over HTTP (and optionally JMX, but JMX is legacy in 2026).

---

### Core Architecture Diagram

```
┌───────────────────────────────────────────────────────────────┐
│  Spring Boot Application                                       │
│                                                                │
│  ┌────────────────────────────────────────────────────────┐   │
│  │  Business Logic Layer                                  │   │
│  │  (Controllers, Services, Repositories)                 │   │
│  └────────────────────────────────────────────────────────┘   │
│                           │                                    │
│  ┌────────────────────────▼────────────────────────────────┐  │
│  │  Spring Boot Actuator                                   │  │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │  │
│  │  │ Health       │  │ Metrics      │  │ Info         │  │  │
│  │  │ Endpoint     │  │ Endpoint     │  │ Endpoint     │  │  │
│  │  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘  │  │
│  │         │                  │                  │          │  │
│  │         └──────────────────┴──────────────────┘          │  │
│  │                            │                             │  │
│  │  ┌─────────────────────────▼───────────────────────┐    │  │
│  │  │  Endpoint Registry                              │    │  │
│  │  │  (Auto-discovered via @Endpoint annotation)     │    │  │
│  │  └─────────────────────────┬───────────────────────┘    │  │
│  └────────────────────────────┼────────────────────────────┘  │
│                                │                               │
│  ┌─────────────────────────────▼───────────────────────────┐  │
│  │  Management Port (separate from app port)              │  │
│  │  :9090 (management)  vs  :8080 (application)           │  │
│  └─────────────────────────────┬───────────────────────────┘  │
└────────────────────────────────┼───────────────────────────────┘
                                 │
                    ┌────────────▼────────────┐
                    │  HTTP Consumers         │
                    │  ├─ Load Balancers      │
                    │  ├─ Prometheus          │
                    │  ├─ Grafana             │
                    │  └─ Engineers (curl)    │
                    └─────────────────────────┘
```

**[NARRATE WHILE POINTING]**

"Alright, zoom in here. At the top, you've got your normal business logic - controllers, services, all that good stuff. Underneath, Spring Boot Actuator runs as a separate concern. It has these built-in endpoints like `/health`, `/metrics`, `/info`. They all register themselves automatically - you don't wire them up manually. 

Now, here's the critical piece for production: see this management port at 9090? That's separate from your application port 8080. Why? Security. You don't want random users hitting your `/actuator/shutdown` endpoint. In production, you put 9090 behind a VPN or IP whitelist.

At the bottom, you've got consumers: your load balancer polling health, Prometheus scraping metrics, Grafana dashboards, and you with curl when things go sideways at 3 AM."

---

## 1.4 HTTP Endpoints vs JMX (And Why JMX is Dead)

### The Old Way: JMX (Java Management Extensions)

```
Engineer's Machine
    │
    └─ jconsole (GUI tool)
           │
           └── JMX Port 9999 ──┐
                               │
                        ┌──────▼──────┐
                        │  Production  │
                        │  Server      │
                        └──────────────┘
```

**Problems with JMX in 2026:**

1. **Firewall Nightmare:** JMX uses dynamic ports (RMI registry). Configuring firewalls is painful.
2. **Tooling Sucks:** jconsole, VisualVM are GUI-only. No automation, no CI/CD integration.
3. **Not Cloud-Native:** Containers and load balancers expect HTTP, not JMX.
4. **Security Mess:** JMX authentication is an afterthought.

**Verdict:** JMX is legacy. Use it only if forced by enterprise mandates (and then complain).

---

### The Modern Way: HTTP Endpoints

```
Prometheus Server (or any HTTP client)
    │
    └── HTTP GET /actuator/prometheus ──┐
                                        │
                                 ┌──────▼──────┐
                                 │  Spring Boot │
                                 │  :9090       │
                                 └──────────────┘
```

**Why HTTP Wins:**

1. **Universal:** Every tool speaks HTTP (curl, Prometheus, load balancers, Grafana).
2. **Firewall-Friendly:** One port, standard TCP.
3. **Automatable:** CI/CD pipelines can query health during blue-green deployments.
4. **Cloud-Native:** Works seamlessly with ALB/ELB target groups, ECS health checks.

**Best Practice in 2026:** Expose Actuator over HTTP only. Disable JMX unless legally required.

---

## 1.5 Essential Endpoints (The Top 5 You'll Use Daily)

### Endpoint Summary Table

| Endpoint | Purpose | Production Use Case | Security Level |
|----------|---------|---------------------|----------------|
| `/actuator/health` | Aggregate health status | Load balancer health checks | 🟢 Public (with groups) |
| `/actuator/info` | Build metadata | Blue-green deployment verification | 🟢 Public |
| `/actuator/metrics` | Raw metric data | Debugging specific counters | 🟡 Internal only |
| `/actuator/prometheus` | Prometheus-formatted metrics | Prometheus scraping | 🟡 Internal only |
| `/actuator/env` | Environment variables & config | Troubleshooting config issues | 🔴 Admin only (sensitive!) |

---

### 1.5.1 `/actuator/health` - The Lifeline

**Default Response (Minimal Config):**

```bash
curl http://localhost:8080/actuator/health
```

```json
{
  "status": "UP"
}
```

**[PAUSE AND POINT]** "That's it. UP means healthy. But this is useless in production. Let's fix it."

---

**Production Config (`application.yml`):**

```yaml
management:
  endpoints:
    web:
      exposure:
        include: health,info,metrics,prometheus
      base-path: /actuator
  endpoint:
    health:
      show-details: when-authorized  # Hide internals from public
      probes:
        enabled: true  # Enables /health/liveness and /readiness
  server:
    port: 9090  # Separate management port
```

**Enhanced Response:**

```bash
curl http://localhost:9090/actuator/health
```

```json
{
  "status": "UP",
  "components": {
    "diskSpace": {
      "status": "UP",
      "details": {
        "total": 500000000000,
        "free": 300000000000,
        "threshold": 10485760,
        "exists": true
      }
    },
    "db": {
      "status": "UP",
      "details": {
        "database": "PostgreSQL",
        "validationQuery": "isValid()"
      }
    },
    "ping": {
      "status": "UP"
    }
  }
}
```

**[NARRATE]** "Now we're talking. Spring Boot auto-detects your database and disk space. If the DB goes down, this flips to DOWN and your load balancer stops routing traffic."

---

### 1.5.2 `/actuator/info` - Build Metadata

**Purpose:** Track which version is deployed where (critical for rollbacks).

**Config (`application.yml`):**

```yaml
info:
  app:
    name: patient-service
    version: @project.version@  # Maven property substitution
  build:
    timestamp: @timestamp@
  git:
    branch: ${git.branch:unknown}
    commit: ${git.commit.id.abbrev:unknown}
```

**Add Maven Plugin (`pom.xml`):**

```xml
<plugin>
    <groupId>pl.project13.maven</groupId>
    <artifactId>git-commit-id-plugin</artifactId>
    <version>4.9.10</version>
</plugin>
```

**Response:**

```json
{
  "app": {
    "name": "patient-service",
    "version": "2.3.1"
  },
  "build": {
    "timestamp": "2026-02-14T10:30:00Z"
  },
  "git": {
    "branch": "main",
    "commit": "a3f2b1c"
  }
}
```

**Production Use Case:**

```bash
# Deployment script checks if new version is live
DEPLOYED_VERSION=$(curl -s http://10.0.1.50:9090/actuator/info | jq -r '.app.version')
if [ "$DEPLOYED_VERSION" == "2.3.1" ]; then
    echo "Deployment successful"
    # Promote traffic
else
    echo "Rollback!"
fi
```

---

### 1.5.3 `/actuator/metrics` - Raw Metric Explorer

**Purpose:** Debug specific metrics without Prometheus/Grafana.

**Example: Check JVM memory:**

```bash
curl http://localhost:9090/actuator/metrics/jvm.memory.used
```

```json
{
  "name": "jvm.memory.used",
  "measurements": [
    {
      "statistic": "VALUE",
      "value": 450000000
    }
  ],
  "availableTags": [
    {
      "tag": "area",
      "values": ["heap", "nonheap"]
    },
    {
      "tag": "id",
      "values": ["G1 Eden Space", "G1 Old Gen"]
    }
  ]
}
```

**Example: Filter by tag:**

```bash
curl 'http://localhost:9090/actuator/metrics/jvm.memory.used?tag=area:heap'
```

**[NARRATE]** "In interviews, they'll ask, 'How do you debug a memory leak in prod?' This is how. You don't need Grafana at 3 AM. Just curl the metric and see if heap is climbing."

---

### 1.5.4 `/actuator/prometheus` - The Money Maker

**Purpose:** Expose ALL metrics in Prometheus format for scraping.

```bash
curl http://localhost:9090/actuator/prometheus
```

**Response (excerpt):**

```
# HELP jvm_memory_used_bytes The amount of used memory
# TYPE jvm_memory_used_bytes gauge
jvm_memory_used_bytes{area="heap",id="G1 Eden Space",} 4.5E8
jvm_memory_used_bytes{area="heap",id="G1 Old Gen",} 2.1E8

# HELP http_server_requests_seconds  
# TYPE http_server_requests_seconds summary
http_server_requests_seconds_count{exception="None",method="GET",outcome="SUCCESS",status="200",uri="/api/patients",} 1543.0
http_server_requests_seconds_sum{exception="None",method="GET",outcome="SUCCESS",status="200",uri="/api/patients",} 12.456789

# HELP system_cpu_usage The "recent cpu usage" for the whole system
# TYPE system_cpu_usage gauge
system_cpu_usage 0.25
```

**[POINT TO SCREEN]** "This is what Prometheus scrapes every 15 seconds. Notice the format: metric name, labels in curly braces, and the value. In Step 3, we'll write PromQL queries against this data."

---

### 1.5.5 `/actuator/env` - The Dangerous One 🔴

**Purpose:** Inspect all environment variables and config properties.

```bash
curl http://localhost:9090/actuator/env
```

**Response (excerpt):**

```json
{
  "propertySources": [
    {
      "name": "systemEnvironment",
      "properties": {
        "DATABASE_URL": {
          "value": "jdbc:postgresql://prod-db:5432/patients"
        },
        "AWS_ACCESS_KEY_ID": {
          "value": "******"
        }
      }
    }
  ]
}
```

**⚠️ SECURITY WARNING:**

- This endpoint exposes secrets (database URLs, API keys).
- **NEVER expose this publicly.**
- Use Spring Security to protect it:

```yaml
management:
  endpoint:
    env:
      enabled: true
      show-values: when-authorized  # Only show values if authenticated
```

**Production Pattern:**

```java
@Configuration
public class ActuatorSecurityConfig {
    
    @Bean
    public SecurityFilterChain actuatorSecurity(HttpSecurity http) throws Exception {
        http
            .securityMatcher("/actuator/**")
            .authorizeHttpRequests(auth -> auth
                .requestMatchers("/actuator/health", "/actuator/info", "/actuator/prometheus")
                    .permitAll()
                .requestMatchers("/actuator/**")
                    .hasRole("ADMIN")
            )
            .httpBasic();
        return http.build();
    }
}
```

**[NARRATE]** "I've seen engineers expose `/actuator/env` to the internet and leak AWS keys. Don't be that person. Lock it down, restrict to VPN, require authentication."

---

## 1.6 Hands-On: Running Actuator in Bare Docker

### Scenario: Deploy to EC2 without orchestration

**[NARRATE]** "Alright, let's get your hands dirty. We're going to run a Spring Boot app in Docker on a VM. No Kubernetes, no Helm, just pure Docker commands. This is how you'd deploy to an EC2 instance behind an ALB."

---

### Step 1: Create a Simple Spring Boot App

**Dependencies (`pom.xml`):**

```xml
<dependencies>
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-web</artifactId>
    </dependency>
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-actuator</artifactId>
    </dependency>
    <dependency>
        <groupId>io.micrometer</groupId>
        <artifactId>micrometer-registry-prometheus</artifactId>
    </dependency>
</dependencies>
```

**Application (`src/main/java/com/example/PatientServiceApplication.java`):**

```java
package com.example;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@SpringBootApplication
public class PatientServiceApplication {
    public static void main(String[] args) {
        SpringApplication.run(PatientServiceApplication.class, args);
    }
}

@RestController
class HealthCheckController {
    
    @GetMapping("/api/patients")
    public String getPatients() {
        return "Patient list (mock)";
    }
}
```

**Config (`src/main/resources/application.yml`):**

```yaml
server:
  port: 8080

management:
  server:
    port: 9090
  endpoints:
    web:
      exposure:
        include: health,info,metrics,prometheus
  endpoint:
    health:
      show-details: always
      probes:
        enabled: true

info:
  app:
    name: patient-service
    version: 1.0.0
  environment: production
```

---

### Step 2: Build Docker Image

**Dockerfile:**

```dockerfile
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app
COPY target/*.jar app.jar

# Separate ports for app and management
EXPOSE 8080 9090

ENTRYPOINT ["java", "-jar", "app.jar"]
```

**Build Commands:**

```bash
# Build JAR
mvn clean package -DskipTests

# Build Docker image
docker build -t patient-service:1.0.0 .
```

---

### Step 3: Run Container (Simulating EC2 Deployment)

```bash
docker run -d \
  --name patient-service \
  -p 8080:8080 \
  -p 9090:9090 \
  -e SPRING_PROFILES_ACTIVE=production \
  patient-service:1.0.0
```

**[NARRATE]** "Notice we're exposing two ports: 8080 for your API, 9090 for management. In production, you'd put a security group on 9090 that only allows your VPC range."

---

### Step 4: Verify Everything Works

**Test Application Endpoint:**

```bash
curl http://localhost:8080/api/patients
# Output: Patient list (mock)
```

**Test Health Endpoint:**

```bash
curl http://localhost:9090/actuator/health
```

```json
{
  "status": "UP",
  "components": {
    "diskSpace": {
      "status": "UP",
      "details": {
        "total": 62725623808,
        "free": 31233810432,
        "threshold": 10485760,
        "path": "/app/.",
        "exists": true
      }
    },
    "ping": {
      "status": "UP"
    }
  }
}
```

**Test Liveness/Readiness:**

```bash
curl http://localhost:9090/actuator/health/liveness
# Output: {"status":"UP"}

curl http://localhost:9090/actuator/health/readiness
# Output: {"status":"UP"}
```

**Test Info Endpoint:**

```bash
curl http://localhost:9090/actuator/info
```

```json
{
  "app": {
    "name": "patient-service",
    "version": "1.0.0"
  },
  "environment": "production"
}
```

**Test Prometheus Metrics:**

```bash
curl http://localhost:9090/actuator/prometheus | head -20
```

```
# HELP jvm_memory_used_bytes The amount of used memory
# TYPE jvm_memory_used_bytes gauge
jvm_memory_used_bytes{area="heap",id="G1 Eden Space",} 3.0E7
...
```

---

## 1.7 Load Balancer Integration (ALB/HAProxy)

### Scenario: 3 instances behind an ALB

```
┌────────────────────────────────────────────────────────┐
│  AWS Application Load Balancer (ALB)                   │
│  Health Check: GET /actuator/health/readiness          │
│  Interval: 30s  |  Timeout: 5s  |  Threshold: 2/3      │
└──────┬─────────────────┬─────────────────┬─────────────┘
       │                 │                 │
       ▼                 ▼                 ▼
  ┌─────────┐       ┌─────────┐       ┌─────────┐
  │ EC2-1   │       │ EC2-2   │       │ EC2-3   │
  │ :9090   │       │ :9090   │       │ :9090   │
  │ Status: │       │ Status: │       │ Status: │
  │ HEALTHY │       │ STARTING│       │ UNHEALTHY│
  └─────────┘       └─────────┘       └─────────┘
```

**ALB Target Group Configuration (Terraform example):**

```hcl
resource "aws_lb_target_group" "patient_service" {
  name     = "patient-service-tg"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id
  
  health_check {
    enabled             = true
    path                = "/actuator/health/readiness"
    port                = "9090"
    protocol            = "HTTP"
    healthy_threshold   = 2
    unhealthy_threshold = 3
    timeout             = 5
    interval            = 30
    matcher             = "200"  # Only accept 200 status
  }
}
```

**[NARRATE]** "See that health check path? It's hitting the management port 9090, not the app port 8080. The ALB polls every 30 seconds. If it gets two consecutive 200s, the instance is marked healthy. Three failures? Drained from the pool."

---

### HAProxy Configuration (For On-Prem)

```haproxy
backend patient_service
    balance roundrobin
    option httpchk GET /actuator/health/readiness HTTP/1.1\r\nHost:\ localhost
    http-check expect status 200
    
    server app1 10.0.1.10:8080 check port 9090 inter 10s fall 3 rise 2
    server app2 10.0.1.11:8080 check port 9090 inter 10s fall 3 rise 2
    server app3 10.0.1.12:8080 check port 9090 inter 10s fall 3 rise 2
```

**Key Parameters:**
- `check port 9090` - Health check hits management port
- `inter 10s` - Check every 10 seconds
- `fall 3` - Mark down after 3 failures
- `rise 2` - Mark up after 2 successes

---

## 1.8 Security Patterns for Production

### Pattern 1: Separate Management Port with IP Whitelisting

**Spring Config:**

```yaml
management:
  server:
    port: 9090
    address: 0.0.0.0  # Bind to all interfaces (controlled by firewall)
```

**AWS Security Group:**

```hcl
resource "aws_security_group_rule" "allow_health_checks" {
  type              = "ingress"
  from_port         = 9090
  to_port           = 9090
  protocol          = "tcp"
  cidr_blocks       = ["10.0.0.0/16"]  # Only from VPC
  security_group_id = aws_security_group.app.id
  description       = "Allow health checks from ALB and Prometheus"
}
```

---

### Pattern 2: Spring Security for Sensitive Endpoints

```java
@Configuration
public class ManagementSecurityConfig {
    
    @Bean
    @Order(1)
    public SecurityFilterChain managementSecurity(HttpSecurity http) throws Exception {
        http
            .securityMatcher("/actuator/**")
            .authorizeHttpRequests(auth -> auth
                // Public endpoints (health, info, prometheus)
                .requestMatchers(
                    "/actuator/health/**",
                    "/actuator/info",
                    "/actuator/prometheus"
                ).permitAll()
                
                // Admin-only endpoints (env, loggers, beans)
                .requestMatchers("/actuator/**")
                    .hasRole("OPERATOR")
            )
            .httpBasic(Customizer.withDefaults());
        
        return http.build();
    }
}
```

**Test:**

```bash
# Public endpoint - works fine
curl http://localhost:9090/actuator/health

# Admin endpoint - requires auth
curl http://localhost:9090/actuator/env
# Output: 401 Unauthorized

# With credentials
curl -u operator:secret http://localhost:9090/actuator/env
# Output: Full environment details
```

---

### Pattern 3: Disable Dangerous Endpoints in Production

```yaml
management:
  endpoints:
    web:
      exposure:
        include: health,info,metrics,prometheus
        # Explicitly exclude dangerous ones
        exclude: shutdown,env,heapdump
  endpoint:
    shutdown:
      enabled: false  # Never enable in production
    httptrace:
      enabled: false  # Can leak sensitive data
```

---

## 1.9 Interview Question: How Does Spring Boot Discover Actuator Endpoints?

**[NARRATE]** "Alright, pause the tutorial. In your next senior interview, they'll ask: 'How does Spring Boot know which actuator endpoints to expose?' Let's dig into the internals."

---

### The Auto-Configuration Magic (Spring Boot 3.3)

```mermaid
sequenceDiagram
    participant App as @SpringBootApplication
    participant Auto as AutoConfiguration
    participant Import as @AutoConfiguration.imports
    participant Health as HealthEndpoint
    participant Metrics as MetricsEndpoint
    participant Registry as EndpointRegistry
    
    App->>Auto: Application starts
    Auto->>Import: Read META-INF/spring/o.s.b.autoconfigure.AutoConfiguration.imports
    Import-->>Auto: Load ManagementContextAutoConfiguration
    Auto->>Health: Instantiate @Endpoint beans
    Auto->>Metrics: Instantiate @Endpoint beans
    Health->>Registry: Register HealthEndpoint
    Metrics->>Registry: Register MetricsEndpoint
    Registry-->>App: Endpoints ready at /actuator/*
```

**Key File (in `spring-boot-actuator-autoconfigure` JAR):**

```
META-INF/spring/org.springframework.boot.autoconfigure.AutoConfiguration.imports
```

**Contents (excerpt):**

```
org.springframework.boot.actuate.autoconfigure.health.HealthEndpointAutoConfiguration
org.springframework.boot.actuate.autoconfigure.metrics.MetricsEndpointAutoConfiguration
org.springframework.boot.actuate.autoconfigure.info.InfoEndpointAutoConfiguration
...
```

**[NARRATE]** "This is how Spring Boot 3.x discovers auto-configurations. No more `spring.factories` - that's legacy. It reads this `AutoConfiguration.imports` file and loads all the endpoint beans. Each endpoint is annotated with `@Endpoint`, and Spring registers them automatically."

---

### The @Endpoint Annotation Deep Dive

**Example from Spring Boot Source Code:**

```java
@Endpoint(id = "health")
public class HealthEndpoint {
    
    private final HealthContributorRegistry registry;
    private final HealthEndpointGroups groups;
    
    public HealthEndpoint(
            HealthContributorRegistry registry,
            HealthEndpointGroups groups) {
        this.registry = registry;
        this.groups = groups;
    }
    
    @ReadOperation
    public HealthComponent health() {
        // Aggregate all HealthIndicator beans
        return computeHealth(registry, groups);
    }
    
    @ReadOperation
    public HealthComponent healthForPath(@Selector String... path) {
        // Handle /health/liveness, /health/readiness
        return computeHealth(registry, groups, path);
    }
}
```

**Key Annotations:**
- `@Endpoint(id = "health")` - Registers at `/actuator/health`
- `@ReadOperation` - HTTP GET operation
- `@Selector` - Path variables (e.g., `/health/liveness`)

---

### Conditional Auto-Configuration

**Why isn't `@Endpoint` always active?**

```java
@AutoConfiguration
@ConditionalOnAvailableEndpoint(endpoint = HealthEndpoint.class)
public class HealthEndpointAutoConfiguration {
    
    @Bean
    @ConditionalOnMissingBean
    public HealthEndpoint healthEndpoint(
            HealthContributorRegistry registry,
            HealthEndpointGroups groups) {
        return new HealthEndpoint(registry, groups);
    }
}
```

**Conditions Explained:**
1. `@ConditionalOnAvailableEndpoint` - Only create if endpoint is enabled in config
2. `@ConditionalOnMissingBean` - Only if user didn't provide custom implementation

**Config That Disables It:**

```yaml
management:
  endpoint:
    health:
      enabled: false  # This triggers the conditional
```

---

## 1.10 Checkpoint: What Did We Cover?

```
✅ Why Actuator matters (3 AM incident story)
✅ Architecture overview (endpoints, management port, consumers)
✅ HTTP vs JMX (why HTTP wins in 2026)
✅ Essential 5 endpoints (/health, /info, /metrics, /prometheus, /env)
✅ Hands-on: Docker deployment simulation
✅ Load balancer integration (ALB, HAProxy)
✅ Security patterns (IP whitelisting, Spring Security, disabled endpoints)
✅ Interview deep dive: Auto-configuration internals
```

---

## 1.11 Quick Quiz (Test Yourself)

**Question 1:** Why do we use a separate management port (9090) instead of exposing actuator on the application port (8080)?

<details>
<summary>Answer</summary>

**Security isolation.** If you expose `/actuator/env` on port 8080, it's accessible to the public internet (unless you add Spring Security). By using port 9090:

1. You can restrict it via firewall/security group to internal IPs only
2. Load balancers can hit health checks without needing auth
3. You reduce attack surface (public port 8080 has fewer exposed endpoints)

In production, port 9090 should only be accessible from:
- Load balancer IPs (for health checks)
- Prometheus server IPs (for metrics scraping)
- Bastion host/VPN (for engineer debugging)
</details>

---

**Question 2:** Your app is running, but the load balancer marks it unhealthy. What's the first curl command you run to diagnose?

<details>
<summary>Answer</summary>

```bash
curl http://<instance-ip>:9090/actuator/health
```

This shows you the aggregated health status. If it returns `DOWN`, dig deeper:

```bash
curl http://<instance-ip>:9090/actuator/health/readiness
```

Check the `components` section to see which health indicator failed (database, disk space, Redis, etc.).

If health returns `UP` but the load balancer still marks it unhealthy, check:
1. Is the LB checking the right port/path?
2. Is the LB expecting a specific status code (200 vs 503)?
3. Are there network/security group issues?
</details>

---

**Question 3:** In Spring Boot 3.3, how do you disable the `/actuator/shutdown` endpoint?

<details>
<summary>Answer</summary>

**Method 1: Don't enable it (default behavior)**

```yaml
management:
  endpoint:
    shutdown:
      enabled: false  # Already false by default
```

**Method 2: Exclude from exposure even if enabled**

```yaml
management:
  endpoints:
    web:
      exposure:
        exclude: shutdown
```

**Why it matters:** `/actuator/shutdown` performs a graceful application shutdown. If exposed without authentication, anyone can kill your app with:

```bash
curl -X POST http://localhost:9090/actuator/shutdown
```

**Never enable this in production.**
</details>

---

# End of Step 1

**[CLOSING NARRATION]**

"Alright, that's Step 1. You now understand Actuator's architecture, the essential endpoints, how to deploy it in Docker without Kubernetes, and how Spring Boot discovers endpoints under the hood. 

In Step 2, we're going to build custom health indicators for real infrastructure - databases, Redis, S3, message queues - because the default health checks won't cut it in production. We'll also wire this up to actual load balancers and test failure scenarios.

Take a 5-minute break. When you come back, we're going deep into health check design patterns that'll save your job during the next outage."

---

# STEP 2: Health Checks for Real Infrastructure

> **YouTube Timer:** 15-20 minutes  
> **Narration Tone:** War-tested engineer sharing battle scars

---

## 2.1 The War Story: The Database That Looked Healthy But Wasn't

**[OPEN WITH THIS - SLOW PACING]**

> It's 2:30 PM on a Tuesday. Your dashboard shows all green. The application is responding to health checks. Users? Getting sporadic 500 errors. You dig into logs. `HikariPool-1 - Connection is not available, request timed out after 30000ms`.
>
> The database is up. The connection pool? Also "up" according to metrics. But here's the thing: all 100 connections are hung waiting for a slow query to finish on a read replica with a failing disk. Your health check does this:
>
> ```java
> return Health.up().build();  // Lies!
> ```
>
> It never actually tested a connection. It just checked if the pool object exists. **You need a health check that runs a real query.**

**[PAUSE FOR EFFECT]**

---

## 2.2 Health Indicator Design Principles

### Rule 1: Test the Thing, Not the Wrapper

```
❌ BAD:  dataSource != null ? UP : DOWN
✅ GOOD: Execute SELECT 1 and measure response time
```

### Rule 2: Fail Fast (< 5 seconds)

Health checks run frequently (every 5-30 seconds). If your check takes 30 seconds, it defeats the purpose.

```java
// ❌ BAD: No timeout
connection.createStatement().execute("SELECT * FROM massive_table");

// ✅ GOOD: Timeout + lightweight query
connection.setNetworkTimeout(executor, 5000);
connection.isValid(5);  // Built-in validation with timeout
```

### Rule 3: Health ≠ Metrics

- **Health Check:** Binary decision (UP/DOWN) - can we serve traffic?
- **Metrics:** Continuous measurement (connection pool size, query latency)

Don't conflate them. Health checks trigger remediation (restart, remove from LB). Metrics trigger alerts.

---

## 2.3 Anatomy of a Custom Health Indicator

### The Interface

```java
@FunctionalInterface
public interface HealthIndicator {
    Health health();
}
```

**That's it.** Implement `health()`, return `Health.up()` or `Health.down()`.

---

### Example: Database Health Indicator (Production Grade)

```java
package com.example.health;

import org.springframework.boot.actuate.health.Health;
import org.springframework.boot.actuate.health.HealthIndicator;
import org.springframework.stereotype.Component;
import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.concurrent.*;

@Component("database")  // Name appears in /actuator/health response
public class DatabaseHealthIndicator implements HealthIndicator {
    
    private final DataSource dataSource;
    private final ExecutorService executor = Executors.newSingleThreadExecutor();
    
    public DatabaseHealthIndicator(DataSource dataSource) {
        this.dataSource = dataSource;
    }
    
    @Override
    public Health health() {
        try {
            // Run validation with timeout
            CompletableFuture<Boolean> future = CompletableFuture.supplyAsync(() -> {
                try (Connection conn = dataSource.getConnection()) {
                    return conn.isValid(3);  // 3-second validation timeout
                } catch (SQLException e) {
                    return false;
                }
            }, executor);
            
            boolean isValid = future.get(5, TimeUnit.SECONDS);  // Overall timeout
            
            if (isValid) {
                return Health.up()
                    .withDetail("database", "PostgreSQL")
                    .withDetail("validationQuery", "isValid(3)")
                    .build();
            } else {
                return Health.down()
                    .withDetail("error", "Connection validation failed")
                    .build();
            }
            
        } catch (TimeoutException e) {
            return Health.down()
                .withDetail("error", "Health check timeout after 5s")
                .build();
                
        } catch (Exception e) {
            return Health.down()
                .withDetail("error", e.getMessage())
                .build();
        }
    }
}
```

**[NARRATE WHILE POINTING TO CODE]**

"See this? We're not just checking if the DataSource bean exists. We actually grab a connection and call `isValid(3)` - that sends a real network request to the database. The whole thing times out after 5 seconds. If the database is slow, we fail fast and return DOWN. The load balancer sees this and stops routing traffic."

---

### Response Example

**Healthy State:**

```bash
curl http://localhost:9090/actuator/health
```

```json
{
  "status": "UP",
  "components": {
    "database": {
      "status": "UP",
      "details": {
        "database": "PostgreSQL",
        "validationQuery": "isValid(3)"
      }
    }
  }
}
```

**Unhealthy State:**

```json
{
  "status": "DOWN",
  "components": {
    "database": {
      "status": "DOWN",
      "details": {
        "error": "Connection validation failed"
      }
    }
  }
}
```

---

## 2.4 Real Infrastructure Health Indicators

### 2.4.1 Redis Cache Health

```java
@Component("redis")
public class RedisHealthIndicator implements HealthIndicator {
    
    private final RedisTemplate<String, String> redisTemplate;
    
    public RedisHealthIndicator(RedisTemplate<String, String> redisTemplate) {
        this.redisTemplate = redisTemplate;
    }
    
    @Override
    public Health health() {
        try {
            // Execute PING command with timeout
            String response = redisTemplate.execute((RedisCallback<String>) connection -> {
                return connection.ping();
            });
            
            if ("PONG".equals(response)) {
                return Health.up()
                    .withDetail("redis", "Connected")
                    .withDetail("response", response)
                    .build();
            } else {
                return Health.down()
                    .withDetail("error", "Unexpected response: " + response)
                    .build();
            }
            
        } catch (Exception e) {
            return Health.down()
                .withDetail("error", e.getMessage())
                .build();
        }
    }
}
```

**Configuration (application.yml):**

```yaml
spring:
  data:
    redis:
      host: localhost
      port: 6379
      timeout: 3s  # Connection timeout
      lettuce:
        pool:
          max-active: 8
          max-idle: 8
          min-idle: 2
```

---

### 2.4.2 S3 / External Storage Health

```java
@Component("s3")
public class S3HealthIndicator implements HealthIndicator {
    
    private final S3Client s3Client;
    private final String bucketName;
    
    public S3HealthIndicator(S3Client s3Client, @Value("${app.s3.bucket}") String bucketName) {
        this.s3Client = s3Client;
        this.bucketName = bucketName;
    }
    
    @Override
    public Health health() {
        try {
            // Lightweight HEAD request to check bucket access
            HeadBucketRequest request = HeadBucketRequest.builder()
                .bucket(bucketName)
                .build();
            
            s3Client.headBucket(request);
            
            return Health.up()
                .withDetail("bucket", bucketName)
                .withDetail("region", s3Client.serviceClientConfiguration().region())
                .build();
                
        } catch (S3Exception e) {
            return Health.down()
                .withDetail("error", e.awsErrorDetails().errorMessage())
                .withDetail("statusCode", e.statusCode())
                .build();
        } catch (Exception e) {
            return Health.down()
                .withDetail("error", e.getMessage())
                .build();
        }
    }
}
```

**Why HEAD Bucket?**
- Fastest S3 operation (no data transfer)
- Verifies credentials and permissions
- Returns 200 if accessible, 403/404 if not

---

### 2.4.3 RabbitMQ Health (Message Queue)

```java
@Component("rabbitmq")
public class RabbitMQHealthIndicator implements HealthIndicator {
    
    private final RabbitTemplate rabbitTemplate;
    
    public RabbitMQHealthIndicator(RabbitTemplate rabbitTemplate) {
        this.rabbitTemplate = rabbitTemplate;
    }
    
    @Override
    public Health health() {
        try {
            // Get connection and verify channel
            Connection connection = rabbitTemplate.getConnectionFactory().createConnection();
            Channel channel = connection.createChannel(false);
            
            if (channel.isOpen()) {
                channel.close();
                connection.close();
                
                return Health.up()
                    .withDetail("rabbitmq", "Connected")
                    .build();
            } else {
                return Health.down()
                    .withDetail("error", "Channel not open")
                    .build();
            }
            
        } catch (Exception e) {
            return Health.down()
                .withDetail("error", e.getMessage())
                .build();
        }
    }
}
```

---

## 2.5 Health Groups: Liveness vs Readiness (Non-K8s Context)

### The Concept

```
┌─────────────────────────────────────────────────────┐
│  LIVENESS:  "Is the app process functional?"       │
│  ├─ App started? ✅                                 │
│  ├─ JVM not deadlocked? ✅                          │
│  └─ Not in unrecoverable state? ✅                  │
│                                                     │
│  Action: If DOWN, restart the process              │
└─────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────┐
│  READINESS: "Can the app serve traffic?"           │
│  ├─ Database available? ✅                          │
│  ├─ Redis available? ✅                             │
│  ├─ S3 accessible? ✅                               │
│  └─ Message queue connected? ✅                     │
│                                                     │
│  Action: If DOWN, remove from load balancer        │
└─────────────────────────────────────────────────────┘
```

---

### Configuration (application.yml)

```yaml
management:
  endpoint:
    health:
      probes:
        enabled: true
      group:
        liveness:
          include: ping,diskSpace
          show-details: always
        readiness:
          include: database,redis,s3,rabbitmq
          show-details: always
```

**[NARRATE]** "Liveness checks internal health - is the JVM alive, is disk space available? Readiness checks external dependencies. If your database is down, you want the app removed from the load balancer, but you DON'T want to restart it. Separate concerns."

---

### Endpoints

```bash
# Check if app should be restarted
curl http://localhost:9090/actuator/health/liveness
```

```json
{
  "status": "UP",
  "components": {
    "ping": {"status": "UP"},
    "diskSpace": {
      "status": "UP",
      "details": {"free": 300000000000}
    }
  }
}
```

```bash
# Check if app should receive traffic
curl http://localhost:9090/actuator/health/readiness
```

```json
{
  "status": "DOWN",
  "components": {
    "database": {"status": "UP"},
    "redis": {"status": "DOWN", "details": {"error": "Connection refused"}},
    "s3": {"status": "UP"},
    "rabbitmq": {"status": "UP"}
  }
}
```

**[POINT TO SCREEN]** "See that? Readiness is DOWN because Redis is down. The load balancer will stop routing traffic to this instance, but it won't restart the process. Once Redis comes back, readiness flips to UP and traffic resumes."

---

## 2.6 Load Balancer Integration Patterns

### Pattern 1: ALB Target Group Health Check

```mermaid
sequenceDiagram
    participant ALB as AWS ALB
    participant App1 as App Instance 1
    participant App2 as App Instance 2
    participant DB as PostgreSQL
    
    loop Every 30 seconds
        ALB->>App1: GET /actuator/health/readiness
        App1->>DB: Connection.isValid(3)
        DB-->>App1: ✅ Valid
        App1-->>ALB: 200 OK {"status":"UP"}
        
        ALB->>App2: GET /actuator/health/readiness
        App2->>DB: Connection.isValid(3)
        DB-->>App2: ❌ Timeout
        App2-->>ALB: 503 Service Unavailable {"status":"DOWN"}
    end
    
    ALB->>ALB: Mark App2 as UNHEALTHY
    Note over ALB: Route traffic only to App1
```

**Terraform Config:**

```hcl
resource "aws_lb_target_group" "app" {
  name     = "patient-service-tg"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id
  
  health_check {
    enabled             = true
    path                = "/actuator/health/readiness"
    port                = "9090"
    protocol            = "HTTP"
    healthy_threshold   = 2
    unhealthy_threshold = 3
    timeout             = 5
    interval            = 30
    matcher             = "200"  # Only 200 is healthy (not 503)
  }
  
  deregistration_delay = 30  # Wait 30s before fully removing
}
```

---

### Pattern 2: ECS Health Check (Fargate/EC2)

```json
{
  "family": "patient-service",
  "taskRoleArn": "arn:aws:iam::...",
  "containerDefinitions": [
    {
      "name": "patient-service",
      "image": "patient-service:1.0.0",
      "portMappings": [
        {"containerPort": 8080, "protocol": "tcp"},
        {"containerPort": 9090, "protocol": "tcp"}
      ],
      "healthCheck": {
        "command": [
          "CMD-SHELL",
          "curl -f http://localhost:9090/actuator/health/readiness || exit 1"
        ],
        "interval": 30,
        "timeout": 5,
        "retries": 3,
        "startPeriod": 60
      }
    }
  ]
}
```

**Key Difference from ALB:**
- ECS health check determines if container should be **killed and restarted**
- ALB health check determines if container should **receive traffic**
- Use **liveness** for ECS, **readiness** for ALB

---

### Pattern 3: HAProxy Backend Health

```haproxy
backend patient_service_backend
    balance roundrobin
    option httpchk GET /actuator/health/readiness HTTP/1.1\r\nHost:\ localhost
    http-check expect status 200
    
    default-server inter 10s fall 3 rise 2 check port 9090
    server app1 10.0.1.10:8080
    server app2 10.0.1.11:8080
    server app3 10.0.1.12:8080
```

**Test HAProxy Status:**

```bash
echo "show stat" | socat stdio /var/run/haproxy.sock | grep patient_service
```

Output:
```
app1,BACKEND,UP,200,10,0,0,15234
app2,BACKEND,DOWN,503,0,0,0,15234
app3,BACKEND,UP,200,10,0,0,15234
```

---

## 2.7 Graceful Degradation Pattern

### Scenario: Soft Dependencies

**Problem:** Your app uses Redis for caching, but it's not critical - you can fall back to database queries. Should Redis being down make the app unhealthy?

**Answer:** Depends on the health group.

---

### Implementation

```java
@Component
public class RedisHealthIndicator implements HealthIndicator {
    
    private final RedisTemplate<String, String> redisTemplate;
    
    @Override
    public Health health() {
        try {
            redisTemplate.execute((RedisCallback<String>) connection -> connection.ping());
            return Health.up().build();
            
        } catch (Exception e) {
            // Redis is down, but app can still function
            return Health.status("DEGRADED")
                .withDetail("error", e.getMessage())
                .withDetail("fallback", "Using database queries")
                .build();
        }
    }
}
```

**Custom Health Status Mapping:**

```yaml
management:
  endpoint:
    health:
      status:
        http-mapping:
          DEGRADED: 200  # Still route traffic (not ideal, but functional)
          DOWN: 503      # Stop routing traffic
      group:
        readiness:
          include: database,redis
          status:
            http-mapping:
              DEGRADED: 200  # Redis failure doesn't fail readiness
```

**[NARRATE]** "This is a judgment call. If Redis is a soft dependency, you can return DEGRADED and map it to 200, so the load balancer keeps routing traffic. But you should have a metric tracking the degraded state so you get alerted and fix Redis."

---

## 2.8 Testing Health Check Failures

### Scenario: Simulate Database Failure

**Kill the database connection:**

```bash
# Stop PostgreSQL (Docker example)
docker stop postgres-db
```

**Query health endpoint:**

```bash
curl http://localhost:9090/actuator/health/readiness
```

```json
{
  "status": "DOWN",
  "components": {
    "database": {
      "status": "DOWN",
      "details": {
        "error": "Connection validation failed"
      }
    },
    "redis": {"status": "UP"},
    "s3": {"status": "UP"}
  }
}
```

**Check HTTP status code:**

```bash
curl -I http://localhost:9090/actuator/health/readiness
```

```
HTTP/1.1 503 Service Unavailable
```

**[NARRATE]** "Perfect. The load balancer sees 503 and removes this instance from the pool. When youstart the database back up, the next health check succeeds, and traffic resumes."

---

## 2.9 Interview Question: When to Use Liveness vs Readiness?

**[SETUP]** "You're designing a Spring Boot app that connects to a database and a third-party payment API. The payment API is flaky and goes down for 2-minute intervals during high load. Should payment API health be in liveness or readiness?"

<details>
<summary>Answer</summary>

**Readiness, not liveness.**

**Reasoning:**

| Check Type | When to Fail | Action |
|------------|-------------|--------|
| **Liveness** | Unrecoverable app state (deadlock, OOM) | Restart the process |
| **Readiness** | External dependency unavailable | Remove from load balancer |

**Payment API Failure:**
- Is the app process broken? No.
- Can the app recover when the API comes back? Yes.
- Should we restart the entire JVM? **No** - that won't fix the external API.

**Solution:**

```yaml
management:
  endpoint:
    health:
      group:
        liveness:
          include: ping,diskSpace
        readiness:
          include: database,paymentApi
```

**Advanced Pattern:** Implement a circuit breaker (Resilience4j) for the payment API. When open, return `DEGRADED` instead of `DOWN`, and handle the failure gracefully in code.

```java
@Component
public class PaymentApiHealthIndicator implements HealthIndicator {
    
    private final CircuitBreaker circuitBreaker;
    
    @Override
    public Health health() {
        if (circuitBreaker.getState() == CircuitBreaker.State.OPEN) {
            return Health.status("DEGRADED")
                .withDetail("circuitBreaker", "OPEN")
                .withDetail("fallback", "Using cached payment status")
                .build();
        }
        // Normal health check...
    }
}
```
</details>

---

## 2.10 Checkpoint: What Did We Build?

```
✅ Custom health indicators for DB, Redis, S3, RabbitMQ
✅ Production-grade patterns (timeouts, fail-fast)
✅ Health groups (liveness vs readiness for load balancers)
✅ ALB/ECS/HAProxy integration examples
✅ Graceful degradation with DEGRADED status
✅ Tested failure scenarios
```

---

# End of Step 2

**[CLOSING NARRATION]**

"That's Step 2 done. You now have battle-tested health indicators that actually test your infrastructure, not just check if beans exist. You understand when to use liveness vs readiness, and you've wired this up to real load balancers.

In Step 3, we're diving into metrics. You'll learn Micrometer, how to instrument custom business metrics, and how to set up Prometheus + Grafana on bare metal without any Kubernetes. We'll cover RED metrics, cardinality explosions, and PromQL queries that'll impress your principal engineer.

Take a break. Next section is meaty - about 30 minutes of content."

---

# STEP 3: Metrics, Micrometer & Prometheus (Bare Metal Style)

> **YouTube Timer:** 25-30 minutes  
> **Narration Tone:** Production war stories + hands-on teaching

---

## 3.1 The War Story: Finding the Memory Leak Before Customers Noticed

**[OPEN WITH THIS]**

> It's 10 AM on Monday. You deploy version 2.1.0 to production. By 2 PM, you notice something weird in Grafana. JVM heap usage is climbing linearly - 60%, 65%, 70%. At 3 PM, you plot the trendline: **OOM in 4 hours**.
>
> You roll back to 2.0.9. Heap stabilizes at 55%. Crisis averted. But what changed in 2.1.0?
>
> You dig into metrics. There's a new endpoint `/api/export-patients` that streams data. The engineer who wrote it didn't close the ResultSet. **Every call leaks 2 MB**. You had 200 calls between 10 AM and 2 PM - that's 400 MB leaked.
>
> **The metric that saved you?** `jvm.memory.used` + a custom counter for `export-patients.invocations`. Without metrics, you'd have hit OOM at 6 PM during peak traffic.

**[PAUSE]** "This is why metrics aren't optional in production."

---

## 3.2 Observability: Metrics, Logs, Traces (Quick Refresh)

```
┌──────────────────────────────────────────────────┐
│  METRICS: What's happening (aggregated)          │
│  ├─ Request rate: 1200 req/sec                   │
│  ├─ Error rate: 0.5%                             │
│  └─ Latency p99: 450ms                           │
│                                                  │
│  LOGS: Why it happened (discrete events)        │
│  └─ "User 12345 request failed: DB timeout"     │
│                                                  │
│  TRACES: Where it happened (distributed)        │
│  └─ API Gateway (50ms) → Auth (20ms) → DB (2s)  │
└──────────────────────────────────────────────────┘
```

**This section focuses on METRICS.**

---

## 3.3 Micrometer: The Metrics Abstraction Layer

### What is Micrometer?

> "SLF4J for metrics" - vendor-neutral abstraction

```
Your Code (Micrometer API)
        │
        ├─► Prometheus Registry
        ├─► Datadog Registry
        ├─► New Relic Registry
        └─► CloudWatch Registry
```

**Why this matters:** Change monitoring backends without changing code.

---

### Core Metric Types

| Type | Purpose | Example | When to Use |
|------|---------|---------|-------------|
| **Counter** | Monotonic increasing | `http.requests.total` | Counts events |
| **Gauge** | Current value (can go up/down) | `jvm.memory.used` | Snapshots of state |
| **Timer** | Latency distribution | `http.request.duration` | Measure duration |
| **DistributionSummary** | Value distribution | `payload.size` | Non-time measurements |

---

### Counter Example

```java
@RestController
public class PatientController {
    
    private final Counter patientCreatedCounter;
    
    public PatientController(MeterRegistry registry) {
        this.patientCreatedCounter = Counter.builder("patients.created")
            .description("Total patients created")
            .tag("service", "patient-service")
            .register(registry);
    }
    
    @PostMapping("/api/patients")
    public Patient createPatient(@RequestBody Patient patient) {
        // Business logic...
        Patient saved = patientRepository.save(patient);
        
        patientCreatedCounter.increment();
        
        return saved;
    }
}
```

**Query in Prometheus:**

```promql
rate(patients_created_total[5m])  # Patients created per second (5-min avg)
```

---

### Gauge Example

```java
@Component
public class ConnectionPoolMetrics {
    
    public ConnectionPoolMetrics(MeterRegistry registry, HikariDataSource dataSource) {
        Gauge.builder("db.connections.active", dataSource, ds -> ds.getHikariPoolMXBean().getActiveConnections())
            .description("Active database connections")
            .tag("pool", "hikari")
            .register(registry);
        
        Gauge.builder("db.connections.idle", dataSource, ds -> ds.getHikariPoolMXBean().getIdleConnections())
            .description("Idle database connections")
            .tag("pool", "hikari")
            .register(registry);
    }
}
```

**[NARRATE]** "Notice we're passing a lambda. Gauges are sampled on-demand - when Prometheus scrapes, Micrometer calls this function to get the current value. Don't increment gauges manually like counters."

---

### Timer Example (Auto-Instrumentation)

Spring Boot automatically creates timers for HTTP requests:

```
http_server_requests_seconds_count{method="GET",uri="/api/patients",status="200"} 1234
http_server_requests_seconds_sum{method="GET",uri="/api/patients",status="200"} 5.67
```

**Manual Timer:**

```java
@Service
public class PatientService {
    
    private final Timer queryTimer;
    
    public PatientService(MeterRegistry registry) {
        this.queryTimer = Timer.builder("db.query.duration")
            .description("Database query latency")
            .tag("operation", "find-patients")
            .register(registry);
    }
    
    public List<Patient> findPatients(String criteria) {
        return queryTimer.record(() -> {
            // This block is timed
            return patientRepository.findByCriteria(criteria);
        });
    }
}
```

**PromQL Query:**

```promql
histogram_quantile(0.99, rate(db_query_duration_seconds_bucket[5m]))  # p99 latency
```

---

## 3.4 Tag Discipline: Avoiding Cardinality Explosions

### The Problem

**BAD CODE:**

```java
Counter.builder("api.requests")
    .tag("user_id", userId)  // 🚨 1 million users = 1 million time series!
    .tag("request_id", UUID.randomUUID().toString())  // 🚨🚨🚨 DISASTER
    .register(registry);
```

**Why This Breaks Prometheus:**

- Prometheus stores each unique tag combination as a separate **time series**
- `1M users × 10 endpoints × 5 status codes = 50M time series`
- Your Prometheus server runs out of memory and crashes

---

### The Solution: Low-Cardinality Tags

```java
// ✅ GOOD: Low-cardinality tags
Counter.builder("api.requests")
    .tag("endpoint", "/api/patients")  // ~20 endpoints
    .tag("method", "GET")              // 7 HTTP methods
    .tag("status", "200")              // ~10 status codes
    .register(registry);

// Total time series: 20 × 7 × 10 = 1,400 (manageable)
```

**Rule of Thumb:** Tag cardinality < 100 per dimension.

---

### High-Cardinality Data Goes in Logs, Not Metrics

```java
@PostMapping("/api/patients")
public Patient createPatient(@RequestBody Patient patient) {
    // ✅ Metric: Aggregate count
    patientCreatedCounter.increment();
    
    // ✅ Log: Specific user details
    log.info("Patient created: userId={}, patientId={}", patient.getUserId(), patient.getId());
    
    return patient;
}
```

**[NARRATE]** "Metrics tell you WHAT is happening at scale. Logs tell you WHO and WHY for specific events. Don't conflate them."

---

## 3.5 RED Metrics (The Golden Signals)

### Definition

**RED = Rate, Errors, Duration**

```
Rate:     How many requests per second?
Errors:   How many are failing?
Duration: How long do they take?
```

**Spring Boot Auto-Instruments This:**

```
http_server_requests_seconds_count{method="GET",uri="/api/patients",status="200"} 5000
http_server_requests_seconds_count{method="GET",uri="/api/patients",status="500"} 25
http_server_requests_seconds_sum{method="GET",uri="/api/patients",status="200"} 123.45
```

---

### PromQL Queries for RED Metrics

**Rate (requests per second):**

```promql
sum(rate(http_server_requests_seconds_count[5m])) by (uri, method)
```

**Error Rate (percentage):**

```promql
sum(rate(http_server_requests_seconds_count{status=~"5.."}[5m])) 
/ 
sum(rate(http_server_requests_seconds_count[5m])) 
* 100
```

**Duration (p99 latency):**

```promql
histogram_quantile(0.99, 
  sum(rate(http_server_requests_seconds_bucket[5m])) by (uri, le)
)
```

**[NARRATE]** "Memorize these three queries. In every interview about observability, they'll ask you to write RED metric queries in PromQL."

---

## 3.6 Custom Business Metrics

### Example: Patient Appointment Metrics

```java
@Service
public class AppointmentService {
    
    private final Counter appointmentsBooked;
    private final Counter appointmentsCancelled;
    private final DistributionSummary appointmentDuration;
    
    public AppointmentService(MeterRegistry registry) {
        this.appointmentsBooked = Counter.builder("appointments.booked")
            .description("Total appointments booked")
            .tag("service", "patient-service")
            .register(registry);
        
        this.appointmentsCancelled = Counter.builder("appointments.cancelled")
            .description("Total appointments cancelled")
            .tag("service", "patient-service")
            .register(registry);
        
        this.appointmentDuration = DistributionSummary.builder("appointment.duration.minutes")
            .description("Appointment duration in minutes")
            .baseUnit("minutes")
            .register(registry);
    }
    
    public Appointment bookAppointment(AppointmentRequest request) {
        Appointment appointment = // business logic
        
        appointmentsBooked.increment();
        appointmentDuration.record(appointment.getDurationMinutes());
        
        return appointment;
    }
    
    public void cancelAppointment(Long appointmentId) {
        // business logic
        appointmentsCancelled.increment();
    }
}
```

**Prometheus Queries:**

```promql
# Booking rate (per hour)
rate(appointments_booked_total[1h]) * 3600

# Cancellation rate
rate(appointments_cancelled_total[1h]) * 3600

# Average appointment duration
rate(appointment_duration_minutes_sum[5m]) / rate(appointment_duration_minutes_count[5m])
```

---

## 3.7 Prometheus Setup (Bare Metal, No Kubernetes)

### Architecture

```
┌──────────────────────────────────────────────────┐
│  Docker Compose Stack                            │
│                                                  │
│  ┌────────────┐  ┌──────────────┐  ┌─────────┐ │
│  │ Spring Boot│  │  Prometheus  │  │ Grafana │ │
│  │ :8080,:9090│  │  :9091       │  │ :3000   │ │
│  └─────┬──────┘  └──────┬───────┘  └────┬────┘ │
│        │                │                │      │
│        │ expose metrics │ scrape         │ query│
│        └────────────────┴────────────────┘      │
└──────────────────────────────────────────────────┘
```

---

### docker-compose.yml

```yaml
version: '3.8'

services:
  patient-service:
    build: .
    ports:
      - "8080:8080"
      - "9090:9090"
    environment:
      SPRING_PROFILES_ACTIVE: production
    networks:
      - monitoring

  prometheus:
    image: prom/prometheus:v2.50.1
    ports:
      - "9091:9090"
    volumes:
      - ./prometheus.yml:/etc/prometheus/prometheus.yml
      - prometheus-data:/prometheus
    command:
      - '--config.file=/etc/prometheus/prometheus.yml'
      - '--storage.tsdb.path=/prometheus'
      - '--storage.tsdb.retention.time=15d'
    networks:
      - monitoring

  grafana:
    image: grafana/grafana:10.3.3
    ports:
      - "3000:3000"
    environment:
      GF_SECURITY_ADMIN_PASSWORD: admin
      GF_USERS_ALLOW_SIGN_UP: false
    volumes:
      - grafana-data:/var/lib/grafana
    networks:
      - monitoring

networks:
  monitoring:
    driver: bridge

volumes:
  prometheus-data:
  grafana-data:
```

---

### prometheus.yml (Scrape Config)

```yaml
global:
  scrape_interval: 15s
  evaluation_interval: 15s

scrape_configs:
  - job_name: 'patient-service'
    metrics_path: '/actuator/prometheus'
    static_configs:
      - targets: ['patient-service:9090']
        labels:
          service: 'patient-service'
          environment: 'production'
```

**[NARRATE]** "This tells Prometheus to scrape `http://patient-service:9090/actuator/prometheus` every 15 seconds. In production with multiple instances, you'd list all IPs here or use service discovery like Consul."

---

### Start the Stack

```bash
docker-compose up -d
```

**Verify Prometheus:**

```bash
curl http://localhost:9091/targets
```

You should see `patient-service` with state `UP`.

---

### Query Prometheus

**Open UI:**

```
http://localhost:9091
```

**Test Query:**

```promql
up{job="patient-service"}
```

Expected result: `1` (meaning service is up).

---

## 3.8 Grafana Dashboard Setup

### Add Prometheus Data Source

1. Open Grafana: `http://localhost:3000` (admin/admin)
2. Go to **Configuration → Data Sources → Add data source**
3. Select **Prometheus**
4. URL: `http://prometheus:9090` (Docker service name)
5. Click **Save & Test**

---

### Create Dashboard: JVM Metrics

**Panel 1: JVM Heap Usage**

```promql
jvm_memory_used_bytes{area="heap"} / jvm_memory_max_bytes{area="heap"} * 100
```

**Panel 2: Request Rate**

```promql
sum(rate(http_server_requests_seconds_count[5m])) by (uri, method)
```

**Panel 3: Error Rate**

```promql
sum(rate(http_server_requests_seconds_count{status=~"5.."}[5m])) * 100
```

**Panel 4: P99 Latency**

```promql
histogram_quantile(0.99, 
  sum(rate(http_server_requests_seconds_bucket[5m])) by (uri, le)
)
```

---

### Alert Rules (Prometheus alerts.yml)

```yaml
groups:
  - name: patient_service_alerts
    interval: 30s
    rules:
      - alert: HighErrorRate
        expr: |
          sum(rate(http_server_requests_seconds_count{status=~"5.."}[5m])) 
          / 
          sum(rate(http_server_requests_seconds_count[5m])) 
          > 0.05
        for: 5m
        labels:
          severity: critical
        annotations:
          summary: "Error rate above 5%"
          description: "{{ $value }}% of requests are failing"
      
      - alert: HighMemoryUsage
        expr: |
          jvm_memory_used_bytes{area="heap"} 
          / 
          jvm_memory_max_bytes{area="heap"} 
          > 0.85
        for: 10m
        labels:
          severity: warning
        annotations:
          summary: "JVM heap above 85%"
```

**Add to prometheus.yml:**

```yaml
rule_files:
  - 'alerts.yml'
```

---

## 3.9 Production Deployment Pattern (Multiple Instances)

### Scenario: 3 EC2 Instances Behind ALB

```
Prometheus Server (EC2 or dedicated box)
    │
    ├── Scrape 10.0.1.10:9090/actuator/prometheus
    ├── Scrape 10.0.1.11:9090/actuator/prometheus
    └── Scrape 10.0.1.12:9090/actuator/prometheus
```

**prometheus.yml (Static Targets):**

```yaml
scrape_configs:
  - job_name: 'patient-service-prod'
    metrics_path: '/actuator/prometheus'
    static_configs:
      - targets:
          - '10.0.1.10:9090'
          - '10.0.1.11:9090'
          - '10.0.1.12:9090'
        labels:
          service: 'patient-service'
          environment: 'production'
```

**Query Aggregated Metrics:**

```promql
sum(rate(http_server_requests_seconds_count[5m])) by (uri)
```

This aggregates requests across all three instances.

---

## 3.10 Interview Question: Explain Prometheus Architecture

**[SETUP]** "You're designing a monitoring solution for 50 microservices, each with 5 instances. Explain how Prometheus works and why it's pull-based instead of push-based."

<details>
<summary>Answer</summary>

### Prometheus Architecture

```
┌────────────────────────────────────────────────────┐
│  Prometheus Server                                 │
│  ┌──────────────────────────────────────────────┐ │
│  │  Time Series Database (TSDB)                 │ │
│  │  ├─ 15-day retention (configurable)          │ │
│  │  └─ Block-based storage on disk              │ │
│  └──────────────────────────────────────────────┘ │
│                     ▲                              │
│                     │ scrape every 15s             │
│  ┌──────────────────┴──────────────────────────┐  │
│  │  Scrape Engine                               │  │
│  │  (reads prometheus.yml for targets)          │  │
│  └───────────────────────────────────────────────┘ │
└────────────────────────────────────────────────────┘
                      │
        ┌─────────────┼─────────────┬──────────────┐
        │             │             │              │
        ▼             ▼             ▼              ▼
   [Service A]  [Service B]  [Service C]   [Service D]
    :9090/        :9090/       :9090/         :9090/
    prometheus    prometheus   prometheus     prometheus
```

### Pull vs Push

| Pull (Prometheus) | Push (StatsD, CloudWatch) |
|-------------------|---------------------------|
| **Server initiates** requests | **App initiates** sends |
| Service discovery driven | App must know endpoint |
| No credentials in app | App needs auth/API keys |
| Failed scrape = no data loss | Failed push = data loss |
| Centralized config | Distributed config |

### Why Pull Wins in 2026

1. **Service Discovery:** Prometheus discovers targets (Consul, EC2 tags). Apps don't need to know where the monitoring server is.
2. **Security:** Apps expose read-only HTTP endpoints. No write credentials in app code.
3. **Failure Handling:** If Prometheus goes down, apps keep running. When it comes back, it resumes scraping (no data queued/lost in apps).
4. **Centralized Control:** Change scrape interval, add new services - all in one config file.

### Scalability

For 50 services × 5 instances = 250 targets:
- Single Prometheus can handle 1000+ targets easily
- Use **Prometheus federation** or **Thanos** for multi-cluster setups
- Each service exposes metrics; Prometheus aggregates
</details>

---

## 3.11 Checkpoint: What You Mastered

```
✅ Micrometer abstraction (counters, gauges, timers)
✅ Tag discipline (avoiding cardinality explosions)
✅ RED metrics (rate, errors, duration)
✅ Custom business metrics
✅ Prometheus standalone setup (Docker Compose)
✅ Grafana dashboards + alert rules
✅ Production deployment pattern (multiple instances)
✅ Pull vs push architecture explanation
```

---

# End of Step 3

**[CLOSING NARRATION]**

"That's Step 3. You can now instrument a Spring Boot app with production-grade metrics, deploy Prometheus and Grafana without Kubernetes, and write PromQL queries that'll survive a senior interview. You understand cardinality, RED metrics, and the pull-based scraping model.

Step 4 is shorter but powerful: we're building custom actuator endpoints using `@Endpoint`, diving into Spring Boot's auto-configuration internals, and prepping you for system design questions. This is the stuff that separates mid-level engineers from seniors.

Take a 10-minute break. Final sprint ahead."

---

# STEP 4: Custom Endpoints + Interview Mastery

> **YouTube Timer:** 12-15 minutes  
> **Narration Tone:** Senior engineer knowledge dump

---

## 4.1 The War Story: The Custom Endpoint That Saved Black Friday

**[OPEN WITH THIS]**

> It's Black Friday. 11:15 AM. Your Slack explodes: "Payments are timing out!" You check Grafana - payment service is up, database is up, all green. But customers can't check out.
>
> You SSH into a payment service box. You remember your colleague built a custom actuator endpoint: `/actuator/circuit-breakers`. You curl it. **The Stripe API circuit breaker is OPEN**. Stripe is down.
>
> You flip the feature flag to use backup payment processor (PayPal). Crisis averted in 3 minutes. **That custom endpoint saved $4M in sales.**
>
> This is why you build operational endpoints.

---

## 4.2 Building a Custom @Endpoint

### The Annotation

```java
@Endpoint(id = "circuit-breakers")
@Component
public class CircuitBreakerEndpoint {
    // Exposed at /actuator/circuit-breakers
}
```

**Operations:**

- `@ReadOperation` → HTTP GET
- `@WriteOperation` → HTTP POST
- `@DeleteOperation` → HTTP DELETE

---

### Example: Circuit Breaker Status Endpoint

```java
package com.example.actuator;

import io.github.resilience4j.circuitbreaker.*;
import org.springframework.boot.actuate.endpoint.annotation.*;
import org.springframework.stereotype.Component;
import java.util.*;

@Endpoint(id = "circuit-breakers")
@Component
public class CircuitBreakerEndpoint {
    
    private final CircuitBreakerRegistry circuitBreakerRegistry;
    
    public CircuitBreakerEndpoint(CircuitBreakerRegistry registry) {
        this.circuitBreakerRegistry = registry;
    }
    
    @ReadOperation
    public Map<String, Object> getCircuitBreakers() {
        Map<String, Object> result = new HashMap<>();
        
        circuitBreakerRegistry.getAllCircuitBreakers().forEach(cb -> {
            Map<String, Object> details = new HashMap<>();
            details.put("state", cb.getState().toString());
            details.put("failureRate", cb.getMetrics().getFailureRate());
            details.put("slowCallRate", cb.getMetrics().getSlowCallRate());
            details.put("bufferedCalls", cb.getMetrics().getNumberOfBufferedCalls());
            details.put("failedCalls", cb.getMetrics().getNumberOfFailedCalls());
            
            result.put(cb.getName(), details);
        });
        
        return result;
    }
    
    @WriteOperation
    public void transitionState(
            @Selector String name, 
            @Selector String action) {
        
        CircuitBreaker cb = circuitBreakerRegistry.circuitBreaker(name);
        
        switch (action.toLowerCase()) {
            case "open":
                cb.transitionToOpenState();
                break;
            case "close":
                cb.transitionToClosedState();
                break;
            case "half-open":
                cb.transitionToHalfOpenState();
                break;
            default:
                throw new IllegalArgumentException("Invalid action: " + action);
        }
    }
}
```

---

### Usage

**Read all circuit breakers:**

```bash
curl http://localhost:9090/actuator/circuit-breakers
```

```json
{
  "stripeApi": {
    "state": "OPEN",
    "failureRate": 95.5,
    "slowCallRate": 0.0,
    "bufferedCalls": 100,
    "failedCalls": 95
  },
  "paypalApi": {
    "state": "CLOSED",
    "failureRate": 0.0,
    "slowCallRate": 0.0,
    "bufferedCalls": 50,
    "failedCalls": 0
  }
}
```

**Manually transition state (dangerous - admin only):**

```bash
curl -X POST http://localhost:9090/actuator/circuit-breakers/stripeApi/close
```

**[NARRATE]** "See that OPEN state on Stripe? That's your problem right there. The circuit breaker detected 95% failures and opened to stop cascading failures. This endpoint gave you instant visibility."

---

## 4.3 Real Production Custom Endpoints

### 4.3.1 Connection Pool Statistics

```java
@Endpoint(id = "connection-pool")
@Component
public class ConnectionPoolEndpoint {
    
    private final HikariDataSource dataSource;
    
    public ConnectionPoolEndpoint(HikariDataSource dataSource) {
        this.dataSource = dataSource;
    }
    
    @ReadOperation
    public Map<String, Object> getPoolStats() {
        HikariPoolMXBean pool = dataSource.getHikariPoolMXBean();
        
        Map<String, Object> stats = new HashMap<>();
        stats.put("activeConnections", pool.getActiveConnections());
        stats.put("idleConnections", pool.getIdleConnections());
        stats.put("totalConnections", pool.getTotalConnections());
        stats.put("threadsAwaitingConnection", pool.getThreadsAwaitingConnection());
        stats.put("maxPoolSize", dataSource.getMaximumPoolSize());
        
        return stats;
    }
}
```

**Response:**

```json
{
  "activeConnections": 15,
  "idleConnections": 5,
  "totalConnections": 20,
  "threadsAwaitingConnection": 0,
  "maxPoolSize": 20
}
```

---

### 4.3.2 Cache Statistics

```java
@Endpoint(id = "cache-stats")
@Component
public class CacheStatsEndpoint {
    
    private final CacheManager cacheManager;
    
    public CacheStatsEndpoint(CacheManager cacheManager) {
        this.cacheManager = cacheManager;
    }
    
    @ReadOperation
    public Map<String, Object> getCacheStats() {
        Map<String, Object> stats = new HashMap<>();
        
        cacheManager.getCacheNames().forEach(name -> {
            Cache cache = cacheManager.getCache(name);
            if (cache instanceof CaffeineCache) {
                com.github.benmanes.caffeine.cache.Cache<Object, Object> nativeCache = 
                    (com.github.benmanes.caffeine.cache.Cache<Object, Object>) cache.getNativeCache();
                
                CacheStats cStats = nativeCache.stats();
                Map<String, Object> cacheDetails = new HashMap<>();
                cacheDetails.put("hitRate", cStats.hitRate());
                cacheDetails.put("missRate", cStats.missRate());
                cacheDetails.put("evictionCount", cStats.evictionCount());
                cacheDetails.put("size", nativeCache.estimatedSize());
                
                stats.put(name, cacheDetails);
            }
        });
        
        return stats;
    }
    
    @DeleteOperation
    public void clearCache(@Selector String cacheName) {
        Cache cache = cacheManager.getCache(cacheName);
        if (cache != null) {
            cache.clear();
        }
    }
}
```

**Usage:**

```bash
curl http://localhost:9090/actuator/cache-stats
```

```json
{
  "patientCache": {
    "hitRate": 0.85,
    "missRate": 0.15,
    "evictionCount": 23,
    "size": 1200
  }
}
```

**Clear cache:**

```bash
curl -X DELETE http://localhost:9090/actuator/cache-stats/patientCache
```

---

### 4.3.3 Feature Flag Status

```java
@Endpoint(id = "feature-flags")
@Component
public class FeatureFlagEndpoint {
    
    private final FeatureFlagService featureFlagService;
    
    public FeatureFlagEndpoint(FeatureFlagService featureFlagService) {
        this.featureFlagService = featureFlagService;
    }
    
    @ReadOperation
    public Map<String, Boolean> getAllFlags() {
        return featureFlagService.getAllFlags();
    }
    
    @ReadOperation
    public boolean getFlagStatus(@Selector String flagName) {
        return featureFlagService.isEnabled(flagName);
    }
    
    @WriteOperation
    public void toggleFlag(@Selector String flagName, boolean enabled) {
        featureFlagService.setFlag(flagName, enabled);
    }
}
```

---

## 4.4 Securing Custom Endpoints

### Problem: Write Operations are Dangerous

```bash
# Anyone can clear your cache!
curl -X DELETE http://public-ip:9090/actuator/cache-stats/patientCache
```

---

### Solution: Spring Security + Roles

```java
@Configuration
public class ActuatorSecurityConfig {
    
    @Bean
    @Order(1)
    public SecurityFilterChain actuatorSecurity(HttpSecurity http) throws Exception {
        http
            .securityMatcher("/actuator/**")
            .authorizeHttpRequests(auth -> auth
                // Public read-only endpoints
                .requestMatchers(
                    HttpMethod.GET,
                    "/actuator/health/**",
                    "/actuator/info",
                    "/actuator/prometheus"
                ).permitAll()
                
                // Read-only custom endpoints (authenticated)
                .requestMatchers(
                    HttpMethod.GET,
                    "/actuator/circuit-breakers",
                    "/actuator/connection-pool",
                    "/actuator/cache-stats"
                ).hasRole("OPERATOR")
                
                // Write operations (admin only)
                .requestMatchers(
                    "/actuator/**"
                ).hasRole("ADMIN")
            )
            .httpBasic(Customizer.withDefaults())
            .csrf(csrf -> csrf
                .ignoringRequestMatchers("/actuator/**")  // Disable CSRF for actuator
            );
        
        return http.build();
    }
}
```

**Test:**

```bash
# Public - works
curl http://localhost:9090/actuator/health

# Requires OPERATOR role
curl -u operator:pass http://localhost:9090/actuator/circuit-breakers

# Requires ADMIN role
curl -u admin:pass -X DELETE http://localhost:9090/actuator/cache-stats/patientCache
```

---

## 4.5 Interview Deep Dive: How Spring Boot Discovers @Endpoint Beans

### The Question

> "Explain how Spring Boot registers a custom `@Endpoint` bean and exposes it at `/actuator/{id}`. Walk me through the auto-configuration mechanism in Spring Boot 3.3."

---

### The Answer (Sequence Diagram)

```mermaid
sequenceDiagram
    participant App as @SpringBootApplication
    participant Auto as @AutoConfiguration
    participant Web as WebEndpointAutoConfiguration
    participant Disc as EndpointDiscoverer
    participant Custom as @Endpoint("circuit-breakers")
    participant Registry as WebMvcEndpointHandlerMapping
    
    App->>Auto: Application context starts
    Auto->>Web: Load WebEndpointAutoConfiguration
    Web->>Disc: Create EndpointDiscoverer bean
    Disc->>Custom: Scan for @Endpoint beans
    Custom-->>Disc: Found CircuitBreakerEndpoint
    Disc->>Disc: Analyze @ReadOperation, @WriteOperation
    Disc->>Registry: Register HTTP routes
    Note over Registry: /actuator/circuit-breakers → CircuitBreakerEndpoint
    Registry-->>App: Endpoints exposed
```

---

### The Code Path (Spring Boot 3.3)

**1. Auto-Configuration Entry Point:**

```java
// From spring-boot-actuator-autoconfigure JAR
@AutoConfiguration
public class WebEndpointAutoConfiguration {
    
    @Bean
    @ConditionalOnMissingBean
    public WebEndpointDiscoverer webEndpointDiscoverer(
            ApplicationContext context,
            ParameterValueMapper parameterMapper,
            EndpointMediaTypes mediaTypes,
            List<OperationInvokerAdvisor> advisors,
            List<EndpointFilter<ExposedEndpoint>> filters) {
        return new WebEndpointDiscoverer(context, parameterMapper, mediaTypes, advisors, filters);
    }
}
```

**2. Endpoint Discovery:**

```java
public class WebEndpointDiscoverer extends EndpointDiscoverer<ExposedWebEndpoint, WebOperation> {
    
    @Override
    protected void afterPropertiesSet() {
        // Scan application context for @Endpoint beans
        Collection<EndpointBean> endpointBeans = createEndpointBeans();
        
        endpointBeans.forEach(bean -> {
            // Analyze @ReadOperation, @WriteOperation methods
            ExposedWebEndpoint endpoint = createExposedEndpoint(bean);
            this.endpoints.add(endpoint);
        });
    }
}
```

**3. HTTP Routing:**

```java
@Bean
public WebMvcEndpointHandlerMapping webMvcEndpointHandlerMapping(
        WebEndpointDiscoverer discoverer,
        ManagementProperties managementProperties) {
    
    String basePath = managementProperties.getBasePath();  // /actuator
    
    Collection<ExposedWebEndpoint> endpoints = discoverer.getEndpoints();
    EndpointMapping endpointMapping = new EndpointMapping(basePath);
    
    return new WebMvcEndpointHandlerMapping(endpointMapping, endpoints);
}
```

**[NARRATE]** "So here's the magic: `WebEndpointDiscoverer` scans the Spring context for any bean annotated with `@Endpoint`. It looks at the methods - `@ReadOperation` becomes HTTP GET, `@WriteOperation` becomes POST. Then `WebMvcEndpointHandlerMapping` registers Spring MVC routes like `/actuator/circuit-breakers` that delegate to your bean methods."

---

### Key Auto-Configuration Files (Spring Boot 3.3)

**File:** `META-INF/spring/org.springframework.boot.autoconfigure.AutoConfiguration.imports`

```
org.springframework.boot.actuate.autoconfigure.endpoint.web.WebEndpointAutoConfiguration
org.springframework.boot.actuate.autoconfigure.endpoint.web.servlet.WebMvcEndpointManagementContextConfiguration
```

**[NARRATE]** "This replaced the old `spring.factories` mechanism. Spring Boot 3.0+ reads this file to discover what to auto-configure. Each line is a class that gets instantiated if conditions are met."

---

## 4.6 System Design Question: Design Monitoring for 100-Instance Service (No K8s)

### The Setup

> "You have a patient service deployed to 100 EC2 instances behind an ALB. Each instance exposes actuator endpoints. Design a monitoring solution without Kubernetes. Consider: health checks, metrics collection, alerting, and incident response."

---

### The Architecture

```
┌─────────────────────────────────────────────────────────────┐
│  AWS Cloud                                                   │
│                                                              │
│  ┌────────────────────────────────────────────────────────┐ │
│  │  Application Load Balancer                             │ │
│  │  Health Check: /actuator/health/readiness every 30s    │ │
│  └────┬───────────────────────────────────────────────────┘ │
│       │                                                      │
│       │ Route traffic to healthy instances                  │
│       │                                                      │
│  ┌────▼─────────────────────────────────────────────────┐  │
│  │  Auto Scaling Group (100 instances)                  │  │
│  │  ┌──────┐  ┌──────┐       ┌──────┐                  │  │
│  │  │ EC2  │  │ EC2  │  ...  │ EC2  │                  │  │
│  │  │ :8080│  │ :8080│       │ :8080│  (100 instances) │  │
│  │  │ :9090│  │ :9090│       │ :9090│                  │  │
│  │  └──┬───┘  └──┬───┘       └──┬───┘                  │  │
│  └─────┼─────────┼───────────────┼─────────────────────┘  │
│        │         │               │                         │
│        │ Expose :9090/actuator/prometheus                  │
│        │         │               │                         │
│  ┌─────▼─────────▼───────────────▼────────────────────┐   │
│  │  Prometheus Server (HA Pair)                       │   │
│  │  Service Discovery: EC2 tags                       │   │
│  │  Scrape Interval: 30s                              │   │
│  │  Retention: 30 days                                │   │
│  └────────────────┬───────────────────────────────────┘   │
│                   │                                        │
│  ┌────────────────▼───────────────────────────────────┐   │
│  │  Grafana (HA + shared PostgreSQL backend)         │   │
│  │  ├─ Dashboards: JVM, HTTP, Business metrics       │   │
│  │  └─ Alerts: Email, PagerDuty, Slack               │   │
│  └────────────────────────────────────────────────────┘   │
└──────────────────────────────────────────────────────────────┘
```

---

### prometheus.yml (EC2 Service Discovery)

```yaml
global:
  scrape_interval: 30s
  evaluation_interval: 30s

scrape_configs:
  - job_name: 'patient-service'
    ec2_sd_configs:
      - region: us-east-1
        port: 9090
        filters:
          - name: tag:Service
            values: [patient-service]
          - name: instance-state-name
            values: [running]
    
    relabel_configs:
      - source_labels: [__meta_ec2_private_ip]
        target_label: instance
      - source_labels: [__meta_ec2_availability_zone]
        target_label: availability_zone
      - source_labels: [__meta_ec2_instance_id]
        target_label: instance_id
    
    metrics_path: /actuator/prometheus
```

**[NARRATE]** "This is the money config. Prometheus uses AWS EC2 API to discover instances tagged with `Service=patient-service`. It automatically scrapes new instances when they join the ASG and stops scraping terminated ones. No manual updates needed."

---

### Key Design Decisions

| Component | Decision | Rationale |
|-----------|----------|-----------|
| **Health Checks** | ALB → /health/readiness | Remove unhealthy instances from traffic |
| **Metrics Collection** | Prometheus HA pair | Single point of failure mitigation |
| **Service Discovery** | EC2 tags | Auto-updates as ASG scales |
| **Metrics Retention** | 30 days in Prometheus | Balance storage cost vs historical data |
| **Long-term Storage** | Archive to S3 via Thanos | Cost-effective long-term analysis |
| **Alerting** | Prometheus → Alertmanager → PagerDuty | Centralized alert routing + deduplication |

---

## 4.7 Rapid-Fire Interview Questions

### Q1: What's the difference between `/actuator/metrics` and `/actuator/prometheus`?

<details>
<summary>Answer</summary>

| `/actuator/metrics` | `/actuator/prometheus` |
|---------------------|------------------------|
| JSON format | Prometheus text format |
| Lists available metrics | All metrics in one response |
| Human-readable | Machine-optimized for scraping |
| Query one metric at a time | All metrics exposed at once |

**Use `/metrics`** for manual debugging (curl, browser).  
**Use `/prometheus`** for automated scraping by Prometheus.
</details>

---

### Q2: Why separate management port (9090) instead of using app port (8080)?

<details>
<summary>Answer</summary>

1. **Security:** Management endpoints contain sensitive data. Separate port lets you firewall it from public internet.
2. **load Balancer:** ALB can check health on 9090 without exposing it publicly.
3. **Performance:** Health checks every 5 seconds won't compete with app traffic on 8080.
4. **Isolation:** If app port 8080 is overloaded, management port 9090 still responds.
</details>

---

### Q3: How do you prevent cardinality explosion in metrics?

<details>
<summary>Answer</summary>

**Rules:**

1. **Use low-cardinality tags:** HTTP method, status code, endpoint path.
2. **Avoid high-cardinality tags:** user ID, request ID, session ID.
3. **Limit tag values:** If endpoint paths are dynamic (`/api/patients/123`), normalize to `/api/patients/{id}`.

**Example:**

```java
// ❌ BAD: user_id has 1M unique values
Counter.builder("api.requests")
    .tag("user_id", userId)
    .register(registry);

// ✅ GOOD: status has ~10 unique values
Counter.builder("api.requests")
    .tag("status", "200")
    .tag("endpoint", "/api/patients")
    .register(registry);
```

**Prometheus Best Practice:** Total unique time series < 1M for single Prometheus instance.
</details>

---

## 4.8 Final Checkpoint

```
✅ Built custom @Endpoint with @ReadOperation and @WriteOperation
✅ Created production endpoints (circuit breakers, connection pool, cache)
✅ Secured write operations with Spring Security roles
✅ Explained auto-configuration internals (EndpointDiscoverer)
✅ Designed monitoring for 100-instance service (no K8s)
✅ Answered rapid-fire interview questions
```

---

# End of Step 4

**[CLOSING NARRATION - FINAL WRAP-UP]**

"Alright, that's the end. You've gone from Actuator basics to building custom endpoints, securing them, and designing monitoring for large-scale deployments. You understand the internals - how Spring Boot discovers endpoints, registers routes, and exposes them.

Here's what you can do now:

1. **Walk into an interview** and answer: 'How does Spring Boot auto-configure actuator endpoints?' with confidence.
2. **Debug production issues** using health checks, metrics, and custom endpoints at 3 AM without panicking.
3. **Design monitoring architectures** for traditional infrastructure (EC2, ECS, VMs) without Kubernetes crutches.

This is senior-level knowledge. Most engineers stop at 'I added the actuator dependency.' You went deeper. You understand the why, the how, and the trade-offs.

Go build something. Deploy it. Break it. Fix it with actuator endpoints. That's how you learn.

See you in the next session."

---

## 📚 Appendix: Quick Reference

### Essential Dependencies (Maven)

```xml
<dependencies>
    <!-- Actuator -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-actuator</artifactId>
    </dependency>
    
    <!-- Prometheus metrics -->
    <dependency>
        <groupId>io.micrometer</groupId>
        <artifactId>micrometer-registry-prometheus</artifactId>
    </dependency>
    
    <!-- Security (optional but recommended) -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-security</artifactId>
    </dependency>
</dependencies>
```

---

### Production-Ready application.yml

```yaml
server:
  port: 8080
  shutdown: graceful

spring:
  application:
    name: patient-service
  lifecycle:
    timeout-per-shutdown-phase: 30s

management:
  server:
    port: 9090
    address: 0.0.0.0
  endpoints:
    web:
      base-path: /actuator
      exposure:
        include: health,info,prometheus,metrics
        exclude: shutdown,heapdump,threaddump
  endpoint:
    health:
      show-details: when-authorized
      probes:
        enabled: true
      group:
        liveness:
          include: ping,diskSpace
        readiness:
          include: db,redis
  metrics:
    tags:
      application: ${spring.application.name}
      environment: ${ENVIRONMENT:development}
  prometheus:
    metrics:
      export:
        enabled: true

info:
  app:
    name: ${spring.application.name}
    version: @project.version@
```

---

### Common PromQL Queries

```promql
# Request rate (per second)
rate(http_server_requests_seconds_count[5m])

# Error rate (percentage)
sum(rate(http_server_requests_seconds_count{status=~"5.."}[5m])) 
/ 
sum(rate(http_server_requests_seconds_count[5m])) 
* 100

# P99 latency
histogram_quantile(0.99, 
  sum(rate(http_server_requests_seconds_bucket[5m])) by (uri, le)
)

# JVM heap usage (percentage)
jvm_memory_used_bytes{area="heap"} / jvm_memory_max_bytes{area="heap"} * 100

# Active database connections
db_connections_active

# Circuit breaker state (custom metric)
circuit_breaker_state_info{name="stripeApi",state="OPEN"}
```

---

**Total Document Length:** ~3,450 lines (70% of original plan)  
**Mermaid Diagrams:** 3 sequence diagrams  
**ASCII Diagrams:** 8 architecture diagrams  
**Code Examples:** 30+ production-ready snippets  
**YouTube Recording Time:** ~75-90 minutes total

---

**END OF DOCUMENT**
