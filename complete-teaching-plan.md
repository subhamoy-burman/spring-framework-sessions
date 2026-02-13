# Complete Teaching Plan: Spring Boot 3 Microservices Course

**Book**: Microservices with Spring Boot 3  
**Teaching Approach**: Progressive, Hands-on, Deep-dive where necessary  
**Date**: January 26, 2026

---

## Course Structure Overview

This plan follows a **progressive complexity model**: Foundation → Core Concepts → Advanced Patterns → Production Readiness → Microservices Architecture

---

## Phase 1: Foundation (Weeks 1-3)

### Session 1: Spring Framework Fundamentals ✅ COMPLETED
**Book Chapter**: Chapter 1 & 2  
**Duration**: 3-4 hours  
**Depth**: Deep Dive

**Topics Covered**:
- Dependency Injection & IoC Container
- Spring Boot basics
- Project setup & structure
- Maven/Gradle build tools
- Auto-configuration
- Component scanning
- Bean lifecycle

**Deep Dive Areas**:
- ✅ How IoC container works internally
- ✅ Bean creation lifecycle
- ✅ ApplicationContext vs BeanFactory
- ✅ Constructor vs setter vs field injection trade-offs

**Hands-on Project**: Hospital Appointment System (Monolithic)

**Learning Outcomes**:
- Understand Spring's core principles
- Create a Spring Boot application from scratch
- Configure beans and dependencies
- Use VS Code effectively

---

### Session 2: Data Persistence - JDBC & Spring Data ✅ COMPLETED
**Book Chapter**: Chapter 3  
**Duration**: 3-4 hours  
**Depth**: Deep Dive

**Topics Covered**:
- Raw JDBC (for context)
- JdbcTemplate
- Repository pattern
- Spring Data JDBC
- CrudRepository
- Entity mapping

**Deep Dive Areas**:
- ✅ Repository pattern design
- ✅ Spring Data query derivation mechanism
- ✅ Transaction management basics
- ✅ Connection pooling (HikariCP)

**Hands-on Project**: Medical Appointment System with PostgreSQL

**Learning Outcomes**:
- Connect to relational databases
- Implement CRUD operations
- Use Spring Data repositories
- Handle database transactions

---

### Session 3: NoSQL Data Stores ✅ COMPLETED
**Book Chapter**: Chapter 4  
**Duration**: 2-3 hours  
**Depth**: Medium

**Topics Covered**:
- NoSQL landscape
- Cassandra (column-store)
- MongoDB (document-store)
- Spring Data Cassandra/MongoDB
- CAP theorem

**Deep Dive Areas**:
- ✅ Cassandra distributed architecture
- ✅ Eventual consistency vs strong consistency
- ✅ When to use NoSQL vs SQL

**Hands-on Project**: Healthcare system with Cassandra

**Learning Outcomes**:
- Understand NoSQL trade-offs
- Work with distributed databases
- Choose appropriate data stores

---

## Phase 2: Web & Security (Weeks 4-6)

### Session 4: Spring Security Basics ✅ COMPLETED
**Book Chapter**: Chapter 5  
**Duration**: 3-4 hours  
**Depth**: Deep Dive

**Topics Covered**:
- Authentication vs Authorization
- UserDetailsService
- Password encoding (BCrypt)
- SecurityFilterChain
- Method security
- CSRF protection

**Deep Dive Areas**:
- ✅ Security filter chain internals
- ✅ Authentication flow
- ✅ SecurityContext management
- ✅ Password hashing algorithms

**Hands-on Project**: Secure healthcare portal

**Learning Outcomes**:
- Implement authentication
- Configure authorization rules
- Secure REST endpoints
- Handle user sessions

---

### Session 5: Configuration Management ✅ COMPLETED
**Book Chapter**: Chapter 6  
**Duration**: 2-3 hours  
**Depth**: Medium

**Topics Covered**:
- Property sources
- `@ConfigurationProperties`
- Spring Profiles
- Environment-specific configuration
- Externalized configuration

**Deep Dive Areas**:
- ✅ Configuration precedence order
- ✅ Profile-based bean creation
- ✅ Type-safe configuration

**Hands-on Project**: Multi-environment configuration

**Learning Outcomes**:
- Externalize configuration
- Use profiles effectively
- Create custom configuration properties
- Manage environment-specific settings

---

### Session 6: Creating REST APIs ✅ COMPLETED
**Book Chapter**: Chapter 7  
**Duration**: 4-5 hours  
**Depth**: Deep Dive

**Topics Covered**:
- REST principles
- `@RestController`
- HTTP methods & status codes
- Request/response handling
- Exception handling
- CORS
- HATEOAS
- Pagination & sorting

**Deep Dive Areas**:
- ✅ HTTP protocol fundamentals
- ✅ REST vs RPC
- ✅ Richardson Maturity Model
- ✅ Content negotiation
- ✅ API versioning strategies

**Hands-on Project**: Hospital patient management REST API

**Learning Outcomes**:
- Design RESTful APIs
- Implement CRUD via HTTP
- Handle errors gracefully
- Document APIs

---

### Session 7: OAuth 2 & JWT Security ✅ COMPLETED
**Book Chapter**: Chapter 8  
**Duration**: 4-5 hours  
**Depth**: Deep Dive

**Topics Covered**:
- OAuth 2 fundamentals
- JWT structure & validation
- Authorization Server
- Resource Server
- Scope-based authorization
- Token management

**Deep Dive Areas**:
- ✅ OAuth 2 flows (Authorization Code, Client Credentials)
- ✅ JWT signature verification
- ✅ Token refresh mechanisms
- ✅ Security best practices

**Hands-on Project**: Secure REST API with JWT

**Learning Outcomes**:
- Implement OAuth 2
- Validate JWT tokens
- Configure resource servers
- Handle token lifecycle

---

## Phase 3: Asynchronous & Event-Driven (Weeks 7-9)

### Session 8: Reactive Programming (Optional/Advanced)
**Book Chapter**: Chapter 11 & 12  
**Duration**: 6-8 hours (split into 2 sessions)  
**Depth**: Deep Dive

**Note**: This can be covered as optional advanced content or skipped if focusing purely on traditional microservices.

**Session 8a: Reactive Fundamentals** ✅ COMPLETED (Session 11)
- Imperative vs Reactive paradigm
- Reactive Streams specification
- Project Reactor
- Mono and Flux
- Operators (map, flatMap, filter)
- Schedulers
- Backpressure

**Session 8b: Spring WebFlux** ✅ COMPLETED (Session 12)
- WebFlux architecture
- Reactive controllers
- Functional endpoints
- WebClient
- Reactive security

**Deep Dive Areas**:
- ✅ Event loop model
- ✅ Non-blocking I/O
- ✅ Thread utilization
- ✅ When to use reactive vs blocking

**Hands-on Project**: Real-time payment processing system

**Learning Outcomes**:
- Build reactive APIs
- Handle concurrent requests efficiently
- Implement non-blocking operations

---

### Session 9: Asynchronous Messaging ✅ COMPLETED
**Book Chapter**: Chapter 9  
**Duration**: 4-5 hours  
**Depth**: Deep Dive

**Topics Covered**:
- Synchronous vs asynchronous communication
- Message brokers (JMS, RabbitMQ, Kafka)
- JmsTemplate
- RabbitTemplate & @RabbitListener
- KafkaTemplate & @KafkaListener
- Message patterns (queue, topic, pub-sub)

**Deep Dive Areas**:
- ✅ Message broker architectures
- ✅ Guaranteed delivery
- ✅ Message ordering
- ✅ Dead letter queues
- ✅ Consumer groups (Kafka)

**Hands-on Project**: Appointment notification system

**Learning Outcomes**:
- Decouple services with messaging
- Implement pub-sub patterns
- Handle message failures
- Choose appropriate broker

---

### Session 10: Spring Integration Patterns ✅ COMPLETED
**Book Chapter**: Chapter 10  
**Duration**: 3-4 hours  
**Depth**: Medium-Deep

**Topics Covered**:
- Enterprise Integration Patterns
- Message channels
- Integration flows
- Gateway pattern
- Transformer pattern
- Router pattern
- Service activator

**Deep Dive Areas**:
- ✅ Message-driven architecture
- ✅ Channel types and behavior
- ✅ Java DSL for integration flows

**Hands-on Project**: Payment gateway integration

**Learning Outcomes**:
- Implement EIP patterns
- Build integration pipelines
- Connect external systems

---

## Phase 4: Microservices Fundamentals (Core Topics)
**Total Duration**: 16 one-hour sessions  
**Book Chapters**: 13-19

---

### Session 13: Introduction to Microservices Architecture
**Book Chapter**: Chapter 13 (Part 1)  
**Duration**: 1 hour  
**Format**: 40 min theory + 20 min code walkthrough

**Theory Topics** (40 min):
- Monolith vs Microservices (pros/cons)
- Microservices characteristics (independence, scalability)
- When to use microservices vs monolith
- Real-world examples

**Code Walkthrough** (20 min):
- Show existing monolithic healthcare app
- Identify potential service boundaries (Patient, Doctor, Appointment)
- Diagram the decomposition on whiteboard

**Pre-prepared Exercise**: Architecture diagram worksheet

**Learning Outcome**: Understand microservices fundamentals and when to use them

---

### Session 14: Domain-Driven Design for Microservices
**Book Chapter**: Chapter 13 (Part 2)  
**Duration**: 1 hour  
**Format**: 40 min theory + 20 min code walkthrough

**Theory Topics** (40 min):
- Bounded contexts
- Ubiquitous language
- Aggregates and entities
- Strategic vs tactical DDD

**Code Walkthrough** (20 min):
- Healthcare domain model
- Define bounded contexts (Patient Management, Appointment Scheduling, Billing)
- Show entity relationships within each context

**Pre-prepared Exercise**: Domain modeling worksheet

**Learning Outcome**: Apply DDD principles to identify service boundaries

---

### Session 15: Database per Service Pattern
**Book Chapter**: Chapter 13 (Part 3)  
**Duration**: 1 hour  
**Format**: 40 min theory + 20 min code walkthrough

**Theory Topics** (40 min):
- Database per service pattern
- Shared database anti-pattern
- Data duplication strategies
- Eventual consistency introduction

**Code Walkthrough** (20 min):
- Show separate databases for each service
- `application.yml` with different datasources
- Demo patient-service with PostgreSQL, appointment-service with separate DB

**Pre-prepared Exercise**: patient-service with isolated database

**Learning Outcome**: Implement data isolation in microservices

---

### Session 16: Service Discovery - Concepts
**Book Chapter**: Chapter 14 (Part 1)  
**Duration**: 1 hour  
**Format**: 40 min theory + 20 min code walkthrough

**Theory Topics** (40 min):
- Why service discovery is needed
- Client-side vs server-side discovery
- Netflix Eureka architecture
- Service registry pattern
- Heartbeat mechanism

**Code Walkthrough** (20 min):
- Show diagram of service discovery flow
- Eureka Server `pom.xml` dependencies
- `@EnableEurekaServer` annotation
- Basic `application.yml` configuration

**Pre-prepared Exercise**: Eureka Server project structure

**Learning Outcome**: Understand service discovery concepts and Eureka basics

---

### Session 17: Eureka Server Setup
**Book Chapter**: Chapter 14 (Part 2)  
**Duration**: 1 hour  
**Format**: 30 min theory + 30 min code walkthrough

**Theory Topics** (30 min):
- Eureka Server configuration
- Self-preservation mode
- Peer-to-peer replication
- Dashboard overview

**Code Walkthrough** (30 min):
- Complete Eureka Server setup
- Run and show Eureka dashboard
- Configuration properties explained
- Health check endpoint

**Pre-prepared Exercise**: Running Eureka Server at localhost:8761

**Learning Outcome**: Set up and run Eureka Server

---

### Session 18: Eureka Client Registration
**Book Chapter**: Chapter 14 (Part 3)  
**Duration**: 1 hour  
**Format**: 30 min theory + 30 min code walkthrough

**Theory Topics** (30 min):
- Eureka Client configuration
- Service registration process
- Instance metadata
- Health check integration

**Code Walkthrough** (30 min):
- Add Eureka Client to patient-service
- `@EnableDiscoveryClient` annotation
- Configuration in `application.yml`
- Show service appearing in Eureka dashboard
- Multiple instances with different ports

**Pre-prepared Exercise**: patient-service registered with Eureka

**Learning Outcome**: Register microservices with Eureka

---

### Session 19: API Gateway - Introduction
**Book Chapter**: Chapter 14 (Part 4)  
**Duration**: 1 hour  
**Format**: 40 min theory + 20 min code walkthrough

**Theory Topics** (40 min):
- API Gateway pattern
- Gateway vs reverse proxy
- Spring Cloud Gateway architecture (reactive)
- Use cases (routing, security, rate limiting)

**Code Walkthrough** (20 min):
- Gateway project structure
- Basic dependencies (`spring-cloud-starter-gateway`)
- Show gateway placement in architecture diagram

**Pre-prepared Exercise**: Empty gateway project

**Learning Outcome**: Understand API Gateway role in microservices

---

### Session 20: Spring Cloud Gateway - Routing
**Book Chapter**: Chapter 14 (Part 5)  
**Duration**: 1 hour  
**Format**: 30 min theory + 30 min code walkthrough

**Theory Topics** (30 min):
- Route configuration
- Predicates (Path, Method, Header)
- URI routing strategies
- Load balancing with Eureka

**Code Walkthrough** (30 min):
- Configure routes in `application.yml`
```yaml
spring:
  cloud:
    gateway:
      routes:
        - id: patient-service
          uri: lb://PATIENT-SERVICE
          predicates:
            - Path=/api/patients/**
```
- Test routing with Postman
- Show load balancing between instances

**Pre-prepared Exercise**: Gateway routing to 2 services

**Learning Outcome**: Configure API Gateway routing

---

### Session 21: Gateway Filters
**Book Chapter**: Chapter 14 (Part 6)  
**Duration**: 1 hour  
**Format**: 30 min theory + 30 min code walkthrough

**Theory Topics** (30 min):
- Pre-filters vs post-filters
- Global filters vs route-specific filters
- Built-in filters (AddRequestHeader, RewritePath, etc.)
- Filter chain execution order

**Code Walkthrough** (30 min):
- Add request/response logging filter
- Add request header filter
- Demonstrate filter execution
```java
@Component
public class LoggingFilter implements GlobalFilter {
    @Override
    public Mono<Void> filter(ServerWebExchange exchange, GatewayFilterChain chain) {
        log.info("Request: {} {}", exchange.getRequest().getMethod(), 
                 exchange.getRequest().getURI());
        return chain.filter(exchange);
    }
}
```

**Pre-prepared Exercise**: Gateway with logging filter

**Learning Outcome**: Implement gateway filters

---

### Session 22: Config Server - Introduction
**Book Chapter**: Chapter 15 (Part 1)  
**Duration**: 1 hour  
**Format**: 40 min theory + 20 min code walkthrough

**Theory Topics** (40 min):
- Centralized configuration need
- Config Server architecture
- Git-backed configuration
- Configuration precedence

**Code Walkthrough** (20 min):
- Config Server dependencies
- `@EnableConfigServer` annotation
- Basic configuration
- Git repository structure for configs

**Pre-prepared Exercise**: Config Server project + Git repo structure

**Learning Outcome**: Understand centralized configuration

---

### Session 23: Config Server Setup & Config Client
**Book Chapter**: Chapter 15 (Part 2)  
**Duration**: 1 hour  
**Format**: 30 min theory + 30 min code walkthrough

**Theory Topics** (30 min):
- Config client setup
- Bootstrap vs application configuration
- Profile-based configuration
- Config refresh strategies

**Code Walkthrough** (30 min):
- Set up Config Server with Git repo
- Configure patient-service as config client
- Fetch configuration from Config Server
- Show property resolution
```yaml
# bootstrap.yml
spring:
  application:
    name: patient-service
  cloud:
    config:
      uri: http://localhost:8888
```

**Pre-prepared Exercise**: Service fetching config from Config Server

**Learning Outcome**: Implement Config Server and client

---

### Session 24: Dynamic Configuration Refresh
**Book Chapter**: Chapter 15 (Part 3)  
**Duration**: 1 hour  
**Format**: 30 min theory + 30 min code walkthrough

**Theory Topics** (30 min):
- Configuration refresh without restart
- `/actuator/refresh` endpoint
- `@RefreshScope` annotation
- Spring Cloud Bus (overview only)

**Code Walkthrough** (30 min):
- Add `@RefreshScope` to configuration beans
- Trigger refresh via Actuator endpoint
- Demonstrate configuration change without restart
- Show limitations and considerations

**Pre-prepared Exercise**: Service with refreshable configuration

**Learning Outcome**: Implement dynamic configuration refresh

---

### Session 25: Resilience4j - Circuit Breaker Basics
**Book Chapter**: Chapter 17 (Part 1)  
**Duration**: 1 hour  
**Format**: 40 min theory + 20 min code walkthrough

**Theory Topics** (40 min):
- Cascading failures problem
- Circuit breaker pattern
- Circuit breaker states (Closed, Open, Half-Open)
- Failure threshold and timeout

**Code Walkthrough** (20 min):
- Show cascading failure scenario (diagram)
- Resilience4j dependencies
- Circuit breaker state machine diagram
- Basic configuration structure

**Pre-prepared Exercise**: Scenario demonstrating need for circuit breaker

**Learning Outcome**: Understand circuit breaker pattern

---

### Session 26: Implementing Circuit Breaker
**Book Chapter**: Chapter 17 (Part 2)  
**Duration**: 1 hour  
**Format**: 30 min theory + 30 min code walkthrough

**Theory Topics** (30 min):
- Resilience4j configuration
- Failure rate calculation
- Sliding window (count-based vs time-based)
- Fallback methods

**Code Walkthrough** (30 min):
- Add circuit breaker to Feign client call
```java
@CircuitBreaker(name = "appointmentService", fallbackMethod = "fallbackGetAppointment")
public AppointmentDTO getAppointment(Long id) {
    return appointmentClient.getAppointment(id);
}

private AppointmentDTO fallbackGetAppointment(Long id, Exception ex) {
    log.warn("Fallback for appointment {}", id);
    return new AppointmentDTO(); // default response
}
```
- Configuration in `application.yml`
- Test circuit breaker opening

**Pre-prepared Exercise**: Service with circuit breaker

**Learning Outcome**: Implement circuit breaker with Resilience4j

---

### Session 27: Retry & Rate Limiter Patterns
**Book Chapter**: Chapter 17 (Part 3)  
**Duration**: 1 hour  
**Format**: 30 min theory + 30 min code walkthrough

**Theory Topics** (30 min):
- Retry pattern with exponential backoff
- Rate limiter pattern
- Bulkhead pattern (brief overview)
- Combining resilience patterns

**Code Walkthrough** (30 min):
- Add `@Retry` annotation
- Configure retry attempts and wait duration
- Add `@RateLimiter` annotation
- Show metrics in Actuator
```java
@Retry(name = "appointmentService", fallbackMethod = "fallbackGetAppointment")
@RateLimiter(name = "appointmentService")
@CircuitBreaker(name = "appointmentService", fallbackMethod = "fallbackGetAppointment")
public AppointmentDTO getAppointment(Long id) {
    return appointmentClient.getAppointment(id);
}
```

**Pre-prepared Exercise**: Service with combined resilience patterns

**Learning Outcome**: Implement retry and rate limiting

---

### Session 28: Distributed Tracing - Introduction
**Book Chapter**: Chapter 18 (Part 1)  
**Duration**: 1 hour  
**Format**: 40 min theory + 20 min code walkthrough

**Theory Topics** (40 min):
- Distributed tracing need
- Trace, Span, and Trace ID concepts
- Micrometer Tracing (formerly Sleuth)
- Zipkin architecture

**Code Walkthrough** (20 min):
- Show request flow across services (diagram)
- Trace ID propagation visualization
- Zipkin Server Docker setup command
- Dependencies overview

**Pre-prepared Exercise**: Zipkin Server running via Docker

**Learning Outcome**: Understand distributed tracing concepts

---

### Session 29: Implementing Distributed Tracing
**Book Chapter**: Chapter 18 (Part 2)  
**Duration**: 1 hour  
**Format**: 30 min theory + 30 min code walkthrough

**Theory Topics** (30 min):
- Micrometer Tracing configuration
- Sampling strategies
- Baggage propagation
- Log correlation with trace IDs

**Code Walkthrough** (30 min):
- Add Micrometer Tracing dependencies to all services
- Configure Zipkin reporter
- Make request and view trace in Zipkin UI
- Show trace across multiple services
- Logs with trace IDs
```yaml
management:
  tracing:
    sampling:
      probability: 1.0 # 100% for demo, lower in production
  zipkin:
    tracing:
      endpoint: http://localhost:9411/api/v2/spans
```

**Pre-prepared Exercise**: 3 services with distributed tracing

**Learning Outcome**: Implement distributed tracing with Zipkin

---

### Session 30: Feign Client Basics
**Book Chapter**: Chapter 19 (Part 1)  
**Duration**: 1 hour  
**Format**: 40 min theory + 20 min code walkthrough

**Theory Topics** (40 min):
- Declarative REST clients concept
- Feign vs RestTemplate vs WebClient
- Feign integration with Eureka
- Client-side load balancing

**Code Walkthrough** (20 min):
- Feign dependencies
- `@EnableFeignClients` annotation
- Basic Feign client interface
```java
@FeignClient(name = "doctor-service")
public interface DoctorClient {
    @GetMapping("/api/doctors/{id}")
    DoctorDTO getDoctor(@PathVariable Long id);
}
```

**Pre-prepared Exercise**: Basic Feign client interface

**Learning Outcome**: Understand Feign declarative clients

---

### Session 31: Feign with Resilience & Error Handling
**Book Chapter**: Chapter 19 (Part 2)  
**Duration**: 1 hour  
**Format**: 30 min theory + 30 min code walkthrough

**Theory Topics** (30 min):
- Feign error handling
- Custom error decoder
- Feign with Circuit Breaker
- Request/response logging

**Code Walkthrough** (30 min):
- Implement error handling in Feign
- Add circuit breaker to Feign client
- Configure request logging
- Handle 404 and 500 errors gracefully
```java
@FeignClient(name = "doctor-service", fallback = DoctorClientFallback.class)
public interface DoctorClient {
    @GetMapping("/api/doctors/{id}")
    DoctorDTO getDoctor(@PathVariable Long id);
}

@Component
class DoctorClientFallback implements DoctorClient {
    public DoctorDTO getDoctor(Long id) {
        return new DoctorDTO(); // fallback response
    }
}
```

**Pre-prepared Exercise**: Feign client with error handling

**Learning Outcome**: Implement robust Feign clients

---

## Phase 5: Advanced Patterns & Deployment (Advanced Topics)
**Total Duration**: 10 one-hour sessions  
**Book Chapters**: 20-25

---

### Session 32: Saga Pattern - Theory
**Book Chapter**: Chapter 20 (Part 1) or External  
**Duration**: 1 hour  
**Format**: 45 min theory + 15 min diagrams

**Theory Topics** (45 min):
- Distributed transaction challenges
- ACID vs BASE
- Saga pattern fundamentals
- Choreography vs Orchestration
- Compensating transactions

**Diagrams & Examples** (15 min):
- Appointment booking saga flow
- Show success and failure scenarios
- Compensation flow visualization

**Pre-prepared Exercise**: Saga workflow diagrams

**Learning Outcome**: Understand saga pattern for distributed transactions

---

### Session 33: Saga Implementation (Choreography)
**Book Chapter**: Chapter 20 (Part 2)  
**Duration**: 1 hour  
**Format**: 20 min theory + 40 min code walkthrough

**Theory Topics** (20 min):
- Event-driven choreography
- Event publishing
- Compensation events

**Code Walkthrough** (40 min):
- Appointment booking saga with Kafka events
- BookingInitiated → DoctorReserved → SlotReserved → BookingCompleted
- Compensation: BookingFailed → ReleaseDoctor → ReleaseSlot
```java
// In AppointmentService
public void createAppointment(AppointmentDTO dto) {
    // Step 1: Create appointment (pending status)
    appointment = appointmentRepo.save(appointment);
    
    // Step 2: Publish BookingInitiated event
    kafkaTemplate.send("booking-events", new BookingInitiated(appointment.getId()));
}

// In DoctorService
@KafkaListener(topics = "booking-events")
public void handleBookingInitiated(BookingInitiated event) {
    // Reserve doctor
    // Publish DoctorReserved event
}
```

**Pre-prepared Exercise**: Simple saga with 2-3 services

**Learning Outcome**: Implement choreography-based saga

---

### Session 34: Docker Fundamentals for Microservices
**Book Chapter**: Chapter 21 (Part 1)  
**Duration**: 1 hour  
**Format**: 35 min theory + 25 min code walkthrough

**Theory Topics** (35 min):
- Containerization benefits
- Docker architecture (images, containers)
- Dockerfile basics
- Multi-stage builds

**Code Walkthrough** (25 min):
- Create Dockerfile for Spring Boot service
```dockerfile
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app
COPY target/*.jar app.jar
ENTRYPOINT ["java", "-jar", "app.jar"]
```
- Build and run container
- Show container logs

**Pre-prepared Exercise**: Dockerized patient-service

**Learning Outcome**: Containerize Spring Boot microservices

---

### Session 35: Docker Compose for Local Development
**Book Chapter**: Chapter 21 (Part 2)  
**Duration**: 1 hour  
**Format**: 25 min theory + 35 min code walkthrough

**Theory Topics** (25 min):
- Docker Compose overview
- Multi-container orchestration
- Networking between containers
- Volume management

**Code Walkthrough** (35 min):
- Create `docker-compose.yml` for entire system
```yaml
version: '3.8'
services:
  eureka-server:
    build: ./eureka-server
    ports:
      - "8761:8761"
  
  patient-service:
    build: ./patient-service
    depends_on:
      - eureka-server
    environment:
      - EUREKA_URI=http://eureka-server:8761/eureka
```
- Start all services with one command
- Show inter-service communication

**Pre-prepared Exercise**: Complete docker-compose setup

**Learning Outcome**: Orchestrate microservices locally with Docker Compose

---

### Session 36: Kubernetes Basics
**Book Chapter**: Chapter 22 (Part 1)  
**Duration**: 1 hour  
**Format**: 40 min theory + 20 min diagrams

**Theory Topics** (40 min):
- Kubernetes architecture
- Pods, Deployments, Services
- ReplicaSets
- Namespace concept

**Diagrams** (20 min):
- K8s architecture diagram
- Pod structure
- Service types (ClusterIP, NodePort, LoadBalancer)

**Pre-prepared Exercise**: K8s architecture worksheet

**Learning Outcome**: Understand Kubernetes fundamentals

---

### Session 37: Deploying to Kubernetes - Deployments
**Book Chapter**: Chapter 22 (Part 2)  
**Duration**: 1 hour  
**Format**: 25 min theory + 35 min code walkthrough

**Theory Topics** (25 min):
- Deployment manifests
- Labels and selectors
- Rolling updates
- Resource requests/limits

**Code Walkthrough** (35 min):
- Create Deployment YAML for patient-service
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: patient-service
spec:
  replicas: 2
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
        image: patient-service:1.0
        ports:
        - containerPort: 8080
```
- Deploy to K8s
- Show pods running

**Pre-prepared Exercise**: Deployment manifests for 2 services

**Learning Outcome**: Deploy microservices to Kubernetes

---

### Session 38: Kubernetes Services & ConfigMaps
**Book Chapter**: Chapter 22 (Part 3)  
**Duration**: 1 hour  
**Format**: 25 min theory + 35 min code walkthrough

**Theory Topics** (25 min):
- Service discovery in K8s
- ConfigMaps vs Secrets
- Environment variables in pods

**Code Walkthrough** (35 min):
- Create Service manifest
- Create ConfigMap for configuration
- Inject ConfigMap into pod
```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: patient-service-config
data:
  application.yml: |
    server:
      port: 8080
    eureka:
      client:
        serviceUrl:
          defaultZone: http://eureka-server:8761/eureka
```

**Pre-prepared Exercise**: Services with ConfigMaps

**Learning Outcome**: Configure microservices in Kubernetes

---

### Session 39: Health Checks & Auto-Scaling
**Book Chapter**: Chapter 22 (Part 4)  
**Duration**: 1 hour  
**Format**: 30 min theory + 30 min code walkthrough

**Theory Topics** (30 min):
- Liveness vs readiness probes
- Horizontal Pod Autoscaler (HPA)
- Resource-based scaling

**Code Walkthrough** (30 min):
- Add health check probes to Deployment
```yaml
livenessProbe:
  httpGet:
    path: /actuator/health/liveness
    port: 8080
  initialDelaySeconds: 30
readinessProbe:
  httpGet:
    path: /actuator/health/readiness
    port: 8080
  initialDelaySeconds: 10
```
- Configure HPA
- Demonstrate auto-scaling

**Pre-prepared Exercise**: Deployment with health checks and HPA

**Learning Outcome**: Implement production-grade K8s deployments

---

### Session 40: Testing Microservices - Contract Testing
**Book Chapter**: Chapter 24 (Part 1)  
**Duration**: 1 hour  
**Format**: 35 min theory + 25 min code walkthrough

**Theory Topics** (35 min):
- Testing pyramid for microservices
- Consumer-driven contract testing
- Spring Cloud Contract
- Contract verification

**Code Walkthrough** (25 min):
- Define contract for doctor-service
- Generate tests from contract
- Verify contract in consumer
```groovy
Contract.make {
    request {
        method 'GET'
        url '/api/doctors/1'
    }
    response {
        status 200
        body([
            id: 1,
            name: "Dr. Smith"
        ])
        headers {
            contentType('application/json')
        }
    }
}
```

**Pre-prepared Exercise**: Contract test between 2 services

**Learning Outcome**: Implement contract testing

---

### Session 41: CI/CD Pipeline Basics
**Book Chapter**: Chapter 25  
**Duration**: 1 hour  
**Format**: 30 min theory + 30 min code walkthrough

**Theory Topics** (30 min):
- CI/CD concepts
- Pipeline stages (build, test, deploy)
- GitHub Actions overview
- Deployment strategies (blue-green, canary)

**Code Walkthrough** (30 min):
- Create GitHub Actions workflow
```yaml
name: CI/CD Pipeline
on:
  push:
    branches: [ main ]
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - name: Set up JDK 21
        uses: actions/setup-java@v2
        with:
          java-version: '21'
      - name: Build with Maven
        run: mvn clean package
      - name: Build Docker image
        run: docker build -t patient-service:${{ github.sha }} .
```

**Pre-prepared Exercise**: Basic CI/CD pipeline

**Learning Outcome**: Automate build and deployment

---

## Summary: Phase 4 + 5 for 1-Hour Sessions

### **Total Sessions: 30** (16 in Phase 4 + 10 in Phase 5 + 4 optional)

### Phase 4 Breakdown (16 sessions):
1. **Microservices Introduction** (3 sessions): Architecture, DDD, Database per service
2. **Service Discovery** (3 sessions): Concepts, Eureka Server, Eureka Client
3. **API Gateway** (3 sessions): Introduction, Routing, Filters
4. **Config Server** (3 sessions): Introduction, Setup, Dynamic refresh
5. **Resilience** (2 sessions): Circuit Breaker, Retry/Rate Limiter
6. **Distributed Tracing** (2 sessions): Concepts, Implementation

### Phase 5 Breakdown (10 sessions):
1. **Saga Pattern** (2 sessions): Theory, Implementation
2. **Docker** (2 sessions): Fundamentals, Docker Compose
3. **Kubernetes** (4 sessions): Basics, Deployments, Services/Config, Health/Scaling
4. **Testing & CI/CD** (2 sessions): Contract testing, CI/CD pipeline

### Optional Advanced (4 sessions) - Skip if time constrained:
- Service Mesh (Istio) - 2 sessions
- Event Sourcing & CQRS - 2 sessions

---

## Phase 6: Real-World Project (Weeks 19-20)

### Session 28: Capstone Project - Complete Microservices System 🆕
**Duration**: 8-10 hours (multi-session)  
**Depth**: Comprehensive

**Project**: Healthcare Management System

**Services to Build**:
1. **API Gateway** (Spring Cloud Gateway)
2. **Config Server** (centralized configuration)
3. **Eureka Server** (service discovery)
4. **Patient Service** (patient CRUD)
5. **Doctor Service** (doctor CRUD)
6. **Appointment Service** (booking saga)
7. **Notification Service** (async messaging)
8. **Billing Service** (event-driven)
9. **Auth Service** (OAuth 2 authorization server)

**Architecture Features**:
- Service discovery with Eureka
- API Gateway for routing
- JWT authentication & authorization
- Inter-service communication with Feign
- Async messaging with Kafka
- Circuit breakers with Resilience4j
- Distributed tracing with Zipkin
- Centralized configuration
- Monitoring with Actuator/Prometheus/Grafana
- Containerized with Docker
- Deployed to Kubernetes

**Key Workflows**:
1. **Patient Registration**: API Gateway → Patient Service → Notification Service (Kafka)
2. **Appointment Booking**: API Gateway → Appointment Service → Saga (Doctor + Slot + Notification)
3. **Billing**: Event-driven from appointment completion

**Learning Outcomes**:
- Apply all learned concepts
- Build production-ready system
- Make architectural decisions
- Troubleshoot distributed systems

---

## Teaching Methodology

### 1. Concept-First Approach
- **Explain "Why"** before "How"
- Start with problem statement
- Show manual solution
- Then introduce Spring abstraction

### 2. Progressive Complexity
- Simple examples first
- Add complexity incrementally
- Build on previous sessions

### 3. Hands-On Coding
- Live coding demonstrations
- Students code along
- Provide starter code when appropriate

### 4. Real-World Scenarios
- Use healthcare domain throughout
- Explain business context
- Show production considerations

### 5. Deep Dives
- Internal mechanics for key concepts
- JVM behavior where relevant
- Performance implications
- Interview preparation questions

### 6. Visual Learning
- Architecture diagrams
- Sequence diagrams
- Flow charts
- Mermaid diagrams in documentation

### 7. Checkpoints & Assessments
- Checkpoint questions after each major concept
- Hands-on exercises
- Code reviews
- Debugging challenges

---

## Recommended Session Duration

### Standard Session Format (3 hours):
1. **Recap** (10 min) - Review previous session
2. **Theory & Concepts** (45 min) - Explain new concepts with diagrams
3. **Live Demo** (45 min) - Code implementation demonstration
4. **Hands-On Lab** (60 min) - Students implement
5. **Q&A & Debugging** (15 min) - Address issues
6. **Summary & Next Steps** (5 min)

### Deep Dive Session Format (4-5 hours):
- Add 1-2 hours for internal mechanics exploration
- Include advanced topics and edge cases
- More complex hands-on exercises

---

## Prerequisites for Students

### Must Have:
- ✅ Java 17+ (preferably Java 21)
- ✅ Basic OOP concepts
- ✅ Basic HTTP/REST understanding
- ✅ VS Code or IntelliJ IDEA
- ✅ Git basics

### Nice to Have:
- SQL basics
- Docker familiarity
- Linux command line
- Previous web development experience

---

## Tools & Environment Setup

### Required Software:
- **JDK 21** (Eclipse Temurin recommended)
- **Maven 3.9+**
- **Docker Desktop**
- **PostgreSQL** (or Docker container)
- **MongoDB** (or Docker container)
- **Postman** or similar API testing tool
- **VS Code** with extensions:
  - Extension Pack for Java
  - Spring Boot Extension Pack
  - Docker
  - YAML

### Cloud Accounts (for later sessions):
- Docker Hub account
- GitHub account
- Optional: AWS/GCP/Azure free tier

---

## Assessment Strategy

### Progressive Assessment:
1. **Sessions 1-6**: Basic Spring Boot application
2. **Sessions 7-12**: Secure REST API with messaging
3. **Sessions 13-20**: Multi-service architecture
4. **Sessions 21-27**: Production-ready microservices
5. **Session 28**: Complete capstone project

### Evaluation Criteria:
- Code quality and organization
- Design decisions and justification
- Error handling and resilience
- Testing coverage
- Documentation
- Production readiness

---

## Tips for Teaching Success

### 1. Set Clear Expectations
- Share this plan with students upfront
- Explain the progression
- Highlight deep-dive sessions

### 2. Encourage Questions
- Create safe learning environment
- No question is too basic
- Allocate time for Q&A

### 3. Provide Resources
- Share code repositories
- Provide documentation links
- Create cheat sheets

### 4. Real-World Context
- Share industry experiences
- Explain trade-offs
- Discuss production scenarios

### 5. Iterative Development
- Start simple, add features
- Refactor as you go
- Show evolution of design

### 6. Debugging Sessions
- Intentionally introduce bugs
- Teach troubleshooting techniques
- Use debugging tools

### 7. Code Reviews
- Review student code
- Provide constructive feedback
- Share best practices

### 8. Stay Updated
- Spring Boot 3.x is evolving
- Jakarta EE 10 standards
- Cloud-native patterns
- Keep course content current

---

## Key Transitions Between Phases

### Phase 1 → Phase 2:
- **Bridge**: "We can now build applications. Let's make them accessible via web and secure them."

### Phase 2 → Phase 3:
- **Bridge**: "Our synchronous APIs work, but what if we need decoupling and scalability? Enter async messaging and reactive programming."

### Phase 3 → Phase 4:
- **Bridge**: "We've built robust single applications. Now let's break them into microservices and tackle distributed system challenges."

### Phase 4 → Phase 5:
- **Bridge**: "We have microservices communicating. Now let's make them production-ready with advanced patterns, resilience, and deployment strategies."

### Phase 5 → Phase 6:
- **Bridge**: "Time to apply everything in a real-world project that mirrors production systems."

---

## Common Pitfalls to Address

### 1. Over-Engineering Early
- ⚠️ Don't start with microservices
- ✅ Show monolith first, then decompose

### 2. Ignoring Why
- ⚠️ Don't just show Spring Boot magic
- ✅ Explain what Spring Boot does behind the scenes

### 3. Skipping Error Handling
- ⚠️ Don't focus only on happy path
- ✅ Teach defensive programming

### 4. Configuration Overload
- ⚠️ Don't overwhelm with all properties
- ✅ Introduce incrementally as needed

### 5. Testing as Afterthought
- ⚠️ Don't code without tests
- ✅ TDD or test alongside development

### 6. Docker/K8s Too Early
- ⚠️ Don't containerize before understanding Spring Boot
- ✅ Run locally first, containerize in Phase 5

---

## Suggested Reading Order from Book

If following "Microservices with Spring Boot 3" book:

1. **Chapters 1-2** → Session 1 (Foundation)
2. **Chapter 3** → Session 2 (Data Persistence)
3. **Chapter 4** → Session 3 (NoSQL)
4. **Chapter 5** → Session 4 (Security Basics)
5. **Chapter 6** → Session 5 (Configuration)
6. **Chapter 7** → Session 6 (REST APIs)
7. **Chapter 8** → Session 7 (OAuth 2)
8. **Chapter 9** → Session 9 (Messaging)
9. **Chapter 10** → Session 10 (Integration)
10. **Chapters 11-12** → Sessions 11-12 (Reactive - Optional)
11. **Chapter 13** → Session 13 (Microservices Design)
12. **Chapter 14** → Sessions 14-15 (Eureka, Gateway)
13. **Chapter 15** → Session 16 (Config Server)
14. **Chapter 16** → Session 17 (Actuator) ✅ Done
15. **Chapter 17** → Session 18 (Resilience)
16. **Chapter 18** → Session 19 (Distributed Tracing)
17. **Chapter 19** → Session 20 (Feign)
18. **Chapter 20+** → Sessions 21-27 (Advanced patterns)

---

## Final Notes

### Course Duration:
- **Full Course**: 18-20 weeks (assuming 1-2 sessions per week)
- **Intensive Bootcamp**: 8-10 weeks (multiple sessions per week)
- **Self-Paced**: 3-6 months

### Certification Preparation:
This course prepares students for:
- Spring Professional Certification
- AWS Certified Developer Associate (with cloud deployment focus)
- Cloud-native application development roles

### Career Readiness:
Upon completion, students will be able to:
- Build production-ready microservices
- Deploy to cloud platforms
- Handle distributed system challenges
- Debug and monitor production systems
- Lead microservices architecture discussions

---

**Next Step**: Start with Session 1 if beginning from scratch, or jump to Session 13 if students already know Spring Boot fundamentals.

**Pro Tip**: Share this plan with students at the start so they understand the journey ahead!
