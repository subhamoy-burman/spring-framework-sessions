# Topics Already Covered in Spring Framework Sessions

**Purpose**: This document catalogs all topics covered in Sessions 1-15 to avoid duplication in a Spring Boot Microservices video. Use this to identify **microservices-specific** topics that need exclusive focus.

---

## Session 1: Getting Started with Spring - Foundation & Core Concepts

### Core Spring Framework Concepts
- **Spring Framework vs Spring Boot**
  - Spring Framework (IoC/DI container)
  - Spring Boot (opinionated, convention-over-configuration)
  
- **Inversion of Control (IoC) Container**
  - ApplicationContext
  - Bean Factory
  - Bean lifecycle management
  
- **Dependency Injection (DI)**
  - Constructor injection (recommended)
  - Setter injection
  - Field injection (deprecated)
  
- **Configuration Approaches**
  - XML Configuration (deprecated)
  - Java-based Configuration (`@Configuration`, `@Bean`)
  - Annotation-based Configuration (`@Component`, `@Service`, `@Repository`)
  
- **Component Scanning**
  - `@ComponentScan`
  - Stereotype annotations
  - Auto-detection of beans
  
- **Autowiring**
  - By type
  - By name
  - `@Autowired`, `@Qualifier`
  
- **Bean Scopes**
  - Singleton (default)
  - Prototype
  - Request
  - Session
  
- **Spring Boot Autoconfiguration**
  - `@SpringBootApplication`
  - Conditional beans
  - Auto-configuration classes
  
### Project Setup & Structure
- **Build Tools**
  - Maven (`pom.xml`)
  - Starter dependencies
  - Maven wrapper
  
- **Spring Initializr**
  - Project generation
  - Dependency selection
  
- **Project Structure**
  - Standard Maven directory layout
  - Package organization
  - Static resources (`/static`, `/public`)
  
- **Bootstrap Class**
  - `@SpringBootApplication` composite annotation
  - Main method
  
### Web Development
- **Controller Layer**
  - `@Controller`
  - `@RestController`
  - `@GetMapping`, `@PostMapping`, etc.
  - Request mapping
  
- **View Layer (Thymeleaf)**
  - Template engine basics
  - Thymeleaf syntax (`th:*` attributes)
  - Model binding
  - Form handling
  
- **Static Resources**
  - CSS, JavaScript, images
  - Resource handling
  
### Configuration
- **Configuration Files**
  - `application.properties`
  - `application.yml`
  - Environment-specific configuration
  - Property injection with `@Value`
  
### Testing
- **Testing Framework**
  - JUnit integration
  - `@SpringBootTest`
  - `@WebMvcTest`
  - `MockMvc`
  
### Development Tools
- **Spring Boot DevTools**
  - Automatic restart
  - LiveReload
  - Template cache disabling
  - H2 console
  
- **Packaging & Deployment**
  - Executable JAR (Fat JAR)
  - `java -jar` execution
  
### VS Code Setup
- **Environment Setup**
  - Java Development Kit (JDK)
  - VS Code extensions
  - Project creation workflow
  
---

## Session 2: Data Persistence with JDBC & Spring Data JDBC

### Database Connectivity
- **Raw JDBC** (outdated approach)
  - Connection management
  - Statement/PreparedStatement
  - ResultSet handling
  
- **JdbcTemplate**
  - Simplified database access
  - Exception translation
  - Query methods (`query()`, `update()`, `queryForObject()`)
  
### Repository Pattern
- **Repository Design Pattern**
  - Interface-based data access
  - Decoupling business logic from data access
  
### Spring Data JDBC
- **Spring Data JDBC Framework**
  - Aggregate-oriented persistence
  - No lazy loading
  - No dirty tracking
  - Simpler than JPA
  
- **CrudRepository Interface**
  - Standard CRUD operations
  - `save()`, `findById()`, `findAll()`, `delete()`
  - Custom query methods
  
### Entity Mapping
- **Entity Classes**
  - `@Table` annotation
  - `@Id` annotation
  - Domain models
  
### Database Configuration
- **DataSource Configuration**
  - Connection strings
  - Database properties
  - Embedded databases (H2)
  
---

## Session 3: Working with Nonrelational Data

### NoSQL Databases
- **NoSQL Database Types**
  - Document stores
  - Column stores
  - Key-value stores
  - Graph databases
  
### Cassandra
- **Cassandra Fundamentals**
  - Distributed architecture
  - Nodes and clusters
  - Eventual consistency
  - CAP theorem
  - Partition keys
  - Clustering keys
  
- **Spring Data Cassandra**
  - `@Table`, `@PrimaryKey`
  - `@PrimaryKeyColumn`
  - `@UserDefinedType` (UDT)
  - Keyspace configuration
  - CassandraRepository
  
### MongoDB
- **MongoDB Basics**
  - Document-oriented storage
  - Collections
  - BSON format
  
- **Spring Data MongoDB**
  - `@Document` annotation
  - MongoRepository
  - Embedded documents
  
### Configuration
- **NoSQL Configuration**
  - Connection strings
  - Database settings
  - `application.yml` configuration
  
---

## Session 4: Securing Spring (Security Fundamentals)

### Security Concepts
- **Authentication vs Authorization**
  - User identity verification
  - Permission enforcement
  
### Spring Security Framework
- **Spring Security Architecture**
  - Security filter chain
  - Security context
  
- **Configuration**
  - `SecurityFilterChain` bean
  - HttpSecurity configuration
  - Lambda DSL
  
### User Management
- **UserDetailsService**
  - User loading contract
  - Custom user details
  
- **User Storage**
  - In-memory users
  - Database-backed users
  - User registration
  
### Password Security
- **PasswordEncoder**
  - BCrypt hashing
  - Password encoding/verification
  
### Web Security
- **URL-based Authorization**
  - Securing endpoints
  - Role-based access control
  - `authorizeHttpRequests()`
  
- **Login Customization**
  - Form-based login
  - Custom login pages
  
- **CSRF Protection**
  - Token-based attack prevention
  - CSRF configuration
  
### Method Security
- **Method-level Authorization**
  - `@EnableMethodSecurity`
  - `@PreAuthorize`
  - SpEL expressions
  
### User Context
- **SecurityContextHolder**
  - Accessing authenticated user
  - `@AuthenticationPrincipal`
  
---

## Session 5: Working with Configuration Properties

### Configuration Types
- **Bean Wiring vs Property Injection**
  - Structural configuration
  - Behavioral configuration
  
### Spring Environment Abstraction
- **Property Sources**
  - JVM properties
  - Environment variables
  - Configuration files
  - Property source hierarchy
  
### Autoconfiguration Fine-Tuning
- **DataSource Properties**
  - Database connection configuration
  - Connection pooling
  
- **Embedded Server Configuration**
  - Port configuration
  - SSL settings
  - Server tuning
  
- **Logging Framework**
  - Logback configuration
  - Log levels
  - File output
  
### Custom Configuration
- **@ConfigurationProperties**
  - Type-safe configuration
  - Property binding
  - Nested properties
  - Validation with `@Validated`
  
- **Configuration Metadata**
  - IDE support
  - Documentation
  
### Environment Management
- **Spring Profiles**
  - Environment-specific configurations
  - Profile activation
  - `@Profile` annotation
  - Conditional bean creation
  
---

## Session 6: Creating REST Services in Spring

### REST Fundamentals
- **HTTP Protocol**
  - HTTP methods (GET, POST, PUT, PATCH, DELETE)
  - Request/response cycles
  - Headers
  
- **REST Architectural Style**
  - Resource-oriented design
  - Statelessness
  - Uniform interface
  
### REST Controllers
- **@RestController**
  - JSON/XML serialization
  - Response body handling
  
- **Request Mapping**
  - `@RequestMapping`
  - Method-specific mappings
  - URL templates
  
### Request/Response Handling
- **Request Parameters**
  - `@PathVariable` (URL path parameters)
  - `@RequestParam` (query strings)
  - `@RequestBody` (JSON deserialization)
  
- **Response Control**
  - `ResponseEntity<T>`
  - HTTP status codes
  - Custom headers
  
### HTTP Status Codes
- **Semantic Status Codes**
  - 200 OK
  - 201 Created
  - 204 No Content
  - 404 Not Found
  - 400 Bad Request
  - 500 Internal Server Error
  
### Update Operations
- **PUT vs PATCH**
  - Full replacement
  - Partial updates
  
### Error Handling
- **RESTful Error Responses**
  - `@ControllerAdvice`
  - `@ExceptionHandler`
  - Global exception handling
  - Custom error responses
  
### CORS
- **Cross-Origin Resource Sharing**
  - `@CrossOrigin`
  - CORS configuration
  - Browser-based clients
  
### Spring Data REST
- **Auto-generated APIs**
  - Repository exposure
  - REST endpoints from repositories
  
### HATEOAS
- **Hypermedia Links**
  - Links in responses
  - Self-documenting APIs
  
### Pagination & Sorting
- **Large Dataset Handling**
  - Page/Size parameters
  - Sort parameters
  - Pageable interface
  
### REST Client
- **RestTemplate** (legacy, still covered)
  - Consuming REST APIs
  - HTTP client operations
  
---

## Session 7: Securing REST APIs with OAuth 2

### OAuth 2 Fundamentals
- **Token-Based Authentication**
  - Delegated authorization
  - Scope-based permissions
  - Token expiration
  
- **OAuth 2 Actors**
  - Resource Owner
  - Client Application
  - Authorization Server
  - Resource Server
  
### Grant Types
- **Authorization Code Grant**
  - PKCE (Proof Key for Code Exchange)
  - Redirect flows
  
- **Deprecated Grants**
  - Password Grant (deprecated)
  - Implicit Grant (deprecated)
  
### JWT (JSON Web Tokens)
- **JWT Structure**
  - Header
  - Payload (claims)
  - Signature
  
- **JWT Validation**
  - Signature verification
  - Token parsing
  
### Spring Security OAuth 2
- **Resource Server Configuration**
  - JWT token validation
  - Bearer token authentication
  - Security configuration
  
- **OAuth 2 Client**
  - Token acquisition
  - Client credentials
  
### Scope-Based Authorization
- **Fine-Grained Permissions**
  - Scope definitions
  - `@PreAuthorize` with scopes
  - Scope validation
  
### Authorization Server
- **Spring Authorization Server**
  - Token issuance
  - Client registration
  - Endpoint configuration
  
---

## Session 9: Asynchronous Messaging

### Messaging Concepts
- **Synchronous vs Asynchronous Communication**
  - Blocking vs non-blocking
  - Message brokers
  - Decoupling
  
### Messaging Patterns
- **Queue vs Topic**
  - Point-to-point
  - Publish-subscribe
  
### JMS (Java Message Service)
- **JMS Standard**
  - JMS API
  - Message types
  
- **Spring JmsTemplate**
  - Sending messages
  - Receiving messages
  - Message converters
  
### RabbitMQ (AMQP)
- **AMQP Protocol**
  - Advanced Message Queuing Protocol
  
- **RabbitMQ Concepts**
  - Exchanges (direct, fanout, topic, headers)
  - Queues
  - Bindings
  - Routing keys
  
- **Spring RabbitMQ**
  - RabbitTemplate
  - `@RabbitListener`
  - Message conversion
  
### Apache Kafka
- **Kafka Architecture**
  - Topics
  - Partitions
  - Producers
  - Consumers
  - Consumer groups
  - Offsets
  
- **Spring Kafka**
  - KafkaTemplate
  - `@KafkaListener`
  - Serialization/deserialization
  
### Message-Driven POJOs
- **MDP Pattern**
  - Message listeners
  - Asynchronous processing
  
---

## Session 10: Spring Integration - Enterprise Integration Patterns

### EIP (Enterprise Integration Patterns)
- **Message-Driven Architecture**
  - Event-based communication
  - Channel-based patterns
  
### Spring Integration Framework
- **Core Concepts**
  - Message (Headers + Payload)
  - Channels
  - Integration flows
  
- **Channel Types**
  - DirectChannel
  - QueueChannel
  - PublishSubscribeChannel
  
### Integration Patterns
- **Gateway Pattern**
  - `@MessagingGateway`
  - Entry points to integration flows
  
- **Transformer Pattern**
  - `@Transformer`
  - Message conversion
  
- **Router Pattern**
  - `@Router`
  - Conditional routing
  
- **Service Activator**
  - `@ServiceActivator`
  - Bridge to business logic
  
- **Filter Pattern**
  - `@Filter`
  - Conditional message passing
  
### Channel Adapters
- **Inbound/Outbound Adapters**
  - External system connectors
  - `@InboundChannelAdapter`
  
### Java DSL
- **IntegrationFlow**
  - Fluent API
  - Pipeline definition
  - Functional configuration
  
---

## Session 11: Reactive Programming Fundamentals

### Reactive Paradigm
- **Imperative vs Reactive**
  - Blocking vs non-blocking I/O
  - Thread utilization
  - Backpressure
  
### Reactive Streams Specification
- **Core Interfaces**
  - Publisher<T>
  - Subscriber<T>
  - Subscription
  - Processor<T,R>
  
- **Reactive Contract**
  - Subscribe flow
  - Request/response signals
  - Backpressure strategies
  
### Project Reactor
- **Reactor Library**
  - Spring's reactive foundation
  
- **Mono<T> vs Flux<T>**
  - Single-value streams
  - Multi-value streams
  - Cold vs Hot publishers
  
### Reactive Operations
- **Creation Operators**
  - `just()`, `fromArray()`, `fromIterable()`
  - `range()`, `interval()`
  
- **Transformation**
  - `map()` (synchronous)
  - `flatMap()` (asynchronous)
  - `filter()`, `skip()`, `take()`
  
- **Combining Streams**
  - `merge()`, `zip()`
  - `firstWithSignal()`
  
- **Buffering & Collection**
  - `buffer()`, `bufferTimeout()`
  - `collectList()`, `collectMap()`
  
### Schedulers
- **Thread Control**
  - `Schedulers.parallel()`
  - `Schedulers.boundedElastic()`
  - `subscribeOn()`, `publishOn()`
  
### Testing
- **StepVerifier**
  - Testing reactive streams
  - Expectation verification
  
---

## Session 12: Spring WebFlux - Reactive APIs

### WebFlux Framework
- **Non-Blocking Architecture**
  - Event loop model
  - Netty server
  - Reactive Streams integration
  
### Reactive Controllers
- **Annotation Model**
  - `@RestController` with reactive types
  - Returning `Mono<T>` and `Flux<T>`
  
### Functional Programming Model
- **RouterFunction**
  - Functional endpoints
  - Route definitions
  - Handler functions
  
### WebClient (Reactive HTTP Client)
- **Non-Blocking Client**
  - Reactive HTTP requests
  - GET, POST, PUT, DELETE operations
  - Error handling
  
### Reactive Security
- **WebFlux Security**
  - ReactiveUserDetailsService
  - Reactive security configuration
  - JWT with reactive flows
  
### Testing Reactive APIs
- **WebTestClient**
  - Testing reactive endpoints
  - Request/response verification
  
---

## Session 15: Spring Boot Actuator - Cloud-Native Production Monitoring

### Actuator Fundamentals
- **Production-Ready Features**
  - Monitoring endpoints
  - Health checks
  - Metrics
  
### Health Checks
- **Health Endpoints**
  - `/actuator/health`
  - Liveness probes
  - Readiness probes
  - Custom health indicators
  
- **Kubernetes Integration**
  - `/actuator/health/liveness`
  - `/actuator/health/readiness`
  - Container orchestration
  
### Metrics & Observability
- **Micrometer Integration**
  - Metrics abstraction
  - MeterRegistry
  
- **Prometheus Integration**
  - `/actuator/prometheus`
  - Prometheus scraping
  - Time-series metrics
  
- **Built-in Metrics**
  - JVM metrics
  - HTTP metrics
  - Database connection pool metrics
  - Custom business metrics
  
### Grafana Dashboards
- **Visualization**
  - Grafana setup
  - Dashboard creation
  - Alert configuration
  
### Configuration Inspection
- **Runtime Configuration**
  - `/actuator/env`
  - `/actuator/configprops`
  - Property sources
  
### Dynamic Management
- **Runtime Changes**
  - `/actuator/loggers` (dynamic log level changes)
  - Configuration updates
  
### Message Queue Monitoring
- **RabbitMQ Metrics**
  - Queue health
  - Consumer lag
  - Dead letter queues
  
### Custom Endpoints
- **@Endpoint Annotation**
  - Business-specific endpoints
  - Custom metrics
  - Operational insights
  
### Graceful Shutdown
- **Safe Termination**
  - Kubernetes pod shutdown
  - Request draining
  
---

## Topics NOT Covered (Microservices-Specific)

The following topics are **specific to microservices** and have **NOT** been covered in the sessions. These should be the focus of your Spring Boot Microservices video:

### 1. Service Discovery & Registration
- **Eureka Server/Client**
  - Service registry
  - Dynamic service discovery
  - Heartbeat mechanisms
  
- **Consul**
  - Alternative service discovery
  - Health checks
  
### 2. API Gateway
- **Spring Cloud Gateway**
  - Routing
  - Load balancing
  - Rate limiting
  - Request filtering
  - Circuit breaking at gateway
  
- **Zuul** (legacy, if needed)

### 3. Configuration Management
- **Spring Cloud Config Server**
  - Centralized configuration
  - Git-backed configuration
  - Configuration refresh
  - Encryption/decryption
  
### 4. Circuit Breaker Pattern
- **Resilience4j**
  - Circuit breaker
  - Retry
  - Rate limiter
  - Bulkhead
  - Time limiter
  
### 5. Distributed Tracing
- **Zipkin**
  - Trace collection
  - Span visualization
  
- **Micrometer Tracing** (formerly Sleuth)
  - Trace ID propagation
  - Correlation IDs
  
### 6. Inter-Service Communication
- **Feign Client**
  - Declarative REST clients
  - Load balancing
  
- **Service-to-Service Authentication**
  - Token propagation
  - OAuth 2 client credentials
  
### 7. Distributed Data Management
- **Saga Pattern**
  - Choreography
  - Orchestration
  
- **Event Sourcing**
  - Event store
  - Event replay
  
### 8. Containerization & Orchestration
- **Docker**
  - Dockerfile creation
  - Multi-stage builds
  - Container registries
  
- **Kubernetes Deployment**
  - Deployment manifests
  - Services
  - ConfigMaps
  - Secrets
  - Ingress
  
### 9. Service Mesh
- **Istio**
  - Traffic management
  - Security policies
  - Observability
  
### 10. Microservices Patterns
- **Database per Service**
- **API Composition**
- **Strangler Fig Pattern**
- **Backends for Frontends (BFF)**
- **Sidecar Pattern**

### 11. Deployment Strategies
- **Blue-Green Deployment**
- **Canary Releases**
- **Rolling Updates**

### 12. Testing Strategies
- **Contract Testing** (Spring Cloud Contract)
- **Integration Testing** with Testcontainers
- **Chaos Engineering**

---

## Summary for Microservices Video Focus

Your Spring Boot Microservices video should **exclusively cover**:

1. **Service Discovery** (Eureka)
2. **API Gateway** (Spring Cloud Gateway)
3. **Centralized Configuration** (Config Server)
4. **Circuit Breaker & Resilience** (Resilience4j)
5. **Distributed Tracing** (Zipkin/Micrometer Tracing)
6. **Feign for Inter-Service Communication**
7. **Saga Pattern for Distributed Transactions**
8. **Docker & Kubernetes Deployment**
9. **Service Mesh** (optional/advanced)
10. **Microservices-Specific Patterns**

**Avoid duplicating**:
- Basic Spring Boot setup
- REST API creation
- Database access (JDBC/JPA)
- Security basics
- Messaging (Kafka/RabbitMQ)
- Actuator/Monitoring (already covered)
- Reactive programming (unless for reactive microservices)

---

**Date Created**: January 26, 2026  
**Author**: GitHub Copilot (Claude Sonnet 4.5)
