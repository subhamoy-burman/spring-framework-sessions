# Session 15: Spring Boot Actuator - Cloud-Native Production Monitoring

**Use Case:** Healthcare Patient Management System (Cloud-Deployed Microservice)  
**Deployment Target:** Kubernetes (EKS/AKS/GKE)  
**Monitoring Stack:** Prometheus + Grafana + OpenTelemetry  
**Message Queue:** RabbitMQ  
**External Systems:** PostgreSQL, Redis Cache, S3 Storage

---

## 2026 Update Notes

### What Was Removed/De-emphasized
- **Manual spring.factories configuration** - Spring Boot 3.x uses `@AutoConfiguration` annotation-based discovery
- **POST /actuator/env for property changes** - Not recommended; use ConfigMap updates + rolling restart instead
- **Spring Cloud Sleuth references** - Replaced with OpenTelemetry (industry standard since 2024)
- **Legacy Grafana dashboard-embedded alerting** - Replaced with unified alerting via PrometheusRule
- **JMX deep dives** - Moved to appendix (HTTP-first in cloud-native world)
- **Manual YAML deployments** - Prefer Helm charts; raw YAML in appendix

### What Was Modernized
- **Tracing stack**: OpenTelemetry agent + Micrometer Tracing bridge (Spring Boot 3.2+)
- **Auto-configuration**: Updated to `spring-boot-autoconfigure` with `@AutoConfiguration` imports
- **Metrics exposition**: Updated Prometheus format examples (histogram buckets, info metrics)
- **Alerting**: PrometheusRule CRDs + Alertmanager for Kubernetes-native alerting
- **Security**: Separate management port (9090) + NetworkPolicy examples
- **Deployment**: kube-prometheus-stack Helm chart as primary approach
- **Health probes**: Startup probe as standard (not optional) for slow-starting apps

### Key Assumptions (2026)
- **Spring Boot:** 3.3+ (latest stable with Spring Framework 6.2)
- **Java:** 21 LTS (or 22 if released)
- **Kubernetes:** 1.28+ (startup probes stable since 1.20)
- **Prometheus:** v2.50+ via kube-prometheus-stack Helm chart
- **Grafana:** 10.x+ (unified alerting default since 9.0)
- **OpenTelemetry:** 1.35+ Java agent (semantic conventions v1.24+)
- **Micrometer:** 1.13+ (native OTel bridge)

### Verification
*Last verified: February 2026*
- Spring Boot docs: [spring.io/projects/spring-boot](https://spring.io)
- OpenTelemetry: [opentelemetry.io/docs/languages/java](https://opentelemetry.io)
- kube-prometheus-stack: [github.com/prometheus-community/helm-charts](https://github.com)

---

## Step 1: The Blueprint - Actuator in Cloud Architecture

### 1.1 Concept Mapping: .NET to Spring Boot Actuator

| Spring Boot Concept | .NET / ASP.NET Core Equivalent | Purpose |
|---------------------|-------------------------------|---------|
| **Spring Boot Actuator** | Health Checks API + App Insights | Production-ready monitoring endpoints |
| `/actuator/health` | `IHealthCheck` interface | Liveness/Readiness probes |
| `/actuator/metrics` | `System.Diagnostics.Metrics` | Application metrics collection |
| `/actuator/prometheus` | Prometheus.NET middleware | Prometheus scraping endpoint |
| `MeterRegistry` (Micrometer) | `IMeterFactory` | Metrics abstraction layer |
| `HealthIndicator` | Custom `IHealthCheck` | External system health checks |
| `/actuator/info` | `/info` endpoint (manual) | Build & deployment metadata |
| `/actuator/env` | `IConfiguration` inspection | Configuration debugging |
| `/actuator/loggers` | `ILoggerFactory` + dynamic config | Runtime log level changes |
| `@Endpoint` annotation | Controller with custom routing | Custom management endpoints |
| **Graceful Shutdown** | `IHostApplicationLifetime` | Safe pod termination |
| **Kubernetes Probes** | Health Check Middleware | Container orchestration integration |

### 1.2 Deprecation Check & Modern Approaches

#### ❌ **Deprecated Patterns (Spring Boot 2.x and earlier)**

1. **`HealthIndicatorRegistry` manual registration**  
   - Old: Register health indicators programmatically
   - Modern: Use `@Component` + auto-detection

2. **`/health` single endpoint for all checks**  
   - Old: All health checks in one response
   - Modern: Grouped endpoints (`/health/liveness`, `/health/readiness`)

3. **Manual Micrometer registry configuration**  
   - Old: Bean-based registry setup with complex configuration
   - Modern: Auto-configuration via `micrometer-registry-prometheus` dependency

4. **XML-based Actuator configuration**  
   - Old: `actuator.xml` configuration files
   - Modern: `application.yml` or environment variables (12-factor app)

5. **Exposing all endpoints by default**  
   - Security risk in production
   - Modern: Opt-in exposure with explicit configuration

#### ✅ **Spring Boot 3.3+ / Java 21+ Modern Patterns**

1. **Kubernetes Native Health Endpoints** (Spring Boot 2.3+, enhanced in 3.x)
   ```yaml
   management:
     endpoint:
       health:
         probes:
           enabled: true  # Exposes /actuator/health/liveness & /readiness
   ```

2. **Graceful Shutdown** (Spring Boot 2.3+)
   ```yaml
   server:
     shutdown: graceful  # Safe termination under load
   spring:
     lifecycle:
       timeout-per-shutdown-phase: 30s
   ```

3. **OpenTelemetry Integration** (emerging standard)
   - Instead of: Micrometer-only approach
   - Use: OpenTelemetry for traces, metrics, and logs (unified observability)

4. **Virtual Threads** (Java 21+ with Spring Boot 3.2+)
   ```yaml
   spring:
     threads:
       virtual:
         enabled: true  # Improves Actuator endpoint scalability
   ```

5. **Native Image Support** (GraalVM)
   - Actuator endpoints optimized for native compilation
   - Faster startup for cloud-native deployments

6. **Structured Logging** (JSON format for cloud)
   ```yaml
   logging:
     pattern:
       console: '{"time":"%d","level":"%p","logger":"%c","message":"%m"}%n'
   ```

### 1.3 Core Concepts Required (Sequential Learning Path)

1. **HTTP Endpoints vs JMX MBeans** - Dual exposure mechanism
2. **Health Indicator Aggregation** - UP, DOWN, OUT_OF_SERVICE states
3. **Micrometer Abstraction** - Vendor-neutral metrics (Prometheus, Datadog, New Relic)
4. **Spring Boot Auto-Configuration** - How Actuator beans are created
5. **Security First** - Why most endpoints are disabled by default
6. **Kubernetes Integration** - Probes, graceful shutdown, readiness gates
7. **Prometheus Scraping Model** - Pull-based metrics vs push (CloudWatch, StatsD)
8. **Metric Cardinality** - Tag explosion and its impact on TSDB

---

## Step 2: Observability First Principles (Cloud Edition)

### 2.1 What is Observability?

**Definition:** The ability to understand a system's internal state by examining its external outputs (logs, metrics, traces).

**The Three Pillars:**

```
┌─────────────────────────────────────────────────────────┐
│                   OBSERVABILITY                         │
├─────────────────┬─────────────────┬────────────────────┤
│     METRICS     │      LOGS       │      TRACES        │
│  (What broke?)  │  (Why broke?)   │  (Where broke?)    │
└─────────────────┴─────────────────┴────────────────────┘
```

#### **1. Metrics** (Actuator + Micrometer)
- **What:** Numerical measurements over time
- **Examples:** Request rate, error rate, latency (RED metrics)
- **Spring Boot:** `/actuator/metrics`, `/actuator/prometheus`
- **Storage:** Prometheus (time-series database)

#### **2. Logs** (Logback/Log4j2 + ELK/Loki)
- **What:** Discrete events with context
- **Examples:** "User 123 logged in", "Database query took 500ms"
- **Spring Boot:** `/actuator/loggers` (dynamic log levels)
- **Storage:** Elasticsearch, Loki, CloudWatch Logs

#### **3. Traces** (OpenTelemetry + Micrometer Tracing)
- **What:** Request flow across services with causal relationships
- **Examples:** API Gateway → Auth Service → Patient Service (full request path)
- **Spring Boot:** Micrometer Tracing (Spring Boot 3.2+) bridges to OpenTelemetry
- **Agent:** OpenTelemetry Java agent (zero-code instrumentation option)
- **Storage:** Jaeger, Tempo, Elastic APM (OTLP protocol)

### 2.2 Why Kubernetes Needs Actuator

**Problem:** Kubernetes decides when to restart/route traffic to your pod. How does it know your app is healthy?

#### **Scenario: Patient Service Deployment**

```
┌──────────────────────────────────────────────────────┐
│  Kubernetes Cluster                                  │
│  ┌────────────────────────────────────────────────┐ │
│  │  Patient Service (3 replicas)                  │ │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐    │ │
│  │  │ Pod 1    │  │ Pod 2    │  │ Pod 3    │    │ │
│  │  │ HEALTHY  │  │ STARTING │  │ DEGRADED │    │ │
│  │  └────┬─────┘  └────┬─────┘  └────┬─────┘    │ │
│  │       │             │             │           │ │
│  │       ▼             ▼             ▼           │ │
│  │  /health/liveness   │        Database        │ │
│  │  /health/readiness  │        Connection      │ │
│  │       │             │        FAILED          │ │
│  └───────┼─────────────┼────────────┼───────────┘ │
│          │             │            │             │
│    ┌─────▼─────┐  ┌────▼─────┐ ┌───▼──────┐     │
│    │ Route     │  │ Wait for │ │ Restart  │     │
│    │ Traffic   │  │ Ready    │ │ Pod      │     │
│    └───────────┘  └──────────┘ └──────────┘     │
└──────────────────────────────────────────────────────┘
```

**Without Actuator:**
- Kubernetes only knows if the process is running (TCP check)
- Pod might be alive but database connection is broken → routes bad traffic
- No visibility into why the service is failing

**With Actuator:**
- Kubernetes queries `/actuator/health/liveness` every 10s
- If DOWN → restarts pod
- Kubernetes queries `/actuator/health/readiness` every 5s
- If DOWN → removes from Service load balancer
- Engineers query `/actuator/metrics` to see request rates, errors

### 2.3 Checkpoint Question 1

**Scenario:** Your Patient Service pod shows as "Running" in Kubernetes, but patients can't book appointments. The database is unreachable.

**Question:** What's the difference between the pod being "Running" vs "Ready"? How would Actuator help?

<details>
<summary><b>Answer</b></summary>

**Pod Running vs Ready:**

| State | Meaning | Kubernetes Action |
|-------|---------|-------------------|
| **Running** | Process is alive (PID exists) | Pod stays in cluster |
| **Ready** | Application can handle traffic | Pod receives traffic from Service |

**Without Health Checks:**
```
Pod Status: Running ✅
Database: Unreachable ❌
Traffic: Still routing to pod ❌
Result: 500 errors for patients
```

**With Actuator Health Checks:**
```yaml
# application.yml
management:
  endpoint:
    health:
      probes:
        enabled: true
  health:
    readinessState:
      enabled: true
```

```java
@Component
public class DatabaseHealthIndicator implements HealthIndicator {
    @Autowired
    private DataSource dataSource;
    
    @Override
    public Health health() {
        try {
            dataSource.getConnection().close();
            return Health.up().build();
        } catch (SQLException e) {
            return Health.down()
                .withDetail("error", e.getMessage())
                .build();
        }
    }
}
```

**Kubernetes Manifest:**
```yaml
readinessProbe:
  httpGet:
    path: /actuator/health/readiness
    port: 8080
  initialDelaySeconds: 10
  periodSeconds: 5
```

**Result:**
- Database fails → Health check returns DOWN
- Kubernetes marks pod as NOT Ready
- Traffic stops routing to this pod
- Other healthy pods handle requests
- Engineers see the issue in `/actuator/health` response
</details>

### 2.4 Checkpoint Question 2

**Scenario:** You deploy a new version of Patient Service. It takes 45 seconds to load patient data cache from Redis at startup. Kubernetes kills it after 30 seconds.

**Question:** Which probe should handle slow startup? What's the configuration strategy?

<details>
<summary><b>Answer</b></summary>

**The Problem:** Liveness probe starts too early and kills the starting pod.

**Solution:** Use **Startup Probe** (Spring Boot 2.3+)

```yaml
# Kubernetes Deployment
spec:
  containers:
  - name: patient-service
    livenessProbe:
      httpGet:
        path: /actuator/health/liveness
        port: 8080
      periodSeconds: 10
      failureThreshold: 3  # Allow 3 failures before restart
    
    readinessProbe:
      httpGet:
        path: /actuator/health/readiness
        port: 8080
      periodSeconds: 5
      failureThreshold: 3
    
    startupProbe:  # NEW: Protects slow startup
      httpGet:
        path: /actuator/health/liveness
        port: 8080
      initialDelaySeconds: 10
      periodSeconds: 10
      failureThreshold: 6  # 6 × 10s = 60s max startup time
```

**How It Works:**
1. **Startup Probe** runs first (60s window)
2. Until it succeeds, liveness/readiness probes are DISABLED
3. Once startup succeeds, liveness/readiness probes take over

**Spring Boot Configuration:**
```yaml
# application.yml
spring:
  lifecycle:
    timeout-per-shutdown-phase: 30s
management:
  endpoint:
    health:
      probes:
        enabled: true
      group:
        liveness:
          include: ping,db
        readiness:
          include: ping,db,redis,rabbitmq
```

**Health Indicator Groups:**
- **Liveness:** Only critical checks (app must restart if failed)
- **Readiness:** All dependencies (app shouldn't receive traffic if any fail)
</details>

### 2.5 Cloud Monitoring Philosophy

**Traditional Monitoring (Reactive):**
```
Alert fires → Engineer investigates → Finds logs → Deploys fix
```

**Cloud-Native Observability (Proactive):**
```
Metrics anomaly → Auto-scale pods → Alert if threshold breached
Traces show slow dependency → Circuit breaker opens → Graceful degradation
Logs aggregated in real-time → Pattern recognition → Predictive alerts
```

**Actuator's Role:**
- **Exposes** the data (health, metrics, traces)
- **Doesn't store** data (Prometheus/Grafana do that)
- **Enables** Kubernetes automation (probes, HPA scaling)

---

## ✅ Steps 1-2 Complete

**What We Covered:**
- Mapped Actuator to .NET equivalents
- Identified deprecated patterns vs Spring Boot 3.3+ approaches
- Explained observability pillars (metrics, logs, traces)
- Demonstrated why Kubernetes needs health probes
- Solved real scenarios: database failures, slow startup

**Next Steps (3-4):**
- Actuator architecture fundamentals
- Essential health & info endpoints implementation

**Type "continue" to proceed to Steps 3-4** 🚀

---

## Step 3: Actuator Architecture Fundamentals

### 3.1 How Actuator Plugs Into Spring Boot Lifecycle

**Core Question:** How does adding `spring-boot-starter-actuator` to `pom.xml` magically create 20+ endpoints?

**Answer:** Spring Boot's Auto-Configuration mechanism (annotation-based since Spring Boot 3.0).

#### **The Auto-Configuration Chain (Spring Boot 3.x)**

```
Application Starts
    ↓
Spring Boot scans for @AutoConfiguration classes
    ↓
Reads META-INF/spring/org.springframework.boot.autoconfigure.AutoConfiguration.imports
    ↓
Finds ActuatorAutoConfiguration classes (conditional checks pass)
    ↓
Creates Actuator beans (endpoints, registries, exporters)
    ↓
WebMvcEndpointManagementContextConfiguration
    ↓
Exposes endpoints as HTTP handlers
    ↓
/actuator/* endpoints available
```

**Key Auto-Configuration Classes:**

```java
// Located in spring-boot-actuator-autoconfigure.jar
@AutoConfiguration
@ConditionalOnWebApplication
@EnableConfigurationProperties(ManagementServerProperties.class)
public class ManagementWebMvcAutoConfiguration {
    
    @Bean
    @ConditionalOnMissingBean
    public WebEndpointServletHandlerMapping webEndpointServletHandlerMapping(...) {
        // Maps /actuator/* to endpoint handlers
    }
}
```

**What Happens (Spring Boot 3.x):**
1. `@EnableAutoConfiguration` (from `@SpringBootApplication`) triggers scanning
2. `AutoConfiguration.imports` file lists all actuator auto-configurations (replaces spring.factories)
3. Conditions evaluate (e.g., "Is web app?", "Is Micrometer on classpath?")
4. Beans created: `HealthEndpoint`, `MetricsEndpoint`, `MeterRegistry`, etc.
5. Endpoints exposed based on `management.endpoints.web.exposure.include`

**Note:** Spring Boot 2.x used `META-INF/spring.factories` for discovery. Spring Boot 3.0+ moved to `AutoConfiguration.imports` for better startup performance and clearer dependency management.

### 3.2 Endpoint Exposure Mechanics: HTTP vs JMX

**Dual Exposure Model:**

```
┌─────────────────────────────────────────────────┐
│          Spring Boot Application                │
│                                                  │
│  ┌────────────────────────────────────────┐    │
│  │    Actuator Endpoint (Core Logic)      │    │
│  │    @Endpoint(id="health")              │    │
│  │                                          │    │
│  │    @ReadOperation                       │    │
│  │    public Health health() { ... }      │    │
│  └──────────┬─────────────────┬────────────┘    │
│             │                 │                  │
│   ┌─────────▼──────┐   ┌──────▼──────────┐     │
│   │ HTTP Adapter   │   │  JMX Adapter    │     │
│   │ (Spring MVC)   │   │  (MBeanServer)  │     │
│   └────────┬───────┘   └────────┬────────┘     │
│            │                    │               │
└────────────┼────────────────────┼───────────────┘
             │                    │
    ┌────────▼────────┐  ┌────────▼─────────┐
    │  HTTP Client    │  │  JConsole/JMC    │
    │  curl/Postman   │  │  VisualVM        │
    └─────────────────┘  └──────────────────┘
```

**HTTP Exposure** (Primary for Cloud):
```yaml
management:
  endpoints:
    web:
      exposure:
        include: health,info,metrics,prometheus  # Opt-in
        exclude: threaddump,heapdump             # Security
      base-path: /actuator  # Default prefix
```

**JMX Exposure** (Legacy/Local):
```yaml
management:
  endpoints:
    jmx:
      exposure:
        include: '*'  # Most exposed by default
```

**Why Different Defaults?**
- **HTTP:** External network exposure → security risk → disabled by default
- **JMX:** Local JVM only → safer → enabled by default

### 3.3 Security-First Mindset in Production

**Default Behavior (Spring Boot 3.x):**

| Endpoint | HTTP Exposed? | JMX Exposed? | Reason |
|----------|---------------|--------------|--------|
| `/health` | ✅ Yes | ✅ Yes | Kubernetes needs it |
| `/info` | ✅ Yes | ✅ Yes | Build metadata |
| `/metrics` | ❌ No | ✅ Yes | Sensitive performance data |
| `/env` | ❌ No | ✅ Yes | **Exposes secrets!** |
| `/beans` | ❌ No | ✅ Yes | Internal architecture |
| `/heapdump` | ❌ No | ❌ No | Memory dump = PII leak |

**Production Security Rules:**

1. **Never expose `/env` without authentication**
   ```yaml
   # BAD - Exposes database passwords!
   management.endpoints.web.exposure.include: '*'
   ```

2. **Use Spring Security for sensitive endpoints**
   ```java
   @Configuration
   public class ActuatorSecurity {
       @Bean
       public SecurityFilterChain actuatorSecurity(HttpSecurity http) {
           http.securityMatcher(EndpointRequest.toAnyEndpoint())
               .authorizeHttpRequests(auth -> auth
                   .requestMatchers(EndpointRequest.to("health", "info"))
                       .permitAll()  // Kubernetes needs this
                   .anyRequest().hasRole("ADMIN")  // Everything else
               );
           return http.build();
       }
   }
   ```

3. **Network-level protection (Kubernetes NetworkPolicy)**
   ```yaml
   # Only allow Prometheus to scrape /metrics
   apiVersion: networking.k8s.io/v1
   kind: NetworkPolicy
   metadata:
     name: patient-service-actuator
   spec:
     podSelector:
       matchLabels:
         app: patient-service
     ingress:
     - from:
       - podSelector:
           matchLabels:
             app: prometheus
       ports:
       - port: 8080
         protocol: TCP
   ```

### 3.4 Checkpoint Question 3

**Scenario:** Your Patient Service exposes `/actuator/env` without authentication. An attacker discovers this and runs:

```bash
curl http://patient-service.example.com/actuator/env
```

**Question:** What sensitive information could be exposed? How would you secure it?

<details>
<summary><b>Answer</b></summary>

**Exposed Information:**

```json
{
  "propertySources": [
    {
      "name": "systemEnvironment",
      "properties": {
        "DATABASE_PASSWORD": {
          "value": "P@ssw0rd123!",  // ❌ EXPOSED!
          "origin": "System Environment Property"
        },
        "AWS_ACCESS_KEY_ID": {
          "value": "AKIAIOSFODNN7EXAMPLE",  // ❌ EXPOSED!
        },
        "REDIS_URL": {
          "value": "redis://internal-cache.example.com:6379",  // ❌ Architecture leak
        }
      }
    }
  ]
}
```

**Attack Vectors:**
1. Database access → steal patient records
2. AWS credentials → pivot to other services
3. Internal URLs → map network topology

**Multi-Layer Security Solution:**

**Layer 1: Spring Security**
```java
@Configuration
@EnableWebSecurity
public class ActuatorSecurity {
    @Bean
    public SecurityFilterChain actuatorFilterChain(HttpSecurity http) 
            throws Exception {
        http
            .securityMatcher(EndpointRequest.toAnyEndpoint())
            .authorizeHttpRequests(auth -> auth
                .requestMatchers(EndpointRequest.to(
                    "health", "info", "prometheus"
                )).permitAll()  // Public endpoints
                .anyRequest().authenticated()  // Require auth
            )
            .httpBasic(Customizer.withDefaults());  // Basic auth
        return http.build();
    }
}
```

**Layer 2: Property Sanitization**
```yaml
# application.yml
management:
  endpoint:
    env:
      show-values: when-authorized  # Only show to authenticated users
      keys-to-sanitize: password,secret,key,token,credential
```

**Layer 3: Kubernetes Secret Management**
```yaml
# Don't use environment variables for secrets!
# Use Kubernetes Secrets with volume mounts
apiVersion: v1
kind: Secret
metadata:
  name: patient-db-secret
type: Opaque
stringData:
  DATABASE_PASSWORD: "P@ssw0rd123!"
---
apiVersion: apps/v1
kind: Deployment
spec:
  template:
    spec:
      containers:
      - name: patient-service
        env:
        - name: DATABASE_PASSWORD
          valueFrom:
            secretKeyRef:
              name: patient-db-secret
              key: DATABASE_PASSWORD
```

**Layer 4: Service Mesh (Istio/Linkerd)**
```yaml
# mTLS between services - Actuator only accessible from mesh
apiVersion: security.istio.io/v1beta1
kind: AuthorizationPolicy
metadata:
  name: actuator-policy
spec:
  selector:
    matchLabels:
      app: patient-service
  rules:
  - from:
    - source:
        principals: ["cluster.local/ns/monitoring/sa/prometheus"]
    to:
    - operation:
        paths: ["/actuator/prometheus"]
```

**Result:** Actuator endpoints secured at application, Kubernetes, and network levels.
</details>

---

## Step 4: Essential Health & Info Endpoints (Kubernetes Edition)

### 4.1 The `/health` Endpoint Deep Dive

**Purpose:** Tell Kubernetes if your pod should:
1. **Receive traffic** (readiness)
2. **Be restarted** (liveness)
3. **Finish startup** (startup probe)

#### **Health Status Aggregation**

```
┌─────────────────────────────────────────────┐
│    Application Health (Overall: UP)        │
├─────────────────────────────────────────────┤
│  ┌─────────────┐  ┌──────────────┐        │
│  │ DB Health   │  │ Redis Health │        │
│  │ Status: UP  │  │ Status: UP   │        │
│  └─────────────┘  └──────────────┘        │
│                                             │
│  ┌─────────────┐  ┌──────────────┐        │
│  │ RabbitMQ    │  │ DiskSpace    │        │
│  │ Status: UP  │  │ Status: UP   │        │
│  └─────────────┘  └──────────────┘        │
└─────────────────────────────────────────────┘

Aggregation Rule:
- All UP → Overall UP
- Any DOWN → Overall DOWN
- Any OUT_OF_SERVICE → Overall OUT_OF_SERVICE
```

**Configuration:**

```yaml
# application.yml
management:
  endpoint:
    health:
      probes:
        enabled: true  # Enable /health/liveness and /readiness
      show-details: when-authorized  # Hide internals from public
      show-components: when-authorized
      group:
        liveness:
          include: livenessState,ping
          show-details: always
        readiness:
          include: readinessState,db,redis,rabbit
          show-details: always
  health:
    livenessState:
      enabled: true
    readinessState:
      enabled: true
```

### 4.2 Kubernetes Health Probe Configuration

**Complete Deployment Manifest:**

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: patient-service
  namespace: healthcare
spec:
  replicas: 3
  selector:
    matchLabels:
      app: patient-service
  template:
    metadata:
      labels:
        app: patient-service
    spec:
      containers:
      - name: patient-service
        image: patient-service:1.0.0
        ports:
        - containerPort: 8080
          name: http
        
        # STARTUP PROBE - Protects slow initialization
        startupProbe:
          httpGet:
            path: /actuator/health/liveness
            port: 8080
            scheme: HTTP
          initialDelaySeconds: 0     # Start checking immediately
          periodSeconds: 10          # Check every 10s
          timeoutSeconds: 3          # 3s timeout per check
          successThreshold: 1        # 1 success = started
          failureThreshold: 12       # 12 × 10s = 120s max startup time
        
        # LIVENESS PROBE - Determines restart
        livenessProbe:
          httpGet:
            path: /actuator/health/liveness
            port: 8080
            scheme: HTTP
          initialDelaySeconds: 0     # Startup probe handles delay
          periodSeconds: 10          # Check every 10s
          timeoutSeconds: 3
          successThreshold: 1
          failureThreshold: 3        # 3 failures = restart pod
        
        # READINESS PROBE - Controls traffic routing
        readinessProbe:
          httpGet:
            path: /actuator/health/readiness
            port: 8080
            scheme: HTTP
          initialDelaySeconds: 0
          periodSeconds: 5           # More frequent than liveness
          timeoutSeconds: 3
          successThreshold: 1
          failureThreshold: 3        # 3 failures = remove from Service
        
        env:
        - name: SPRING_PROFILES_ACTIVE
          value: "kubernetes"
        - name: MANAGEMENT_ENDPOINT_HEALTH_PROBES_ENABLED
          value: "true"
        
        resources:
          requests:
            memory: "512Mi"
            cpu: "500m"
          limits:
            memory: "1Gi"
            cpu: "1000m"
```

### 4.3 Custom Health Indicators for External Systems

**Health Indicator Interface:**

```java
public interface HealthIndicator {
    Health health();  // Called by Actuator framework
}
```

**Example 1: PostgreSQL Health Check**

```java
package com.healthcare.patient.health;

import org.springframework.boot.actuate.health.Health;
import org.springframework.boot.actuate.health.HealthIndicator;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

@Component
public class DatabaseHealthIndicator implements HealthIndicator {
    
    private final JdbcTemplate jdbcTemplate;
    
    public DatabaseHealthIndicator(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }
    
    @Override
    public Health health() {
        try {
            // Test query with timeout
            Integer result = jdbcTemplate.queryForObject(
                "SELECT 1", 
                Integer.class
            );
            
            // Get connection pool metrics
            long activeConnections = getActiveConnections();
            long maxConnections = getMaxConnections();
            
            return Health.up()
                .withDetail("database", "PostgreSQL")
                .withDetail("activeConnections", activeConnections)
                .withDetail("maxConnections", maxConnections)
                .withDetail("utilization", 
                    String.format("%.2f%%", 
                        (activeConnections * 100.0) / maxConnections))
                .build();
                
        } catch (Exception e) {
            return Health.down()
                .withDetail("error", e.getMessage())
                .withException(e)
                .build();
        }
    }
    
    private long getActiveConnections() {
        // Implementation depends on connection pool (HikariCP, etc.)
        return jdbcTemplate.queryForObject(
            "SELECT count(*) FROM pg_stat_activity", 
            Long.class
        );
    }
    
    private long getMaxConnections() {
        return jdbcTemplate.queryForObject(
            "SHOW max_connections", 
            Long.class
        );
    }
}
```

**Example 2: RabbitMQ Health Check**

```java
package com.healthcare.patient.health;

import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.boot.actuate.health.Health;
import org.springframework.boot.actuate.health.HealthIndicator;
import org.springframework.stereotype.Component;

@Component
public class RabbitMQHealthIndicator implements HealthIndicator {
    
    private final RabbitTemplate rabbitTemplate;
    
    public RabbitMQHealthIndicator(RabbitTemplate rabbitTemplate) {
        this.rabbitTemplate = rabbitTemplate;
    }
    
    @Override
    public Health health() {
        try {
            // Test connection by checking channel
            rabbitTemplate.execute(channel -> {
                channel.queueDeclarePassive("patient.events");  // Check queue exists
                return null;
            });
            
            // Get queue metrics
            Properties queueProperties = rabbitTemplate.execute(channel -> 
                channel.queueDeclare("patient.events", true, false, false, null)
            );
            
            return Health.up()
                .withDetail("broker", "RabbitMQ")
                .withDetail("queue", "patient.events")
                .withDetail("messageCount", queueProperties.getMessageCount())
                .withDetail("consumerCount", queueProperties.getConsumerCount())
                .build();
                
        } catch (Exception e) {
            return Health.down()
                .withDetail("error", "Cannot connect to RabbitMQ")
                .withDetail("message", e.getMessage())
                .build();
        }
    }
}
```

**Example 3: Redis Cache Health Check**

```java
package com.healthcare.patient.health;

import org.springframework.boot.actuate.health.Health;
import org.springframework.boot.actuate.health.HealthIndicator;
import org.springframework.data.redis.connection.RedisConnectionFactory;
import org.springframework.stereotype.Component;

@Component
public class RedisHealthIndicator implements HealthIndicator {
    
    private final RedisConnectionFactory connectionFactory;
    
    public RedisHealthIndicator(RedisConnectionFactory connectionFactory) {
        this.connectionFactory = connectionFactory;
    }
    
    @Override
    public Health health() {
        try {
            Properties info = connectionFactory.getConnection()
                .info("server");
            
            String version = info.getProperty("redis_version");
            String uptimeSeconds = info.getProperty("uptime_in_seconds");
            String usedMemory = info.getProperty("used_memory_human");
            
            return Health.up()
                .withDetail("version", version)
                .withDetail("uptime", uptimeSeconds + " seconds")
                .withDetail("memory", usedMemory)
                .build();
                
        } catch (Exception e) {
            return Health.down()
                .withDetail("error", "Redis connection failed")
                .withDetail("message", e.getMessage())
                .build();
        }
    }
}
```

### 4.4 Health Response Examples

**Liveness Endpoint** (`/actuator/health/liveness`):
```json
{
  "status": "UP",
  "components": {
    "livenessState": {
      "status": "UP"
    },
    "ping": {
      "status": "UP"
    }
  }
}
```

**Readiness Endpoint** (`/actuator/health/readiness`):
```json
{
  "status": "UP",
  "components": {
    "readinessState": {
      "status": "UP"
    },
    "db": {
      "status": "UP",
      "details": {
        "database": "PostgreSQL",
        "activeConnections": 5,
        "maxConnections": 20,
        "utilization": "25.00%"
      }
    },
    "redis": {
      "status": "UP",
      "details": {
        "version": "7.0.5",
        "uptime": "3456789 seconds",
        "memory": "2.5M"
      }
    },
    "rabbit": {
      "status": "UP",
      "details": {
        "broker": "RabbitMQ",
        "queue": "patient.events",
        "messageCount": 42,
        "consumerCount": 3
      }
    }
  }
}
```

### 4.5 The `/info` Endpoint for Deployment Tracking

**Purpose:** Answer "What version is running in production?"

**Configuration:**

```yaml
# application.yml
management:
  info:
    git:
      mode: full  # Show full git commit details
    build:
      enabled: true
    env:
      enabled: true

info:
  app:
    name: Patient Management Service
    description: Handles patient records and appointments
    team: Healthcare Platform Team
    contact:
      email: healthcare-platform@example.com
      slack: #healthcare-alerts
```

**Maven Plugin (pom.xml):**

```xml
<build>
  <plugins>
    <!-- Generate build-info.properties -->
    <plugin>
      <groupId>org.springframework.boot</groupId>
      <artifactId>spring-boot-maven-plugin</artifactId>
      <executions>
        <execution>
          <goals>
            <goal>build-info</goal>
          </goals>
        </execution>
      </executions>
    </plugin>
    
    <!-- Generate git.properties -->
    <plugin>
      <groupId>io.github.git-commit-id</groupId>
      <artifactId>git-commit-id-maven-plugin</artifactId>
      <version>6.0.0</version>
      <executions>
        <execution>
          <goals>
            <goal>revision</goal>
          </goals>
        </execution>
      </executions>
      <configuration>
        <generateGitPropertiesFile>true</generateGitPropertiesFile>
        <failOnNoGitDirectory>false</failOnNoGitDirectory>
      </configuration>
    </plugin>
  </plugins>
</build>
```

**Response Example:**

```json
{
  "app": {
    "name": "Patient Management Service",
    "description": "Handles patient records and appointments",
    "team": "Healthcare Platform Team",
    "contact": {
      "email": "healthcare-platform@example.com",
      "slack": "#healthcare-alerts"
    }
  },
  "build": {
    "artifact": "patient-service",
    "name": "patient-service",
    "version": "2.5.3",
    "group": "com.healthcare",
    "time": "2026-01-14T10:30:00.000Z"
  },
  "git": {
    "branch": "main",
    "commit": {
      "id": "a3f5c21",
      "time": "2026-01-14T09:15:00Z",
      "message": {
        "short": "Fix appointment slot race condition"
      },
      "user": {
        "name": "Jane Doe",
        "email": "jane.doe@example.com"
      }
    }
  }
}
```

### 4.6 Checkpoint Question 4

**Scenario:** Your Patient Service is deployed to production. Database queries are timing out (30+ seconds), but the pod isn't restarting. Health checks show UP.

**Question:** Why isn't Kubernetes restarting the pod? What's the issue with the health check design?

<details>
<summary><b>Answer</b></summary>

**The Problem:** Database health check is blocking!

**Current (Broken) Implementation:**
```java
@Override
public Health health() {
    // This query times out after 30 seconds!
    jdbcTemplate.queryForObject("SELECT 1", Integer.class);
    return Health.up().build();
}
```

**What Happens:**
1. Kubernetes calls `/actuator/health/liveness` every 10s
2. Health check starts database query (30s timeout)
3. Kubernetes liveness probe times out after 3s (configured)
4. Kubernetes sees HTTP timeout as temporary network issue, not health failure
5. Pod stays UP despite broken database

**Root Cause:** Health checks must complete faster than probe timeout!

**Fixed Implementation:**

```java
@Component
public class DatabaseHealthIndicator implements HealthIndicator {
    
    private final JdbcTemplate jdbcTemplate;
    private final Duration healthCheckTimeout = Duration.ofSeconds(2);
    
    @Override
    public Health health() {
        try {
            // Use CompletableFuture for timeout control
            CompletableFuture<Health> future = CompletableFuture.supplyAsync(() -> {
                try {
                    jdbcTemplate.queryForObject("SELECT 1", Integer.class);
                    return Health.up()
                        .withDetail("database", "PostgreSQL")
                        .build();
                } catch (Exception e) {
                    return Health.down()
                        .withDetail("error", e.getMessage())
                        .build();
                }
            });
            
            // Timeout health check faster than probe timeout
            return future.get(healthCheckTimeout.toMillis(), TimeUnit.MILLISECONDS);
            
        } catch (TimeoutException e) {
            return Health.down()
                .withDetail("error", "Health check timed out")
                .withDetail("timeout", healthCheckTimeout.toString())
                .build();
                
        } catch (Exception e) {
            return Health.down()
                .withDetail("error", "Health check failed")
                .withDetail("message", e.getMessage())
                .build();
        }
    }
}
```

**Best Practice:** Configure query timeout in DataSource:

```yaml
spring:
  datasource:
    hikari:
      connection-timeout: 2000  # 2 seconds
      validation-timeout: 1000  # 1 second for health checks
```

**Kubernetes Probe Timing:**
```yaml
livenessProbe:
  httpGet:
    path: /actuator/health/liveness
    port: 8080
  timeoutSeconds: 3           # Must be > health check timeout
  periodSeconds: 10
  failureThreshold: 3         # 3 consecutive failures = restart
```

**Timing Rule:**
```
Health Check Timeout < Probe Timeout < Period * FailureThreshold
     (2s)                (3s)              (30s = 10s × 3)
```
</details>

---

## ✅ Steps 3-4 Complete

**What We Covered:**
- Actuator auto-configuration mechanism and bean creation
- HTTP vs JMX endpoint exposure models
- Production security best practices
- Complete Kubernetes health probe configuration
- Custom health indicators for PostgreSQL, Redis, RabbitMQ
- Build and Git info tracking
- Solved timing issues in health checks

**Next Steps (5-6):**
- Configuration inspection endpoints (`/env`, `/configprops`, `/loggers`)
- Runtime metrics with Micrometer

**Type "continue" to proceed to Steps 5-6** 🚀

---

## Step 5: Configuration Inspection Endpoints

### 5.1 The `/env` Endpoint - Runtime Configuration Visibility

**Purpose:** Debug configuration issues in production without redeploying.

**Common Scenarios:**
- "Is the correct database URL being used?"
- "Did Kubernetes ConfigMap changes get applied?"
- "Which property source is winning?"

#### **Property Source Hierarchy**

```
┌─────────────────────────────────────────────┐
│     Spring Boot Property Resolution        │
│              (Highest to Lowest)            │
├─────────────────────────────────────────────┤
│  1. Command-line arguments                  │
│  2. Java System Properties (System.getProperty) │
│  3. OS Environment Variables                │
│  4. application-{profile}.yml               │
│  5. application.yml                         │
│  6. @PropertySource annotations             │
│  7. Default properties                      │
└─────────────────────────────────────────────┘
```

**Exposing `/env` Safely:**

```yaml
# application.yml
management:
  endpoints:
    web:
      exposure:
        include: health,info,env,configprops,loggers,prometheus
  endpoint:
    env:
      show-values: when-authorized  # CRITICAL: Don't leak secrets
      keys-to-sanitize: 
        - password
        - secret
        - key
        - token
        - credential
        - vcap_services
        - sun.java.command
```

#### **Request Example:**

```bash
# Get all environment properties
curl -u admin:secret http://patient-service:8080/actuator/env

# Get specific property
curl -u admin:secret http://patient-service:8080/actuator/env/spring.datasource.url
```

**Response (sanitized):**

```json
{
  "activeProfiles": ["kubernetes", "prod"],
  "propertySources": [
    {
      "name": "Kubernetes ConfigMap: patient-service-config",
      "properties": {
        "spring.datasource.url": {
          "value": "jdbc:postgresql://postgres.healthcare.svc:5432/patients",
          "origin": "ConfigMap[patient-service-config].property[spring.datasource.url]"
        },
        "spring.datasource.username": {
          "value": "patient_app",
          "origin": "ConfigMap[patient-service-config].property[spring.datasource.username]"
        }
      }
    },
    {
      "name": "Kubernetes Secret: patient-db-secret",
      "properties": {
        "spring.datasource.password": {
          "value": "******",  // Sanitized!
          "origin": "Secret[patient-db-secret].property[spring.datasource.password]"
        }
      }
    },
    {
      "name": "applicationConfig: [classpath:/application.yml]",
      "properties": {
        "server.port": {
          "value": 8080,
          "origin": "class path resource [application.yml]:3:9"
        }
      }
    }
  ]
}
```

#### **Dynamic Configuration Updates (Kubernetes-Native Approach)**

**❌ Deprecated Pattern:** POST to `/actuator/env` for runtime changes

```bash
# OLD WAY (not recommended in 2026)
curl -X POST http://patient-service:8080/actuator/env \
  -H "Content-Type: application/json" \
  -d '{"name":"feature.appointment-reminders","value":"true"}'
```

**Why Avoid:**
- Changes are **ephemeral** (lost on pod restart)
- Creates configuration drift between pods
- No audit trail or version control
- Can't be rolled back safely

**✅ Modern Approach:** ConfigMap + Rolling Restart

```bash
# Update ConfigMap
kubectl patch configmap patient-service-config \
  -p '{"data":{"feature.appointment-reminders":"true"}}'

# Restart pods to pick up changes (graceful rolling restart)
kubectl rollout restart deployment patient-service

# Or use Reloader (stakater/reloader) for automatic restarts
```

**Even Better:** Feature flags via external config system (Spring Cloud Config, Consul, etc.) with refresh actuator.

### 5.2 The `/configprops` Endpoint - Configuration Properties Inspector

**Purpose:** See all `@ConfigurationProperties` beans and their current values.

**Example Configuration Class:**

```java
package com.healthcare.patient.config;

import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

@Component
@ConfigurationProperties(prefix = "patient-service")
public class PatientServiceProperties {
    
    private Appointments appointments = new Appointments();
    private Notifications notifications = new Notifications();
    private Cache cache = new Cache();
    
    public static class Appointments {
        private int maxPerDay = 50;
        private Duration slotDuration = Duration.ofMinutes(30);
        private boolean allowOverlap = false;
        
        // Getters and setters...
    }
    
    public static class Notifications {
        private boolean emailEnabled = true;
        private boolean smsEnabled = false;
        private Duration reminderAdvance = Duration.ofHours(24);
        
        // Getters and setters...
    }
    
    public static class Cache {
        private Duration ttl = Duration.ofMinutes(10);
        private int maxSize = 1000;
        
        // Getters and setters...
    }
    
    // Getters and setters for nested objects...
}
```

**Configuration in `application.yml`:**

```yaml
patient-service:
  appointments:
    max-per-day: 100
    slot-duration: 15m
    allow-overlap: false
  notifications:
    email-enabled: true
    sms-enabled: true
    reminder-advance: 48h
  cache:
    ttl: 5m
    max-size: 5000
```

**Request:**

```bash
curl -u admin:secret http://patient-service:8080/actuator/configprops
```

**Response:**

```json
{
  "contexts": {
    "patient-service": {
      "beans": {
        "patientServiceProperties": {
          "prefix": "patient-service",
          "properties": {
            "appointments": {
              "maxPerDay": 100,
              "slotDuration": "PT15M",
              "allowOverlap": false
            },
            "notifications": {
              "emailEnabled": true,
              "smsEnabled": true,
              "reminderAdvance": "PT48H"
            },
            "cache": {
              "ttl": "PT5M",
              "maxSize": 5000
            }
          },
          "inputs": {
            "appointments.maxPerDay": {
              "value": 100,
              "origin": "class path resource [application.yml]:5:19"
            },
            "appointments.slotDuration": {
              "value": "15m",
              "origin": "class path resource [application.yml]:6:21"
            }
          }
        },
        "spring.datasource-org.springframework.boot.autoconfigure.jdbc.DataSourceProperties": {
          "prefix": "spring.datasource",
          "properties": {
            "url": "jdbc:postgresql://postgres.healthcare.svc:5432/patients",
            "username": "patient_app",
            "driverClassName": "org.postgresql.Driver"
          }
        }
      }
    }
  }
}
```

**Value:** See which `application.yml` line set each property → faster debugging!

### 5.3 The `/loggers` Endpoint - Dynamic Log Level Management

**Purpose:** Change logging levels at runtime without restarting pods.

#### **Why This Matters in Production**

**Scenario:** Production incident at 2 AM:
1. Patients can't book appointments
2. No debug logs (set to INFO in production)
3. Options:
   - **Old way:** Redeploy with DEBUG enabled → 5-10 minutes downtime
   - **Actuator way:** `curl` to change log level → instant, no restart

#### **View Current Log Levels**

```bash
# All loggers
curl http://patient-service:8080/actuator/loggers

# Specific package
curl http://patient-service:8080/actuator/loggers/com.healthcare.patient
```

**Response:**

```json
{
  "levels": ["OFF", "ERROR", "WARN", "INFO", "DEBUG", "TRACE"],
  "loggers": {
    "ROOT": {
      "configuredLevel": "INFO",
      "effectiveLevel": "INFO"
    },
    "com.healthcare.patient": {
      "configuredLevel": null,
      "effectiveLevel": "INFO"
    },
    "com.healthcare.patient.service.AppointmentService": {
      "configuredLevel": null,
      "effectiveLevel": "INFO"
    },
    "org.springframework.web": {
      "configuredLevel": "WARN",
      "effectiveLevel": "WARN"
    },
    "org.hibernate.SQL": {
      "configuredLevel": "DEBUG",
      "effectiveLevel": "DEBUG"
    }
  }
}
```

**Key Concepts:**
- **configuredLevel:** Explicitly set in `application.yml` or via Actuator
- **effectiveLevel:** Actual level used (inherits from parent if not configured)

#### **Change Log Levels Dynamically**

**Enable DEBUG for appointment service:**

```bash
curl -X POST http://patient-service:8080/actuator/loggers/com.healthcare.patient.service.AppointmentService \
  -H "Content-Type: application/json" \
  -d '{"configuredLevel":"DEBUG"}'
```

**Enable SQL logging:**

```bash
curl -X POST http://patient-service:8080/actuator/loggers/org.hibernate.SQL \
  -H "Content-Type: application/json" \
  -d '{"configuredLevel":"TRACE"}'
```

**Reset to inherited level:**

```bash
curl -X POST http://patient-service:8080/actuator/loggers/com.healthcare.patient.service.AppointmentService \
  -H "Content-Type: application/json" \
  -d '{"configuredLevel":null}'
```

#### **Kubernetes Sidecar Pattern for Log Management**

**Problem:** Multiple pods → change log level on all pods individually?

**Solution:** ConfigMap + Init Container

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: logging-config
data:
  logback-spring.xml: |
    <configuration>
      <include resource="org/springframework/boot/logging/logback/base.xml"/>
      <logger name="com.healthcare.patient" level="${LOG_LEVEL_PATIENT:-INFO}"/>
      <logger name="org.hibernate.SQL" level="${LOG_LEVEL_SQL:-WARN}"/>
    </configuration>
---
apiVersion: apps/v1
kind: Deployment
spec:
  template:
    spec:
      containers:
      - name: patient-service
        env:
        - name: LOG_LEVEL_PATIENT
          valueFrom:
            configMapKeyRef:
              name: logging-config
              key: patient-log-level
              optional: true
        - name: LOG_LEVEL_SQL
          valueFrom:
            configMapKeyRef:
              name: logging-config
              key: sql-log-level
              optional: true
```

**Change for all pods at once:**

```bash
kubectl patch configmap logging-config -p '{"data":{"patient-log-level":"DEBUG"}}'
kubectl rollout restart deployment patient-service
```

### 5.4 Checkpoint Question 5

**Scenario:** You deploy Patient Service v2.5.0 to production. Suddenly, appointments are being saved to the **test database** instead of production. The Kubernetes Secret has the correct database URL.

**Question:** How would you use `/env` endpoint to diagnose which property source is winning? What could cause this?

<details>
<summary><b>Answer</b></summary>

**Diagnosis Steps:**

**Step 1: Check specific property**
```bash
curl -u admin:secret http://patient-service:8080/actuator/env/spring.datasource.url
```

**Response reveals the issue:**
```json
{
  "property": {
    "source": "systemProperties",
    "value": "jdbc:postgresql://test-db.example.com:5432/patients_test"
  },
  "activeProfiles": ["kubernetes", "prod"],
  "propertySources": [
    {
      "name": "systemProperties",
      "property": {
        "value": "jdbc:postgresql://test-db.example.com:5432/patients_test",
        "origin": "System Property [spring.datasource.url]"
      }
    },
    {
      "name": "Kubernetes Secret: patient-db-secret",
      "property": {
        "value": "jdbc:postgresql://prod-db.example.com:5432/patients",
        "origin": "Secret[patient-db-secret]"
      }
    }
  ]
}
```

**Root Cause:** System property is overriding Kubernetes Secret!

**Possible Causes:**

**1. Dockerfile ENTRYPOINT with hardcoded properties:**
```dockerfile
# BAD - Hardcoded test URL!
ENTRYPOINT ["java", \
  "-Dspring.datasource.url=jdbc:postgresql://test-db.example.com:5432/patients_test", \
  "-jar", "patient-service.jar"]
```

**Fix:**
```dockerfile
# GOOD - No hardcoded properties
ENTRYPOINT ["java", "-jar", "patient-service.jar"]
```

**2. Kubernetes Deployment with test args:**
```yaml
# BAD
spec:
  containers:
  - name: patient-service
    args: ["-Dspring.datasource.url=jdbc:postgresql://test-db.example.com:5432/patients_test"]
```

**Fix:** Remove args, rely on ConfigMap/Secret:
```yaml
spec:
  containers:
  - name: patient-service
    env:
    - name: SPRING_DATASOURCE_URL
      valueFrom:
        secretKeyRef:
          name: patient-db-secret
          key: DATABASE_URL
```

**3. Developer accidentally set via `/env` POST:**
```bash
# Someone tested in prod (bad practice!)
curl -X POST http://patient-service:8080/actuator/env \
  -d '{"name":"spring.datasource.url","value":"jdbc:postgresql://test-db..."}'
```

**Prevention:**
1. **Disable POST to `/env` in production:**
```yaml
management:
  endpoint:
    env:
      enabled: true
      # Only allow GET, block POST/DELETE
```

2. **Use read-only root filesystem:**
```yaml
securityContext:
  readOnlyRootFilesystem: true
```

3. **Monitor property changes via audit logs**

**Property Precedence Rule to Remember:**
```
Command-line args > System properties > Environment variables > 
ConfigMap/Secret > application.yml > Defaults
```
</details>

---

## Step 6: Runtime Metrics with Micrometer & Prometheus

### 6.1 Micrometer - The Metrics Abstraction Layer

**What is Micrometer?**
- **SLF4J for metrics** - abstraction over metric backends
- Built into Spring Boot Actuator
- Supports: Prometheus, Datadog, New Relic, InfluxDB, CloudWatch, etc.

**Architecture:**

```
┌────────────────────────────────────────────────────┐
│         Spring Boot Application                    │
│                                                     │
│  ┌──────────────────────────────────────────────┐ │
│  │  Your Code                                   │ │
│  │  counter.increment()                         │ │
│  │  timer.record(...)                           │ │
│  └──────────────┬───────────────────────────────┘ │
│                 │                                  │
│  ┌──────────────▼───────────────────────────────┐ │
│  │  Micrometer MeterRegistry (Abstraction)     │ │
│  └──────────────┬───────────────────────────────┘ │
│                 │                                  │
│     ┌───────────┼───────────┬──────────┐          │
│     ▼           ▼           ▼          ▼          │
│  ┌──────┐  ┌──────┐  ┌──────┐  ┌──────┐         │
│  │Prome-│  │Data- │  │New   │  │Cloud │         │
│  │theus │  │dog   │  │Relic │  │Watch │         │
│  └───┬──┘  └───┬──┘  └───┬──┘  └───┬──┘         │
└──────┼─────────┼─────────┼─────────┼─────────────┘
       │         │         │         │
       ▼         ▼         ▼         ▼
   (Pull)    (Push)    (Push)    (Push)
```

### 6.2 Prometheus Integration

**Why Prometheus?**
- Open-source, CNCF graduated project
- Pull-based model (scrapes metrics from apps)
- Powerful query language (PromQL)
- Native Kubernetes integration

#### **Step 1: Add Dependencies**

```xml
<!-- pom.xml -->
<dependencies>
  <!-- Actuator (includes Micrometer core) -->
  <dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-actuator</artifactId>
  </dependency>
  
  <!-- Prometheus registry -->
  <dependency>
    <groupId>io.micrometer</groupId>
    <artifactId>micrometer-registry-prometheus</artifactId>
  </dependency>
</dependencies>
```

#### **Step 2: Expose Prometheus Endpoint**

```yaml
# application.yml
management:
  endpoints:
    web:
      exposure:
        include: health,info,prometheus  # Expose /actuator/prometheus
  metrics:
    tags:
      application: ${spring.application.name}
      environment: ${spring.profiles.active}
      region: ${AWS_REGION:us-east-1}
```

**Why tags?** Filter metrics by service/environment in Grafana dashboards.

#### **Step 3: Test Prometheus Endpoint**

```bash
curl http://patient-service:8080/actuator/prometheus
```

**Sample Output (Prometheus format):**

```prometheus
# HELP jvm_memory_used_bytes The amount of used memory
# TYPE jvm_memory_used_bytes gauge
jvm_memory_used_bytes{application="patient-service",area="heap",environment="prod",id="G1 Eden Space",} 5.24288E7

# HELP http_server_requests_seconds
# TYPE http_server_requests_seconds summary
http_server_requests_seconds_count{application="patient-service",exception="None",method="GET",outcome="SUCCESS",status="200",uri="/api/patients/{id}",} 1523.0
http_server_requests_seconds_sum{application="patient-service",exception="None",method="GET",outcome="SUCCESS",status="200",uri="/api/patients/{id}",} 12.456

# HELP patient_appointments_created_total
# TYPE patient_appointments_created_total counter
patient_appointments_created_total{application="patient-service",environment="prod",} 342.0
```

### 6.3 Built-in Metrics Categories

**JVM Metrics:**
- `jvm.memory.used` - Heap/non-heap memory usage
- `jvm.gc.pause` - Garbage collection pause times
- `jvm.threads.live` - Active thread count
- `jvm.classes.loaded` - Loaded class count

**HTTP Metrics:**
- `http.server.requests` - Request count, latency, status codes
- Tags: `method`, `uri`, `status`, `exception`

**Database Metrics (HikariCP):**
- `hikaricp.connections.active` - Active DB connections
- `hikaricp.connections.max` - Max connection pool size
- `hikaricp.connections.pending` - Waiting threads

**Logback Metrics:**
- `logback.events` - Count of log events by level

**System Metrics:**
- `system.cpu.usage` - CPU utilization
- `system.load.average.1m` - 1-minute load average
- `process.uptime` - Application uptime

### 6.4 Custom Business Metrics

**Scenario:** Track appointment booking metrics for Patient Service.

```java
package com.healthcare.patient.service;

import io.micrometer.core.instrument.Counter;
import io.micrometer.core.instrument.MeterRegistry;
import io.micrometer.core.instrument.Timer;
import org.springframework.stereotype.Service;

@Service
public class AppointmentService {
    
    private final Counter appointmentsCreated;
    private final Counter appointmentsCancelled;
    private final Counter appointmentsFailed;
    private final Timer appointmentProcessingTime;
    private final AppointmentRepository repository;
    
    public AppointmentService(MeterRegistry registry, 
                             AppointmentRepository repository) {
        this.repository = repository;
        
        // Counter - monotonically increasing value
        this.appointmentsCreated = Counter.builder("appointments.created")
            .description("Total appointments created")
            .tag("service", "patient-service")
            .register(registry);
        
        this.appointmentsCancelled = Counter.builder("appointments.cancelled")
            .description("Total appointments cancelled")
            .register(registry);
        
        this.appointmentsFailed = Counter.builder("appointments.failed")
            .description("Failed appointment attempts")
            .register(registry);
        
        // Timer - measures duration and count
        this.appointmentProcessingTime = Timer.builder("appointments.processing.time")
            .description("Time to process appointment request")
            .register(registry);
    }
    
    public Appointment createAppointment(AppointmentRequest request) {
        return appointmentProcessingTime.record(() -> {
            try {
                // Business logic
                validateSlot(request.getDateTime());
                Appointment appointment = repository.save(
                    new Appointment(request)
                );
                
                // Increment success counter
                appointmentsCreated.increment();
                
                return appointment;
                
            } catch (SlotUnavailableException e) {
                appointmentsFailed.increment();
                throw e;
            }
        });
    }
    
    public void cancelAppointment(Long appointmentId) {
        repository.deleteById(appointmentId);
        appointmentsCancelled.increment();
    }
}
```

**Advanced: Gauge for Real-Time State**

```java
@Service
public class AppointmentMetricsService {
    
    private final AppointmentRepository repository;
    
    public AppointmentMetricsService(MeterRegistry registry, 
                                     AppointmentRepository repository) {
        this.repository = repository;
        
        // Gauge - current value (polled on scrape)
        Gauge.builder("appointments.pending", repository, 
                repo -> repo.countByStatus(AppointmentStatus.PENDING))
            .description("Number of pending appointments")
            .register(registry);
        
        Gauge.builder("appointments.today", repository,
                repo -> repo.countByDateBetween(
                    LocalDate.now().atStartOfDay(),
                    LocalDate.now().atTime(23, 59, 59)
                ))
            .description("Appointments scheduled for today")
            .register(registry);
    }
}
```

**Tags for Dimensional Metrics:**

```java
public void recordAppointment(Appointment appointment) {
    Counter.builder("appointments.by.department")
        .tag("department", appointment.getDepartment())
        .tag("doctor", appointment.getDoctorId())
        .tag("priority", appointment.getPriority().name())
        .register(registry)
        .increment();
}
```

**Query in Prometheus:**
```promql
# Total appointments by department
sum by(department) (appointments_by_department_total)

# Appointments for cardiology department only
appointments_by_department_total{department="cardiology"}
```

### 6.5 Prometheus Scrape Configuration

**Kubernetes ServiceMonitor (Prometheus Operator):**

```yaml
apiVersion: monitoring.coreos.com/v1
kind: ServiceMonitor
metadata:
  name: patient-service
  namespace: healthcare
  labels:
    app: patient-service
spec:
  selector:
    matchLabels:
      app: patient-service
  endpoints:
  - port: http
    path: /actuator/prometheus
    interval: 15s        # Scrape every 15 seconds
    scrapeTimeout: 10s   # Timeout after 10 seconds
```

**Traditional Prometheus Configuration:**

```yaml
# prometheus.yml
scrape_configs:
  - job_name: 'patient-service'
    metrics_path: '/actuator/prometheus'
    scrape_interval: 15s
    kubernetes_sd_configs:
    - role: pod
      namespaces:
        names:
        - healthcare
    relabel_configs:
    - source_labels: [__meta_kubernetes_pod_label_app]
      action: keep
      regex: patient-service
    - source_labels: [__meta_kubernetes_pod_name]
      target_label: pod
    - source_labels: [__meta_kubernetes_namespace]
      target_label: namespace
```

### 6.6 The `/metrics` Endpoint

**List all available metrics:**

```bash
curl http://patient-service:8080/actuator/metrics
```

**Response:**

```json
{
  "names": [
    "jvm.memory.used",
    "jvm.gc.pause",
    "http.server.requests",
    "hikaricp.connections.active",
    "appointments.created",
    "appointments.processing.time"
  ]
}
```

**Get specific metric details:**

```bash
curl http://patient-service:8080/actuator/metrics/http.server.requests
```

**Response:**

```json
{
  "name": "http.server.requests",
  "measurements": [
    {"statistic": "COUNT", "value": 1523.0},
    {"statistic": "TOTAL_TIME", "value": 12.456},
    {"statistic": "MAX", "value": 0.342}
  ],
  "availableTags": [
    {"tag": "method", "values": ["GET", "POST", "PUT", "DELETE"]},
    {"tag": "uri", "values": ["/api/patients/{id}", "/api/appointments"]},
    {"tag": "status", "values": ["200", "201", "400", "404", "500"]},
    {"tag": "outcome", "values": ["SUCCESS", "CLIENT_ERROR", "SERVER_ERROR"]}
  ]
}
```

**Filter by tags:**

```bash
# Get 404 errors only
curl "http://patient-service:8080/actuator/metrics/http.server.requests?tag=status:404"

# Get slow POST requests to /api/appointments
curl "http://patient-service:8080/actuator/metrics/http.server.requests?tag=method:POST&tag=uri:/api/appointments"
```

### 6.7 Checkpoint Question 6

**Scenario:** Your Patient Service handles 1000 requests/sec. After adding custom metrics with tags for `patientId`, `doctorId`, and `departmentId`, Prometheus scrapes start timing out and Grafana dashboards become slow.

**Question:** What's wrong? How would you fix the cardinality explosion?

<details>
<summary><b>Answer</b></summary>

**The Problem: Cardinality Explosion**

**Current (Broken) Implementation:**
```java
// BAD - Creates unique metric for every patient!
Counter.builder("appointments.created")
    .tag("patient_id", patientId.toString())      // 10,000+ unique values
    .tag("doctor_id", doctorId.toString())        // 500 unique values
    .tag("department_id", departmentId.toString()) // 20 unique values
    .register(registry)
    .increment();

// Cardinality = 10,000 × 500 × 20 = 100,000,000 time series!
```

**What Happens:**
1. Prometheus stores separate time series for each unique tag combination
2. 100M time series → massive memory usage
3. Scrape takes 30+ seconds → timeouts
4. Queries are slow, Grafana dashboards fail

**Cardinality Rules:**
- **Good:** 10-100 unique values per tag (HTTP status codes, methods)
- **Acceptable:** 100-1,000 values (service names, endpoints)
- **Bad:** 1,000-10,000 values (user IDs, session IDs)
- **Catastrophic:** 10,000+ values (individual patient/doctor IDs)

**Fixed Implementation:**

**Option 1: Remove High-Cardinality Tags**
```java
// GOOD - Only low-cardinality tags
Counter.builder("appointments.created")
    .tag("department", department.getName())  // 20 values
    .tag("priority", priority.name())         // 3 values (LOW, MEDIUM, HIGH)
    .register(registry)
    .increment();

// Cardinality = 20 × 3 = 60 time series ✅
```

**Option 2: Use Exemplars (Prometheus 2.26+)**
```java
// Track aggregate metrics, but link to detailed traces
Counter counter = Counter.builder("appointments.created")
    .tag("department", department.getName())
    .register(registry);

counter.increment();

// Separately log details for tracing
log.info("Appointment created: patientId={}, doctorId={}, traceId={}", 
    patientId, doctorId, TraceContext.getCurrentTraceId());
```

**Option 3: Pre-Aggregate in Application**
```java
@Scheduled(fixedRate = 60000)  // Every minute
public void publishAggregatedMetrics() {
    Map<String, Long> countsByDept = appointmentRepository
        .countByDepartmentGrouped();
    
    countsByDept.forEach((dept, count) -> {
        Gauge.builder("appointments.count.by.department", () -> count)
            .tag("department", dept)
            .register(registry);
    });
}
```

**Best Practices:**
1. **Never tag with unique IDs** (user, session, transaction)
2. **Use traces for request-level detail** (Zipkin, Jaeger)
3. **Use logs for events** (who did what)
4. **Use metrics for aggregates** (how many, how fast)

**Monitoring Tag Cardinality:**
```promql
# Check cardinality in Prometheus
count({__name__=~"appointments.*"})
```

If > 10,000 time series for one metric family → investigate!
</details>

---

## ✅ Steps 5-6 Complete

**What We Covered:**
- `/env` endpoint for configuration debugging and property precedence
- `/configprops` for inspecting `@ConfigurationProperties` beans
- `/loggers` for dynamic log level management
- Micrometer architecture and Prometheus integration
- Built-in metrics (JVM, HTTP, database)
- Custom business metrics (counters, timers, gauges)
- Prometheus scrape configuration for Kubernetes
- **Checkpoint 5:** Diagnosed property source conflicts
- **Checkpoint 6:** Solved cardinality explosion

**Progress:** 6/12 steps complete (50% - Halfway!)

**Next Steps (7-8):**
- Prometheus integration & scraping mechanics
- Grafana dashboard creation & alerting

**Type "continue" to proceed to Steps 7-8** 🚀

---

## Step 7: Prometheus Integration & Scraping Mechanics

### 7.1 Complete Prometheus Setup for Kubernetes

**Architecture Overview:**

```
┌────────────────────────────────────────────────────────┐
│                  Kubernetes Cluster                    │
│                                                         │
│  ┌──────────────────────────────────────────────────┐ │
│  │  Patient Service Pods (with /actuator/prometheus)│ │
│  │  ┌────────┐  ┌────────┐  ┌────────┐             │ │
│  │  │ Pod 1  │  │ Pod 2  │  │ Pod 3  │             │ │
│  │  │ :8080  │  │ :8080  │  │ :8080  │             │ │
│  │  └────┬───┘  └────┬───┘  └────┬───┘             │ │
│  └───────┼───────────┼───────────┼──────────────────┘ │
│          │           │           │                     │
│          │  HTTP GET /actuator/prometheus             │
│          │  every 15s                                  │
│          │           │           │                     │
│  ┌───────▼───────────▼───────────▼──────────────────┐ │
│  │           Prometheus Server                      │ │
│  │  - Scrapes metrics from all pods                │ │
│  │  - Stores in time-series database (TSDB)        │ │
│  │  - Evaluates alert rules                        │ │
│  │  - Provides PromQL query interface              │ │
│  └──────────────────┬───────────────────────────────┘ │
│                     │                                  │
│  ┌──────────────────▼───────────────────────────────┐ │
│  │              Grafana Dashboard                   │ │
│  │  - Visualizes metrics                            │ │
│  │  - Creates dashboards                            │ │
│  │  - Sends alerts (email, Slack, PagerDuty)       │ │
│  └──────────────────────────────────────────────────┘ │
└────────────────────────────────────────────────────────┘
```

### 7.2 Modern Deployment: kube-prometheus-stack Helm Chart (Recommended)

**Why Helm in 2026?**
- One command deploys: Prometheus, Grafana, Alertmanager, node-exporter, kube-state-metrics
- Pre-configured ServiceMonitor CRDs for Kubernetes components
- Automatic updates and version management
- Community-maintained with 40k+ stars

**Installation:**

```bash
# Add Prometheus community Helm repo
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update

# Install kube-prometheus-stack (includes everything)
helm install kube-prometheus prometheus-community/kube-prometheus-stack \
  --namespace monitoring \
  --create-namespace \
  --set prometheus.prometheusSpec.serviceMonitorSelectorNilUsesHelmValues=false \
  --set grafana.adminPassword='secure-password-change-me'

# Wait for pods to be ready
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=prometheus \
  -n monitoring --timeout=300s
```

**What Gets Installed:**
- **Prometheus Operator:** Manages Prometheus instances via CRDs
- **Prometheus:** Main metrics database
- **Alertmanager:** Alert routing and silencing
- **Grafana:** Visualization platform
- **node-exporter:** Host-level metrics
- **kube-state-metrics:** Kubernetes object metrics
- **Pre-configured ServiceMonitors:** For Kubernetes API, kubelet, CoreDNS, etc.

**Access Dashboards:**

```bash
# Grafana (default: admin/prom-operator)
kubectl port-forward -n monitoring svc/kube-prometheus-grafana 3000:80

# Prometheus UI
kubectl port-forward -n monitoring svc/kube-prometheus-kube-prometheus 9090:9090

# Alertmanager
kubectl port-forward -n monitoring svc/kube-prometheus-kube-alertmanager 9093:9093
```

### 7.3 Application Integration: ServiceMonitor Creation

**Now that Prometheus Operator is installed, create ServiceMonitor for your app:**

**Step 1: Create Service for Metrics**

```yaml
# k8s/patient-service-service.yaml
apiVersion: v1
kind: Service
metadata:
  name: patient-service
  namespace: healthcare
  labels:
    app: patient-service
    monitoring: prometheus  # Important for ServiceMonitor selector
spec:
  selector:
    app: patient-service
  ports:
  - name: http
    port: 8080
    targetPort: 8080
    protocol: TCP
  - name: metrics  # Separate port for metrics (optional)
    port: 8080
    targetPort: 8080
    protocol: TCP
  type: ClusterIP
```

**Step 2: Create ServiceMonitor (Prometheus Operator)**

```yaml
# k8s/patient-service-servicemonitor.yaml
apiVersion: monitoring.coreos.com/v1
kind: ServiceMonitor
metadata:
  name: patient-service
  namespace: healthcare
  labels:
    app: patient-service
    prometheus: kube-prometheus  # Must match Prometheus selector
spec:
  selector:
    matchLabels:
      app: patient-service
  namespaceSelector:
    matchNames:
    - healthcare
  endpoints:
  - port: http
    path: /actuator/prometheus
    interval: 15s              # Scrape every 15 seconds
    scrapeTimeout: 10s         # Timeout after 10 seconds
    honorLabels: true          # Keep application-provided labels
    relabelings:
    - sourceLabels: [__meta_kubernetes_pod_name]
      targetLabel: pod
    - sourceLabels: [__meta_kubernetes_pod_node_name]
      targetLabel: node
    - sourceLabels: [__meta_kubernetes_namespace]
      targetLabel: namespace
```

**Step 3: Verify Prometheus Targets**

```bash
# Port-forward to Prometheus
kubectl port-forward -n monitoring svc/kube-prometheus-kube-prometheus 9090:9090

# Open browser: http://localhost:9090/targets
# Look for: healthcare/patient-service/0 (UP)
```

### 7.4 Spring Boot Metrics Configuration Best Practices

```yaml
# application.yml (production-ready configuration)
management:
  endpoints:
    web:
      exposure:
        include: health,info,prometheus
  endpoint:
    prometheus:
      enabled: true
  metrics:
    export:
      prometheus:
        enabled: true
        step: 1m  # Push interval (not used in scrape model, but good for docs)
    distribution:
      percentiles-histogram:
        http.server.requests: true  # Enable histogram for SLO calculations
      slo:
        http.server.requests: 100ms,200ms,500ms,1s,2s  # SLO buckets
    tags:
      application: ${spring.application.name}
      environment: ${ENVIRONMENT:local}
      region: ${AWS_REGION:us-east-1}
      version: ${BUILD_VERSION:unknown}
      pod: ${HOSTNAME:localhost}
    enable:
      jvm: true
      system: true
      process: true
      logback: true
      tomcat: true
      hikaricp: true

spring:
  application:
    name: patient-service
```

**Why These Settings Matter:**

- **percentiles-histogram:** Enables accurate percentile calculation in Prometheus (p50, p95, p99)
- **slo buckets:** Define latency thresholds for SLO monitoring
- **tags:** Dimensional filtering in Grafana (by environment, region, version)

### 7.4 Key Metrics to Monitor (RED + USE Method)

#### **RED Metrics (Request-driven Services)**

**Rate:** Request throughput
```promql
# Requests per second
rate(http_server_requests_seconds_count{application="patient-service"}[5m])

# By endpoint
sum by(uri) (rate(http_server_requests_seconds_count[5m]))
```

**Errors:** Error rate
```promql
# Error ratio (4xx + 5xx)
sum(rate(http_server_requests_seconds_count{status=~"4..|5.."}[5m])) 
/ 
sum(rate(http_server_requests_seconds_count[5m]))

# 500 errors specifically
rate(http_server_requests_seconds_count{status="500"}[5m])
```

**Duration:** Latency percentiles
```promql
# p95 latency
histogram_quantile(0.95, 
  sum by(le) (rate(http_server_requests_seconds_bucket[5m]))
)

# p99 latency by endpoint
histogram_quantile(0.99,
  sum by(uri, le) (rate(http_server_requests_seconds_bucket[5m]))
)
```

#### **USE Metrics (Infrastructure-level)**

**Utilization:**
```promql
# CPU usage
system_cpu_usage{application="patient-service"}

# Memory usage (heap)
jvm_memory_used_bytes{area="heap"} / jvm_memory_max_bytes{area="heap"}

# Database connection pool utilization
hikaricp_connections_active / hikaricp_connections_max
```

**Saturation:**
```promql
# Pending connections (waiting for DB connection)
hikaricp_connections_pending

# Thread pool queue size (if using async processing)
executor_queue_remaining{application="patient-service"}
```

**Errors:**
```promql
# Database connection failures
rate(hikaricp_connections_timeout_total[5m])

# JVM errors
rate(logback_events_total{level="error"}[5m])
```

### 7.5 Recording Rules for Performance

**Problem:** Complex queries slow down Grafana dashboards.

**Solution:** Pre-compute queries with Prometheus Recording Rules.

```yaml
# k8s/prometheus-rules.yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: patient-service-rules
  namespace: healthcare
spec:
  groups:
  - name: patient-service.rules
    interval: 30s
    rules:
    # Pre-compute request rate
    - record: patient_service:http_requests:rate5m
      expr: |
        sum by(application, uri, method, status) (
          rate(http_server_requests_seconds_count{application="patient-service"}[5m])
        )
    
    # Pre-compute error rate
    - record: patient_service:http_requests:error_rate5m
      expr: |
        sum by(application) (
          rate(http_server_requests_seconds_count{application="patient-service",status=~"5.."}[5m])
        ) 
        / 
        sum by(application) (
          rate(http_server_requests_seconds_count{application="patient-service"}[5m])
        )
    
    # Pre-compute p95 latency
    - record: patient_service:http_requests:latency_p95
      expr: |
        histogram_quantile(0.95,
          sum by(le, uri) (
            rate(http_server_requests_seconds_bucket{application="patient-service"}[5m])
          )
        )
    
    # Database connection pool health
    - record: patient_service:db_pool:utilization
      expr: |
        hikaricp_connections_active{application="patient-service"} 
        / 
        hikaricp_connections_max{application="patient-service"}
```

**Usage in Grafana:**
```promql
# Instead of complex query, use pre-computed metric
patient_service:http_requests:error_rate5m
```

### 7.6 Alert Rules for Incident Response

```yaml
# k8s/prometheus-alerts.yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: patient-service-alerts
  namespace: healthcare
spec:
  groups:
  - name: patient-service.alerts
    interval: 30s
    rules:
    
    # CRITICAL: Service Down
    - alert: PatientServiceDown
      expr: up{job="patient-service"} == 0
      for: 2m
      labels:
        severity: critical
        team: healthcare-platform
      annotations:
        summary: "Patient Service is down"
        description: "Patient Service {{ $labels.pod }} has been down for 2 minutes"
        runbook_url: "https://wiki.example.com/runbooks/patient-service-down"
    
    # CRITICAL: High Error Rate
    - alert: PatientServiceHighErrorRate
      expr: |
        sum(rate(http_server_requests_seconds_count{application="patient-service",status=~"5.."}[5m]))
        /
        sum(rate(http_server_requests_seconds_count{application="patient-service"}[5m]))
        > 0.05
      for: 5m
      labels:
        severity: critical
        team: healthcare-platform
      annotations:
        summary: "High 5xx error rate (> 5%)"
        description: "Error rate is {{ $value | humanizePercentage }}"
        dashboard_url: "https://grafana.example.com/d/patient-service"
    
    # WARNING: High Latency
    - alert: PatientServiceHighLatency
      expr: |
        histogram_quantile(0.95,
          sum by(le) (rate(http_server_requests_seconds_bucket{application="patient-service"}[5m]))
        ) > 2
      for: 10m
      labels:
        severity: warning
        team: healthcare-platform
      annotations:
        summary: "P95 latency > 2 seconds"
        description: "P95 latency is {{ $value }}s"
    
    # WARNING: Database Connection Pool Exhausted
    - alert: DatabaseConnectionPoolExhausted
      expr: |
        hikaricp_connections_active{application="patient-service"} 
        / 
        hikaricp_connections_max{application="patient-service"} 
        > 0.9
      for: 5m
      labels:
        severity: warning
        team: healthcare-platform
      annotations:
        summary: "Database connection pool > 90% utilized"
        description: "Active connections: {{ $value | humanizePercentage }}"
    
    # WARNING: High Memory Usage
    - alert: PatientServiceHighMemory
      expr: |
        jvm_memory_used_bytes{application="patient-service",area="heap"}
        /
        jvm_memory_max_bytes{application="patient-service",area="heap"}
        > 0.85
      for: 10m
      labels:
        severity: warning
        team: healthcare-platform
      annotations:
        summary: "JVM heap usage > 85%"
        description: "Heap usage: {{ $value | humanizePercentage }}"
    
    # INFO: Deployment Detected
    - alert: PatientServiceDeployment
      expr: |
        changes(process_start_time_seconds{application="patient-service"}[5m]) > 0
      labels:
        severity: info
        team: healthcare-platform
      annotations:
        summary: "Patient Service deployment detected"
        description: "Pod {{ $labels.pod }} restarted"
```

### 7.7 Checkpoint Question 7

**Scenario:** Your Patient Service shows P95 latency of 150ms in Grafana, but users complain about 5-second delays. The dashboard queries:

```promql
histogram_quantile(0.95, 
  rate(http_server_requests_seconds_bucket{application="patient-service"}[5m])
)
```

**Question:** Why is the metric misleading? What's missing?

<details>
<summary><b>Answer</b></summary>

**The Problem: Survivorship Bias**

**What's Being Measured:**
- Only **successful** requests that complete within the timeout
- Timeouts (30s) and circuit breaker failures are excluded from latency histograms

**Hidden Reality:**
```
Successful requests (150ms) ───┐
                                ├─→ Metric shows 150ms P95
Successful requests (200ms) ───┘

Timed out requests (30s+)  ───┐
                               ├─→ NOT in histogram!
Circuit breaker opens      ───┘
```

**What's Actually Happening:**
1. 90% of requests: 150ms (captured in histogram)
2. 10% of requests: timeout after 30s (marked as error, no latency recorded)
3. Grafana shows P95 = 150ms, but user experience is much worse

**Root Cause:**
```java
// Spring Boot only records latency for completed requests
@Timed(value = "http.server.requests")
public Response getPatient(Long id) {
    // If this times out, latency is NOT recorded
    return patientService.findById(id);
}
```

**Solution 1: Monitor Error Rate Alongside Latency**

```promql
# Error rate (shows timeouts)
sum(rate(http_server_requests_seconds_count{status=~"5.."}[5m]))
/
sum(rate(http_server_requests_seconds_count[5m]))

# If error rate spikes when latency is "normal", timeouts are occurring
```

**Solution 2: Custom Timeout Metric**

```java
@RestController
public class PatientController {
    
    private final Timer requestTimer;
    private final Counter timeoutCounter;
    
    public PatientController(MeterRegistry registry) {
        this.requestTimer = Timer.builder("patient.request.duration")
            .description("All request durations including timeouts")
            .register(registry);
        
        this.timeoutCounter = Counter.builder("patient.request.timeout")
            .description("Timed out requests")
            .register(registry);
    }
    
    @GetMapping("/api/patients/{id}")
    public ResponseEntity<Patient> getPatient(@PathVariable Long id) {
        Timer.Sample sample = Timer.start();
        
        try {
            Patient patient = patientService.findById(id)
                .orTimeout(5, TimeUnit.SECONDS)  // Explicit timeout
                .block();
            
            sample.stop(requestTimer);  // Record latency
            return ResponseEntity.ok(patient);
            
        } catch (TimeoutException e) {
            sample.stop(requestTimer);  // Record timeout latency!
            timeoutCounter.increment();
            throw new ServiceUnavailableException("Request timed out");
        }
    }
}
```

**Solution 3: SLI/SLO Dashboard**

```promql
# Good requests (< 2s AND successful)
sum(rate(http_server_requests_seconds_count{
  application="patient-service",
  status=~"2..",
  le="2.0"
}[5m]))
/
# Total requests
sum(rate(http_server_requests_seconds_count{
  application="patient-service"
}[5m]))

# SLO: 99.9% of requests should be good
# Alert if < 99.9%
```

**Best Practice: The Four Golden Signals**
1. **Latency** (successful requests)
2. **Errors** (failed requests + timeouts)
3. **Traffic** (requests per second)
4. **Saturation** (resource utilization)

Never monitor latency alone!
</details>

---

## Step 8: Grafana Dashboard & Alerting

### 8.1 Grafana Already Installed (via kube-prometheus-stack)

**Good News:** If you followed Step 7's Helm installation, Grafana is already running!

**Access Grafana:**

```bash
# Get Grafana admin password (auto-generated during install)
kubectl get secret -n monitoring kube-prometheus-grafana \
  -o jsonpath="{.data.admin-password}" | base64 --decode; echo

# Port-forward
kubectl port-forward -n monitoring svc/kube-prometheus-grafana 3000:80

# Open: http://localhost:3000
# Login: admin / <password-from-above>
```

**Pre-configured Data Source:**
- Prometheus data source is **already configured** and connected
- No manual setup needed!

**Note:** For production, expose via Ingress with TLS (see Appendix for YAML example).

```yaml
# k8s/grafana-datasources-configmap.yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: grafana-datasources
  namespace: monitoring
data:
  datasources.yaml: |
    apiVersion: 1
    datasources:
    - name: Prometheus
      type: prometheus
      access: proxy
      url: http://prometheus-operated.monitoring.svc:9090
      isDefault: true
      editable: false
      jsonData:
        timeInterval: 15s
        queryTimeout: 30s
        httpMethod: POST
```

### 8.2 Patient Service Dashboard (Production-Ready)

**Dashboard JSON Configuration:**

```json
{
  "dashboard": {
    "title": "Patient Service - Production Monitoring",
    "tags": ["healthcare", "patient-service", "production"],
    "timezone": "browser",
    "refresh": "30s",
    "time": {
      "from": "now-6h",
      "to": "now"
    },
    "panels": [
      {
        "id": 1,
        "title": "Request Rate (RPS)",
        "type": "graph",
        "targets": [
          {
            "expr": "sum(rate(http_server_requests_seconds_count{application=\"patient-service\"}[5m]))",
            "legendFormat": "Total RPS"
          },
          {
            "expr": "sum by(uri) (rate(http_server_requests_seconds_count{application=\"patient-service\"}[5m]))",
            "legendFormat": "{{ uri }}"
          }
        ],
        "yaxes": [
          {"format": "reqps", "label": "Requests/sec"}
        ]
      },
      {
        "id": 2,
        "title": "Error Rate",
        "type": "graph",
        "targets": [
          {
            "expr": "sum(rate(http_server_requests_seconds_count{application=\"patient-service\",status=~\"5..\"}[5m])) / sum(rate(http_server_requests_seconds_count{application=\"patient-service\"}[5m]))",
            "legendFormat": "5xx Error Rate"
          },
          {
            "expr": "sum(rate(http_server_requests_seconds_count{application=\"patient-service\",status=~\"4..\"}[5m])) / sum(rate(http_server_requests_seconds_count{application=\"patient-service\"}[5m]))",
            "legendFormat": "4xx Error Rate"
          }
        ],
        "yaxes": [
          {"format": "percentunit", "max": 1}
        ],
        "alert": {
          "conditions": [
            {
              "evaluator": {"params": [0.05], "type": "gt"},
              "query": {"params": ["A", "5m", "now"]}
            }
          ],
          "frequency": "1m",
          "name": "High Error Rate"
        }
      },
      {
        "id": 3,
        "title": "Latency Percentiles",
        "type": "graph",
        "targets": [
          {
            "expr": "histogram_quantile(0.50, sum by(le) (rate(http_server_requests_seconds_bucket{application=\"patient-service\"}[5m])))",
            "legendFormat": "P50"
          },
          {
            "expr": "histogram_quantile(0.95, sum by(le) (rate(http_server_requests_seconds_bucket{application=\"patient-service\"}[5m])))",
            "legendFormat": "P95"
          },
          {
            "expr": "histogram_quantile(0.99, sum by(le) (rate(http_server_requests_seconds_bucket{application=\"patient-service\"}[5m])))",
            "legendFormat": "P99"
          }
        ],
        "yaxes": [
          {"format": "s", "label": "Latency"}
        ]
      },
      {
        "id": 4,
        "title": "JVM Memory (Heap)",
        "type": "graph",
        "targets": [
          {
            "expr": "jvm_memory_used_bytes{application=\"patient-service\",area=\"heap\"}",
            "legendFormat": "Used - {{ pod }}"
          },
          {
            "expr": "jvm_memory_max_bytes{application=\"patient-service\",area=\"heap\"}",
            "legendFormat": "Max - {{ pod }}"
          }
        ],
        "yaxes": [
          {"format": "bytes"}
        ]
      },
      {
        "id": 5,
        "title": "Database Connection Pool",
        "type": "graph",
        "targets": [
          {
            "expr": "hikaricp_connections_active{application=\"patient-service\"}",
            "legendFormat": "Active - {{ pod }}"
          },
          {
            "expr": "hikaricp_connections_idle{application=\"patient-service\"}",
            "legendFormat": "Idle - {{ pod }}"
          },
          {
            "expr": "hikaricp_connections_max{application=\"patient-service\"}",
            "legendFormat": "Max"
          }
        ]
      },
      {
        "id": 6,
        "title": "Custom Business Metrics",
        "type": "stat",
        "targets": [
          {
            "expr": "appointments_created_total{application=\"patient-service\"}",
            "legendFormat": "Total Appointments"
          },
          {
            "expr": "rate(appointments_created_total{application=\"patient-service\"}[1h])",
            "legendFormat": "Appointments/hour"
          }
        ]
      }
    ]
  }
}
```

### 8.3 Modern Alerting: PrometheusRule + Alertmanager (2026 Best Practice)

**Why PrometheusRule over Grafana Alerts?**
- **Kubernetes-native:** Defined in YAML, version-controlled
- **Survives Grafana restarts:** Alerts live in Prometheus, not Grafana
- **Better for GitOps:** Declarative, reviewable in PRs
- **Cluster-scoped:** Works across all Grafana instances

**Create Alert Rules:**

```yaml
# k8s/patient-service-alerts.yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: patient-service-alerts
  namespace: healthcare
  labels:
    prometheus: kube-prometheus  # Must match Prometheus selector
    role: alert-rules
spec:
  groups:
  - name: patient-service.rules
    interval: 30s
    rules:
    # High Error Rate Alert
    - alert: PatientServiceHighErrorRate
      expr: |
        sum(rate(http_server_requests_seconds_count{
          application="patient-service",
          status=~"5.."
        }[5m]))
        /
        sum(rate(http_server_requests_seconds_count{
          application="patient-service"
        }[5m]))
        > 0.05
      for: 2m
      labels:
        severity: critical
        team: healthcare-platform
      annotations:
        summary: "Patient Service error rate > 5%"
        description: "Error rate is {{ $value | humanizePercentage }} (threshold: 5%)"
        runbook_url: "https://wiki.example.com/runbooks/patient-service-errors"
    
    # High Latency Alert
    - alert: PatientServiceHighLatency
      expr: |
        histogram_quantile(0.95, 
          sum by(le) (rate(http_server_requests_seconds_bucket{
            application="patient-service"
          }[5m]))
        ) > 2
      for: 5m
      labels:
        severity: warning
        team: healthcare-platform
      annotations:
        summary: "Patient Service P95 latency > 2s"
        description: "P95 latency is {{ $value | humanizeDuration }}"
    
    # Pod Down Alert
    - alert: PatientServicePodDown
      expr: |
        sum(up{job="patient-service"}) < 2
      for: 1m
      labels:
        severity: critical
        team: healthcare-platform
      annotations:
        summary: "Less than 2 Patient Service pods are running"
        description: "Only {{ $value }} pod(s) running (expected: 3)"
    
    # Database Connection Pool Exhaustion
    - alert: PatientServiceDBPoolExhausted
      expr: |
        hikaricp_connections_active{application="patient-service"}
        /
        hikaricp_connections_max{application="patient-service"}
        > 0.9
      for: 3m
      labels:
        severity: warning
        team: healthcare-platform
      annotations:
        summary: "DB connection pool > 90% utilized"
        description: "Connection pool utilization: {{ $value | humanizePercentage }}"
    
    # Memory Pressure
    - alert: PatientServiceHighMemoryUsage
      expr: |
        jvm_memory_used_bytes{application="patient-service",area="heap"}
        /
        jvm_memory_max_bytes{application="patient-service",area="heap"}
        > 0.85
      for: 5m
      labels:
        severity: warning
        team: healthcare-platform
      annotations:
        summary: "JVM heap > 85% full"
        description: "Heap usage: {{ $value | humanizePercentage }}"
```

**Apply the Rules:**

```bash
kubectl apply -f k8s/patient-service-alerts.yaml

# Verify rules are loaded
kubectl port-forward -n monitoring svc/kube-prometheus-kube-prometheus 9090:9090
# Visit: http://localhost:9090/rules
```

**Configure Alertmanager Routing:**

```yaml
# k8s/alertmanager-config.yaml
apiVersion: v1
kind: Secret
metadata:
  name: alertmanager-kube-prometheus-alertmanager
  namespace: monitoring
type: Opaque
stringData:
  alertmanager.yaml: |
    global:
      resolve_timeout: 5m
      slack_api_url: 'https://hooks.slack.com/services/YOUR/WEBHOOK/URL'
    
    route:
      group_by: ['alertname', 'cluster', 'service']
      group_wait: 10s
      group_interval: 5m
      repeat_interval: 12h
      receiver: 'default'
      
      routes:
      # Critical alerts → PagerDuty + Slack
      - match:
          severity: critical
        receiver: 'pagerduty-critical'
        continue: true
      
      - match:
          severity: critical
        receiver: 'slack-critical'
      
      # Warning alerts → Slack only
      - match:
          severity: warning
        receiver: 'slack-warnings'
    
    receivers:
    - name: 'default'
      slack_configs:
      - channel: '#healthcare-alerts'
        title: '{{ .GroupLabels.alertname }}'
        text: '{{ range .Alerts }}{{ .Annotations.description }}{{ end }}'
    
    - name: 'slack-critical'
      slack_configs:
      - channel: '#healthcare-critical'
        username: 'Alertmanager'
        icon_emoji: ':rotating_light:'
        title: '🚨 CRITICAL: {{ .GroupLabels.alertname }}'
        text: |
          *Severity:* `{{ .GroupLabels.severity }}`
          *Team:* {{ .GroupLabels.team }}
          {{ range .Alerts }}
          *Summary:* {{ .Annotations.summary }}
          *Description:* {{ .Annotations.description }}
          *Runbook:* {{ .Annotations.runbook_url }}
          {{ end }}
    
    - name: 'slack-warnings'
      slack_configs:
      - channel: '#healthcare-alerts'
        title: '⚠️ Warning: {{ .GroupLabels.alertname }}'
    
    - name: 'pagerduty-critical'
      pagerduty_configs:
      - service_key: 'YOUR_PAGERDUTY_INTEGRATION_KEY'
        description: '{{ .GroupLabels.alertname }}: {{ .GroupLabels.instance }}'
```

**Apply Alertmanager Config:**

```bash
kubectl apply -f k8s/alertmanager-config.yaml

# Restart Alertmanager pods to pick up config
kubectl rollout restart statefulset/alertmanager-kube-prometheus-alertmanager -n monitoring
```

### 8.5 Import Pre-built Spring Boot Dashboards

**Grafana Dashboard ID: 12900** (JVM Micrometer)

```bash
# Import via Grafana UI
1. Go to Dashboards > Import
2. Enter Dashboard ID: 12900
3. Select Prometheus data source
4. Click Import
```

**Popular Spring Boot Dashboards:**
- **12900:** JVM (Micrometer) - Memory, GC, threads
- **11378:** Spring Boot 2.1 Statistics
- **4701:** Spring Boot Statistics (older)

### 8.6 SLO Dashboard (Google SRE Approach)

**Service Level Indicators (SLIs):**

```promql
# Availability SLI (percentage of successful requests)
sum(rate(http_server_requests_seconds_count{application="patient-service",status=~"2.."}[30d]))
/
sum(rate(http_server_requests_seconds_count{application="patient-service"}[30d]))

# Latency SLI (percentage of requests < 500ms)
sum(rate(http_server_requests_seconds_bucket{application="patient-service",le="0.5"}[30d]))
/
sum(rate(http_server_requests_seconds_count{application="patient-service"}[30d]))
```

**Error Budget Calculation:**

```promql
# SLO: 99.9% availability (0.1% error budget)
# Error budget remaining (30 days)
1 - (
  sum(rate(http_server_requests_seconds_count{status=~"5.."}[30d]))
  /
  sum(rate(http_server_requests_seconds_count[30d]))
) / 0.001

# > 1.0 means error budget is spent
# < 1.0 means error budget remaining
```

**Burn Rate Alert:**

```promql
# Fast burn (1 hour) - 36x SLO violation
sum(rate(http_server_requests_seconds_count{status=~"5.."}[1h]))
/
sum(rate(http_server_requests_seconds_count[1h]))
> (0.001 * 36)

# Slow burn (6 hours) - 6x SLO violation
sum(rate(http_server_requests_seconds_count{status=~"5.."}[6h]))
/
sum(rate(http_server_requests_seconds_count[6h]))
> (0.001 * 6)
```

### 8.7 Checkpoint Question 8

**Scenario:** Your Grafana dashboard shows:
- Request rate: 1000 RPS
- Error rate: 0.1% (1 error per 1000 requests)
- P95 latency: 200ms

Your SLO is 99.9% availability. After a 30-minute outage (100% errors), your monthly error budget calculation shows 85% remaining.

**Question:** Is this math correct? How much error budget did the outage actually consume?

<details>
<summary><b>Answer</b></summary>

**The Problem: Rolling Window Confusion**

**Incorrect Calculation (What Grafana Might Show):**
```promql
# Using 30-day rolling window AT THE CURRENT MOMENT
1 - (sum(rate(http_server_requests_seconds_count{status=~"5.."}[30d])) 
     / sum(rate(http_server_requests_seconds_count[30d])))

# This averages the outage over the entire 30-day window
30 minutes / 30 days = 0.069% of time
At 1000 RPS, error budget consumed ≈ 15% (incorrect!)
```

**Correct Calculation:**

**Error Budget for 30 Days:**
```
SLO: 99.9% availability
Error budget: 0.1% of requests
Monthly requests: 1000 RPS × 60s × 60m × 24h × 30d = 2,592,000,000 requests
Allowed errors: 2,592,000,000 × 0.001 = 2,592,000 errors
```

**Errors During 30-Minute Outage:**
```
Duration: 30 minutes
Request rate: 1000 RPS
Errors: 1000 RPS × 60s × 30m = 1,800,000 errors
```

**Error Budget Consumed:**
```
1,800,000 / 2,592,000 = 69.4%

Remaining error budget: 100% - 69.4% = 30.6%
```

**Why the Discrepancy?**

The dashboard query uses a **rolling window rate**, which dilutes recent errors across the entire 30-day period. This is misleading for recent outages.

**Fixed Implementation:**

**Method 1: Use Recording Rule with Cumulative Counters**
```yaml
# Prometheus recording rule
- record: patient_service:slo:error_budget_remaining
  expr: |
    1 - (
      (increase(http_server_requests_seconds_count{status=~"5.."}[30d]))
      /
      (increase(http_server_requests_seconds_count[30d]))
    ) / 0.001
```

**Method 2: Use Grafana Stat Panel with Correct Time Range**
```promql
# Set time range to exactly 30 days from now
# Use instant query, not range query
1 - (
  sum(increase(http_server_requests_seconds_count{status=~"5.."}[30d]))
  /
  sum(increase(http_server_requests_seconds_count[30d]))
) / 0.001
```

**Key Lesson:** Always validate SLO calculations manually during incidents!
</details>

---

## ✅ Steps 7-8 Complete

**What We Covered:**
- Complete Prometheus setup (Service, ServiceMonitor, scraping configuration)
- Spring Boot metrics best practices (histogram buckets, SLO tags)
- RED (Rate, Errors, Duration) and USE (Utilization, Saturation, Errors) metrics
- Prometheus recording rules and alert rules
- Production-ready Grafana dashboard with multiple panels
- Alert notification channels (Slack, Email, PagerDuty)
- SLO tracking and error budget calculations
- **Checkpoint 7:** Diagnosed survivorship bias in latency metrics
- **Checkpoint 8:** Fixed error budget calculation with rolling windows

**Progress:** 8/12 steps complete (67%)

**Next Steps (9-10):**
- Message queue health & metrics (RabbitMQ/Kafka)
- Custom endpoints for business operations

**Type "continue" to proceed to Steps 9-10** 🚀

---

## Step 9: Message Queue Health & Metrics (RabbitMQ Edition)

### 9.1 Why Message Queues Need Special Monitoring

**Problem:** Message queues fail silently:
- **Consumer lag** builds up → patients don't receive notifications
- **Dead letter queues** fill up → lost messages
- **Connection failures** → messages pile up unprocessed

**Observability Requirements:**
1. **Health:** Is the broker reachable?
2. **Producer Metrics:** Message send rate, failures
3. **Consumer Metrics:** Processing rate, lag, retries
4. **Queue Metrics:** Depth, DLQ size, age of oldest message

### 9.2 RabbitMQ Health Indicator (Production-Grade)

**Enhanced Health Check with Detailed Diagnostics:**

```java
package com.healthcare.patient.health;

import com.rabbitmq.client.Channel;
import org.springframework.amqp.rabbit.connection.Connection;
import org.springframework.amqp.rabbit.connection.ConnectionFactory;
import org.springframework.amqp.rabbit.core.RabbitAdmin;
import org.springframework.boot.actuate.health.Health;
import org.springframework.boot.actuate.health.HealthIndicator;
import org.springframework.stereotype.Component;

import java.util.Properties;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.TimeUnit;

@Component
public class RabbitMQHealthIndicator implements HealthIndicator {
    
    private final ConnectionFactory connectionFactory;
    private final RabbitAdmin rabbitAdmin;
    
    public RabbitMQHealthIndicator(ConnectionFactory connectionFactory,
                                   RabbitAdmin rabbitAdmin) {
        this.connectionFactory = connectionFactory;
        this.rabbitAdmin = rabbitAdmin;
    }
    
    @Override
    public Health health() {
        try {
            // Timeout health check (2s max)
            CompletableFuture<Health> future = CompletableFuture.supplyAsync(() -> 
                checkRabbitMQHealth()
            );
            return future.get(2, TimeUnit.SECONDS);
            
        } catch (Exception e) {
            return Health.down()
                .withDetail("error", "Health check timeout or failure")
                .withDetail("message", e.getMessage())
                .build();
        }
    }
    
    private Health checkRabbitMQHealth() {
        try (Connection connection = connectionFactory.createConnection();
             Channel channel = connection.createChannel(false)) {
            
            // Check critical queues exist and are accessible
            Properties appointmentQueue = rabbitAdmin.getQueueProperties("appointment.events");
            Properties notificationQueue = rabbitAdmin.getQueueProperties("notification.events");
            Properties dlq = rabbitAdmin.getQueueProperties("appointment.events.dlq");
            
            if (appointmentQueue == null || notificationQueue == null) {
                return Health.down()
                    .withDetail("error", "Critical queues missing")
                    .build();
            }
            
            // Get queue metrics
            int appointmentMessages = (Integer) appointmentQueue.get("QUEUE_MESSAGE_COUNT");
            int appointmentConsumers = (Integer) appointmentQueue.get("QUEUE_CONSUMER_COUNT");
            int dlqMessages = dlq != null ? (Integer) dlq.get("QUEUE_MESSAGE_COUNT") : 0;
            
            // Health status based on queue state
            Health.Builder builder = Health.up();
            
            // Warning: No consumers
            if (appointmentConsumers == 0) {
                builder.withDetail("warning", "No active consumers on appointment.events");
            }
            
            // Warning: Messages piling up
            if (appointmentMessages > 10000) {
                builder.withDetail("warning", 
                    "High queue depth: " + appointmentMessages + " messages");
            }
            
            // Critical: Dead letter queue growing
            if (dlqMessages > 100) {
                return Health.down()
                    .withDetail("error", "Dead letter queue has " + dlqMessages + " messages")
                    .withDetail("action", "Investigate failed messages")
                    .build();
            }
            
            return builder
                .withDetail("broker", "RabbitMQ")
                .withDetail("queues", Map.of(
                    "appointment.events", Map.of(
                        "messages", appointmentMessages,
                        "consumers", appointmentConsumers
                    ),
                    "notification.events", Map.of(
                        "messages", notificationQueue.get("QUEUE_MESSAGE_COUNT"),
                        "consumers", notificationQueue.get("QUEUE_CONSUMER_COUNT")
                    ),
                    "dlq.messages", dlqMessages
                ))
                .build();
                
        } catch (Exception e) {
            return Health.down()
                .withDetail("error", "RabbitMQ connection failed")
                .withDetail("message", e.getMessage())
                .build();
        }
    }
}
```

### 9.3 RabbitMQ Metrics with Micrometer

**Producer Metrics:**

```java
package com.healthcare.patient.messaging;

import io.micrometer.core.instrument.Counter;
import io.micrometer.core.instrument.MeterRegistry;
import io.micrometer.core.instrument.Timer;
import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.stereotype.Service;

@Service
public class AppointmentEventPublisher {
    
    private final RabbitTemplate rabbitTemplate;
    private final Counter messagesSent;
    private final Counter messagesFailed;
    private final Timer messageSendTime;
    
    public AppointmentEventPublisher(RabbitTemplate rabbitTemplate,
                                     MeterRegistry registry) {
        this.rabbitTemplate = rabbitTemplate;
        
        this.messagesSent = Counter.builder("rabbitmq.messages.sent")
            .description("Messages successfully sent to RabbitMQ")
            .tag("queue", "appointment.events")
            .register(registry);
        
        this.messagesFailed = Counter.builder("rabbitmq.messages.failed")
            .description("Failed message sends")
            .tag("queue", "appointment.events")
            .register(registry);
        
        this.messageSendTime = Timer.builder("rabbitmq.send.time")
            .description("Time to send message to RabbitMQ")
            .register(registry);
    }
    
    public void publishAppointmentCreated(AppointmentCreatedEvent event) {
        messageSendTime.record(() -> {
            try {
                rabbitTemplate.convertAndSend(
                    "appointment.exchange",
                    "appointment.created",
                    event
                );
                messagesSent.increment();
                
            } catch (Exception e) {
                messagesFailed.increment();
                throw new MessagePublishException("Failed to publish event", e);
            }
        });
    }
}
```

**Consumer Metrics:**

```java
package com.healthcare.patient.messaging;

import io.micrometer.core.instrument.Counter;
import io.micrometer.core.instrument.MeterRegistry;
import io.micrometer.core.instrument.Timer;
import org.springframework.amqp.rabbit.annotation.RabbitListener;
import org.springframework.stereotype.Component;

@Component
public class AppointmentEventConsumer {
    
    private final Counter messagesReceived;
    private final Counter messagesProcessed;
    private final Counter messagesFailed;
    private final Timer messageProcessingTime;
    
    public AppointmentEventConsumer(MeterRegistry registry) {
        this.messagesReceived = Counter.builder("rabbitmq.messages.received")
            .description("Messages received from RabbitMQ")
            .tag("queue", "appointment.events")
            .register(registry);
        
        this.messagesProcessed = Counter.builder("rabbitmq.messages.processed")
            .description("Messages successfully processed")
            .tag("queue", "appointment.events")
            .register(registry);
        
        this.messagesFailed = Counter.builder("rabbitmq.messages.processing.failed")
            .description("Messages that failed processing")
            .tag("queue", "appointment.events")
            .register(registry);
        
        this.messageProcessingTime = Timer.builder("rabbitmq.processing.time")
            .description("Time to process message")
            .tag("queue", "appointment.events")
            .register(registry);
    }
    
    @RabbitListener(queues = "appointment.events")
    public void handleAppointmentEvent(AppointmentCreatedEvent event) {
        messagesReceived.increment();
        
        messageProcessingTime.record(() -> {
            try {
                // Process event (send notification, update cache, etc.)
                processEvent(event);
                messagesProcessed.increment();
                
            } catch (Exception e) {
                messagesFailed.increment();
                throw e;  // Requeue for retry
            }
        });
    }
    
    private void processEvent(AppointmentCreatedEvent event) {
        // Business logic...
    }
}
```

### 9.4 Consumer Lag Monitoring

**Problem:** Messages arriving faster than processing → lag grows.

**Custom Gauge for Queue Depth:**

```java
package com.healthcare.patient.metrics;

import io.micrometer.core.instrument.Gauge;
import io.micrometer.core.instrument.MeterRegistry;
import org.springframework.amqp.rabbit.core.RabbitAdmin;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import java.util.Properties;
import java.util.concurrent.atomic.AtomicInteger;

@Component
public class RabbitMQMetricsCollector {
    
    private final RabbitAdmin rabbitAdmin;
    private final AtomicInteger appointmentQueueDepth = new AtomicInteger(0);
    private final AtomicInteger dlqDepth = new AtomicInteger(0);
    
    public RabbitMQMetricsCollector(RabbitAdmin rabbitAdmin,
                                    MeterRegistry registry) {
        this.rabbitAdmin = rabbitAdmin;
        
        // Register gauges
        Gauge.builder("rabbitmq.queue.depth", 
                appointmentQueueDepth, AtomicInteger::get)
            .description("Number of messages in queue")
            .tag("queue", "appointment.events")
            .register(registry);
        
        Gauge.builder("rabbitmq.dlq.depth", 
                dlqDepth, AtomicInteger::get)
            .description("Number of messages in dead letter queue")
            .tag("queue", "appointment.events.dlq")
            .register(registry);
    }
    
    @Scheduled(fixedRate = 10000)  // Update every 10 seconds
    public void updateQueueMetrics() {
        try {
            Properties queueProps = rabbitAdmin.getQueueProperties("appointment.events");
            Properties dlqProps = rabbitAdmin.getQueueProperties("appointment.events.dlq");
            
            if (queueProps != null) {
                appointmentQueueDepth.set(
                    (Integer) queueProps.get("QUEUE_MESSAGE_COUNT")
                );
            }
            
            if (dlqProps != null) {
                dlqDepth.set(
                    (Integer) dlqProps.get("QUEUE_MESSAGE_COUNT")
                );
            }
            
        } catch (Exception e) {
            // Queue might not exist yet, ignore
        }
    }
}
```

### 9.5 Circuit Breaker Integration with Resilience4j

**Why?** If RabbitMQ is down, don't keep trying → fail fast and return errors.

**Dependencies:**

```xml
<dependency>
    <groupId>org.springframework.cloud</groupId>
    <artifactId>spring-cloud-starter-circuitbreaker-resilience4j</artifactId>
</dependency>
<dependency>
    <groupId>io.github.resilience4j</groupId>
    <artifactId>resilience4j-micrometer</artifactId>
</dependency>
```

**Configuration:**

```yaml
# application.yml
resilience4j:
  circuitbreaker:
    instances:
      rabbitmq:
        sliding-window-size: 100
        failure-rate-threshold: 50  # Open circuit if >50% failures
        wait-duration-in-open-state: 30s
        permitted-number-of-calls-in-half-open-state: 10
        automatic-transition-from-open-to-half-open-enabled: true
        
management:
  metrics:
    tags:
      application: ${spring.application.name}
    export:
      prometheus:
        enabled: true
```

**Circuit Breaker Wrapped Publisher:**

```java
package com.healthcare.patient.messaging;

import io.github.resilience4j.circuitbreaker.annotation.CircuitBreaker;
import org.springframework.stereotype.Service;

@Service
public class ResilientAppointmentPublisher {
    
    private final AppointmentEventPublisher publisher;
    
    public ResilientAppointmentPublisher(AppointmentEventPublisher publisher) {
        this.publisher = publisher;
    }
    
    @CircuitBreaker(name = "rabbitmq", fallbackMethod = "publishFallback")
    public void publishAppointmentCreated(AppointmentCreatedEvent event) {
        publisher.publishAppointmentCreated(event);
    }
    
    private void publishFallback(AppointmentCreatedEvent event, Exception e) {
        // Fallback: Store event in database for later retry
        log.error("RabbitMQ circuit breaker open, storing event for retry", e);
        eventRepository.save(new FailedEvent(event, LocalDateTime.now()));
    }
}
```

**Circuit Breaker Metrics (auto-exported by Resilience4j):**

```promql
# Circuit breaker state (0=closed, 1=open, 2=half_open)
resilience4j_circuitbreaker_state{name="rabbitmq"}

# Failure rate
rate(resilience4j_circuitbreaker_failure_rate{name="rabbitmq"}[5m])

# Calls allowed/rejected
resilience4j_circuitbreaker_calls{name="rabbitmq",kind="successful"}
resilience4j_circuitbreaker_calls{name="rabbitmq",kind="failed"}
```

### 9.6 Dead Letter Queue Monitoring & Alerts

**Prometheus Alert for DLQ Growth:**

```yaml
# prometheus-rules.yml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: rabbitmq-alerts
  namespace: healthcare
spec:
  groups:
  - name: rabbitmq.dlq
    interval: 30s
    rules:
    - alert: DeadLetterQueueGrowing
      expr: |
        rabbitmq_dlq_depth{queue="appointment.events.dlq"} > 100
      for: 5m
      labels:
        severity: critical
        team: healthcare-platform
      annotations:
        summary: "Dead letter queue has {{ $value }} messages"
        description: "Messages are failing processing and going to DLQ"
        runbook: "https://wiki.example.com/runbooks/rabbitmq-dlq"
    
    - alert: NoRabbitMQConsumers
      expr: |
        rabbitmq_queue_consumers{queue="appointment.events"} == 0
      for: 2m
      labels:
        severity: warning
      annotations:
        summary: "No consumers on {{ $labels.queue }}"
        description: "Messages will pile up without consumers"
    
    - alert: RabbitMQHighLag
      expr: |
        rabbitmq_queue_depth{queue="appointment.events"} > 10000
      for: 10m
      labels:
        severity: warning
      annotations:
        summary: "Queue depth is {{ $value }} messages"
        description: "Consumer lag detected, messages piling up"
```

### 9.7 Checkpoint Question 9

**Scenario:** Your appointment notification service uses RabbitMQ. After a deployment, patients report not receiving email reminders. The pod shows healthy, and RabbitMQ connection is UP. However, you notice the DLQ has 5,000 messages.

**Question:** How would you diagnose this using Actuator metrics? What PromQL queries would help?

<details>
<summary><b>Answer</b></summary>

**Diagnosis Steps:**

**Step 1: Check Health Endpoint**
```bash
curl http://patient-service:8080/actuator/health/readiness
```

**Response shows the issue:**
```json
{
  "status": "UP",
  "components": {
    "rabbit": {
      "status": "DOWN",
      "details": {
        "error": "Dead letter queue has 5000 messages",
        "action": "Investigate failed messages"
      }
    }
  }
}
```

**Step 2: Check Processing Metrics in Prometheus**

```promql
# Messages received vs processed (should be equal)
rate(rabbitmq_messages_received_total[5m])
rate(rabbitmq_messages_processed_total[5m])

# Gap indicates processing failures
rate(rabbitmq_messages_received_total[5m]) 
  - rate(rabbitmq_messages_processed_total[5m])

# Check failure rate
rate(rabbitmq_messages_processing_failed_total[5m])

# DLQ depth over time
rabbitmq_dlq_depth{queue="appointment.events.dlq"}
```

**Step 3: Grafana Dashboard Query Results**
```
Messages Received: 100 msg/sec
Messages Processed: 0 msg/sec  ❌ NO PROCESSING!
Messages Failed: 100 msg/sec
DLQ Depth: 5,000 messages (and growing)
```

**Root Cause Analysis:**

**Check 1: Consumer running?**
```promql
rabbitmq_queue_consumers{queue="appointment.events"}
# Result: 3 consumers ✅ Consumers exist
```

**Check 2: Processing time spiking?**
```promql
histogram_quantile(0.95, 
  rate(rabbitmq_processing_time_seconds_bucket[5m])
)
# Result: 0.05s (50ms) ✅ Fast processing
```

**Check 3: What error is causing failures?**
```bash
# Check application logs
kubectl logs -f patient-service-abc123 | grep "ERROR"
```

**Logs reveal:**
```
ERROR: Failed to send email: SMTPConnectionException: 
  Could not connect to smtp.gmail.com:587
```

**Root Cause:** SMTP server credentials changed in deployment, but Kubernetes Secret not updated!

**Fix:**
```bash
# Update secret
kubectl create secret generic smtp-credentials \
  --from-literal=username=new-user@example.com \
  --from-literal=password=new-password \
  --dry-run=client -o yaml | kubectl apply -f -

# Restart pods to pick up new secret
kubectl rollout restart deployment patient-service
```

**Step 4: Drain DLQ (after fix)**
```bash
# Move messages from DLQ back to main queue for reprocessing
kubectl exec -it rabbitmq-0 -- rabbitmqadmin shovel create \
  name=drain-dlq \
  src-queue=appointment.events.dlq \
  dest-queue=appointment.events
```

**Prevention: Better Health Check**

Enhanced health check that fails if DLQ > threshold:
```java
if (dlqMessages > 100) {
    return Health.down()
        .withDetail("error", "Dead letter queue has " + dlqMessages)
        .build();
}
```

**Result:** Kubernetes marks pod as NOT ready → stops routing traffic → alerts fire.

**Key Metrics for Message Queue Monitoring:**
1. **Consumer Lag:** Queue depth over time
2. **Processing Rate:** Messages/sec processed
3. **Error Rate:** Failed messages/sec
4. **DLQ Depth:** Dead letter queue size
5. **Circuit Breaker State:** Open/closed status
</details>

---

## Step 10: Custom Actuator Endpoints for Business Operations

### 10.1 Why Create Custom Endpoints?

**Built-in endpoints** cover infrastructure (health, metrics).  
**Custom endpoints** expose business-specific operations:
- Manually trigger background jobs
- View application-specific diagnostics
- Perform admin operations (clear cache, refresh config)

### 10.2 Custom Endpoint Anatomy

**Core Annotations:**

```java
@Endpoint(id = "customName")        // Creates /actuator/customName
@ReadOperation                       // HTTP GET
@WriteOperation                      // HTTP POST
@DeleteOperation                     // HTTP DELETE
@Selector                           // Path parameter: /actuator/custom/{id}
```

### 10.3 Example 1: Patient Admission Rate Endpoint

**Business Requirement:** Hospital administrators need to see real-time admission rates by department.

```java
package com.healthcare.patient.actuator;

import org.springframework.boot.actuate.endpoint.annotation.Endpoint;
import org.springframework.boot.actuate.endpoint.annotation.ReadOperation;
import org.springframework.boot.actuate.endpoint.annotation.Selector;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.Map;

@Component
@Endpoint(id = "admissions")
public class AdmissionRateEndpoint {
    
    private final PatientRepository patientRepository;
    
    public AdmissionRateEndpoint(PatientRepository patientRepository) {
        this.patientRepository = patientRepository;
    }
    
    @ReadOperation
    public Map<String, Object> getAdmissionRates() {
        LocalDateTime now = LocalDateTime.now();
        LocalDateTime last24h = now.minusHours(24);
        LocalDateTime last7d = now.minusDays(7);
        
        Map<String, Object> rates = new HashMap<>();
        rates.put("timestamp", now);
        rates.put("last24Hours", calculateRates(last24h, now));
        rates.put("last7Days", calculateRates(last7d, now));
        rates.put("currentOccupancy", getCurrentOccupancy());
        
        return rates;
    }
    
    @ReadOperation
    public Map<String, Object> getAdmissionsByDepartment(@Selector String department) {
        LocalDateTime now = LocalDateTime.now();
        LocalDateTime last24h = now.minusHours(24);
        
        long admissions = patientRepository.countAdmissionsByDepartment(
            department, last24h, now
        );
        
        return Map.of(
            "department", department,
            "admissions24h", admissions,
            "averagePerHour", admissions / 24.0
        );
    }
    
    private Map<String, Object> calculateRates(LocalDateTime start, LocalDateTime end) {
        Map<String, Long> byDepartment = patientRepository
            .countAdmissionsByDepartmentGrouped(start, end);
        
        return Map.of(
            "total", byDepartment.values().stream().mapToLong(Long::longValue).sum(),
            "byDepartment", byDepartment
        );
    }
    
    private Map<String, Integer> getCurrentOccupancy() {
        return Map.of(
            "totalBeds", 500,
            "occupiedBeds", patientRepository.countCurrentlyAdmitted(),
            "availableBeds", 500 - patientRepository.countCurrentlyAdmitted()
        );
    }
}
```

**Configuration:**

```yaml
# application.yml
management:
  endpoints:
    web:
      exposure:
        include: health,info,metrics,prometheus,admissions  # Expose custom endpoint
```

**Usage:**

```bash
# Get all admission rates
curl http://patient-service:8080/actuator/admissions

# Response
{
  "timestamp": "2026-01-14T15:30:00",
  "last24Hours": {
    "total": 42,
    "byDepartment": {
      "cardiology": 15,
      "neurology": 12,
      "emergency": 15
    }
  },
  "last7Days": {
    "total": 320,
    "byDepartment": {
      "cardiology": 110,
      "neurology": 85,
      "emergency": 125
    }
  },
  "currentOccupancy": {
    "totalBeds": 500,
    "occupiedBeds": 387,
    "availableBeds": 113
  }
}

# Get specific department
curl http://patient-service:8080/actuator/admissions/cardiology

# Response
{
  "department": "cardiology",
  "admissions24h": 15,
  "averagePerHour": 0.625
}
```

### 10.4 Example 2: Critical Alerts Endpoint

**Business Requirement:** Operations team needs to see active critical alerts.

```java
package com.healthcare.patient.actuator;

import org.springframework.boot.actuate.endpoint.annotation.*;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;

@Component
@Endpoint(id = "alerts")
public class CriticalAlertsEndpoint {
    
    private final Map<String, Alert> activeAlerts = new ConcurrentHashMap<>();
    
    @ReadOperation
    public Map<String, Object> getActiveAlerts() {
        List<Alert> critical = activeAlerts.values().stream()
            .filter(a -> a.getSeverity() == AlertSeverity.CRITICAL)
            .sorted(Comparator.comparing(Alert::getTimestamp).reversed())
            .toList();
        
        List<Alert> warning = activeAlerts.values().stream()
            .filter(a -> a.getSeverity() == AlertSeverity.WARNING)
            .sorted(Comparator.comparing(Alert::getTimestamp).reversed())
            .toList();
        
        return Map.of(
            "summary", Map.of(
                "total", activeAlerts.size(),
                "critical", critical.size(),
                "warning", warning.size()
            ),
            "alerts", Map.of(
                "critical", critical,
                "warning", warning
            )
        );
    }
    
    @ReadOperation
    public Alert getAlert(@Selector String alertId) {
        Alert alert = activeAlerts.get(alertId);
        if (alert == null) {
            throw new AlertNotFoundException("Alert not found: " + alertId);
        }
        return alert;
    }
    
    @WriteOperation
    public Map<String, Object> acknowledgeAlert(@Selector String alertId,
                                                 String acknowledgedBy) {
        Alert alert = activeAlerts.get(alertId);
        if (alert == null) {
            throw new AlertNotFoundException("Alert not found: " + alertId);
        }
        
        alert.setAcknowledged(true);
        alert.setAcknowledgedBy(acknowledgedBy);
        alert.setAcknowledgedAt(LocalDateTime.now());
        
        return Map.of(
            "alertId", alertId,
            "acknowledged", true,
            "acknowledgedBy", acknowledgedBy
        );
    }
    
    @DeleteOperation
    public Map<String, Object> clearAlert(@Selector String alertId) {
        Alert removed = activeAlerts.remove(alertId);
        if (removed == null) {
            throw new AlertNotFoundException("Alert not found: " + alertId);
        }
        
        return Map.of(
            "alertId", alertId,
            "cleared", true,
            "clearedAt", LocalDateTime.now()
        );
    }
    
    // Called by application code to register alerts
    public void registerAlert(String id, String message, AlertSeverity severity) {
        activeAlerts.put(id, new Alert(id, message, severity, LocalDateTime.now()));
    }
    
    public static class Alert {
        private String id;
        private String message;
        private AlertSeverity severity;
        private LocalDateTime timestamp;
        private boolean acknowledged;
        private String acknowledgedBy;
        private LocalDateTime acknowledgedAt;
        
        // Constructor, getters, setters...
    }
    
    public enum AlertSeverity {
        CRITICAL, WARNING, INFO
    }
}
```

**Usage:**

```bash
# View all alerts
curl http://patient-service:8080/actuator/alerts

# Response
{
  "summary": {
    "total": 5,
    "critical": 2,
    "warning": 3
  },
  "alerts": {
    "critical": [
      {
        "id": "db-connection-pool-exhausted",
        "message": "Database connection pool at 100%",
        "severity": "CRITICAL",
        "timestamp": "2026-01-14T15:25:00",
        "acknowledged": false
      }
    ],
    "warning": [...]
  }
}

# Acknowledge an alert
curl -X POST http://patient-service:8080/actuator/alerts/db-connection-pool-exhausted \
  -H "Content-Type: application/json" \
  -d '{"acknowledgedBy":"jane.doe@example.com"}'

# Clear an alert
curl -X DELETE http://patient-service:8080/actuator/alerts/db-connection-pool-exhausted
```

### 10.5 Example 3: Database Connection Pool Inspector

**Business Requirement:** DBAs need real-time visibility into connection pool health.

```java
package com.healthcare.patient.actuator;

import com.zaxxer.hikari.HikariDataSource;
import com.zaxxer.hikari.HikariPoolMXBean;
import org.springframework.boot.actuate.endpoint.annotation.Endpoint;
import org.springframework.boot.actuate.endpoint.annotation.ReadOperation;
import org.springframework.boot.actuate.endpoint.annotation.WriteOperation;
import org.springframework.stereotype.Component;

import javax.sql.DataSource;
import java.util.HashMap;
import java.util.Map;

@Component
@Endpoint(id = "dbpool")
public class DatabasePoolEndpoint {
    
    private final HikariDataSource dataSource;
    
    public DatabasePoolEndpoint(DataSource dataSource) {
        this.dataSource = (HikariDataSource) dataSource;
    }
    
    @ReadOperation
    public Map<String, Object> getPoolStatus() {
        HikariPoolMXBean pool = dataSource.getHikariPoolMXBean();
        
        Map<String, Object> status = new HashMap<>();
        status.put("activeConnections", pool.getActiveConnections());
        status.put("idleConnections", pool.getIdleConnections());
        status.put("totalConnections", pool.getTotalConnections());
        status.put("threadsAwaitingConnection", pool.getThreadsAwaitingConnection());
        status.put("maxPoolSize", dataSource.getMaximumPoolSize());
        status.put("minIdle", dataSource.getMinimumIdle());
        
        // Calculate health metrics
        int total = pool.getTotalConnections();
        int active = pool.getActiveConnections();
        double utilization = (active * 100.0) / dataSource.getMaximumPoolSize();
        
        status.put("utilization", String.format("%.2f%%", utilization));
        status.put("health", determineHealth(utilization, pool.getThreadsAwaitingConnection()));
        
        return status;
    }
    
    @WriteOperation
    public Map<String, Object> evictIdleConnections() {
        HikariPoolMXBean pool = dataSource.getHikariPoolMXBean();
        int idleBefore = pool.getIdleConnections();
        
        dataSource.getHikariPoolMXBean().softEvictConnections();
        
        int idleAfter = pool.getIdleConnections();
        
        return Map.of(
            "idleConnectionsBefore", idleBefore,
            "idleConnectionsAfter", idleAfter,
            "connectionsEvicted", idleBefore - idleAfter
        );
    }
    
    private String determineHealth(double utilization, int waiting) {
        if (utilization > 90 || waiting > 10) {
            return "CRITICAL - Pool exhausted";
        } else if (utilization > 75 || waiting > 5) {
            return "WARNING - High utilization";
        } else {
            return "HEALTHY";
        }
    }
}
```

**Usage:**

```bash
# Check pool status
curl http://patient-service:8080/actuator/dbpool

# Response
{
  "activeConnections": 15,
  "idleConnections": 5,
  "totalConnections": 20,
  "threadsAwaitingConnection": 2,
  "maxPoolSize": 20,
  "minIdle": 5,
  "utilization": "75.00%",
  "health": "WARNING - High utilization"
}

# Evict idle connections
curl -X POST http://patient-service:8080/actuator/dbpool

# Response
{
  "idleConnectionsBefore": 5,
  "idleConnectionsAfter": 2,
  "connectionsEvicted": 3
}
```

### 10.6 Example 4: S3 Storage Health Endpoint

**Business Requirement:** Monitor AWS S3 connectivity and storage usage for medical images.

```java
package com.healthcare.patient.actuator;

import org.springframework.boot.actuate.endpoint.annotation.Endpoint;
import org.springframework.boot.actuate.endpoint.annotation.ReadOperation;
import org.springframework.stereotype.Component;
import software.amazon.awssdk.services.s3.S3Client;
import software.amazon.awssdk.services.s3.model.*;

import java.util.HashMap;
import java.util.Map;

@Component
@Endpoint(id = "s3storage")
public class S3StorageEndpoint {
    
    private final S3Client s3Client;
    private final String bucketName = "patient-medical-images";
    
    public S3StorageEndpoint(S3Client s3Client) {
        this.s3Client = s3Client;
    }
    
    @ReadOperation
    public Map<String, Object> getStorageStatus() {
        try {
            // Check bucket accessibility
            HeadBucketRequest headRequest = HeadBucketRequest.builder()
                .bucket(bucketName)
                .build();
            s3Client.headBucket(headRequest);
            
            // Get bucket metrics
            ListObjectsV2Request listRequest = ListObjectsV2Request.builder()
                .bucket(bucketName)
                .maxKeys(1000)
                .build();
            ListObjectsV2Response response = s3Client.listObjectsV2(listRequest);
            
            long totalSize = response.contents().stream()
                .mapToLong(S3Object::size)
                .sum();
            
            Map<String, Object> status = new HashMap<>();
            status.put("bucket", bucketName);
            status.put("accessible", true);
            status.put("objectCount", response.keyCount());
            status.put("totalSize", formatBytes(totalSize));
            status.put("region", s3Client.serviceClientConfiguration().region().toString());
            status.put("health", "UP");
            
            return status;
            
        } catch (Exception e) {
            return Map.of(
                "bucket", bucketName,
                "accessible", false,
                "health", "DOWN",
                "error", e.getMessage()
            );
        }
    }
    
    private String formatBytes(long bytes) {
        if (bytes < 1024) return bytes + " B";
        int exp = (int) (Math.log(bytes) / Math.log(1024));
        char pre = "KMGTPE".charAt(exp - 1);
        return String.format("%.2f %sB", bytes / Math.pow(1024, exp), pre);
    }
}
```

### 10.7 Security for Custom Endpoints

**Best Practice:** Secure custom endpoints like built-in ones.

```java
@Configuration
public class ActuatorSecurityConfig {
    
    @Bean
    public SecurityFilterChain actuatorSecurity(HttpSecurity http) throws Exception {
        http
            .securityMatcher(EndpointRequest.toAnyEndpoint())
            .authorizeHttpRequests(auth -> auth
                // Public endpoints
                .requestMatchers(EndpointRequest.to("health", "info"))
                    .permitAll()
                
                // Read-only access for monitoring team
                .requestMatchers(EndpointRequest.to(
                    "admissions", "dbpool", "s3storage"
                ))
                    .hasRole("MONITOR")
                
                // Write operations require admin
                .requestMatchers(request -> 
                    request.getMethod().equals("POST") || 
                    request.getMethod().equals("DELETE")
                )
                    .hasRole("ADMIN")
                
                .anyRequest().hasRole("ADMIN")
            )
            .httpBasic(Customizer.withDefaults());
        
        return http.build();
    }
}
```

### 10.8 Checkpoint Question 10

**Scenario:** You create a custom `/actuator/cache-clear` endpoint that flushes Redis cache. It's exposed without authentication. A developer accidentally hits it in production via a cURL command, clearing all patient data cache. The service experiences a spike in database load and becomes unresponsive.

**Question:** How would you prevent this? What are the security layers needed?

<details>
<summary><b>Answer</b></summary>

**Multi-Layer Security Strategy:**

**Layer 1: Spring Security (Application Level)**

```java
@Configuration
public class ActuatorSecurityConfig {
    
    @Bean
    public SecurityFilterChain actuatorSecurity(HttpSecurity http) throws Exception {
        http
            .securityMatcher(EndpointRequest.toAnyEndpoint())
            .authorizeHttpRequests(auth -> auth
                .requestMatchers(EndpointRequest.to("health", "info", "prometheus"))
                    .permitAll()
                
                // Dangerous operations require ADMIN role
                .requestMatchers(request -> 
                    EndpointRequest.to("cache-clear").matches(request) &&
                    request.getMethod().equals("POST")
                )
                    .hasRole("ADMIN")  // ✅ Require authentication
                
                .anyRequest().authenticated()
            )
            .httpBasic(Customizer.withDefaults());
        
        return http.build();
    }
}
```

**Layer 2: Audit Logging**

```java
@Component
@Endpoint(id = "cache-clear")
public class CacheClearEndpoint {
    
    private final CacheManager cacheManager;
    private final AuditLogger auditLogger;
    
    @WriteOperation
    public Map<String, Object> clearCache(
            @Selector String cacheName,
            Authentication authentication) {  // Inject security context
        
        // Log who performed the action
        auditLogger.log(
            "CACHE_CLEAR",
            Map.of(
                "cacheName", cacheName,
                "user", authentication.getName(),
                "timestamp", LocalDateTime.now(),
                "ipAddress", getCurrentIpAddress()
            )
        );
        
        // Confirm before clearing
        if (!cacheName.equals("confirm")) {
            return Map.of(
                "error", "Must pass 'confirm' to proceed",
                "hint", "POST /actuator/cache-clear/confirm"
            );
        }
        
        // Clear cache
        cacheManager.getCacheNames().forEach(name -> 
            cacheManager.getCache(name).clear()
        );
        
        return Map.of(
            "cleared", true,
            "caches", cacheManager.getCacheNames()
        );
    }
}
```

**Layer 3: Rate Limiting**

```java
@Component
public class CacheClearRateLimiter {
    
    private final Map<String, LocalDateTime> lastClearTime = new ConcurrentHashMap<>();
    private final Duration cooldown = Duration.ofMinutes(5);
    
    public void checkRateLimit(String user) {
        LocalDateTime lastClear = lastClearTime.get(user);
        
        if (lastClear != null && 
            Duration.between(lastClear, LocalDateTime.now()).compareTo(cooldown) < 0) {
            throw new RateLimitException(
                "Cache clear cooldown active. Wait " + cooldown.toMinutes() + " minutes"
            );
        }
        
        lastClearTime.put(user, LocalDateTime.now());
    }
}
```

**Layer 4: Kubernetes NetworkPolicy**

```yaml
# Only allow internal admin tools to access write endpoints
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: patient-service-actuator-write
spec:
  podSelector:
    matchLabels:
      app: patient-service
  policyTypes:
  - Ingress
  ingress:
  # Allow Prometheus scraping (read-only)
  - from:
    - podSelector:
        matchLabels:
          app: prometheus
    ports:
    - port: 8080
      protocol: TCP
  
  # Allow admin tool (for write operations)
  - from:
    - podSelector:
        matchLabels:
          app: admin-portal
    ports:
    - port: 8080
      protocol: TCP
```

**Layer 5: Separate Management Port**

```yaml
# application.yml
server:
  port: 8080  # Application traffic

management:
  server:
    port: 9090  # Management endpoints on different port
  endpoints:
    web:
      base-path: /actuator
```

**Kubernetes Service (expose management port only internally):**

```yaml
apiVersion: v1
kind: Service
metadata:
  name: patient-service
spec:
  ports:
  - name: http
    port: 80
    targetPort: 8080  # Public traffic
  - name: management
    port: 9090
    targetPort: 9090  # Internal only
  clusterIP: 10.0.1.50  # No external load balancer
```

**Layer 6: Confirmation Token**

```java
@WriteOperation
public Map<String, Object> clearCache(
        String cacheName,
        String confirmationToken) {
    
    // Generate token: echo -n "cache-clear-$(date +%Y%m%d)" | sha256sum
    String expectedToken = generateDailyToken();
    
    if (!confirmationToken.equals(expectedToken)) {
        return Map.of(
            "error", "Invalid confirmation token",
            "hint", "Contact ops team for daily token"
        );
    }
    
    // Proceed with cache clear...
}
```

**Prevention Checklist:**
- ✅ Authentication required (Spring Security)
- ✅ Authorization (ROLE_ADMIN only)
- ✅ Audit logging (who, what, when)
- ✅ Rate limiting (cooldown period)
- ✅ Network policy (internal access only)
- ✅ Separate management port
- ✅ Confirmation token for dangerous operations
- ✅ Read-only by default (POST/DELETE require extra perms)

**Result:** Multi-layered defense prevents accidental or malicious cache clearing.
</details>

---

## ✅ Steps 9-10 Complete

**What We Covered:**
- RabbitMQ health indicators with detailed diagnostics
- Producer and consumer metrics with Micrometer
- Consumer lag monitoring with gauges
- Circuit breaker integration (Resilience4j)
- Dead letter queue monitoring and alerts
- Custom Actuator endpoints (admissions, alerts, dbpool, S3 storage)
- Security best practices for custom endpoints
- **Checkpoint 9:** Diagnosed DLQ message failures
- **Checkpoint 10:** Secured dangerous cache-clear endpoint

**Progress:** 10/12 steps complete (83%)

**Next Steps (11-12):**
- Complete VS Code implementation (end-to-end setup)
- Internal mechanics & senior engineer interview prep

**Type "continue" to proceed to Steps 11-12** 🚀

---

## Step 11: Complete VS Code Implementation - End-to-End Setup

### 11.1 Project Structure Overview

**Healthcare Patient Management Service** - Production-ready Spring Boot application with full Actuator integration.

```
patient-service/
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   └── com/
│   │   │       └── healthcare/
│   │   │           └── patient/
│   │   │               ├── PatientServiceApplication.java
│   │   │               ├── config/
│   │   │               │   ├── ActuatorSecurityConfig.java
│   │   │               │   ├── MicrometerConfig.java
│   │   │               │   └── PatientServiceProperties.java
│   │   │               ├── controller/
│   │   │               │   ├── PatientController.java
│   │   │               │   └── AppointmentController.java
│   │   │               ├── service/
│   │   │               │   ├── PatientService.java
│   │   │               │   └── AppointmentService.java
│   │   │               ├── repository/
│   │   │               │   ├── PatientRepository.java
│   │   │               │   └── AppointmentRepository.java
│   │   │               ├── health/
│   │   │               │   ├── DatabaseHealthIndicator.java
│   │   │               │   ├── RedisHealthIndicator.java
│   │   │               │   └── RabbitMQHealthIndicator.java
│   │   │               ├── actuator/
│   │   │               │   ├── AdmissionRateEndpoint.java
│   │   │               │   ├── CriticalAlertsEndpoint.java
│   │   │               │   └── DatabasePoolEndpoint.java
│   │   │               ├── messaging/
│   │   │               │   ├── AppointmentEventPublisher.java
│   │   │               │   └── AppointmentEventConsumer.java
│   │   │               └── model/
│   │   │                   ├── Patient.java
│   │   │                   └── Appointment.java
│   │   └── resources/
│   │       ├── application.yml
│   │       ├── application-kubernetes.yml
│   │       ├── application-dev.yml
│   │       └── logback-spring.xml
│   └── test/
│       └── java/
│           └── com/
│               └── healthcare/
│                   └── patient/
│                       ├── PatientServiceApplicationTests.java
│                       └── controller/
│                           ├── PatientControllerTest.java
│                           └── AppointmentControllerTest.java
├── k8s/
│   ├── deployment.yaml
│   ├── service.yaml
│   ├── configmap.yaml
│   ├── secret.yaml
│   ├── servicemonitor.yaml
│   └── prometheusrule.yaml
├── monitoring/
│   ├── grafana-dashboard.json
│   └── prometheus-alerts.yaml
├── Dockerfile
├── pom.xml
├── README.md
└── .vscode/
    ├── settings.json
    ├── launch.json
    └── tasks.json
```

### 11.2 VS Code Extensions Setup

**Required Extensions for Spring Boot Development:**

1. **Extension Pack for Java** (Microsoft)
   - Language Support for Java
   - Debugger for Java
   - Test Runner for Java
   - Maven for Java
   - Project Manager for Java

2. **Spring Boot Extension Pack** (VMware)
   - Spring Boot Tools
   - Spring Initializr
   - Spring Boot Dashboard

3. **Additional Recommended:**
   - Docker (Microsoft) - For containerization
   - Kubernetes (Microsoft) - For K8s YAML editing
   - YAML (Red Hat) - YAML syntax support
   - REST Client (Huachao Mao) - Test Actuator endpoints

**Installation via VS Code:**
```
1. Press Ctrl+Shift+X (or Cmd+Shift+X on Mac)
2. Search for "Extension Pack for Java"
3. Click "Install"
4. Search for "Spring Boot Extension Pack"
5. Click "Install"
```

### 11.3 Step-by-Step Implementation

#### **Step 1: Create Project with Spring Initializr**

**Option A: Using VS Code Command Palette**
```
1. Press Ctrl+Shift+P (Cmd+Shift+P on Mac)
2. Type "Spring Initializr: Create a Maven Project"
3. Select Spring Boot version: 3.3.0
4. Project language: Java
5. Group Id: com.healthcare
6. Artifact Id: patient-service
7. Packaging: Jar
8. Java version: 21
9. Dependencies: Select:
   - Spring Web
   - Spring Boot Actuator
   - Spring Data JPA
   - PostgreSQL Driver
   - Spring for RabbitMQ
   - Spring Data Redis
   - Spring Security
   - Prometheus (Micrometer)
   - Validation
```

**Option B: Using start.spring.io in Browser**
```
1. Go to https://start.spring.io
2. Configure as above
3. Click "Generate"
4. Extract ZIP
5. Open folder in VS Code
```

#### **Step 2: Configure `pom.xml`**

**Open `pom.xml` and verify/add dependencies:**

```xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0
         https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    
    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.3.0</version>
        <relativePath/>
    </parent>
    
    <groupId>com.healthcare</groupId>
    <artifactId>patient-service</artifactId>
    <version>1.0.0</version>
    <name>Patient Service</name>
    <description>Healthcare Patient Management Service with Actuator</description>
    
    <properties>
        <java.version>21</java.version>
    </properties>
    
    <dependencies>
        <!-- Spring Boot Starters -->
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
        </dependency>
        
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-actuator</artifactId>
        </dependency>
        
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-data-jpa</artifactId>
        </dependency>
        
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-amqp</artifactId>
        </dependency>
        
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-data-redis</artifactId>
        </dependency>
        
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-security</artifactId>
        </dependency>
        
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-validation</artifactId>
        </dependency>
        
        <!-- Micrometer for Prometheus -->
        <dependency>
            <groupId>io.micrometer</groupId>
            <artifactId>micrometer-registry-prometheus</artifactId>
        </dependency>
        
        <!-- Circuit Breaker -->
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-circuitbreaker-resilience4j</artifactId>
            <version>3.1.0</version>
        </dependency>
        
        <dependency>
            <groupId>io.github.resilience4j</groupId>
            <artifactId>resilience4j-micrometer</artifactId>
            <version>2.1.0</version>
        </dependency>
        
        <!-- Database -->
        <dependency>
            <groupId>org.postgresql</groupId>
            <artifactId>postgresql</artifactId>
            <scope>runtime</scope>
        </dependency>
        
        <!-- Lombok (optional, for cleaner code) -->
        <dependency>
            <groupId>org.projectlombok</groupId>
            <artifactId>lombok</artifactId>
            <optional>true</optional>
        </dependency>
        
        <!-- Test Dependencies -->
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-test</artifactId>
            <scope>test</scope>
        </dependency>
    </dependencies>
    
    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
                <executions>
                    <execution>
                        <goals>
                            <goal>build-info</goal>
                        </goals>
                    </execution>
                </executions>
            </plugin>
            
            <!-- Git Commit ID Plugin -->
            <plugin>
                <groupId>io.github.git-commit-id</groupId>
                <artifactId>git-commit-id-maven-plugin</artifactId>
                <version>6.0.0</version>
                <executions>
                    <execution>
                        <goals>
                            <goal>revision</goal>
                        </goals>
                    </execution>
                </executions>
                <configuration>
                    <generateGitPropertiesFile>true</generateGitPropertiesFile>
                    <failOnNoGitDirectory>false</failOnNoGitDirectory>
                </configuration>
            </plugin>
        </plugins>
    </build>
</project>
```

**In VS Code:**
1. Open `pom.xml`
2. VS Code will detect it and show "Update project configuration" notification
3. Click "Update" or press `Ctrl+Shift+P` → "Java: Force Java compilation"

#### **Step 3: Create `application.yml`**

**File:** `src/main/resources/application.yml`

```yaml
# Application Configuration
spring:
  application:
    name: patient-service
  
  profiles:
    active: dev
  
  # Database Configuration
  datasource:
    url: jdbc:postgresql://localhost:5432/patients
    username: patient_app
    password: dev_password
    driver-class-name: org.postgresql.Driver
    hikari:
      maximum-pool-size: 20
      minimum-idle: 5
      connection-timeout: 2000
      validation-timeout: 1000
  
  # JPA Configuration
  jpa:
    hibernate:
      ddl-auto: update
    show-sql: false
    properties:
      hibernate:
        format_sql: true
        dialect: org.hibernate.dialect.PostgreSQLDialect
  
  # Redis Configuration
  data:
    redis:
      host: localhost
      port: 6379
      timeout: 2000ms
  
  # RabbitMQ Configuration
  rabbitmq:
    host: localhost
    port: 5672
    username: guest
    password: guest
  
  # Graceful Shutdown
  lifecycle:
    timeout-per-shutdown-phase: 30s

# Server Configuration
server:
  port: 8080
  shutdown: graceful

# Actuator Configuration
management:
  endpoints:
    web:
      exposure:
        include: health,info,metrics,prometheus,env,configprops,loggers,admissions,alerts,dbpool
      base-path: /actuator
  
  endpoint:
    health:
      probes:
        enabled: true
      show-details: when-authorized
      show-components: when-authorized
      group:
        liveness:
          include: livenessState,ping
          show-details: always
        readiness:
          include: readinessState,db,redis,rabbit
          show-details: always
    
    env:
      show-values: when-authorized
      keys-to-sanitize:
        - password
        - secret
        - key
        - token
        - credential
  
  health:
    livenessState:
      enabled: true
    readinessState:
      enabled: true
  
  metrics:
    tags:
      application: ${spring.application.name}
      environment: ${spring.profiles.active}
    distribution:
      percentiles-histogram:
        http.server.requests: true
  
  info:
    git:
      mode: full
    build:
      enabled: true
    env:
      enabled: true

# Custom Application Properties
patient-service:
  appointments:
    max-per-day: 100
    slot-duration: 15m
    allow-overlap: false
  notifications:
    email-enabled: true
    sms-enabled: true
    reminder-advance: 48h
  cache:
    ttl: 5m
    max-size: 5000

# Info Endpoint
info:
  app:
    name: Patient Management Service
    description: Handles patient records and appointments
    team: Healthcare Platform Team
    contact:
      email: healthcare-platform@example.com
      slack: "#healthcare-alerts"

# Resilience4j Circuit Breaker
resilience4j:
  circuitbreaker:
    instances:
      rabbitmq:
        sliding-window-size: 100
        failure-rate-threshold: 50
        wait-duration-in-open-state: 30s
        permitted-number-of-calls-in-half-open-state: 10
        automatic-transition-from-open-to-half-open-enabled: true

# Logging
logging:
  level:
    root: INFO
    com.healthcare.patient: DEBUG
    org.springframework.web: WARN
    org.hibernate.SQL: DEBUG
  pattern:
    console: "%d{yyyy-MM-dd HH:mm:ss} - %msg%n"
```

#### **Step 4: Create Main Application Class**

**File:** `src/main/java/com/healthcare/patient/PatientServiceApplication.java`

```java
package com.healthcare.patient;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.ConfigurationPropertiesScan;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@EnableScheduling
@ConfigurationPropertiesScan
public class PatientServiceApplication {
    
    public static void main(String[] args) {
        SpringApplication.run(PatientServiceApplication.class, args);
    }
}
```

#### **Step 5: Create Domain Models**

**File:** `src/main/java/com/healthcare/patient/model/Patient.java`

```java
package com.healthcare.patient.model;

import jakarta.persistence.*;
import jakarta.validation.constraints.*;
import lombok.*;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "patients")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Patient {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @NotBlank(message = "First name is required")
    @Column(nullable = false)
    private String firstName;
    
    @NotBlank(message = "Last name is required")
    @Column(nullable = false)
    private String lastName;
    
    @Email(message = "Invalid email format")
    @Column(unique = true, nullable = false)
    private String email;
    
    @Pattern(regexp = "^\\+?[1-9]\\d{1,14}$", message = "Invalid phone number")
    private String phone;
    
    @Past(message = "Date of birth must be in the past")
    @Column(nullable = false)
    private LocalDate dateOfBirth;
    
    @NotBlank(message = "Department is required")
    private String department;
    
    @Column(updatable = false)
    private LocalDateTime createdAt;
    
    private LocalDateTime updatedAt;
    
    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
        updatedAt = LocalDateTime.now();
    }
    
    @PreUpdate
    protected void onUpdate() {
        updatedAt = LocalDateTime.now();
    }
}
```

**File:** `src/main/java/com/healthcare/patient/model/Appointment.java`

```java
package com.healthcare.patient.model;

import jakarta.persistence.*;
import jakarta.validation.constraints.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "appointments")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Appointment {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "patient_id", nullable = false)
    private Patient patient;
    
    @NotNull(message = "Appointment time is required")
    @Future(message = "Appointment must be in the future")
    private LocalDateTime appointmentTime;
    
    @NotBlank(message = "Doctor name is required")
    private String doctorName;
    
    @NotBlank(message = "Department is required")
    private String department;
    
    @Enumerated(EnumType.STRING)
    private AppointmentStatus status;
    
    private String notes;
    
    @Column(updatable = false)
    private LocalDateTime createdAt;
    
    private LocalDateTime updatedAt;
    
    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
        updatedAt = LocalDateTime.now();
        if (status == null) {
            status = AppointmentStatus.SCHEDULED;
        }
    }
    
    @PreUpdate
    protected void onUpdate() {
        updatedAt = LocalDateTime.now();
    }
    
    public enum AppointmentStatus {
        SCHEDULED,
        CONFIRMED,
        CANCELLED,
        COMPLETED
    }
}
```

#### **Step 6: Create Repositories**

**File:** `src/main/java/com/healthcare/patient/repository/PatientRepository.java`

```java
package com.healthcare.patient.repository;

import com.healthcare.patient.model.Patient;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.Map;
import java.util.Optional;

@Repository
public interface PatientRepository extends JpaRepository<Patient, Long> {
    
    Optional<Patient> findByEmail(String email);
    
    @Query("SELECT COUNT(p) FROM Patient p WHERE p.createdAt >= :since")
    long countAdmissionsSince(@Param("since") LocalDateTime since);
    
    @Query("SELECT p.department as department, COUNT(p) as count " +
           "FROM Patient p " +
           "WHERE p.createdAt BETWEEN :start AND :end " +
           "GROUP BY p.department")
    Map<String, Long> countAdmissionsByDepartmentGrouped(
        @Param("start") LocalDateTime start,
        @Param("end") LocalDateTime end
    );
    
    @Query("SELECT COUNT(p) FROM Patient p " +
           "WHERE p.department = :department " +
           "AND p.createdAt BETWEEN :start AND :end")
    long countAdmissionsByDepartment(
        @Param("department") String department,
        @Param("start") LocalDateTime start,
        @Param("end") LocalDateTime end
    );
}
```

#### **Step 7: Run the Application**

**VS Code Launch Configuration** - Create `.vscode/launch.json`:

```json
{
    "version": "0.2.0",
    "configurations": [
        {
            "type": "java",
            "name": "Launch PatientServiceApplication",
            "request": "launch",
            "mainClass": "com.healthcare.patient.PatientServiceApplication",
            "projectName": "patient-service",
            "args": "",
            "vmArgs": "-Dspring.profiles.active=dev"
        },
        {
            "type": "java",
            "name": "Launch PatientServiceApplication (Kubernetes Profile)",
            "request": "launch",
            "mainClass": "com.healthcare.patient.PatientServiceApplication",
            "projectName": "patient-service",
            "args": "",
            "vmArgs": "-Dspring.profiles.active=kubernetes"
        }
    ]
}
```

**Run Steps:**
1. Press `F5` or click "Run" → "Start Debugging"
2. Or use Spring Boot Dashboard: View → Open View → Spring Boot Dashboard
3. Right-click on `patient-service` → "Start"

**Verify Actuator Endpoints:**

Open **REST Client** file: `test-actuator.http`

```http
### Test Health Endpoint
GET http://localhost:8080/actuator/health

### Test Liveness
GET http://localhost:8080/actuator/health/liveness

### Test Readiness
GET http://localhost:8080/actuator/health/readiness

### Test Metrics
GET http://localhost:8080/actuator/metrics

### Test Prometheus Endpoint
GET http://localhost:8080/actuator/prometheus

### Test Info Endpoint
GET http://localhost:8080/actuator/info

### Test Environment (requires auth)
GET http://localhost:8080/actuator/env
Authorization: Basic admin password

### Change Log Level
POST http://localhost:8080/actuator/loggers/com.healthcare.patient
Content-Type: application/json

{
  "configuredLevel": "DEBUG"
}
```

### 11.4 Docker Multi-Stage Build

**File:** `Dockerfile`

```dockerfile
# Stage 1: Build
FROM eclipse-temurin:21-jdk-alpine AS builder
WORKDIR /app

# Copy Maven files
COPY pom.xml .
COPY src ./src

# Build application
RUN ./mvnw clean package -DskipTests

# Stage 2: Runtime
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app

# Create non-root user
RUN addgroup -S spring && adduser -S spring -G spring
USER spring:spring

# Copy JAR from builder
COPY --from=builder /app/target/*.jar app.jar

# Expose ports
EXPOSE 8080 9090

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=40s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:8080/actuator/health/liveness || exit 1

# Run application
ENTRYPOINT ["java", \
    "-Xms512m", \
    "-Xmx1024m", \
    "-XX:+UseG1GC", \
    "-XX:MaxGCPauseMillis=200", \
    "-jar", "app.jar"]
```

**Build and Run:**

```powershell
# Build Docker image
docker build -t patient-service:1.0.0 .

# Run locally
docker run -p 8080:8080 -p 9090:9090 `
  -e SPRING_PROFILES_ACTIVE=dev `
  -e SPRING_DATASOURCE_URL=jdbc:postgresql://host.docker.internal:5432/patients `
  patient-service:1.0.0
```

### 11.5 Kubernetes Deployment

**Complete Kubernetes Manifests in `k8s/` directory:**

**File:** `k8s/deployment.yaml`

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: patient-service
  namespace: healthcare
  labels:
    app: patient-service
    version: v1
spec:
  replicas: 3
  selector:
    matchLabels:
      app: patient-service
  template:
    metadata:
      labels:
        app: patient-service
        version: v1
      annotations:
        prometheus.io/scrape: "true"
        prometheus.io/path: "/actuator/prometheus"
        prometheus.io/port: "8080"
    spec:
      serviceAccountName: patient-service-sa
      securityContext:
        runAsNonRoot: true
        runAsUser: 1000
        fsGroup: 1000
      
      containers:
      - name: patient-service
        image: patient-service:1.0.0
        imagePullPolicy: IfNotPresent
        
        ports:
        - name: http
          containerPort: 8080
          protocol: TCP
        - name: management
          containerPort: 9090
          protocol: TCP
        
        env:
        - name: SPRING_PROFILES_ACTIVE
          value: "kubernetes"
        - name: MANAGEMENT_ENDPOINT_HEALTH_PROBES_ENABLED
          value: "true"
        - name: SPRING_DATASOURCE_URL
          valueFrom:
            configMapKeyRef:
              name: patient-service-config
              key: database-url
        - name: SPRING_DATASOURCE_USERNAME
          valueFrom:
            secretKeyRef:
              name: patient-db-secret
              key: username
        - name: SPRING_DATASOURCE_PASSWORD
          valueFrom:
            secretKeyRef:
              name: patient-db-secret
              key: password
        
        startupProbe:
          httpGet:
            path: /actuator/health/liveness
            port: 8080
          initialDelaySeconds: 0
          periodSeconds: 10
          timeoutSeconds: 3
          failureThreshold: 12
        
        livenessProbe:
          httpGet:
            path: /actuator/health/liveness
            port: 8080
          initialDelaySeconds: 0
          periodSeconds: 10
          timeoutSeconds: 3
          failureThreshold: 3
        
        readinessProbe:
          httpGet:
            path: /actuator/health/readiness
            port: 8080
          initialDelaySeconds: 0
          periodSeconds: 5
          timeoutSeconds: 3
          failureThreshold: 3
        
        resources:
          requests:
            memory: "512Mi"
            cpu: "500m"
          limits:
            memory: "1Gi"
            cpu: "1000m"
        
        securityContext:
          allowPrivilegeEscalation: false
          readOnlyRootFilesystem: true
          capabilities:
            drop:
              - ALL
```

**Deploy to Kubernetes:**

```powershell
# Create namespace
kubectl create namespace healthcare

# Apply all manifests
kubectl apply -f k8s/

# Watch deployment
kubectl rollout status deployment/patient-service -n healthcare

# Check pods
kubectl get pods -n healthcare

# View logs
kubectl logs -f deployment/patient-service -n healthcare

# Test health endpoints
kubectl port-forward svc/patient-service 8080:80 -n healthcare
```

**Access Actuator endpoints:**
```
http://localhost:8080/actuator/health
http://localhost:8080/actuator/prometheus
```

### 11.6 VS Code Debug Configuration

**Attach to Running Spring Boot App:**

Add to `.vscode/launch.json`:

```json
{
    "type": "java",
    "name": "Attach to Remote JVM",
    "request": "attach",
    "hostName": "localhost",
    "port": 5005
}
```

**Run with debug port:**
```powershell
java -agentlib:jdwp=transport=dt_socket,server=y,suspend=n,address=*:5005 -jar target/patient-service-1.0.0.jar
```

### 11.7 Testing Checklist

**Manual Testing in VS Code:**

1. ✅ **Start Application:** Press F5
2. ✅ **Check Console:** Look for "Started PatientServiceApplication"
3. ✅ **Test Health:** `curl http://localhost:8080/actuator/health`
4. ✅ **Test Metrics:** `curl http://localhost:8080/actuator/metrics`
5. ✅ **Test Prometheus:** `curl http://localhost:8080/actuator/prometheus`
6. ✅ **Create Patient:** POST to `/api/patients`
7. ✅ **Verify Metrics:** Check custom metrics appear
8. ✅ **Test Log Change:** POST to `/actuator/loggers`
9. ✅ **Verify Logs:** See DEBUG logs appear

---

## Step 12: Internal Mechanics & Senior Engineer Interview Prep

### 12.1 Under-the-Hood Architecture

#### **How Actuator Processes Metrics Collection**

```mermaid
sequenceDiagram
    participant Client as HTTP Client
    participant Controller as PatientController
    participant Service as AppointmentService
    participant Registry as MeterRegistry
    participant Actuator as ActuatorEndpoint
    participant Prometheus as Prometheus Server
    
    Client->>Controller: POST /api/appointments
    Controller->>Service: createAppointment()
    Service->>Registry: counter.increment()
    Service->>Registry: timer.record(() -> {...})
    Registry->>Registry: Store in internal buffers
    Service-->>Controller: Appointment created
    Controller-->>Client: 201 Created
    
    Note over Prometheus: Every 15 seconds
    Prometheus->>Actuator: GET /actuator/prometheus
    Actuator->>Registry: Collect all metrics
    Registry-->>Actuator: Metrics in memory
    Actuator->>Actuator: Format as Prometheus text
    Actuator-->>Prometheus: Prometheus exposition format
    Prometheus->>Prometheus: Store in TSDB
```

#### **ApplicationContext Lifecycle During Health Checks**

```
Application Startup
    ↓
ApplicationContext Created
    ↓
Auto-Configuration Classes Processed
    ↓
HealthIndicator Beans Registered
    ├── DatabaseHealthIndicator
    ├── RedisHealthIndicator
    └── RabbitMQHealthIndicator
    ↓
HealthEndpoint Bean Created
    ├── Aggregates all HealthIndicators
    └── Exposes /actuator/health
    ↓
Spring MVC Routes Configured
    ├── /actuator/health → HealthEndpoint
    ├── /actuator/metrics → MetricsEndpoint
    └── /actuator/prometheus → PrometheusScrapeEndpoint
    ↓
Application Ready
    ↓
[Kubernetes calls /actuator/health/liveness every 10s]
    ↓
HealthEndpoint.health() invoked
    ↓
For each HealthIndicator:
    ↓
    DatabaseHealthIndicator.health()
        ↓
        Execute: SELECT 1 (with 2s timeout)
        ↓
        Return: Health.up() or Health.down()
    ↓
Aggregate all results:
    - All UP → Overall UP
    - Any DOWN → Overall DOWN
    ↓
Return JSON response to Kubernetes
```

### 12.2 JVM Internals During Metric Collection

**Memory Impact of Micrometer:**

```
Heap Memory Layout:
┌────────────────────────────────────────┐
│  Young Generation (Eden + Survivor)   │
│  ┌──────────────────────────────────┐ │
│  │ Short-lived objects:             │ │
│  │ - HTTP request/response          │ │
│  │ - Temporary metric samples       │ │
│  └──────────────────────────────────┘ │
├────────────────────────────────────────┤
│  Old Generation (Tenured)             │
│  ┌──────────────────────────────────┐ │
│  │ Long-lived objects:              │ │
│  │ - MeterRegistry (singleton)      │ │
│  │ - Counter/Timer instances        │ │
│  │ - Metric buffers (ring buffers)  │ │
│  │ - ApplicationContext             │ │
│  └──────────────────────────────────┘ │
└────────────────────────────────────────┘

Memory per Metric:
- Counter: ~200 bytes
- Timer (with histogram): ~2-5 KB (due to buckets)
- Gauge: ~100 bytes
```

**CPU Impact:**
- Metric recording: **~50-100 nanoseconds** (negligible)
- Prometheus scrape: **~10-50ms** (depending on metric count)
- Health check execution: **Variable** (depends on external systems)

### 12.3 Senior Engineer Interview Questions

#### **Question 1: Scaling Challenges**

**Scenario:** Your Patient Service has scaled to 100 pods. Prometheus is scraping all of them every 15 seconds. You notice:
1. Prometheus server CPU at 80%
2. Scrapes taking 30+ seconds
3. Some pods timing out

**Question:** How would you diagnose and fix this scaling issue?

<details>
<summary><b>Expected Answer</b></summary>

**Diagnosis:**

1. **Check Prometheus scrape_duration:**
```promql
scrape_duration_seconds{job="patient-service"}
```

2. **Check cardinality per pod:**
```promql
count({job="patient-service"}) by (pod)
```

3. **Identify slow endpoints:**
```promql
topk(10, scrape_duration_seconds{job="patient-service"})
```

**Root Causes:**
- Too many metrics per pod (>10,000)
- High-cardinality tags
- Slow /actuator/prometheus endpoint

**Solutions:**

**Solution 1: Federation (Hierarchical Prometheus)**
```yaml
# Deploy Prometheus per node/zone
apiVersion: monitoring.coreos.com/v1
kind: Prometheus
metadata:
  name: prometheus-zone-a
spec:
  replicas: 1
  serviceMonitorSelector:
    matchLabels:
      zone: zone-a
---
# Central Prometheus federates from zone Prometheus
scrape_configs:
  - job_name: 'federate'
    honor_labels: true
    metrics_path: '/federate'
    params:
      'match[]':
        - '{job="patient-service"}'
    static_configs:
      - targets:
        - 'prometheus-zone-a:9090'
        - 'prometheus-zone-b:9090'
```

**Solution 2: Recording Rules (Pre-Aggregate)**
```yaml
groups:
  - name: patient-service-aggregates
    interval: 30s
    rules:
    - record: job:http_requests_total:rate5m
      expr: sum by (job, status) (rate(http_server_requests_seconds_count[5m]))
```

**Solution 3: Sample Scraping**
```yaml
# Scrape only 20% of pods, extrapolate
kind: ServiceMonitor
spec:
  endpoints:
  - relabelings:
    - sourceLabels: [__address__]
      regex: '.*[02468]$'  # Only scrape pods ending in even numbers
      action: keep
```

**Solution 4: Metric Filtering**
```yaml
# Drop unwanted metrics at scrape time
metric_relabel_configs:
- source_labels: [__name__]
  regex: 'jvm_classes_.*|jvm_buffer_.*'
  action: drop
```

**Key Metrics to Monitor:**
- `prometheus_tsdb_head_series` (cardinality)
- `prometheus_tsdb_head_chunks` (memory usage)
- `scrape_samples_scraped` (metrics per scrape)
</details>

#### **Question 2: Incident Response with Observability**

**Scenario:** It's 3 AM. PagerDuty alert: "Patient Service 5xx error rate > 10%". You have 5 minutes to identify the root cause.

**Question:** Walk me through your debugging process using Actuator and observability tools.

<details>
<summary><b>Expected Answer</b></summary>

**Minute 1: High-Level Triage**

```promql
# Check error rate spike
rate(http_server_requests_seconds_count{status=~"5..",job="patient-service"}[5m])

# Which endpoint is failing?
topk(5, sum by (uri) (rate(http_server_requests_seconds_count{status=~"5..",job="patient-service"}[5m])))

# Result: /api/appointments endpoint
```

**Minute 2: Health Check Investigation**

```bash
# Check readiness status
kubectl get pods -n healthcare -l app=patient-service

# Result: 2/3 pods NOT READY

# Check detailed health
kubectl exec -it patient-service-abc123 -- curl localhost:8080/actuator/health/readiness

# Response:
{
  "status": "DOWN",
  "components": {
    "db": {
      "status": "DOWN",
      "details": {
        "error": "Connection pool exhausted"
      }
    }
  }
}
```

**Minute 3: Connection Pool Metrics**

```promql
# Check HikariCP metrics
hikaricp_connections_active{application="patient-service"}
hikaricp_connections_max{application="patient-service"}
hikaricp_connections_pending{application="patient-service"}

# Result:
# Active: 20/20 (100%)
# Pending: 150 threads waiting
```

**Minute 4: Identify Slow Queries**

```bash
# Check slow query logs via /actuator/loggers
kubectl exec -it patient-service-abc123 -- curl -X POST localhost:8080/actuator/loggers/org.hibernate.SQL \
  -H "Content-Type: application/json" \
  -d '{"configuredLevel":"TRACE"}'

# Check logs
kubectl logs -f patient-service-abc123 | grep "seconds"

# Result: Slow query found
# "SELECT * FROM appointments WHERE patient_id IN (...10000 IDs...)" - 45 seconds
```

**Minute 5: Immediate Mitigation**

```bash
# Scale up temporarily
kubectl scale deployment patient-service --replicas=10

# Increase connection pool
kubectl set env deployment/patient-service \
  SPRING_DATASOURCE_HIKARI_MAXIMUM_POOL_SIZE=50

# Restart problematic pods
kubectl rollout restart deployment/patient-service
```

**Root Cause:** N+1 query problem in appointment endpoint.

**Permanent Fix:**
```java
// Add @EntityGraph to fix N+1 queries
@EntityGraph(attributePaths = {"patient"})
@Query("SELECT a FROM Appointment a WHERE a.patient.id IN :patientIds")
List<Appointment> findByPatientIds(@Param("patientIds") List<Long> patientIds);
```

**Post-Incident:**
1. Add alert: `hikaricp_connections_pending > 10`
2. Add SLO dashboard for database pool utilization
3. Add integration test for N+1 query detection
</details>

#### **Question 3: Distributed Tracing Integration**

**Question:** Your Patient Service calls 5 downstream services. How would you integrate distributed tracing with existing Actuator metrics?

<details>
<summary><b>Expected Answer</b></summary>

**Solution: OpenTelemetry + Micrometer Bridge**

**Step 1: Add Dependencies**
```xml
<dependency>
    <groupId>io.micrometer</groupId>
    <artifactId>micrometer-tracing-bridge-otel</artifactId>
</dependency>
<dependency>
    <groupId>io.opentelemetry</groupId>
    <artifactId>opentelemetry-exporter-zipkin</artifactId>
</dependency>
```

**Step 2: Configure Tracing**
```yaml
management:
  tracing:
    sampling:
      probability: 1.0  # 100% sampling (adjust in production)
  zipkin:
    tracing:
      endpoint: http://zipkin:9411/api/v2/spans
```

**Step 3: Correlate Metrics with Traces (Using Exemplars)**
```java
@Service
public class AppointmentService {
    
    private final Tracer tracer;
    private final Counter appointmentCounter;
    private final MeterRegistry meterRegistry;
    
    public Appointment createAppointment(AppointmentRequest request) {
        Span span = tracer.nextSpan().name("createAppointment").start();
        
        try (Tracer.SpanInScope ws = tracer.withSpan(span)) {
            // Business logic
            Appointment appointment = repository.save(new Appointment(request));
            
            // ✅ CORRECT: Use exemplars, NOT tags with trace_id
            // Exemplars link metrics to traces without creating high cardinality
            appointmentCounter
                .tag("department", appointment.getDepartment())  // Low cardinality
                .increment();
            
            // Add trace context as span attributes (for trace, not metrics)
            span.tag("appointment.id", appointment.getId().toString());
            span.tag("department", appointment.getDepartment());
            
            return appointment;
        } finally {
            span.end();
        }
    }
}
```

**Important:** Never tag metrics with `trace_id` or `span_id` - this creates unbounded cardinality! Instead:
- Use **exemplars** (Prometheus 2.26+) to link metrics→traces
- Store trace IDs in logs and spans, not metric tags

**Step 4: Grafana Dashboard Integration**
```json
{
  "panels": [{
    "title": "Request Rate with Traces",
    "targets": [{
      "expr": "rate(http_server_requests_seconds_count[5m])",
      "exemplar": true
    }]
  }]
}
```

**Result:** Click on metric spike in Grafana → jumps to Zipkin trace showing exact request.

**Key Benefits:**
1. **Metrics:** What is slow?
2. **Traces:** Which service is slow?
3. **Logs:** Why is it slow?
</details>

### 12.4 Production Best Practices Checklist

- ✅ **Never expose `/env` or `/heapdump` without authentication**
- ✅ **Use separate management port (9090) for internal endpoints**
- ✅ **Implement request tracing with correlation IDs**
- ✅ **Set up SLO-based alerting, not just threshold alerts**
- ✅ **Use recording rules to reduce Prometheus query load**
- ✅ **Implement graceful shutdown (30s timeout minimum)**
- ✅ **Tag all metrics with environment and version**
- ✅ **Monitor metric cardinality in production**
- ✅ **Use circuit breakers for all external dependencies**
- ✅ **Implement custom health checks with timeout control**
- ✅ **Export JVM metrics for GC analysis**
- ✅ **Set up Grafana dashboards before deploying**

---

## ✅ Session 15 Complete!

### 🎓 What You've Mastered

**Core Concepts (Steps 1-2):**
- Actuator architecture and auto-configuration
- Observability pillars (metrics, logs, traces)
- Kubernetes health probe integration

**Implementation (Steps 3-6):**
- Custom health indicators for all external systems
- Configuration inspection and dynamic property management
- Micrometer metrics collection and Prometheus integration
- Managing cardinality explosion

**Production Deployment (Steps 7-10):**
- Complete Prometheus and Grafana setup on Kubernetes
- SLO tracking and error budget calculations
- Message queue monitoring (RabbitMQ)
- Custom Actuator endpoints for business operations

**Hands-On Practice (Step 11):**
- Complete VS Code project setup
- Docker multi-stage builds
- Kubernetes deployment with health probes
- Testing and debugging workflow

**Expert Level (Step 12):**
- Internal JVM mechanics during metric collection
- Senior engineer interview scenarios
- Incident response with observability tools
- Distributed tracing integration

### 📚 Interview Preparation Summary

**Key Topics to Review:**
1. Health check timeout strategies
2. Metric cardinality management
3. Prometheus federation for scale
4. SLO vs SLA vs SLI differences
5. Circuit breaker patterns
6. Graceful shutdown mechanics
7. Property precedence rules
8. Security multi-layering

### 🚀 Next Steps

1. **Deploy to your local Kubernetes cluster**
2. **Set up Grafana dashboards**
3. **Simulate failure scenarios** (kill database, RabbitMQ)
4. **Practice incident response** with logs/metrics/traces
5. **Review checkpoint questions** before interviews

---

## Appendix: Legacy & Optional Topics

### A. JMX (Java Management Extensions) - Deep Dive

**When to Use JMX (2026):**
- Local development debugging only
- Legacy monitoring tools that only support JMX
- Direct VisualVM/JConsole connection

**Why HTTP is Preferred in Production:**
- JMX requires open RMI ports (security risk)
- Doesn't work well with container orchestration
- Limited firewall traversal capabilities
- Prometheus/Grafana ecosystem is HTTP-based

**JMX Configuration (if needed):**

```yaml
# application.yml
management:
  endpoints:
    jmx:
      exposure:
        include: '*'
spring:
  jmx:
    enabled: true
```

**Access via JConsole:**

```bash
# Port-forward JMX port
kubectl port-forward pod/patient-service-xxx 9010:9010

# Connect JConsole
jconsole localhost:9010
```

**JMX → HTTP Bridge (Alternative):**

Use Jolokia for HTTP-based JMX access:

```xml
<dependency>
    <groupId>org.jolokia</groupId>
    <artifactId>jolokia-core</artifactId>
</dependency>
```

```yaml
management:
  endpoint:
    jolokia:
      enabled: true
  endpoints:
    web:
      exposure:
        include: health,info,jolokia
```

Access: `http://localhost:8080/actuator/jolokia`

---

### B. Manual Kubernetes Deployments (Raw YAML)

**When Helm isn't Available:**

If you can't use kube-prometheus-stack Helm chart, here are raw manifests:

**Prometheus Deployment (Basic):**

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: prometheus-config
  namespace: monitoring
data:
  prometheus.yml: |
    global:
      scrape_interval: 15s
      evaluation_interval: 15s
    
    scrape_configs:
    - job_name: 'patient-service'
      kubernetes_sd_configs:
      - role: pod
        namespaces:
          names:
          - healthcare
      relabel_configs:
      - source_labels: [__meta_kubernetes_pod_label_app]
        action: keep
        regex: patient-service
      - source_labels: [__meta_kubernetes_pod_annotation_prometheus_io_scrape]
        action: keep
        regex: true
      - source_labels: [__meta_kubernetes_pod_annotation_prometheus_io_path]
        action: replace
        target_label: __metrics_path__
        regex: (.+)
      - source_labels: [__address__, __meta_kubernetes_pod_annotation_prometheus_io_port]
        action: replace
        regex: ([^:]+)(?::\d+)?;(\d+)
        replacement: $1:$2
        target_label: __address__
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: prometheus
  namespace: monitoring
spec:
  replicas: 1
  selector:
    matchLabels:
      app: prometheus
  template:
    metadata:
      labels:
        app: prometheus
    spec:
      serviceAccountName: prometheus
      containers:
      - name: prometheus
        image: prom/prometheus:v2.50.0
        args:
        - '--config.file=/etc/prometheus/prometheus.yml'
        - '--storage.tsdb.path=/prometheus'
        - '--storage.tsdb.retention.time=30d'
        - '--web.enable-lifecycle'
        ports:
        - containerPort: 9090
        volumeMounts:
        - name: config
          mountPath: /etc/prometheus
        - name: storage
          mountPath: /prometheus
        resources:
          requests:
            cpu: 500m
            memory: 2Gi
          limits:
            cpu: 2000m
            memory: 4Gi
      volumes:
      - name: config
        configMap:
          name: prometheus-config
      - name: storage
        emptyDir: {}
---
apiVersion: v1
kind: Service
metadata:
  name: prometheus
  namespace: monitoring
spec:
  selector:
    app: prometheus
  ports:
  - port: 9090
    targetPort: 9090
  type: ClusterIP
---
apiVersion: v1
kind: ServiceAccount
metadata:
  name: prometheus
  namespace: monitoring
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: prometheus
rules:
- apiGroups: [""]
  resources:
  - nodes
  - nodes/metrics
  - services
  - endpoints
  - pods
  verbs: ["get", "list", "watch"]
- apiGroups: [""]
  resources:
  - configmaps
  verbs: ["get"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: prometheus
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: prometheus
subjects:
- kind: ServiceAccount
  name: prometheus
  namespace: monitoring
```

**Grafana Deployment (Basic):**

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: grafana-datasources
  namespace: monitoring
data:
  datasources.yaml: |
    apiVersion: 1
    datasources:
    - name: Prometheus
      type: prometheus
      access: proxy
      url: http://prometheus:9090
      isDefault: true
      editable: true
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: grafana
  namespace: monitoring
spec:
  replicas: 1
  selector:
    matchLabels:
      app: grafana
  template:
    metadata:
      labels:
        app: grafana
    spec:
      containers:
      - name: grafana
        image: grafana/grafana:10.4.0
        ports:
        - containerPort: 3000
        env:
        - name: GF_SECURITY_ADMIN_USER
          value: admin
        - name: GF_SECURITY_ADMIN_PASSWORD
          value: admin123
        - name: GF_INSTALL_PLUGINS
          value: grafana-clock-panel,grafana-simple-json-datasource
        volumeMounts:
        - name: grafana-storage
          mountPath: /var/lib/grafana
        - name: grafana-datasources
          mountPath: /etc/grafana/provisioning/datasources
        resources:
          requests:
            cpu: 100m
            memory: 256Mi
          limits:
            cpu: 500m
            memory: 512Mi
      volumes:
      - name: grafana-storage
        emptyDir: {}
      - name: grafana-datasources
        configMap:
          name: grafana-datasources
---
apiVersion: v1
kind: Service
metadata:
  name: grafana
  namespace: monitoring
spec:
  selector:
    app: grafana
  ports:
  - port: 80
    targetPort: 3000
  type: LoadBalancer
```

**Pod Annotations for Scraping:**

```yaml
# patient-service deployment annotations
apiVersion: apps/v1
kind: Deployment
metadata:
  name: patient-service
  namespace: healthcare
spec:
  template:
    metadata:
      annotations:
        prometheus.io/scrape: "true"
        prometheus.io/port: "8080"
        prometheus.io/path: "/actuator/prometheus"
    spec:
      containers:
      - name: patient-service
        image: patient-service:1.0.0
        ports:
        - containerPort: 8080
```

---

### C. Spring Boot 2.x → 3.x Migration Notes

**Key Changes for Actuator:**

1. **Package Renames:**
   ```
   javax.* → jakarta.*
   ```

2. **Auto-Configuration:**
   ```
   spring.factories → AutoConfiguration.imports
   ```

3. **Health Indicators:**
   - `HealthIndicator` interface unchanged
   - New: `ReactiveHealthIndicator` for WebFlux

4. **Metrics:**
   - Micrometer 1.10+ required
   - New: OpenTelemetry bridge built-in
   - Native GraalVM support improved

5. **Security:**
   - New: `EndpointRequest` matcher (more specific than `requestMatchers`)

**Migration Checklist:**

- [ ] Update `pom.xml` to Spring Boot 3.3+
- [ ] Change `javax.*` imports to `jakarta.*`
- [ ] Update health indicator implementations
- [ ] Test Kubernetes probes still work
- [ ] Verify Prometheus scraping (metric format unchanged)
- [ ] Update security configurations
- [ ] Test graceful shutdown behavior

---

### D. Alternative Monitoring Stacks

**Datadog APM:**

```xml
<dependency>
    <groupId>io.micrometer</groupId>
    <artifactId>micrometer-registry-datadog</artifactId>
</dependency>
```

```yaml
management:
  metrics:
    export:
      datadog:
        enabled: true
        api-key: ${DATADOG_API_KEY}
        application-key: ${DATADOG_APP_KEY}
        uri: https://api.datadoghq.com
```

**New Relic:**

```xml
<dependency>
    <groupId>io.micrometer</groupId>
    <artifactId>micrometer-registry-new-relic</artifactId>
</dependency>
```

**Elastic APM:**

```bash
# Java agent approach (zero code changes)
java -javaagent:/path/to/elastic-apm-agent.jar \
     -Delastic.apm.service_name=patient-service \
     -Delastic.apm.server_urls=http://apm-server:8200 \
     -Delastic.apm.application_packages=com.healthcare.patient \
     -jar patient-service.jar
```

**AWS CloudWatch:**

```xml
<dependency>
    <groupId>io.micrometer</groupId>
    <artifactId>micrometer-registry-cloudwatch2</artifactId>
</dependency>
```

---

### E. Production Security Hardening

**Separate Management Port (Recommended 2026):**

```yaml
# application.yml
server:
  port: 8080  # Application traffic

management:
  server:
    port: 9090  # Management endpoints (internal only)
  endpoints:
    web:
      exposure:
        include: health,info,prometheus,metrics
```

**Kubernetes NetworkPolicy:**

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: patient-service-mgmt
  namespace: healthcare
spec:
  podSelector:
    matchLabels:
      app: patient-service
  policyTypes:
  - Ingress
  ingress:
  # Application traffic (from ingress controller)
  - from:
    - namespaceSelector:
        matchLabels:
          name: ingress-nginx
    ports:
    - protocol: TCP
      port: 8080
  
  # Management endpoints (from monitoring namespace only)
  - from:
    - namespaceSelector:
        matchLabels:
          name: monitoring
    ports:
    - protocol: TCP
      port: 9090
```

**Spring Security for Actuator:**

```java
@Configuration
@EnableWebSecurity
public class ActuatorSecurityConfig {
    
    @Bean
    @Order(1)
    public SecurityFilterChain actuatorSecurityFilterChain(HttpSecurity http) 
            throws Exception {
        http
            .securityMatcher("/actuator/**")
            .authorizeHttpRequests(auth -> auth
                .requestMatchers("/actuator/health/**").permitAll()
                .requestMatchers("/actuator/info").permitAll()
                .requestMatchers("/actuator/prometheus").permitAll()
                .anyRequest().hasRole("ACTUATOR_ADMIN")
            )
            .httpBasic(Customizer.withDefaults());
        return http.build();
    }
    
    @Bean
    @Order(2)
    public SecurityFilterChain applicationSecurityFilterChain(HttpSecurity http)
            throws Exception {
        // Main application security config
        return http.build();
    }
}
```

---

### F. Troubleshooting Common Issues

**Issue 1: Prometheus Not Scraping**

```bash
# Check ServiceMonitor is created
kubectl get servicemonitor -n healthcare

# Check Prometheus targets
kubectl port-forward -n monitoring svc/kube-prometheus-kube-prometheus 9090:9090
# Visit: http://localhost:9090/targets

# Check pod labels match ServiceMonitor selector
kubectl get pods -n healthcare --show-labels

# Check /actuator/prometheus is accessible
kubectl port-forward -n healthcare pod/patient-service-xxx 8080:8080
curl http://localhost:8080/actuator/prometheus
```

**Issue 2: High Cardinality Killing Prometheus**

```bash
# Check top metrics by cardinality
promtool tsdb analyze /prometheus/data

# Query cardinality in Prometheus
count by(__name__) ({__name__=~".+"})

# Find problematic metrics
topk(10, count by(__name__, job)({__name__=~".+"}))
```

**Fix:** Remove high-cardinality tags (user IDs, trace IDs, session IDs)

**Issue 3: Grafana Dashboards Not Loading**

```bash
# Check Grafana logs
kubectl logs -n monitoring deployment/kube-prometheus-grafana

# Check Prometheus datasource
curl -u admin:prom-operator http://localhost:3000/api/datasources

# Test Prometheus connectivity from Grafana pod
kubectl exec -n monitoring deployment/kube-prometheus-grafana -- \
  curl http://kube-prometheus-kube-prometheus:9090/api/v1/query?query=up
```

**Issue 4: Alerts Not Firing**

```bash
# Check PrometheusRule is loaded
kubectl get prometheusrule -n healthcare

# Check alert evaluation in Prometheus
# Visit: http://localhost:9090/alerts

# Check Alertmanager status
kubectl port-forward -n monitoring svc/kube-prometheus-kube-alertmanager 9093:9093
# Visit: http://localhost:9093

# Check Alertmanager logs
kubectl logs -n monitoring statefulset/alertmanager-kube-prometheus-alertmanager
```

---

## Quick Reference Card

### Essential kubectl Commands

```bash
# Check pod health
kubectl get pods -n healthcare -w

# View pod logs
kubectl logs -f -n healthcare deployment/patient-service

# Port-forward for local access
kubectl port-forward -n healthcare svc/patient-service 8080:8080
kubectl port-forward -n monitoring svc/kube-prometheus-grafana 3000:80
kubectl port-forward -n monitoring svc/kube-prometheus-kube-prometheus 9090:9090

# Restart deployment (gracefully)
kubectl rollout restart deployment/patient-service -n healthcare

# Check resource usage
kubectl top pods -n healthcare

# Describe pod (events, mounts, env)
kubectl describe pod -n healthcare patient-service-xxx
```

### Critical Actuator Endpoints

```bash
# Health checks
curl http://localhost:8080/actuator/health
curl http://localhost:8080/actuator/health/liveness
curl http://localhost:8080/actuator/health/readiness

# Metrics
curl http://localhost:8080/actuator/metrics
curl http://localhost:8080/actuator/metrics/http.server.requests
curl http://localhost:8080/actuator/prometheus

# Configuration
curl http://localhost:8080/actuator/env
curl http://localhost:8080/actuator/configprops

# Info
curl http://localhost:8080/actuator/info

# Loggers
curl http://localhost:8080/actuator/loggers
curl -X POST http://localhost:8080/actuator/loggers/com.healthcare.patient \
  -H "Content-Type: application/json" \
  -d '{"configuredLevel":"DEBUG"}'
```

### Key PromQL Queries

```promql
# Request rate
rate(http_server_requests_seconds_count{application="patient-service"}[5m])

# Error rate
sum(rate(http_server_requests_seconds_count{status=~"5.."}[5m])) / sum(rate(http_server_requests_seconds_count[5m]))

# P95 latency
histogram_quantile(0.95, sum by(le) (rate(http_server_requests_seconds_bucket[5m])))

# Memory usage
jvm_memory_used_bytes{area="heap"} / jvm_memory_max_bytes{area="heap"}

# DB connections
hikaricp_connections_active / hikaricp_connections_max
```

---

**Congratulations! You're now ready to implement production-grade Spring Boot Actuator monitoring in cloud-native environments!** 🎉

