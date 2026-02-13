# Session 12: Spring WebFlux - Reactive APIs

**Domain Context:** Real-Time Logistics Shipment Tracking System  
**Chapter Coverage:** Spring in Action - Chapter 12  
**Date:** January 14, 2026  
**Focus:** Backend Core Engineering - Reactive API Development

---

## ⚠️ Deprecation Updates & Backend Focus

### Deprecated/Updated APIs (as of Spring Boot 3.3+ / Spring 6.x)

1. **WebSecurityConfigurerAdapter** 
   - ❌ Deprecated since Spring Security 5.7
   - ✅ Use: Component-based SecurityFilterChain @Bean approach

2. **User.withDefaultPasswordEncoder()**
   - ❌ Deprecated - insecure for production use
   - ✅ Use: Explicit PasswordEncoder with BCrypt

3. **RestTemplate**
   - ⚠️ In maintenance mode (not officially deprecated)
   - ✅ Use: WebClient for all backend service-to-service communication
   - Rationale: Blocking, doesn't support reactive streams

4. **@CrossOrigin**
   - ℹ️ Not deprecated but removed from examples
   - Rationale: Backend-focused document - CORS is typically configured at API Gateway level

5. **JDBC Drivers**
   - ⚠️ Blocking - incompatible with reactive streams
   - ✅ Use: R2DBC (Reactive Relational Database Connectivity) for reactive database access
   - Rationale: JDBC blocks threads waiting for database responses, defeating WebFlux benefits

### Backend Engineering Focus

This document is optimized for **core backend engineers** and focuses on:

✅ **Included:**
- Reactive API design patterns
- Non-blocking I/O with Netty
- Service-to-service HTTP communication (WebClient)
- Backend authentication (JWT, mTLS, OAuth2)
- Microservices integration patterns
- Performance optimization for high-throughput APIs
- Database integration with R2DBC (reactive drivers)
- Testing backend APIs with WebTestClient

❌ **Excluded:**
- Frontend integrations (CORS configuration)
- Browser-specific concerns
- UI frameworks (React, Angular, Vue)
- Server-Sent Events (SSE) for browser streaming
- WebSocket client implementations

---

## 📋 12-Step Execution Plan

### Phase 1: Foundations & Architecture
- **Step 1:** The Blueprint - TOC & .NET Mappings (≤1200 chars)
- **Step 2:** Blocking vs Non-Blocking - Event Loop Fundamentals (≤1200 chars)
- **Step 3:** Spring WebFlux Architecture & Dependency Setup (≤1200 chars)

### Phase 2: Reactive Controllers
- **Step 4:** Reactive Types - Mono & Flux with Logistics Examples (≤1200 chars)
- **Step 5:** GET Endpoints - Fetching Shipments (Single & Collections) (≤1200 chars)
- **Step 6:** POST/PUT/DELETE - Creating & Updating Shipments (≤1200 chars)

### Phase 3: Functional Programming Model
- **Step 7:** Functional Request Handlers - RouterFunction Approach (≤1200 chars)
- **Step 8:** Testing Reactive APIs - WebTestClient Deep Dive (≤1200 chars)

### Phase 4: Backend HTTP Client (Service-to-Service Communication)
- **Step 9:** WebClient Basics - GET Operations (≤1200 chars)
- **Step 10:** WebClient Advanced - POST/PUT/DELETE & Error Handling (≤1200 chars)

### Phase 5: Security & Integration
- **Step 11:** Securing Reactive APIs - WebFlux Security (≤1200 chars)
- **Step 12:** Complete Integration + JVM Internals + Mermaid + Interview (≤1200 chars)

---

## ✅ Execution Status
- [x] Step 1: The Blueprint
- [x] Step 2: Event Loop Foundations
- [x] Step 3: WebFlux Architecture
- [x] Step 4: Mono & Flux
- [x] Step 5: GET Endpoints
- [x] Step 6: POST/PUT/DELETE
- [x] Step 7: Functional Handlers
- [x] Step 8: Testing
- [x] Step 9: WebClient GET
- [x] Step 10: WebClient Advanced
- [x] Step 11: Security
- [x] Step 12: Integration & Internals

---

## Step 1: The Blueprint - Table of Contents

### Sequential Learning Path

1. **Blocking vs Non-Blocking I/O**
   - .NET: `async/await` (TAP - Task-based Async Pattern)
   - Status: ✅ Current - Foundation for reactive
   
2. **Event Loop Architecture**
   - .NET: `Kestrel` server architecture, `SynchronizationContext`
   - Status: ✅ Current - Core to Netty/WebFlux

3. **Reactive Streams Specification**
   - .NET: `IAsyncEnumerable<T>`, `System.Reactive` (Rx.NET)
   - Status: ✅ Current - Industry standard

4. **Project Reactor (Flux/Mono)**
   - .NET: `Task<T>` (Mono), `IAsyncEnumerable<T>` (Flux), Rx.NET `IObservable<T>`
   - Status: ✅ Current - Spring's reactive foundation

5. **Spring WebFlux Framework**
   - .NET: Minimal APIs with async handlers
   - Status: ✅ Current - NOT servlet-based
   - Modern: Preferred over Spring MVC for reactive workloads

6. **@RestController (Annotation Model)**
   - .NET: `[ApiController]` + `ControllerBase`
   - Status: ✅ Current - Shared with Spring MVC
   - Modern: Still valid in Spring Boot 3.3+

7. **Functional Endpoints (RouterFunction)**
   - .NET: `MapGet/MapPost` in Minimal APIs
   - Status: ✅ Current - Alternative to annotations
   - Modern: Preferred for pure functional style

8. **WebTestClient**
   - .NET: `WebApplicationFactory<T>` + `HttpClient`
   - Status: ✅ Current - Reactive testing tool

9. **WebClient (Reactive HTTP Client)**
   - .NET: `HttpClient` with async methods
   - Status: ✅ Current - Replaces RestTemplate
   - Deprecation: ⚠️ RestTemplate blocking (legacy)

10. **ReactiveUserDetailsService**
    - .NET: Custom async authentication providers
    - Status: ✅ Current - Security for reactive APIs
    - Modern: Works with Spring Security 6.x, integrates with R2DBC for reactive DB access

11. **Netty Server**
    - .NET: `Kestrel` (async I/O server)
    - Status: ✅ Current - Default for WebFlux
    - Modern: Supports virtual threads (Java 21+)

12. **ServerHttpSecurity**
    - .NET: `AuthenticationBuilder` + `AuthorizationPolicyBuilder`
    - Status: ✅ Current - Reactive security config
    - Modern: Spring Security 6.2+ (Jakarta EE 10)

---

## Step 2: Blocking vs Non-Blocking - Event Loop Fundamentals

### From First Principles

**The Problem: Traditional Thread-Per-Request Model**

Imagine a logistics warehouse with 100 loading docks (threads) and 1000 delivery trucks (requests) arriving hourly.

**Blocking Model (Spring MVC):**
```
Truck arrives → Dock assigned → Worker waits for cargo scan (I/O)
                                ↓
                          DOCK IDLE (blocked)
                                ↓
                          Cargo scanned → Truck loaded → Dock released
```

**Issue:** If cargo scanning takes 5 seconds, the dock (thread) sits idle. With 1000 trucks, you need 1000 docks OR trucks wait in long queues.

**Non-Blocking Model (Spring WebFlux):**
```
Truck arrives → Register callback → Dock immediately free for next truck
                     ↓
              (Cargo scanned in background)
                     ↓
              Callback triggered → Dock briefly assigns, loads, releases
```

**Benefit:** 10 docks can handle 1000 trucks by never blocking.

---

### The Event Loop Explained

**Real-World Analogy:** Restaurant Kitchen

**Blocking (Traditional):**
- Chef 1: Takes order → Waits for oven (blocked) → Plates food
- Chef 2: Takes order → Waits for grill (blocked) → Plates food
- 10 chefs can handle ~10 concurrent orders

**Non-Blocking (Event Loop):**
- Chef: Takes order → Puts in oven → Registers timer callback
- Chef: Takes next order → Puts on grill → Registers callback
- Chef: Hears oven beep → Plates that order
- 1 chef handles 50 concurrent orders

---

### Technical View: Thread Usage

**Spring MVC (Blocking):**
```
Client Request → Servlet Container (Tomcat)
                      ↓
                Thread Pool (200 threads)
                      ↓
                Thread assigned to request
                      ↓
                Waits for DB query (thread blocked)
                      ↓
                Response sent → Thread returned to pool
```

**Cost:** Each request holds a thread (1MB stack) even when waiting.

**Spring WebFlux (Non-Blocking):**
```
Client Request → Netty (Event Loop)
                      ↓
                CPU Core Threads (8 threads on 4-core CPU)
                      ↓
                Request handled → DB query callback registered
                      ↓
                Thread immediately handles next request
                      ↓
                DB callback received → Thread briefly handles response
```

**Cost:** 8 threads can handle thousands of concurrent requests.

---

### Checkpoint Question 1

**Scenario:** Your logistics API receives 5000 tracking requests/second. Each request queries a database (50ms latency). You have a 4-core server.

**Question:** With Spring MVC (200-thread pool), what's the maximum throughput?

**Answer:**
- Each request blocks a thread for 50ms
- Throughput = 200 threads × (1000ms / 50ms) = 4000 requests/second
- **Result: System saturated, requests queue up**

With Spring WebFlux (8 event loop threads):
- Threads never block on I/O
- Throughput = Limited by DB, not threads
- **Result: 8 threads handle 5000 req/sec easily**

---

### Checkpoint Question 2

**Scenario:** You need to call 3 external APIs (weather, traffic, warehouse status) to calculate shipment ETA. Each API takes 200ms.

**Question:** How long does Spring MVC vs WebFlux take?

**Answer:**

**Spring MVC (Sequential blocking):**
```java
String weather = restTemplate.getForObject(weatherApi);  // 200ms
String traffic = restTemplate.getForObject(trafficApi);  // 200ms  
String warehouse = restTemplate.getForObject(whApi);     // 200ms
// Total: 600ms + thread blocked entire time
```

**Spring WebFlux (Parallel non-blocking):**
```java
Mono<String> weather = webClient.get().uri(weatherApi).retrieve().bodyToMono(String.class);
Mono<String> traffic = webClient.get().uri(trafficApi).retrieve().bodyToMono(String.class);
Mono<String> warehouse = webClient.get().uri(whApi).retrieve().bodyToMono(String.class);

Mono.zip(weather, traffic, warehouse)  // Executes in parallel
// Total: 200ms (all three run concurrently) + thread never blocked
```

---

### Key Takeaway

**Use WebFlux when:**
- High I/O operations (DB, HTTP calls, file systems)
- Need to handle many concurrent connections
- Latency from external services

**Stick with Spring MVC when:**
- CPU-intensive processing (data transformations)
- Blocking libraries (JDBC, some security frameworks)
- Team unfamiliar with reactive patterns

---

## Step 3: Spring WebFlux Architecture & Dependency Setup

### Architecture Comparison

**Spring MVC Stack:**
```
┌─────────────────────────────────┐
│   @RestController               │ ← Your code
├─────────────────────────────────┤
│   Spring MVC (DispatcherServlet)│ ← Framework
├─────────────────────────────────┤
│   Servlet API (3.1+)            │ ← Abstraction
├─────────────────────────────────┤
│   Tomcat/Jetty (Servlet Container)│ ← Server
└─────────────────────────────────┘
```

**Spring WebFlux Stack:**
```
┌─────────────────────────────────┐
│   @RestController / RouterFunction│ ← Your code (same annotations!)
├─────────────────────────────────┤
│   Spring WebFlux                │ ← Framework
├─────────────────────────────────┤
│   Reactive HTTP API             │ ← Abstraction (NOT Servlet)
├─────────────────────────────────┤
│   Netty/Undertow/Tomcat         │ ← Server (any non-blocking)
└─────────────────────────────────┘
```

**Key Difference:** WebFlux does NOT depend on Servlet API. It uses Reactive Streams instead.

---

### Setting Up WebFlux in VS Code

**Prerequisite Extensions:**
1. Extension Pack for Java (Microsoft)
2. Spring Boot Extension Pack (VMware)
3. Maven for Java

**Step-by-Step Project Setup:**

**Option 1: Using Spring Initializr in VS Code**

1. `Ctrl+Shift+P` → "Spring Initializr: Create a Maven Project"
2. Select:
   - Spring Boot version: `3.3.0` or higher
   - Language: `Java`
   - Group: `com.logistics`
   - Artifact: `shipment-tracker`
   - Packaging: `Jar`
   - Java version: `21`

3. Add dependencies:
   - **Spring Reactive Web** (this is WebFlux)
   - **Lombok** (optional, reduces boilerplate)
   - **Spring Data R2DBC** (for reactive database, we'll cover in next chapter)

4. Generate and open

**Option 2: Manual pom.xml**

Create `shipment-tracker/pom.xml`:
```xml
<dependencies>
    <!-- WebFlux instead of spring-boot-starter-web -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-webflux</artifactId>
    </dependency>
    
    <!-- Testing support -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-test</artifactId>
        <scope>test</scope>
    </dependency>
    
    <dependency>
        <groupId>io.projectreactor</groupId>
        <artifactId>reactor-test</artifactId>
        <scope>test</scope>
    </dependency>
</dependencies>
```

**Project Structure:**
```
shipment-tracker/
├── src/
│   ├── main/
│   │   ├── java/com/logistics/
│   │   │   ├── ShipmentTrackerApplication.java
│   │   │   ├── controller/
│   │   │   ├── model/
│   │   │   ├── repository/
│   │   │   └── service/
│   │   └── resources/
│   │       └── application.yml
│   └── test/
│       └── java/com/logistics/
└── pom.xml
```

---

### Key Dependency Differences

**Spring MVC:**
```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-web</artifactId>
    <!-- Includes: Tomcat, Jackson, Spring MVC -->
</dependency>
```

**Spring WebFlux:**
```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-webflux</artifactId>
    <!-- Includes: Netty, Jackson, Spring WebFlux, Reactor -->
</dependency>
```

**Side Effect:** Default server changes from **Tomcat** (servlet-based) to **Netty** (event-driven).

---

### Checkpoint Question 3

**Scenario:** You accidentally include BOTH `spring-boot-starter-web` and `spring-boot-starter-webflux` in your pom.xml.

**Question:** What happens when you run the application?

**Answer:**
Spring Boot detects BOTH dependencies and defaults to **Spring MVC** (servlet-based). WebFlux is ignored.

**Why?** Spring Boot's auto-configuration has precedence rules:
1. If servlet classes are on classpath → Use Spring MVC
2. Only if NO servlet classes → Use WebFlux

**Fix:** Remove `spring-boot-starter-web` entirely. Your pom should have ONLY `spring-boot-starter-webflux`.

**Verification:** Check startup logs:
```
Netty started on port 8080  ✅ WebFlux
Tomcat started on port 8080 ❌ Spring MVC (wrong!)
```

---

### Checkpoint Question 4

**Scenario:** Your logistics app needs to support BOTH:
- Public tracking API (high volume, read-only) → Reactive
- Internal admin API (low volume, CRUD) → Traditional

**Question:** Can you mix Spring MVC and WebFlux in one application?

**Answer:**
**No, not in the same application context.** Spring Boot chooses ONE web framework at startup.

**Solutions:**

**Option 1: Separate Services (Recommended)**
```
tracking-service/  → WebFlux (port 8080)
admin-service/     → Spring MVC (port 8081)
```

**Option 2: Use WebFlux for Both**
```java
@RestController
public class AdminController {
    // Even simple CRUD works fine in WebFlux
    @GetMapping("/admin/shipments")
    public Flux<Shipment> getAllShipments() {
        return repository.findAll(); // Reactive
    }
}
```

WebFlux can handle "non-reactive" style code, but you lose blocking benefits.

**Best Practice:** Choose WebFlux if majority of endpoints are I/O-bound. Use Spring MVC if CPU-bound or team prefers traditional style.

---

## Step 4: Reactive Types - Mono & Flux with Logistics Examples

### Understanding Mono and Flux from First Principles

**The Problem They Solve:**

Traditional Java collections are **eager** and **finite**:
```java
List<Shipment> shipments = repository.findAll(); // Loads ALL into memory
// If 1 million shipments → OutOfMemoryError
```

Reactive types are **lazy** and can be **infinite**:
```java
Flux<Shipment> shipments = repository.findAll(); // Returns immediately
// Nothing happens until someone subscribes
// Items flow one-by-one, never all in memory
```

---

### Mono<T> - Zero or One Item

**Real-World Analogy:** Tracking a specific shipment by ID.

**Mental Model:** Like `Optional<T>` but asynchronous.

```java
// Traditional (blocking)
Optional<Shipment> shipment = repository.findById("SH12345");
if (shipment.isPresent()) {
    System.out.println(shipment.get());
}

// Reactive (non-blocking)
Mono<Shipment> shipmentMono = repository.findById("SH12345");
shipmentMono.subscribe(
    shipment -> System.out.println(shipment),  // onNext
    error -> System.err.println(error),        // onError
    () -> System.out.println("Complete")       // onComplete
);
```

**Key Characteristics:**
- Emits **0 or 1** item
- Completes after emitting (or immediately if empty)
- Lazy: Nothing happens until `.subscribe()` is called

---

### Flux<T> - Zero to Many Items

**Real-World Analogy:** Streaming all active shipments in a warehouse.

**Mental Model:** Like `Stream<T>` but asynchronous + push-based.

```java
// Traditional (eager, all in memory)
List<Shipment> shipments = repository.findAll();
for (Shipment s : shipments) {
    System.out.println(s);
}

// Reactive (lazy, streamed)
Flux<Shipment> shipmentFlux = repository.findAll();
shipmentFlux.subscribe(
    shipment -> System.out.println(shipment),  // onNext (called N times)
    error -> System.err.println(error),        // onError
    () -> System.out.println("All done")       // onComplete
);
```

**Key Characteristics:**
- Emits **0 to N** items
- Items arrive over time (streaming)
- Can be infinite (e.g., live tracking updates)

---

### Creating Mono and Flux

**Logistics Domain Models:**

```java
// src/main/java/com/logistics/model/Shipment.java
package com.logistics.model;

import java.time.LocalDateTime;

public class Shipment {
    private String id;
    private String trackingNumber;
    private String origin;
    private String destination;
    private ShipmentStatus status;
    private LocalDateTime estimatedDelivery;
    
    // Constructors, getters, setters
}

enum ShipmentStatus {
    PENDING, IN_TRANSIT, OUT_FOR_DELIVERY, DELIVERED, DELAYED
}
```

**Creating Mono:**

```java
// Empty Mono (like Optional.empty())
Mono<Shipment> empty = Mono.empty();

// Mono with value
Mono<Shipment> shipment = Mono.just(
    new Shipment("SH001", "ABC123", "NYC", "LA", ShipmentStatus.IN_TRANSIT)
);

// Mono from Supplier (lazy)
Mono<Shipment> lazy = Mono.fromSupplier(() -> {
    System.out.println("Creating shipment...");
    return new Shipment(...);
}); // Prints nothing until subscribed

// Mono with error
Mono<Shipment> error = Mono.error(
    new ShipmentNotFoundException("SH999 not found")
);
```

**Creating Flux:**

```java
// Flux from varargs
Flux<Shipment> three = Flux.just(
    new Shipment("SH001", ...),
    new Shipment("SH002", ...),
    new Shipment("SH003", ...)
);

// Flux from collection
List<Shipment> list = Arrays.asList(...);
Flux<Shipment> fromList = Flux.fromIterable(list);

// Flux from range
Flux<Integer> numbers = Flux.range(1, 10); // 1 to 10

// Infinite Flux (ticking every second)
Flux<Long> clock = Flux.interval(Duration.ofSeconds(1));
```

---

### Checkpoint Question 5

**Scenario:** You're building a monitoring API endpoint that provides:
1. Total shipments today (single number)
2. Live feed of shipments being delivered (continuous stream for monitoring systems)

**Question:** Which reactive type for each?

**Answer:**

1. **Total shipments → Mono<Long>**
   ```java
   Mono<Long> totalToday = repository.countByDate(LocalDate.now());
   // Emits one number, then completes
   ```

2. **Live feed → Flux<Shipment>**
   ```java
   Flux<Shipment> liveFeed = repository.findByStatus(ShipmentStatus.OUT_FOR_DELIVERY)
       .delayElements(Duration.ofSeconds(2)); // Simulates real-time
   // Emits shipments as they update, never completes (infinite)
   ```

---

### Checkpoint Question 6

**Scenario:** Your code does this:
```java
Flux<Shipment> shipments = repository.findAll();
System.out.println("Retrieved all shipments");
```

**Question:** How many shipments are loaded into memory after this code runs?

**Answer:**
**Zero.** The code creates a Flux (a recipe for data), but **nothing is executed** until you call `.subscribe()`.

This is lazy evaluation:
```java
Flux<Shipment> shipments = repository.findAll(); // Just a blueprint
// No DB query yet!

shipments.subscribe(); // NOW the query executes
```

**Why this matters:** You can build complex pipelines without executing them, then trigger once.

---

### Common Operations

**Transforming Data (map):**
```java
Flux<Shipment> shipments = repository.findAll();

Flux<String> trackingNumbers = shipments
    .map(shipment -> shipment.getTrackingNumber());
// Transforms each Shipment → String
```

**Filtering (filter):**
```java
Flux<Shipment> delayed = shipments
    .filter(s -> s.getStatus() == ShipmentStatus.DELAYED);
// Only keeps delayed shipments
```

**Limiting (take):**
```java
Flux<Shipment> firstTen = shipments.take(10);
// Takes first 10, then completes
```

**Flattening (flatMap):**
```java
Flux<Shipment> enriched = shipments
    .flatMap(s -> fetchWeatherData(s.getDestination())
        .map(weather -> s.setWeatherInfo(weather))
    );
// For each shipment, makes async call, waits for result
```

---

## Step 5: GET Endpoints - Fetching Shipments (Single & Collections)

### Building Your First Reactive Controller

**Create the Repository Interface:**

```java
// src/main/java/com/logistics/repository/ShipmentRepository.java
package com.logistics.repository;

import com.logistics.model.Shipment;
import reactor.core.publisher.Flux;
import reactor.core.publisher.Mono;

public interface ShipmentRepository {
    Mono<Shipment> findById(String id);
    Flux<Shipment> findAll();
    Flux<Shipment> findByStatus(String status);
    Mono<Shipment> save(Shipment shipment);
    Mono<Void> deleteById(String id);
}
```

**Mock Implementation (for now):**

```java
// src/main/java/com/logistics/repository/InMemoryShipmentRepository.java
package com.logistics.repository;

import com.logistics.model.Shipment;
import com.logistics.model.ShipmentStatus;
import org.springframework.stereotype.Repository;
import reactor.core.publisher.Flux;
import reactor.core.publisher.Mono;

import java.time.LocalDateTime;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

@Repository
public class InMemoryShipmentRepository implements ShipmentRepository {
    
    private final Map<String, Shipment> storage = new ConcurrentHashMap<>();
    
    public InMemoryShipmentRepository() {
        // Seed data
        storage.put("SH001", new Shipment("SH001", "TRK001", "NYC", "LA", 
            ShipmentStatus.IN_TRANSIT, LocalDateTime.now().plusDays(2)));
        storage.put("SH002", new Shipment("SH002", "TRK002", "CHI", "MIA", 
            ShipmentStatus.OUT_FOR_DELIVERY, LocalDateTime.now().plusHours(4)));
        storage.put("SH003", new Shipment("SH003", "TRK003", "SEA", "BOS", 
            ShipmentStatus.DELIVERED, LocalDateTime.now().minusHours(1)));
    }
    
    @Override
    public Mono<Shipment> findById(String id) {
        return Mono.justOrEmpty(storage.get(id));
    }
    
    @Override
    public Flux<Shipment> findAll() {
        return Flux.fromIterable(storage.values());
    }
    
    @Override
    public Flux<Shipment> findByStatus(String status) {
        return Flux.fromIterable(storage.values())
            .filter(s -> s.getStatus().name().equals(status));
    }
    
    @Override
    public Mono<Shipment> save(Shipment shipment) {
        storage.put(shipment.getId(), shipment);
        return Mono.just(shipment);
    }
    
    @Override
    public Mono<Void> deleteById(String id) {
        storage.remove(id);
        return Mono.empty();
    }
}
```

---

### Reactive Controller - GET Single Shipment

**The Pattern:** Return `Mono<T>` for single resources.

```java
// src/main/java/com/logistics/controller/ShipmentController.java
package com.logistics.controller;

import com.logistics.model.Shipment;
import com.logistics.repository.ShipmentRepository;
import org.springframework.web.bind.annotation.*;
import reactor.core.publisher.Mono;

@RestController
@RequestMapping("/api/shipments")
public class ShipmentController {
    
    private final ShipmentRepository repository;
    
    public ShipmentController(ShipmentRepository repository) {
        this.repository = repository;
    }
    
    @GetMapping("/{id}")
    public Mono<Shipment> getShipmentById(@PathVariable String id) {
        return repository.findById(id);
    }
}
```

**What Happens Under the Hood:**

1. Client requests `GET /api/shipments/SH001`
2. Spring WebFlux invokes `getShipmentById("SH001")`
3. Method returns `Mono<Shipment>` **immediately** (doesn't wait for DB)
4. Spring subscribes to the Mono internally
5. When Mono emits data → Spring serializes to JSON → Sends response
6. If Mono is empty → Spring sends HTTP 404 automatically

**Key Difference from Spring MVC:**
```java
// Spring MVC (blocking)
@GetMapping("/{id}")
public Shipment getShipment(@PathVariable String id) {
    return repository.findById(id); // Method waits here
}

// Spring WebFlux (non-blocking)
@GetMapping("/{id}")
public Mono<Shipment> getShipment(@PathVariable String id) {
    return repository.findById(id); // Returns immediately
}
```

---

### Reactive Controller - GET Collection

**The Pattern:** Return `Flux<T>` for collections.

```java
@GetMapping
public Flux<Shipment> getAllShipments() {
    return repository.findAll();
}
```

**With Query Parameters:**

```java
@GetMapping
public Flux<Shipment> getShipments(
    @RequestParam(required = false) String status) {
    
    if (status != null) {
        return repository.findByStatus(status);
    }
    return repository.findAll();
}
```

**Test it:**
- `GET /api/shipments` → Returns all
- `GET /api/shipments?status=IN_TRANSIT` → Filtered

---

### Limiting Results

**Problem:** What if you have 1 million shipments?

```java
@GetMapping("/recent")
public Flux<Shipment> getRecentShipments() {
    return repository.findAll()
        .take(20)  // Limit to first 20
        .sort((a, b) -> b.getEstimatedDelivery()
            .compareTo(a.getEstimatedDelivery()));
}
```

**Why this works:** Flux is lazy. Only 20 items are loaded into memory, even if DB has millions.

---

### Checkpoint Question 7

**Scenario:** Your controller does this:
```java
@GetMapping("/{id}")
public Mono<Shipment> getShipment(@PathVariable String id) {
    Mono<Shipment> shipment = repository.findById(id);
    System.out.println("Found: " + shipment);
    return shipment;
}
```

**Question:** What gets printed when you call `GET /api/shipments/SH001`?

**Answer:**
```
Found: MonoJustOrEmpty
```

**Why?** The Mono hasn't been subscribed yet, so it's just a container. You're printing the Mono object itself, not the Shipment inside.

**To print the actual shipment:**
```java
@GetMapping("/{id}")
public Mono<Shipment> getShipment(@PathVariable String id) {
    return repository.findById(id)
        .doOnNext(s -> System.out.println("Found: " + s)); // Side effect
}
```

`doOnNext()` executes when Mono emits, but doesn't modify the stream.

---

### Checkpoint Question 8

**Scenario:** You want to return HTTP 404 if shipment not found:

```java
@GetMapping("/{id}")
public Mono<Shipment> getShipment(@PathVariable String id) {
    return repository.findById(id);
}
```

**Question:** Does this already return 404 for missing shipments?

**Answer:**
**Yes!** Spring WebFlux automatically converts:
- Empty Mono → HTTP 404 (Not Found)
- Mono with data → HTTP 200 (OK)
- Mono with error → HTTP 500 (Internal Server Error)

**Custom Error Handling:**
```java
@GetMapping("/{id}")
public Mono<Shipment> getShipment(@PathVariable String id) {
    return repository.findById(id)
        .switchIfEmpty(Mono.error(
            new ResponseStatusException(HttpStatus.NOT_FOUND, 
                "Shipment " + id + " not found")
        ));
}
```

---

## Step 6: POST/PUT/DELETE - Creating & Updating Shipments

### POST - Creating Resources

**The Pattern:** Accept `Mono<T>` as input, return `Mono<T>` as output.

```java
@PostMapping
@ResponseStatus(HttpStatus.CREATED)
public Mono<Shipment> createShipment(@RequestBody Mono<Shipment> shipmentMono) {
    return shipmentMono.flatMap(shipment -> {
        shipment.setId("SH" + System.currentTimeMillis()); // Generate ID
        return repository.save(shipment);
    });
}
```

**What's Different from Spring MVC?**

**Spring MVC (blocking):**
```java
@PostMapping
public Shipment create(@RequestBody Shipment shipment) {
    // Method waits for request body to be fully parsed
    shipment.setId(...);
    return repository.save(shipment); // Blocks until saved
}
```

**Spring WebFlux (non-blocking):**
```java
@PostMapping
public Mono<Shipment> create(@RequestBody Mono<Shipment> shipmentMono) {
    // Method returns immediately, before request body arrives
    return shipmentMono.flatMap(repository::save);
    // Chaining operations, nothing blocks
}
```

**When Spring Subscribes:**
1. Request starts arriving (body streaming)
2. Controller method invoked → Returns Mono immediately
3. Spring subscribes to returned Mono
4. When body fully parsed → `shipmentMono` emits → flatMap executes → save() called
5. When save completes → Response sent

---

### Alternative: Non-Reactive Request Body

**If you don't need streaming request bodies:**

```java
@PostMapping
@ResponseStatus(HttpStatus.CREATED)
public Mono<Shipment> createShipment(@RequestBody Shipment shipment) {
    shipment.setId("SH" + System.currentTimeMillis());
    return repository.save(shipment);
}
```

**When to use each:**
- `@RequestBody Mono<T>` → Large payloads, streaming data
- `@RequestBody T` → Small payloads, simpler code

---

### PUT - Updating Resources

```java
@PutMapping("/{id}")
public Mono<Shipment> updateShipment(
    @PathVariable String id,
    @RequestBody Shipment updatedShipment) {
    
    return repository.findById(id)
        .flatMap(existing -> {
            // Update fields
            existing.setStatus(updatedShipment.getStatus());
            existing.setEstimatedDelivery(updatedShipment.getEstimatedDelivery());
            return repository.save(existing);
        })
        .switchIfEmpty(Mono.error(
            new ResponseStatusException(HttpStatus.NOT_FOUND)
        ));
}
```

**Flow:**
1. Find existing shipment by ID
2. If found → Update fields → Save
3. If not found → Return error

**Why `flatMap`?** Because `repository.save()` returns `Mono<Shipment>`. If we used `map()`, we'd get `Mono<Mono<Shipment>>` (nested). `flatMap()` flattens it.

---

### PATCH - Partial Updates

```java
@PatchMapping("/{id}/status")
public Mono<Shipment> updateStatus(
    @PathVariable String id,
    @RequestParam String status) {
    
    return repository.findById(id)
        .flatMap(shipment -> {
            shipment.setStatus(ShipmentStatus.valueOf(status));
            return repository.save(shipment);
        })
        .switchIfEmpty(Mono.error(
            new ResponseStatusException(HttpStatus.NOT_FOUND)
        ));
}
```

**Usage:** `PATCH /api/shipments/SH001/status?status=DELIVERED`

---

### DELETE - Removing Resources

```java
@DeleteMapping("/{id}")
@ResponseStatus(HttpStatus.NO_CONTENT)
public Mono<Void> deleteShipment(@PathVariable String id) {
    return repository.findById(id)
        .flatMap(shipment -> repository.deleteById(id))
        .switchIfEmpty(Mono.error(
            new ResponseStatusException(HttpStatus.NOT_FOUND)
        ));
}
```

**Why `Mono<Void>`?** DELETE typically doesn't return a body. `Void` signals "no data".

**Alternative (simpler, no 404 check):**
```java
@DeleteMapping("/{id}")
@ResponseStatus(HttpStatus.NO_CONTENT)
public Mono<Void> deleteShipment(@PathVariable String id) {
    return repository.deleteById(id);
}
```

---

### Checkpoint Question 9

**Scenario:** You have this POST endpoint:
```java
@PostMapping
public Mono<Shipment> create(@RequestBody Mono<Shipment> shipmentMono) {
    return shipmentMono
        .map(s -> { s.setId("SH" + System.currentTimeMillis()); return s; })
        .flatMap(repository::save);
}
```

**Question:** Client sends a POST request. When is the ID generated?

**Answer:**
**After the request body is fully parsed.** Here's the timeline:

1. Client sends POST → `{"trackingNumber": "TRK999", ...}`
2. Controller method invoked → Returns Mono (ID not generated yet)
3. Spring subscribes to returned Mono
4. Request body streaming completes → `shipmentMono` emits Shipment object
5. `.map()` executes → ID generated NOW
6. `.flatMap()` executes → Saved to repository
7. Response sent

**Key Point:** Operations inside Mono/Flux chains don't execute until subscription.

---

### Checkpoint Question 10

**Scenario:** Your PUT endpoint has a bug:
```java
@PutMapping("/{id}")
public Mono<Shipment> update(@PathVariable String id, @RequestBody Shipment updated) {
    return repository.findById(id)
        .map(existing -> {
            existing.setStatus(updated.getStatus());
            repository.save(existing); // BUG!
            return existing;
        });
}
```

**Question:** What's wrong? Will the shipment be saved?

**Answer:**
**No, it won't be saved!** The bug is calling `repository.save()` inside `.map()` without returning its Mono.

**What happens:**
```java
.map(existing -> {
    existing.setStatus(updated.getStatus());
    repository.save(existing); // Returns Mono<Shipment>, but we ignore it
    return existing; // We return the unsaved object
});
```

The `repository.save()` returns a `Mono<Shipment>`, but nobody subscribes to it. Remember: **Reactive streams are lazy**. No subscription = no execution.

**Fix:** Use `flatMap()` to chain Monos:
```java
@PutMapping("/{id}")
public Mono<Shipment> update(@PathVariable String id, @RequestBody Shipment updated) {
    return repository.findById(id)
        .flatMap(existing -> {
            existing.setStatus(updated.getStatus());
            return repository.save(existing); // Return the Mono
        });
}
```

**Rule of Thumb:**
- `map()` → Transform data (synchronous)
- `flatMap()` → Call another async operation (returns Mono/Flux)

---

### Complete Controller Example

```java
package com.logistics.controller;

import com.logistics.model.Shipment;
import com.logistics.model.ShipmentStatus;
import com.logistics.repository.ShipmentRepository;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import reactor.core.publisher.Flux;
import reactor.core.publisher.Mono;

@RestController
@RequestMapping("/api/shipments")
public class ShipmentController {
    
    private final ShipmentRepository repository;
    
    public ShipmentController(ShipmentRepository repository) {
        this.repository = repository;
    }
    
    // GET all
    @GetMapping
    public Flux<Shipment> getAllShipments(
        @RequestParam(required = false) String status) {
        return status != null 
            ? repository.findByStatus(status)
            : repository.findAll();
    }
    
    // GET recent (limit 20)
    @GetMapping(params = "recent")
    public Flux<Shipment> getRecentShipments() {
        return repository.findAll().take(20);
    }
    
    // GET by ID
    @GetMapping("/{id}")
    public Mono<Shipment> getShipmentById(@PathVariable String id) {
        return repository.findById(id)
            .switchIfEmpty(Mono.error(
                new ResponseStatusException(HttpStatus.NOT_FOUND, 
                    "Shipment not found: " + id)
            ));
    }
    
    // POST create
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Mono<Shipment> createShipment(@RequestBody Shipment shipment) {
        shipment.setId("SH" + System.currentTimeMillis());
        return repository.save(shipment);
    }
    
    // PUT update
    @PutMapping("/{id}")
    public Mono<Shipment> updateShipment(
        @PathVariable String id,
        @RequestBody Shipment updated) {
        
        return repository.findById(id)
            .flatMap(existing -> {
                existing.setTrackingNumber(updated.getTrackingNumber());
                existing.setStatus(updated.getStatus());
                existing.setEstimatedDelivery(updated.getEstimatedDelivery());
                return repository.save(existing);
            })
            .switchIfEmpty(Mono.error(
                new ResponseStatusException(HttpStatus.NOT_FOUND)
            ));
    }
    
    // DELETE
    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public Mono<Void> deleteShipment(@PathVariable String id) {
        return repository.findById(id)
            .flatMap(shipment -> repository.deleteById(id))
            .switchIfEmpty(Mono.error(
                new ResponseStatusException(HttpStatus.NOT_FOUND)
            ));
    }
}
```

---

## Step 7: Functional Request Handlers - RouterFunction Approach

### Why Functional Programming Model?

**Problems with Annotations:**

1. **Split Definition:** `@GetMapping` says "what" (handle GET), but "how" is in framework code you can't see
2. **Debugging:** Can't set breakpoints on annotations
3. **Customization:** Hard to extend behavior
4. **Testing:** Must load Spring context

**Functional Model Benefits:**
- All routing logic in one place (explicit)
- Pure functions (easier to test)
- No magic, no reflection
- More familiar to developers from functional languages

---

### The Four Core Types

**1. RequestPredicate** - Declares which requests to handle
```java
RequestPredicate getPredicate = GET("/api/shipments/{id}");
RequestPredicate postPredicate = POST("/api/shipments");
```

**2. RouterFunction** - Maps predicates to handlers
```java
RouterFunction<ServerResponse> route = route(getPredicate, handlerFunction);
```

**3. ServerRequest** - Represents HTTP request
```java
String id = request.pathVariable("id");
Mono<Shipment> body = request.bodyToMono(Shipment.class);
```

**4. ServerResponse** - Represents HTTP response
```java
ServerResponse.ok().body(shipmentMono, Shipment.class);
```

---

### Hello World Functional Example

```java
// src/main/java/com/logistics/config/RouterConfig.java
package com.logistics.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.reactive.function.server.RouterFunction;
import org.springframework.web.reactive.function.server.ServerResponse;
import reactor.core.publisher.Mono;

import static org.springframework.web.reactive.function.server.RequestPredicates.GET;
import static org.springframework.web.reactive.function.server.RouterFunctions.route;
import static org.springframework.web.reactive.function.server.ServerResponse.ok;

@Configuration
public class RouterConfig {
    
    @Bean
    public RouterFunction<ServerResponse> helloRoute() {
        return route(
            GET("/hello"),
            request -> ok().bodyValue("Hello from Functional API!")
        );
    }
}
```

**Test:** `GET /hello` → Returns "Hello from Functional API!"

---

### Converting ShipmentController to Functional Style

**Step 1: Create Handler Class**

```java
// src/main/java/com/logistics/handler/ShipmentHandler.java
package com.logistics.handler;

import com.logistics.model.Shipment;
import com.logistics.repository.ShipmentRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import org.springframework.web.reactive.function.server.ServerRequest;
import org.springframework.web.reactive.function.server.ServerResponse;
import org.springframework.web.server.ResponseStatusException;
import reactor.core.publisher.Mono;

import java.net.URI;

@Component
public class ShipmentHandler {
    
    private final ShipmentRepository repository;
    
    public ShipmentHandler(ShipmentRepository repository) {
        this.repository = repository;
    }
    
    // GET all shipments
    public Mono<ServerResponse> getAllShipments(ServerRequest request) {
        String status = request.queryParam("status").orElse(null);
        
        return ServerResponse.ok()
            .body(
                status != null 
                    ? repository.findByStatus(status)
                    : repository.findAll(),
                Shipment.class
            );
    }
    
    // GET shipment by ID
    public Mono<ServerResponse> getShipmentById(ServerRequest request) {
        String id = request.pathVariable("id");
        
        return repository.findById(id)
            .flatMap(shipment -> ServerResponse.ok().bodyValue(shipment))
            .switchIfEmpty(ServerResponse.notFound().build());
    }
    
    // POST create shipment
    public Mono<ServerResponse> createShipment(ServerRequest request) {
        return request.bodyToMono(Shipment.class)
            .flatMap(shipment -> {
                shipment.setId("SH" + System.currentTimeMillis());
                return repository.save(shipment);
            })
            .flatMap(savedShipment -> 
                ServerResponse.created(
                    URI.create("/api/shipments/" + savedShipment.getId())
                ).bodyValue(savedShipment)
            );
    }
    
    // DELETE shipment
    public Mono<ServerResponse> deleteShipment(ServerRequest request) {
        String id = request.pathVariable("id");
        
        return repository.findById(id)
            .flatMap(shipment -> repository.deleteById(id)
                .then(ServerResponse.noContent().build()))
            .switchIfEmpty(ServerResponse.notFound().build());
    }
}
```

**Step 2: Wire Routes in Configuration**

```java
// src/main/java/com/logistics/config/ShipmentRouterConfig.java
package com.logistics.config;

import com.logistics.handler.ShipmentHandler;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.reactive.function.server.RouterFunction;
import org.springframework.web.reactive.function.server.ServerResponse;

import static org.springframework.web.reactive.function.server.RequestPredicates.*;
import static org.springframework.web.reactive.function.server.RouterFunctions.route;

@Configuration
public class ShipmentRouterConfig {
    
    @Bean
    public RouterFunction<ServerResponse> shipmentRoutes(ShipmentHandler handler) {
        return route(GET("/api/shipments"), handler::getAllShipments)
            .andRoute(GET("/api/shipments/{id}"), handler::getShipmentById)
            .andRoute(POST("/api/shipments"), handler::createShipment)
            .andRoute(DELETE("/api/shipments/{id}"), handler::deleteShipment);
    }
}
```

**Explanation:**
- `route()` creates first route
- `.andRoute()` chains additional routes
- Method references (`handler::getAllShipments`) point to handler methods
- All routes in one place (easy to visualize)

---

### Advanced: Nested Routes

**Group routes by path prefix:**

```java
@Bean
public RouterFunction<ServerResponse> nestedRoutes(ShipmentHandler handler) {
    return route()
        .path("/api/shipments", builder -> builder
            .GET("", handler::getAllShipments)
            .GET("/{id}", handler::getShipmentById)
            .POST("", handler::createShipment)
            .DELETE("/{id}", handler::deleteShipment)
        )
        .build();
}
```

**Benefits:** DRY principle - no repeated `/api/shipments`

---

### Checkpoint Question 11

**Scenario:** You have both annotation-based controller AND functional routes:

```java
@RestController
@RequestMapping("/api/shipments")
class ShipmentController {
    @GetMapping("/{id}")
    public Mono<Shipment> getById(@PathVariable String id) { ... }
}

@Configuration
class RouterConfig {
    @Bean
    RouterFunction<ServerResponse> routes(ShipmentHandler handler) {
        return route(GET("/api/shipments/{id}"), handler::getShipmentById);
    }
}
```

**Question:** What happens when you call `GET /api/shipments/SH001`?

**Answer:**
**Both will register, but only ONE executes** - whichever Spring matches first (typically the controller).

**Problem:** Route collision. Spring doesn't prevent this.

**Best Practice:** Choose ONE style per application:
- **Annotations** → Traditional, Spring MVC developers comfortable
- **Functional** → Explicit, testable, functional programming fans

**Don't mix** unless routes don't overlap.

---

### Checkpoint Question 12

**Scenario:** Your functional handler returns `Mono<Shipment>`:

```java
public Mono<Shipment> getShipmentById(ServerRequest request) {
    String id = request.pathVariable("id");
    return repository.findById(id); // Wrong return type!
}
```

**Question:** Will this compile?

**Answer:**
**No!** Functional handlers MUST return `Mono<ServerResponse>`, not `Mono<Shipment>`.

**Fix:**
```java
public Mono<ServerResponse> getShipmentById(ServerRequest request) {
    String id = request.pathVariable("id");
    return repository.findById(id)
        .flatMap(shipment -> ServerResponse.ok().bodyValue(shipment))
        .switchIfEmpty(ServerResponse.notFound().build());
}
```

**Why this design?** Handler controls complete response (status, headers, body). Annotations abstract this away.

---

## Step 8: Testing Reactive APIs - WebTestClient Deep Dive

### Setting Up Tests

**Add Test Dependencies (already included in starter-webflux):**
```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-test</artifactId>
    <scope>test</scope>
</dependency>
<dependency>
    <groupId>io.projectreactor</groupId>
    <artifactId>reactor-test</artifactId>
    <scope>test</scope>
</dependency>
```

---

### Test Approach 1: Binding to Controller (Unit Test)

**No Spring Context, Fast, Isolated**

```java
// src/test/java/com/logistics/controller/ShipmentControllerTest.java
package com.logistics.controller;

import com.logistics.model.Shipment;
import com.logistics.model.ShipmentStatus;
import com.logistics.repository.ShipmentRepository;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;
import org.springframework.test.web.reactive.server.WebTestClient;
import reactor.core.publisher.Flux;
import reactor.core.publisher.Mono;

import java.time.LocalDateTime;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;

class ShipmentControllerTest {
    
    @Test
    void shouldReturnShipmentById() {
        // Mock repository
        ShipmentRepository repository = Mockito.mock(ShipmentRepository.class);
        Shipment testShipment = new Shipment(
            "SH001", "TRK001", "NYC", "LA", 
            ShipmentStatus.IN_TRANSIT, LocalDateTime.now()
        );
        when(repository.findById("SH001")).thenReturn(Mono.just(testShipment));
        
        // Create WebTestClient bound to controller
        WebTestClient client = WebTestClient
            .bindToController(new ShipmentController(repository))
            .build();
        
        // Execute request and verify
        client.get()
            .uri("/api/shipments/SH001")
            .exchange()
            .expectStatus().isOk()
            .expectBody(Shipment.class)
            .isEqualTo(testShipment);
    }
    
    @Test
    void shouldReturn404ForMissingShipment() {
        ShipmentRepository repository = Mockito.mock(ShipmentRepository.class);
        when(repository.findById("SH999")).thenReturn(Mono.empty());
        
        WebTestClient client = WebTestClient
            .bindToController(new ShipmentController(repository))
            .build();
        
        client.get()
            .uri("/api/shipments/SH999")
            .exchange()
            .expectStatus().isNotFound();
    }
    
    @Test
    void shouldReturnAllShipments() {
        ShipmentRepository repository = Mockito.mock(ShipmentRepository.class);
        Flux<Shipment> shipments = Flux.just(
            new Shipment("SH001", "TRK001", "NYC", "LA", ShipmentStatus.IN_TRANSIT, LocalDateTime.now()),
            new Shipment("SH002", "TRK002", "CHI", "MIA", ShipmentStatus.DELIVERED, LocalDateTime.now())
        );
        when(repository.findAll()).thenReturn(shipments);
        
        WebTestClient client = WebTestClient
            .bindToController(new ShipmentController(repository))
            .build();
        
        client.get()
            .uri("/api/shipments")
            .exchange()
            .expectStatus().isOk()
            .expectBodyList(Shipment.class)
            .hasSize(2);
    }
}
```

**Key Methods:**
- `.bindToController()` → No Spring context, pure unit test
- `.exchange()` → Submits request
- `.expectStatus()` → Asserts HTTP status
- `.expectBody()` → Asserts single response body
- `.expectBodyList()` → Asserts collection response

---

### Test Approach 2: Integration Test with Server

**Full Spring Context, Real Server**

```java
// src/test/java/com/logistics/ShipmentIntegrationTest.java
package com.logistics;

import com.logistics.model.Shipment;
import com.logistics.model.ShipmentStatus;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.web.reactive.server.WebTestClient;

import java.time.LocalDateTime;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class ShipmentIntegrationTest {
    
    @Autowired
    private WebTestClient webTestClient;
    
    @Test
    void shouldCreateAndRetrieveShipment() {
        Shipment newShipment = new Shipment(
            null, "TRK999", "SEA", "NYC", 
            ShipmentStatus.PENDING, LocalDateTime.now().plusDays(3)
        );
        
        // Create shipment
        webTestClient.post()
            .uri("/api/shipments")
            .bodyValue(newShipment)
            .exchange()
            .expectStatus().isCreated()
            .expectBody(Shipment.class)
            .value(shipment -> {
                // ID should be generated
                assert shipment.getId() != null;
                assert shipment.getTrackingNumber().equals("TRK999");
            });
    }
    
    @Test
    void shouldFilterByStatus() {
        webTestClient.get()
            .uri("/api/shipments?status=IN_TRANSIT")
            .exchange()
            .expectStatus().isOk()
            .expectBodyList(Shipment.class)
            .value(list -> {
                assert list.stream()
                    .allMatch(s -> s.getStatus() == ShipmentStatus.IN_TRANSIT);
            });
    }
}
```

**Differences:**
- `@SpringBootTest` → Loads full application context
- `webEnvironment = RANDOM_PORT` → Starts embedded Netty on random port
- `@Autowired WebTestClient` → Pre-configured, knows port
- Tests real behavior (repository, services, etc.)

---

### Testing POST Requests

```java
@Test
void shouldCreateShipment() {
    ShipmentRepository repository = Mockito.mock(ShipmentRepository.class);
    Shipment inputShipment = new Shipment(null, "TRK555", "BOS", "LA", 
        ShipmentStatus.PENDING, LocalDateTime.now());
    Shipment savedShipment = new Shipment("SH123", "TRK555", "BOS", "LA", 
        ShipmentStatus.PENDING, LocalDateTime.now());
    
    when(repository.save(any(Shipment.class))).thenReturn(Mono.just(savedShipment));
    
    WebTestClient client = WebTestClient
        .bindToController(new ShipmentController(repository))
        .build();
    
    client.post()
        .uri("/api/shipments")
        .bodyValue(inputShipment)
        .exchange()
        .expectStatus().isCreated()
        .expectBody(Shipment.class)
        .value(shipment -> {
            assert shipment.getId().equals("SH123");
            assert shipment.getTrackingNumber().equals("TRK555");
        });
}
```

---

### Testing with JSON Path

**When JSON structure is complex:**

```java
@Test
void shouldReturnShipmentWithJsonPath() {
    // ... setup ...
    
    client.get()
        .uri("/api/shipments/SH001")
        .exchange()
        .expectStatus().isOk()
        .expectBody()
        .jsonPath("$.id").isEqualTo("SH001")
        .jsonPath("$.trackingNumber").isEqualTo("TRK001")
        .jsonPath("$.status").isEqualTo("IN_TRANSIT")
        .jsonPath("$.origin").isEqualTo("NYC")
        .jsonPath("$.destination").isEqualTo("LA");
}
```

**For collections:**
```java
client.get()
    .uri("/api/shipments")
    .exchange()
    .expectBody()
    .jsonPath("$").isArray()
    .jsonPath("$.length()").isEqualTo(3)
    .jsonPath("$[0].id").isEqualTo("SH001")
    .jsonPath("$[?(@.status == 'DELIVERED')]").exists();
```

---

### Checkpoint Question 13

**Scenario:** Your test fails with timeout:

```java
@Test
void testGetShipment() {
    ShipmentRepository repo = Mockito.mock(ShipmentRepository.class);
    when(repo.findById("SH001")).thenReturn(Mono.just(new Shipment(...)));
    
    WebTestClient client = WebTestClient.bindToController(new ShipmentController(repo)).build();
    
    Mono<Shipment> result = client.get()
        .uri("/api/shipments/SH001")
        .exchange()
        .returnResult(Shipment.class)
        .getResponseBody()
        .single();
    
    // Test hangs here forever!
    result.block();
}
```

**Question:** Why does it hang?

**Answer:**
You're calling `.block()` which waits indefinitely. In tests, use `.expectBody()` instead:

```java
client.get()
    .uri("/api/shipments/SH001")
    .exchange()
    .expectStatus().isOk()
    .expectBody(Shipment.class)
    .isEqualTo(new Shipment(...));
```

**Rule:** Never call `.block()` in reactive code (including tests). Use WebTestClient's assertion methods.

---

### Checkpoint Question 14

**Scenario:** Testing a Flux endpoint:

```java
@Test
void testGetAllShipments() {
    // ... mock returns Flux with 100 shipments ...
    
    client.get()
        .uri("/api/shipments")
        .exchange()
        .expectStatus().isOk()
        .expectBodyList(Shipment.class)
        .hasSize(100);
}
```

**Question:** Are all 100 shipments loaded into memory during the test?

**Answer:**
**Yes, in this test approach.** `expectBodyList()` collects the entire Flux into a List for assertions.

**For streaming verification without loading all:**
```java
client.get()
    .uri("/api/shipments")
    .exchange()
    .expectStatus().isOk()
    .returnResult(Shipment.class)
    .getResponseBody()
    .take(10) // Only take first 10
    .collectList()
    .block()
    .forEach(shipment -> {
        // Assert on each
    });
```

**Best for large collections:** Use `StepVerifier` from reactor-test:
```java
Flux<Shipment> flux = repository.findAll();

StepVerifier.create(flux)
    .expectNextCount(100)
    .verifyComplete();
```

---

## Step 9: WebClient Basics - GET Operations

### Why WebClient over RestTemplate?

**RestTemplate (Blocking):**
```java
RestTemplate restTemplate = new RestTemplate();
Shipment shipment = restTemplate.getForObject(
    "http://api.example.com/shipments/SH001", 
    Shipment.class
); // Thread blocks here until response arrives
```

**WebClient (Non-Blocking):**
```java
WebClient webClient = WebClient.create();
Mono<Shipment> shipmentMono = webClient.get()
    .uri("http://api.example.com/shipments/SH001")
    .retrieve()
    .bodyToMono(Shipment.class); // Returns immediately
```

**RestTemplate Status:** While not officially deprecated as of Spring 6.x, RestTemplate is in maintenance mode. Spring team recommends WebClient for all new backend service-to-service communication. RestTemplate remains blocking and doesn't integrate with reactive streams, making it unsuitable for reactive applications.

---

### Creating WebClient

**Option 1: Create on Demand**
```java
WebClient webClient = WebClient.create();
```

**Option 2: With Base URL**
```java
WebClient webClient = WebClient.create("http://api.logistics.com");
```

**Option 3: Bean Configuration (Recommended)**
```java
// src/main/java/com/logistics/config/WebClientConfig.java
package com.logistics.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.reactive.function.client.WebClient;

@Configuration
public class WebClientConfig {
    
    @Bean
    public WebClient trackingWebClient() {
        return WebClient.builder()
            .baseUrl("http://api.tracking-service.com")
            .defaultHeader("User-Agent", "Logistics-Tracker/1.0")
            .build();
    }
    
    @Bean
    public WebClient weatherWebClient() {
        return WebClient.builder()
            .baseUrl("http://api.weather-service.com")
            .defaultHeader("API-Key", "YOUR_API_KEY")
            .build();
    }
}
```

**Benefits:**
- Reusable across services
- Configuration in one place
- Easy to inject and mock in tests

---

### GET Single Resource

**Scenario:** Fetch shipment details from external tracking API.

```java
// src/main/java/com/logistics/service/ExternalTrackingService.java
package com.logistics.service;

import com.logistics.model.Shipment;
import org.springframework.stereotype.Service;
import org.springframework.web.reactive.function.client.WebClient;
import reactor.core.publisher.Mono;

@Service
public class ExternalTrackingService {
    
    private final WebClient trackingWebClient;
    
    public ExternalTrackingService(WebClient trackingWebClient) {
        this.trackingWebClient = trackingWebClient;
    }
    
    public Mono<Shipment> getShipmentById(String id) {
        return trackingWebClient
            .get()
            .uri("/api/shipments/{id}", id)
            .retrieve()
            .bodyToMono(Shipment.class);
    }
}
```

**Breakdown:**
1. `.get()` → HTTP GET method
2. `.uri()` → Path with variable (id)
3. `.retrieve()` → Execute request
4. `.bodyToMono()` → Extract body as Mono<Shipment>

**Important:** Nothing happens until someone subscribes to the Mono!

---

### Using in Controller

```java
@RestController
@RequestMapping("/api/external")
public class ExternalShipmentController {
    
    private final ExternalTrackingService trackingService;
    
    public ExternalShipmentController(ExternalTrackingService trackingService) {
        this.trackingService = trackingService;
    }
    
    @GetMapping("/shipments/{id}")
    public Mono<Shipment> getExternalShipment(@PathVariable String id) {
        return trackingService.getShipmentById(id);
        // Spring subscribes internally when client requests this endpoint
    }
}
```

---

### GET Collection (Flux)

**Scenario:** Fetch all active shipments from external API.

```java
public Flux<Shipment> getAllActiveShipments() {
    return trackingWebClient
        .get()
        .uri("/api/shipments?status=active")
        .retrieve()
        .bodyToFlux(Shipment.class);
}
```

**Key Difference:** `.bodyToFlux()` instead of `.bodyToMono()` for collections.

---

### Adding Headers

**Scenario:** External API requires authentication token.

```java
public Mono<Shipment> getShipmentWithAuth(String id, String token) {
    return trackingWebClient
        .get()
        .uri("/api/shipments/{id}", id)
        .header("Authorization", "Bearer " + token)
        .retrieve()
        .bodyToMono(Shipment.class);
}
```

**Or use headers() for multiple:**
```java
.headers(headers -> {
    headers.add("Authorization", "Bearer " + token);
    headers.add("X-Request-ID", UUID.randomUUID().toString());
})
```

---

### Query Parameters

**Scenario:** Filter shipments by multiple criteria.

```java
public Flux<Shipment> searchShipments(String origin, String destination, String status) {
    return trackingWebClient
        .get()
        .uri(uriBuilder -> uriBuilder
            .path("/api/shipments")
            .queryParam("origin", origin)
            .queryParam("destination", destination)
            .queryParam("status", status)
            .build())
        .retrieve()
        .bodyToFlux(Shipment.class);
}
```

**Result:** `GET /api/shipments?origin=NYC&destination=LA&status=IN_TRANSIT`

---

### Timeout Handling

**Problem:** External API is slow or unresponsive.

```java
import java.time.Duration;

public Mono<Shipment> getShipmentWithTimeout(String id) {
    return trackingWebClient
        .get()
        .uri("/api/shipments/{id}", id)
        .retrieve()
        .bodyToMono(Shipment.class)
        .timeout(Duration.ofSeconds(5)); // Fail if no response in 5 seconds
}
```

**With Fallback:**
```java
public Mono<Shipment> getShipmentWithFallback(String id) {
    return trackingWebClient
        .get()
        .uri("/api/shipments/{id}", id)
        .retrieve()
        .bodyToMono(Shipment.class)
        .timeout(Duration.ofSeconds(5))
        .onErrorResume(TimeoutException.class, e -> {
            // Return cached or default shipment
            return Mono.just(getCachedShipment(id));
        });
}
```

---

### Checkpoint Question 15

**Scenario:** Your service fetches data from 3 external APIs:

```java
public Shipment getEnrichedShipment(String id) {
    Mono<Shipment> shipmentMono = trackingClient.get()...bodyToMono(Shipment.class);
    Mono<Weather> weatherMono = weatherClient.get()...bodyToMono(Weather.class);
    Mono<Traffic> trafficMono = trafficClient.get()...bodyToMono(Traffic.class);
    
    // How to combine them?
}
```

**Question:** How do you wait for all 3 and combine results?

**Answer:**
Use `Mono.zip()` for parallel execution:

```java
public Mono<EnrichedShipment> getEnrichedShipment(String id) {
    Mono<Shipment> shipmentMono = trackingClient.get()
        .uri("/shipments/{id}", id).retrieve().bodyToMono(Shipment.class);
    
    Mono<Weather> weatherMono = weatherClient.get()
        .uri("/weather?city=LA").retrieve().bodyToMono(Weather.class);
    
    Mono<Traffic> trafficMono = trafficClient.get()
        .uri("/traffic?route=I5").retrieve().bodyToMono(Traffic.class);
    
    return Mono.zip(shipmentMono, weatherMono, trafficMono)
        .map(tuple -> {
            Shipment shipment = tuple.getT1();
            Weather weather = tuple.getT2();
            Traffic traffic = tuple.getT3();
            
            return new EnrichedShipment(shipment, weather, traffic);
        });
}
```

**Why this works:** All 3 HTTP calls execute **in parallel**. `zip()` waits for all to complete, then combines results.

**Performance:** Total time = slowest API (not sum of all).

---

### Checkpoint Question 16

**Scenario:** Your controller does this:

```java
@GetMapping("/shipments/{id}")
public Mono<Shipment> getShipment(@PathVariable String id) {
    Mono<Shipment> result = webClient.get()
        .uri("/shipments/{id}", id)
        .retrieve()
        .bodyToMono(Shipment.class);
    
    System.out.println("Shipment: " + result.block()); // BAD!
    return result;
}
```

**Question:** What's wrong with calling `.block()` here?

**Answer:**
**Fatal mistake!** `.block()` defeats the entire purpose of reactive programming:

1. **Blocks the event loop thread** → Can't handle other requests
2. **Possible deadlock** → If called on Netty event loop, hangs forever
3. **No scalability** → Back to thread-per-request model

**Fix:** Never call `.block()` in reactive code. Let Spring subscribe:

```java
@GetMapping("/shipments/{id}")
public Mono<Shipment> getShipment(@PathVariable String id) {
    return webClient.get()
        .uri("/shipments/{id}", id)
        .retrieve()
        .bodyToMono(Shipment.class)
        .doOnNext(s -> System.out.println("Shipment: " + s)); // Side effect
}
```

**Only use `.block()` in:**
- Tests
- Main method
- Non-reactive code (but then why use WebClient?)

---

## Step 10: WebClient Advanced - POST/PUT/DELETE & Error Handling

### POST - Sending Data

**Scenario:** Create shipment in external system.

```java
public Mono<Shipment> createShipment(Shipment shipment) {
    return trackingWebClient
        .post()
        .uri("/api/shipments")
        .bodyValue(shipment)  // For single object
        .retrieve()
        .bodyToMono(Shipment.class);
}
```

**With Mono as Input:**
```java
public Mono<Shipment> createShipmentReactive(Mono<Shipment> shipmentMono) {
    return trackingWebClient
        .post()
        .uri("/api/shipments")
        .body(shipmentMono, Shipment.class)  // For Mono/Flux
        .retrieve()
        .bodyToMono(Shipment.class);
}
```

**Setting Content-Type:**
```java
.post()
.uri("/api/shipments")
.contentType(MediaType.APPLICATION_JSON)
.bodyValue(shipment)
```

---

### PUT - Updating Data

```java
public Mono<Shipment> updateShipment(String id, Shipment updatedShipment) {
    return trackingWebClient
        .put()
        .uri("/api/shipments/{id}", id)
        .bodyValue(updatedShipment)
        .retrieve()
        .bodyToMono(Shipment.class);
}
```

---

### DELETE - Removing Data

```java
public Mono<Void> deleteShipment(String id) {
    return trackingWebClient
        .delete()
        .uri("/api/shipments/{id}", id)
        .retrieve()
        .bodyToMono(Void.class);  // DELETE typically returns no body
}
```

**Or use `.toBodilessEntity()` for just status:**
```java
public Mono<ResponseEntity<Void>> deleteShipmentWithStatus(String id) {
    return trackingWebClient
        .delete()
        .uri("/api/shipments/{id}", id)
        .retrieve()
        .toBodilessEntity();  // Returns ResponseEntity with status
}
```

---

### Error Handling - Basic

**Problem:** External API returns HTTP 404 or 500.

**Default Behavior:**
- 4xx errors → `WebClientResponseException.BadRequest`, `.NotFound`, etc.
- 5xx errors → `WebClientResponseException.InternalServerError`

**Handling Errors:**
```java
public Mono<Shipment> getShipmentWithErrorHandling(String id) {
    return trackingWebClient
        .get()
        .uri("/api/shipments/{id}", id)
        .retrieve()
        .bodyToMono(Shipment.class)
        .onErrorResume(WebClientResponseException.NotFound.class, e -> {
            System.out.println("Shipment not found: " + id);
            return Mono.empty();  // Return empty instead of error
        })
        .onErrorResume(WebClientResponseException.class, e -> {
            System.err.println("API error: " + e.getStatusCode());
            return Mono.error(new RuntimeException("Failed to fetch shipment"));
        });
}
```

---

### Error Handling - Using onStatus()

**More Control Over Status Codes:**

```java
public Mono<Shipment> getShipmentWithCustomErrorHandling(String id) {
    return trackingWebClient
        .get()
        .uri("/api/shipments/{id}", id)
        .retrieve()
        .onStatus(
            HttpStatusCode::is4xxClientError,
            response -> {
                if (response.statusCode() == HttpStatus.NOT_FOUND) {
                    return Mono.error(new ShipmentNotFoundException(id));
                }
                return Mono.error(new RuntimeException("Client error: " + response.statusCode()));
            }
        )
        .onStatus(
            HttpStatusCode::is5xxServerError,
            response -> Mono.error(new RuntimeException("Server error: " + response.statusCode()))
        )
        .bodyToMono(Shipment.class);
}
```

**Custom Exception:**
```java
public class ShipmentNotFoundException extends RuntimeException {
    public ShipmentNotFoundException(String id) {
        super("Shipment not found: " + id);
    }
}
```

---

### Retry Logic

**Scenario:** External API is flaky, retry on failure.

```java
public Mono<Shipment> getShipmentWithRetry(String id) {
    return trackingWebClient
        .get()
        .uri("/api/shipments/{id}", id)
        .retrieve()
        .bodyToMono(Shipment.class)
        .retry(3);  // Retry up to 3 times on any error
}
```

**Retry with Backoff:**
```java
import reactor.util.retry.Retry;

public Mono<Shipment> getShipmentWithBackoff(String id) {
    return trackingWebClient
        .get()
        .uri("/api/shipments/{id}", id)
        .retrieve()
        .bodyToMono(Shipment.class)
        .retryWhen(Retry.backoff(3, Duration.ofSeconds(2))
            .maxBackoff(Duration.ofSeconds(10))
            .filter(throwable -> throwable instanceof WebClientResponseException.InternalServerError)
        );
}
```

**Explanation:**
- Retry up to 3 times
- Wait 2 seconds after 1st failure
- Wait 4 seconds after 2nd failure (exponential backoff)
- Max wait 10 seconds
- Only retry on 500 errors (not 404)

---

### Using exchangeToMono() for Full Control

**When you need access to headers, cookies, or status:**

```java
public Mono<Shipment> getShipmentWithHeaders(String id) {
    return trackingWebClient
        .get()
        .uri("/api/shipments/{id}", id)
        .exchangeToMono(response -> {
            if (response.statusCode().is2xxSuccessful()) {
                // Check custom header
                String etag = response.headers().asHttpHeaders().getFirst("ETag");
                System.out.println("ETag: " + etag);
                
                return response.bodyToMono(Shipment.class);
            } else if (response.statusCode() == HttpStatus.NOT_FOUND) {
                return Mono.empty();
            } else {
                return Mono.error(new RuntimeException("Unexpected status: " + response.statusCode()));
            }
        });
}
```

**Difference from `.retrieve()`:**
- `.retrieve()` → Simple, throws exceptions on 4xx/5xx
- `.exchangeToMono()` → Full control, manual status handling

---

### Complete Service Example

```java
package com.logistics.service;

import com.logistics.model.Shipment;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.reactive.function.client.WebClient;
import org.springframework.web.reactive.function.client.WebClientResponseException;
import reactor.core.publisher.Flux;
import reactor.core.publisher.Mono;
import reactor.util.retry.Retry;

import java.time.Duration;

@Service
public class TrackingApiClient {
    
    private final WebClient webClient;
    
    public TrackingApiClient(WebClient trackingWebClient) {
        this.webClient = trackingWebClient;
    }
    
    // GET single
    public Mono<Shipment> getShipment(String id) {
        return webClient.get()
            .uri("/api/shipments/{id}", id)
            .retrieve()
            .onStatus(
                status -> status == HttpStatus.NOT_FOUND,
                response -> Mono.error(new ShipmentNotFoundException(id))
            )
            .bodyToMono(Shipment.class)
            .timeout(Duration.ofSeconds(5))
            .retryWhen(Retry.backoff(2, Duration.ofSeconds(1)));
    }
    
    // GET all
    public Flux<Shipment> getAllShipments() {
        return webClient.get()
            .uri("/api/shipments")
            .retrieve()
            .bodyToFlux(Shipment.class)
            .timeout(Duration.ofSeconds(10));
    }
    
    // POST create
    public Mono<Shipment> createShipment(Shipment shipment) {
        return webClient.post()
            .uri("/api/shipments")
            .bodyValue(shipment)
            .retrieve()
            .bodyToMono(Shipment.class)
            .timeout(Duration.ofSeconds(5));
    }
    
    // PUT update
    public Mono<Shipment> updateShipment(String id, Shipment shipment) {
        return webClient.put()
            .uri("/api/shipments/{id}", id)
            .bodyValue(shipment)
            .retrieve()
            .bodyToMono(Shipment.class)
            .timeout(Duration.ofSeconds(5));
    }
    
    // DELETE
    public Mono<Void> deleteShipment(String id) {
        return webClient.delete()
            .uri("/api/shipments/{id}", id)
            .retrieve()
            .bodyToMono(Void.class)
            .timeout(Duration.ofSeconds(5));
    }
}
```

---

### Checkpoint Question 17

**Scenario:** You're calling an external API that sometimes returns HTTP 503 (Service Unavailable):

```java
public Mono<Shipment> getShipment(String id) {
    return webClient.get()
        .uri("/shipments/{id}", id)
        .retrieve()
        .bodyToMono(Shipment.class)
        .retry(3);
}
```

**Question:** What happens if the API returns 404 (Not Found)?

**Answer:**
**It retries 3 times unnecessarily!** `.retry(3)` retries on **any error**, including 404.

**Problem:** 404 means "resource doesn't exist" - retrying won't help.

**Fix:** Only retry on transient errors (5xx):
```java
public Mono<Shipment> getShipment(String id) {
    return webClient.get()
        .uri("/shipments/{id}", id)
        .retrieve()
        .onStatus(
            status -> status == HttpStatus.NOT_FOUND,
            response -> Mono.error(new ShipmentNotFoundException(id))
        )
        .bodyToMono(Shipment.class)
        .retryWhen(Retry.backoff(3, Duration.ofSeconds(1))
            .filter(throwable -> throwable instanceof WebClientResponseException.InternalServerError)
        );
}
```

**Now:** 
- 404 → Throws `ShipmentNotFoundException` immediately (no retry)
- 500 → Retries 3 times with backoff

---

### Checkpoint Question 18

**Scenario:** Your service calls 2 external APIs sequentially:

```java
public Mono<EnrichedShipment> getEnrichedShipment(String id) {
    return webClient1.get().uri("/shipments/{id}", id)
        .retrieve().bodyToMono(Shipment.class)
        .flatMap(shipment -> 
            webClient2.get().uri("/weather?city=" + shipment.getDestination())
                .retrieve().bodyToMono(Weather.class)
                .map(weather -> new EnrichedShipment(shipment, weather))
        );
}
```

**Question:** How long does this take if each API responds in 2 seconds?

**Answer:**
**4 seconds total (2 + 2).** The calls are **sequential**, not parallel.

**Why?** `flatMap()` waits for the first Mono to emit before calling the second API.

**Timeline:**
```
t=0s:  Call API 1 (/shipments/SH001)
t=2s:  API 1 responds → Call API 2 (/weather?city=LA)
t=4s:  API 2 responds → Return EnrichedShipment
```

**This is correct IF** the second call depends on data from the first (which it does - we need destination from shipment).

**If independent**, use `Mono.zip()` for parallel execution (see Checkpoint 15).

---

## Step 11: Securing Reactive APIs - WebFlux Security

### The Challenge with Reactive Security

**Spring MVC Security:** Built on Servlet Filters (part of Servlet API)
```
Request → Servlet Filter Chain → DispatcherServlet → Controller
            ↑ Security here
```

**Spring WebFlux:** No Servlet API! How to secure?

**Solution:** Spring Security 5+ uses **WebFilter** (Spring-specific, not servlet-dependent)
```
Request → WebFilter Chain → WebFlux Handler → Controller
            ↑ Security here
```

**Same Dependency:** `spring-boot-starter-security` works for BOTH MVC and WebFlux!

---

### Adding Security Dependency

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-security</artifactId>
</dependency>
```

**Default Behavior:**
- All endpoints secured
- HTTP Basic authentication enabled
- Default user: `user`
- Password printed in console: `Using generated security password: ...`
- Suitable for backend API testing, but production should use JWT or OAuth2

---

### Basic Reactive Security Configuration

**Spring MVC (Deprecated Approach - pre Spring Security 5.7):**
```java
@Configuration
@EnableWebSecurity
public class SecurityConfig extends WebSecurityConfigurerAdapter {  // DEPRECATED
    @Override
    protected void configure(HttpSecurity http) throws Exception {
        http.authorizeRequests()...
    }
}
```

**Spring MVC (Modern Approach - Spring Security 5.7+):**
```java
@Configuration
@EnableWebSecurity
public class SecurityConfig {
    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
        return http
            .authorizeHttpRequests(auth -> auth
                .requestMatchers("/api/public/**").permitAll()
                .anyRequest().authenticated()
            )
            .httpBasic(Customizer.withDefaults())
            .build();
    }
}
```

**Spring WebFlux (Reactive):**
```java
// src/main/java/com/logistics/config/SecurityConfig.java
package com.logistics.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.web.reactive.EnableWebFluxSecurity;
import org.springframework.security.config.web.server.ServerHttpSecurity;
import org.springframework.security.web.server.SecurityWebFilterChain;

@Configuration
@EnableWebFluxSecurity  // Different from @EnableWebSecurity
public class SecurityConfig {
    
    @Bean
    public SecurityWebFilterChain securityWebFilterChain(ServerHttpSecurity http) {
        return http
            .authorizeExchange(exchanges -> exchanges
                .pathMatchers("/api/shipments/public/**").permitAll()
                .pathMatchers("/api/shipments/**").hasRole("USER")
                .pathMatchers("/api/admin/**").hasRole("ADMIN")
                .anyExchange().authenticated()
            )
            .httpBasic()  // Enable HTTP Basic Auth for API
            .and()
            .csrf().disable()  // Disable CSRF for stateless APIs
            .build();
    }
}
```

**Key Differences:**
- `@EnableWebFluxSecurity` instead of `@EnableWebSecurity`
- `ServerHttpSecurity` instead of `HttpSecurity`
- `.authorizeExchange()` instead of `.authorizeRequests()`
- `.pathMatchers()` instead of `.antMatchers()`
- Returns `SecurityWebFilterChain` instead of void

---

### In-Memory User Configuration

**For Development/Testing:**

```java
@Bean
public MapReactiveUserDetailsService userDetailsService(PasswordEncoder passwordEncoder) {
    // NOTE: User.withDefaultPasswordEncoder() is DEPRECATED - insecure for production
    // Use explicit PasswordEncoder instead
    
    UserDetails user = User.builder()
        .username("user")
        .password(passwordEncoder.encode("password"))
        .roles("USER")
        .build();
    
    UserDetails admin = User.builder()
        .username("admin")
        .password(passwordEncoder.encode("admin123"))
        .roles("ADMIN", "USER")
        .build();
    
    return new MapReactiveUserDetailsService(user, admin);
}

@Bean
public PasswordEncoder passwordEncoder() {
    return new BCryptPasswordEncoder();
}
```

**Test:**
```bash
# Without auth - 401 Unauthorized
curl http://localhost:8080/api/shipments

# With basic auth - 200 OK
curl -u user:password http://localhost:8080/api/shipments
```

**Production Note:** For production backend APIs, consider:
- JWT tokens with Spring Security OAuth2 Resource Server
- OAuth2/OpenID Connect for API gateway integration
- Mutual TLS (mTLS) for service-to-service communication

---

### Custom Reactive UserDetailsService

**With Database/Repository:**

```java
// src/main/java/com/logistics/model/User.java
package com.logistics.model;

import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;

import java.util.Collection;
import java.util.List;

public class User implements UserDetails {
    private String id;
    private String username;
    private String password;
    private boolean enabled;
    private List<String> roles;
    
    // Constructor, getters, setters...
    
    @Override
    public Collection<? extends GrantedAuthority> getAuthorities() {
        return roles.stream()
            .map(role -> new SimpleGrantedAuthority("ROLE_" + role))
            .toList();
    }
    
    @Override
    public boolean isAccountNonExpired() { return true; }
    
    @Override
    public boolean isAccountNonLocked() { return true; }
    
    @Override
    public boolean isCredentialsNonExpired() { return true; }
    
    @Override
    public boolean isEnabled() { return enabled; }
}
```

**Reactive Repository:**
```java
// src/main/java/com/logistics/repository/UserRepository.java
package com.logistics.repository;

import com.logistics.model.User;
import reactor.core.publisher.Mono;

public interface UserRepository {
    Mono<User> findByUsername(String username);
}
```

**Reactive UserDetailsService Implementation:**
```java
package com.logistics.config;

import com.logistics.repository.UserRepository;
import org.springframework.security.core.userdetails.ReactiveUserDetailsService;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;
import reactor.core.publisher.Mono;

@Service
public class CustomUserDetailsService implements ReactiveUserDetailsService {
    
    private final UserRepository userRepository;
    
    public CustomUserDetailsService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }
    
    @Override
    public Mono<UserDetails> findByUsername(String username) {
        return userRepository.findByUsername(username)
            .cast(UserDetails.class)
            .switchIfEmpty(Mono.error(
                new UsernameNotFoundException("User not found: " + username)
            ));
    }
}
```

**Key Difference:** Returns `Mono<UserDetails>` instead of `UserDetails` (non-blocking)

---

### Password Encoding

**Never store plain passwords!**

```java
@Bean
public PasswordEncoder passwordEncoder() {
    return new BCryptPasswordEncoder();
}
```

**When creating users:**
```java
@Service
public class UserService {
    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    
    public Mono<User> createUser(User user) {
        user.setPassword(passwordEncoder.encode(user.getPassword()));
        return userRepository.save(user);
    }
}
```

---

### Method-Level Security

**Enable Method Security:**
```java
@Configuration
@EnableReactiveMethodSecurity  // Add this
@EnableWebFluxSecurity
public class SecurityConfig {
    // ...
}
```

**Use Annotations on Methods:**
```java
@RestController
@RequestMapping("/api/shipments")
public class ShipmentController {
    
    @GetMapping
    @PreAuthorize("hasRole('USER')")
    public Flux<Shipment> getAllShipments() {
        return repository.findAll();
    }
    
    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public Mono<Void> deleteShipment(@PathVariable String id) {
        return repository.deleteById(id);
    }
    
    @GetMapping("/{id}")
    @PreAuthorize("hasAnyRole('USER', 'ADMIN')")
    public Mono<Shipment> getShipmentById(@PathVariable String id) {
        return repository.findById(id);
    }
}
```

---

### Accessing Current User in Controllers

```java
@GetMapping("/my-shipments")
public Flux<Shipment> getMyShipments(Principal principal) {
    String username = principal.getName();
    return repository.findByUsername(username);
}
```

**Or use Authentication:**
```java
@GetMapping("/my-shipments")
public Flux<Shipment> getMyShipments(Authentication authentication) {
    UserDetails user = (UserDetails) authentication.getPrincipal();
    return repository.findByUsername(user.getUsername());
}
```

**Reactive Way:**
```java
@GetMapping("/my-shipments")
public Flux<Shipment> getMyShipments() {
    return ReactiveSecurityContextHolder.getContext()
        .map(SecurityContext::getAuthentication)
        .map(Authentication::getName)
        .flatMapMany(username -> repository.findByUsername(username));
}
```

---

### Checkpoint Question 19

**Scenario:** You configure security like this:

```java
@Bean
public SecurityWebFilterChain securityWebFilterChain(ServerHttpSecurity http) {
    return http
        .authorizeExchange(exchanges -> exchanges
            .pathMatchers("/api/**").hasRole("USER")
            .anyExchange().permitAll()
        )
        .build();
}
```

**Question:** Can anonymous users access `/api/shipments`?

**Answer:**
**No!** The order matters. `.pathMatchers("/api/**").hasRole("USER")` is evaluated first and matches `/api/shipments`.

**Rule:** Most specific patterns FIRST, most general LAST.

**If you reverse the order:**
```java
.authorizeExchange(exchanges -> exchanges
    .anyExchange().permitAll()  // This matches everything first!
    .pathMatchers("/api/**").hasRole("USER")  // Never reached
)
```
**Result:** Everything is public! The `/api/**` rule never applies.

**Correct Order:**
```java
.authorizeExchange(exchanges -> exchanges
    .pathMatchers("/api/public/**").permitAll()  // Most specific
    .pathMatchers("/api/admin/**").hasRole("ADMIN")
    .pathMatchers("/api/**").hasRole("USER")
    .anyExchange().authenticated()  // Least specific
)
```

---

### Checkpoint Question 20

**Scenario:** Your repository method is slow (500ms):

```java
@Override
public Mono<UserDetails> findByUsername(String username) {
    return userRepository.findByUsername(username)
        .delayElement(Duration.ofMillis(500))  // Simulating slow DB
        .cast(UserDetails.class);
}
```

**Question:** With 1000 concurrent login requests, how many threads are used?

**Answer:**
**Same as always - ~8 threads (CPU cores × 2).** Even though authentication is slow, threads are never blocked.

**How it works:**
1. Request arrives → Thread handles it → Registers DB callback → Thread freed
2. 500ms later → DB responds → Callback triggers → Thread briefly handles authentication
3. Same thread can process hundreds of login requests during those 500ms

**Contrast with Spring MVC + JDBC (blocking):**
- Each login blocks a thread for 500ms
- 1000 requests need 1000 threads OR massive queuing
- Thread pool exhaustion

**Reactive Security Benefit:** Authentication doesn't block threads, scales to many concurrent users.

---

### Modern Backend Authentication Patterns

**For Production Backend APIs, consider these patterns:**

#### 1. JWT (JSON Web Token) Authentication

**Dependency:**
```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-oauth2-resource-server</artifactId>
</dependency>
```

**Configuration for JWT:**
```java
@Configuration
@EnableWebFluxSecurity
public class JwtSecurityConfig {
    
    @Bean
    public SecurityWebFilterChain securityWebFilterChain(ServerHttpSecurity http) {
        return http
            .authorizeExchange(exchanges -> exchanges
                .pathMatchers("/api/auth/**").permitAll()
                .pathMatchers("/api/public/**").permitAll()
                .anyExchange().authenticated()
            )
            .oauth2ResourceServer(oauth2 -> oauth2
                .jwt(jwt -> jwt.jwtDecoder(jwtDecoder()))
            )
            .csrf().disable()
            .build();
    }
    
    @Bean
    public ReactiveJwtDecoder jwtDecoder() {
        // For symmetric key (HMAC)
        SecretKey key = Keys.hmacShaKeyFor("your-256-bit-secret-key-here-min-32-chars".getBytes());
        return NimbusReactiveJwtDecoder.withSecretKey(key).build();
        
        // For asymmetric key (RSA) - recommended for production
        // return ReactiveJwtDecoders.fromIssuerLocation("https://your-auth-server.com");
    }
}
```

**Extracting User from JWT in Controllers:**
```java
@GetMapping("/my-shipments")
public Flux<Shipment> getMyShipments(@AuthenticationPrincipal Jwt jwt) {
    String userId = jwt.getSubject();
    String role = jwt.getClaimAsString("role");
    return repository.findByUserId(userId);
}
```

#### 2. OAuth2/OpenID Connect for Microservices

**For API Gateway integration with external identity providers:**
```java
@Configuration
@EnableWebFluxSecurity
public class OAuth2SecurityConfig {
    
    @Bean
    public SecurityWebFilterChain securityWebFilterChain(ServerHttpSecurity http) {
        return http
            .authorizeExchange(exchanges -> exchanges
                .pathMatchers("/actuator/health").permitAll()
                .anyExchange().authenticated()
            )
            .oauth2ResourceServer(oauth2 -> oauth2
                .jwt(Customizer.withDefaults())
            )
            .build();
    }
}
```

**application.yml:**
```yaml
spring:
  security:
    oauth2:
      resourceserver:
        jwt:
          issuer-uri: https://your-keycloak-or-auth0-domain.com
          jwk-set-uri: https://your-auth-provider.com/.well-known/jwks.json
```

#### 3. Service-to-Service Authentication with mTLS

**For secure backend microservice communication:**
```yaml
server:
  port: 8443
  ssl:
    enabled: true
    key-store: classpath:keystore.p12
    key-store-password: changeit
    key-store-type: PKCS12
    client-auth: need  # Require client certificates
    trust-store: classpath:truststore.p12
    trust-store-password: changeit
```

**Security Configuration:**
```java
@Configuration
@EnableWebFluxSecurity
public class MtlsSecurityConfig {
    
    @Bean
    public SecurityWebFilterChain securityWebFilterChain(ServerHttpSecurity http) {
        return http
            .authorizeExchange(exchanges -> exchanges
                .anyExchange().authenticated()
            )
            .x509(x509 -> x509
                .principalExtractor(new SubjectDnX509PrincipalExtractor())
            )
            .build();
    }
}
```

#### 4. API Key Authentication for Partner APIs

**Custom WebFilter for API Key validation:**
```java
@Component
public class ApiKeyAuthenticationFilter implements WebFilter {
    
    private static final String API_KEY_HEADER = "X-API-Key";
    private final ApiKeyValidator apiKeyValidator;
    
    @Override
    public Mono<Void> filter(ServerWebExchange exchange, WebFilterChain chain) {
        String apiKey = exchange.getRequest().getHeaders().getFirst(API_KEY_HEADER);
        
        if (apiKey == null) {
            exchange.getResponse().setStatusCode(HttpStatus.UNAUTHORIZED);
            return exchange.getResponse().setComplete();
        }
        
        return apiKeyValidator.validate(apiKey)
            .flatMap(valid -> {
                if (valid) {
                    return chain.filter(exchange);
                } else {
                    exchange.getResponse().setStatusCode(HttpStatus.FORBIDDEN);
                    return exchange.getResponse().setComplete();
                }
            });
    }
}
```

**Backend Best Practices:**
- **Never expose secrets:** Use environment variables or secret management services (AWS Secrets Manager, Azure Key Vault, HashiCorp Vault)
- **Token expiration:** Short-lived access tokens (15-30 min), longer refresh tokens
- **Rate limiting:** Implement with Redis or Spring Cloud Gateway
- **Audit logging:** Log all authentication attempts and sensitive operations
- **HTTPS only:** Never transmit credentials over HTTP in production
- **Principle of least privilege:** Grant minimal necessary permissions per role

**Backend Observability & Monitoring:**
```xml
<!-- Add Spring Boot Actuator for metrics -->
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-actuator</artifactId>
</dependency>

<!-- Add Micrometer for metrics collection -->
<dependency>
    <groupId>io.micrometer</groupId>
    <artifactId>micrometer-registry-prometheus</artifactId>
</dependency>
```

**Expose metrics endpoints:**
```yaml
management:
  endpoints:
    web:
      exposure:
        include: health,metrics,prometheus
  metrics:
    tags:
      application: ${spring.application.name}
    export:
      prometheus:
        enabled: true
```

**Key metrics to monitor for reactive APIs:**
- `http.server.requests` - Request count, latency, status codes
- `reactor.netty.eventloop.pending.tasks` - Event loop backpressure
- `reactor.netty.connection.provider.active.connections` - Active connection count
- `jvm.threads.live` - Thread count (should stay low in reactive apps)
- `process.cpu.usage` - CPU utilization
- `jvm.memory.used` - Memory usage patterns

**Distributed tracing with reactive context:**
```java
@Component
public class TraceFilter implements WebFilter {
    @Override
    public Mono<Void> filter(ServerWebExchange exchange, WebFilterChain chain) {
        String traceId = UUID.randomUUID().toString();
        return chain.filter(exchange)
            .contextWrite(Context.of("traceId", traceId))
            .doOnEach(signal -> {
                if (signal.isOnComplete() || signal.isOnError()) {
                    MDC.put("traceId", traceId);
                    log.info("Request completed");
                    MDC.clear();
                }
            });
    }
}
```

---

## Step 12: Complete Integration + JVM Internals + Interview

### Complete End-to-End Application

**Project Structure:**
```
shipment-tracker/
├── src/main/java/com/logistics/
│   ├── ShipmentTrackerApplication.java
│   ├── config/
│   │   ├── SecurityConfig.java
│   │   ├── WebClientConfig.java
│   │   └── ShipmentRouterConfig.java
│   ├── controller/
│   │   └── ShipmentController.java
│   ├── handler/
│   │   └── ShipmentHandler.java
│   ├── model/
│   │   ├── Shipment.java
│   │   ├── ShipmentStatus.java
│   │   └── User.java
│   ├── repository/
│   │   ├── ShipmentRepository.java
│   │   ├── InMemoryShipmentRepository.java
│   │   └── UserRepository.java
│   └── service/
│       ├── ExternalTrackingService.java
│       └── TrackingApiClient.java
├── src/main/resources/
│   └── application.yml
└── pom.xml
```

**Application Entry Point:**
```java
package com.logistics;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class ShipmentTrackerApplication {
    public static void main(String[] args) {
        SpringApplication.run(ShipmentTrackerApplication.class, args);
    }
}
```

**Run in VS Code:**
1. Open `ShipmentTrackerApplication.java`
2. Click "Run" above the main method
3. Or use Terminal: `./mvnw spring-boot:run`
4. Check logs: `Netty started on port 8080`

---

### Internal View: How WebFlux Works Under the Hood

**Request Lifecycle with Mermaid Diagram:**

```mermaid
sequenceDiagram
    participant Client
    participant Netty as Netty Server<br/>(Event Loop)
    participant WebFlux as Spring WebFlux<br/>(Handler Mapping)
    participant Controller as ShipmentController
    participant Repo as ShipmentRepository
    participant DB as Database<br/>(Non-blocking Driver)
    
    Client->>Netty: HTTP GET /api/shipments/SH001
    Note over Netty: Event Loop Thread<br/>(never blocks)
    
    Netty->>WebFlux: ServerHttpRequest
    Note over WebFlux: Matches route to controller
    
    WebFlux->>Controller: getShipmentById("SH001")
    Note over Controller: Returns Mono<Shipment><br/>(immediately)
    
    Controller->>Repo: findById("SH001")
    Note over Repo: Returns Mono<Shipment><br/>(immediately)
    
    Repo->>DB: Register callback<br/>SELECT * WHERE id='SH001'
    Note over DB: Query executes<br/>asynchronously
    
    Repo-->>Controller: Mono<Shipment> (not subscribed yet)
    Controller-->>WebFlux: Mono<Shipment>
    WebFlux-->>Netty: Mono<Shipment>
    
    Note over Netty: Spring subscribes to Mono<br/>Thread returns to pool
    
    DB-->>Repo: Query result ready
    Repo->>Netty: Callback triggered<br/>Shipment data
    
    Netty->>Netty: Serialize to JSON
    Netty->>Client: HTTP 200 + JSON body
```

---

### JVM & Application Context Internals

**Spring Boot Startup Sequence:**

```mermaid
sequenceDiagram
    participant JVM
    participant SpringBoot as Spring Boot
    participant Context as Application Context
    participant Netty
    participant Beans as Beans<br/>(Controllers, Repos)
    
    JVM->>SpringBoot: main() executed
    SpringBoot->>Context: Create ApplicationContext
    
    Context->>Context: Scan @Component, @Service, etc.
    Context->>Beans: Instantiate beans
    Note over Beans: Constructor injection
    
    Context->>Netty: Start embedded server
    Netty->>Netty: Bind to port 8080
    Netty->>Netty: Initialize event loop threads<br/>(CPU cores × 2)
    
    Netty-->>Context: Server ready
    Context-->>SpringBoot: Context refreshed
    SpringBoot-->>JVM: Application ready
    
    Note over JVM,Netty: Application running<br/>Event loops listening
```

---

### Memory Model: Reactive vs Blocking

**Blocking (Spring MVC + JDBC):**
```
JVM Heap Memory:
┌────────────────────────────────────┐
│ Thread Pool (200 threads)          │
│ Each thread: 1MB stack             │ = 200 MB
│ ├─ Thread 1: Waiting on DB         │
│ ├─ Thread 2: Waiting on HTTP call  │
│ └─ Thread 200: Waiting on I/O      │
├────────────────────────────────────┤
│ Request Data (in memory)           │
│ User 1: Complete request buffered  │ = Variable
│ User 2: Complete request buffered  │
└────────────────────────────────────┘
Total: 200+ MB just for threads + request buffers
```

**Non-Blocking (Spring WebFlux + R2DBC):**
```
JVM Heap Memory:
┌────────────────────────────────────┐
│ Event Loop Threads (8 threads)     │
│ Each thread: 1MB stack             │ = 8 MB
│ ├─ Thread 1: Active                │
│ ├─ Thread 2: Active                │
│ └─ Thread 8: Active                │
├────────────────────────────────────┤
│ Request Data (streaming)           │
│ User 1: Chunks processed on-demand │ = Minimal
│ User 2: Chunks processed on-demand │
└────────────────────────────────────┘
Total: ~10 MB for threads + minimal buffering
```

**Scalability Impact:** 
- 200 threads vs 8 threads
- Can handle 100k concurrent connections with WebFlux
- Spring MVC maxes out at ~1000 connections

---

### Complete Request Flow with Reactive Stack

```mermaid
flowchart TD
    A[Client Request] --> B{Netty Event Loop}
    B --> C[WebFlux Handler Mapping]
    C --> D{Route Match}
    D -->|Annotation| E[@RestController]
    D -->|Functional| F[RouterFunction]
    
    E --> G[Return Mono/Flux]
    F --> H[Handler Method]
    H --> G
    
    G --> I[Spring Subscribes]
    I --> J{Repository Call}
    J --> K[Register DB Callback]
    K --> L[Thread Released]
    
    M[Database] -->|Result Ready| N[Callback Triggered]
    N --> O[Event Loop Picks Up]
    O --> P[Serialize Response]
    P --> Q[Send to Client]
    
    style B fill:#f9f,stroke:#333
    style I fill:#bbf,stroke:#333
    style L fill:#bfb,stroke:#333
    style O fill:#fbf,stroke:#333
```

---

### Socratic Drill: Senior Java Engineer Interview Questions

**Question 1: Architecture & Design**

**Interviewer:** "You're designing a high-traffic logistics tracking API expecting 50,000 requests/second. Each request queries a database (avg 30ms latency) and calls 2 external APIs (avg 100ms each). Would you use Spring MVC or Spring WebFlux? Justify your choice."

**Expected Answer:**
"I'd choose **Spring WebFlux** for several reasons:

1. **I/O Bound:** The workload is dominated by I/O (DB + HTTP calls), not CPU. WebFlux excels here.

2. **Thread Efficiency:** 
   - Spring MVC: 50k req/sec × 30ms DB = ~1500 threads blocked on DB alone. Add HTTP calls → 3000+ threads needed.
   - WebFlux: 8-16 event loop threads can handle all 50k requests because threads never block.

3. **Latency:** External API calls (100ms) would tie up threads in MVC. WebFlux registers callbacks and moves on.

4. **Scalability:** With WebFlux, I can handle 100k concurrent connections on modest hardware. MVC would require massive vertical scaling.

**Trade-offs:** 
- WebFlux has steeper learning curve (reactive programming)
- Requires reactive drivers (R2DBC for DB, not JDBC)
- If team is unfamiliar, training cost vs performance gain

**Conclusion:** For this specific workload (high I/O, high concurrency), WebFlux is the clear winner."

---

**Question 2: Debugging & Troubleshooting**

**Interviewer:** "A developer on your team wrote this code and it's causing production issues - requests hang indefinitely. What's wrong and how do you fix it?"

```java
@GetMapping("/shipments/{id}")
public Mono<Shipment> getShipment(@PathVariable String id) {
    Mono<Shipment> shipment = repository.findById(id);
    if (shipment.block() == null) {
        throw new ResponseStatusException(HttpStatus.NOT_FOUND);
    }
    return shipment;
}
```

**Expected Answer:**
"**Critical bug:** Calling `.block()` on a Mono within a WebFlux controller on the Netty event loop thread.

**Why it hangs:**
1. Netty uses event loop threads (non-blocking)
2. `.block()` tells the thread to wait until Mono completes
3. But the Mono needs the event loop thread to complete (catch-22)
4. Result: Deadlock. Thread waits for itself.

**Fix:**
```java
@GetMapping('/shipments/{id}')
public Mono<Shipment> getShipment(@PathVariable String id) {
    return repository.findById(id)
        .switchIfEmpty(Mono.error(
            new ResponseStatusException(HttpStatus.NOT_FOUND)
        ));
}
```

**Why this works:**
- No blocking
- `switchIfEmpty()` handles null case reactively
- Spring subscribes internally
- Thread never blocks, can handle other requests

**Prevention:** Code reviews, static analysis tools, education on reactive patterns."

---

**Question 3: Performance Optimization**

**Interviewer:** "You're fetching shipment details that require calling 3 external services: weather API, traffic API, and warehouse API. Each takes 200ms. How would you optimize this in WebFlux?"

**Expected Answer:**
"**Anti-pattern (Sequential - 600ms total):**
```java
public Mono<EnrichedShipment> getEnrichedShipment(String id) {
    return weatherClient.get().retrieve().bodyToMono(Weather.class)
        .flatMap(weather -> trafficClient.get().retrieve().bodyToMono(Traffic.class)
            .flatMap(traffic -> warehouseClient.get().retrieve().bodyToMono(Warehouse.class)
                .map(warehouse -> new EnrichedShipment(weather, traffic, warehouse))
            )
        );
}
```

**Optimized (Parallel - 200ms total):**
```java
public Mono<EnrichedShipment> getEnrichedShipment(String id) {
    Mono<Weather> weatherMono = weatherClient.get().retrieve().bodyToMono(Weather.class);
    Mono<Traffic> trafficMono = trafficClient.get().retrieve().bodyToMono(Traffic.class);
    Mono<Warehouse> warehouseMono = warehouseClient.get().retrieve().bodyToMono(Warehouse.class);
    
    return Mono.zip(weatherMono, trafficMono, warehouseMono)
        .map(tuple -> new EnrichedShipment(
            tuple.getT1(), 
            tuple.getT2(), 
            tuple.getT3()
        ));
}
```

**Key Points:**
- `Mono.zip()` executes all 3 calls in parallel
- Total time = slowest API (200ms), not sum (600ms)
- 3x performance improvement
- No additional threads needed (event loop handles all)

**Further Optimizations:**
- Add `.timeout(Duration.ofSeconds(5))` to each call
- Use `.onErrorResume()` for fallback values if one API fails
- Cache results if data is relatively static"

---

**Question 4: Error Handling**

**Interviewer:** "Your WebClient is calling an unreliable external API. It returns 503 (Service Unavailable) about 10% of the time, but usually recovers within seconds. How do you handle this gracefully?"

**Expected Answer:**
```java
public Mono<Shipment> getShipmentWithResilience(String id) {
    return webClient.get()
        .uri("/shipments/{id}", id)
        .retrieve()
        .onStatus(
            status -> status == HttpStatus.NOT_FOUND,
            response -> Mono.error(new ShipmentNotFoundException(id))
        )
        .bodyToMono(Shipment.class)
        .retryWhen(Retry.backoff(3, Duration.ofSeconds(2))
            .maxBackoff(Duration.ofSeconds(10))
            .filter(throwable -> 
                throwable instanceof WebClientResponseException.ServiceUnavailable)
        )
        .timeout(Duration.ofSeconds(15))
        .onErrorResume(TimeoutException.class, e -> 
            Mono.just(getCachedShipment(id))
        );
}
```

**Explanation:**
1. **404 Handling:** Don't retry, throw domain-specific exception
2. **503 Retry:** Exponential backoff (2s, 4s, 8s, max 10s)
3. **Timeout:** Fail fast after 15s total
4. **Fallback:** Return cached data on timeout
5. **Selective Retry:** Only retry transient errors (503), not permanent (404)

**This approach:**
- Resilient to transient failures
- Prevents cascading failures (timeout)
- Good user experience (cached fallback)
- Doesn't waste resources retrying permanent errors"

---

**Question 5: Real-World Scenario**

**Interviewer:** "You've deployed a WebFlux application to production and notice CPU usage is only 15% but response times are slow (2-5 seconds). Thread dumps show 8 threads, all active. What's the likely problem and how do you diagnose?"

**Expected Answer:**
"**Likely Problem:** Blocking code in the reactive pipeline.

**Diagnosis Steps:**

1. **Check for blocking calls:**
   ```java
   // Bad: Blocking I/O in reactive chain
   .map(shipment -> {
       File file = new File("/data/" + shipment.getId());
       return FileUtils.readFileToString(file); // Blocks thread!
   })
   ```

2. **Look for synchronous operations:**
   - JDBC instead of R2DBC
   - `Thread.sleep()`
   - Synchronous HTTP clients (RestTemplate)
   - Blocking file I/O

3. **Enable Reactor debugging:**
   ```java
   Hooks.onOperatorDebug(); // In main method
   ```

4. **Check thread names in logs:**
   - Should see: `reactor-http-nio-X`
   - If seeing: `jdbc-pool-X` → Blocking detected

**Fix:**
- Replace blocking calls with reactive alternatives
- If unavoidable, use `subscribeOn(Schedulers.boundedElastic())`
  ```java
  .flatMap(shipment -> Mono.fromCallable(() -> blockingOperation())
      .subscribeOn(Schedulers.boundedElastic())
  )
  ```

**Why CPU is low but slow:**
- 8 threads blocked waiting on I/O
- No CPU work happening
- Defeats purpose of WebFlux
- Need to eliminate blocking operations"

---

### Summary & Key Takeaways

**When to Use Spring WebFlux:**
✅ High I/O operations (DB, external APIs, file systems)
✅ Need to handle massive concurrent connections (10k+ simultaneous)
✅ Streaming data (live feeds, large file uploads/downloads)
✅ Microservices with many service-to-service calls
✅ Event-driven architectures with message brokers (Kafka, RabbitMQ)
✅ Real-time data pipelines and reactive data processing

**When to Stick with Spring MVC:**
❌ CPU-intensive operations (data transformations, complex calculations)
❌ Blocking libraries mandatory (legacy JDBC drivers, synchronous third-party SDKs)
❌ Team unfamiliar with reactive programming paradigm
❌ Simple CRUD apps with low traffic (<1000 concurrent requests)
❌ Existing codebase heavily invested in blocking patterns
❌ Integration with blocking security frameworks or legacy systems

**Backend Decision Matrix:**

| Scenario | Spring MVC | Spring WebFlux |
|----------|-----------|----------------|
| REST API with PostgreSQL + JDBC | ✅ | ❌ (Use R2DBC) |
| REST API with PostgreSQL + R2DBC | ⚠️ | ✅ |
| Microservice calling 5+ external APIs | ⚠️ | ✅ |
| CPU-intensive data processing | ✅ | ❌ |
| File upload service (large files) | ❌ | ✅ |
| Traditional monolith CRUD | ✅ | ⚠️ |
| Event streaming platform | ❌ | ✅ |
| Low traffic internal admin API | ✅ | ⚠️ |

**Critical Rules:**
1. Never call `.block()` in reactive code
2. Use `flatMap()` for async operations, `map()` for sync transforms
3. Subscribe only once (Spring does it for you in controllers)
4. Match reactive all the way down (controller → service → repository → database)

---

### Final Project Checklist

**To run the complete example:**

1. ✅ Create Spring Boot project with `spring-boot-starter-webflux`
2. ✅ Define domain models (Shipment, User, etc.)
3. ✅ Create reactive repository (in-memory or R2DBC)
4. ✅ Write controllers (annotation or functional style)
5. ✅ Configure WebClient for external APIs
6. ✅ Add security with `@EnableWebFluxSecurity`
7. ✅ Write tests with WebTestClient
8. ✅ Run: `./mvnw spring-boot:run`
9. ✅ Test: `curl -u user:password http://localhost:8080/api/shipments`

**Congratulations!** You've mastered Spring WebFlux reactive programming.

---

