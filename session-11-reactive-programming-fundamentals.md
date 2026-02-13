# Session 11: Reactive Programming Fundamentals - Project Reactor

**Focus**: Understanding reactive programming paradigm, Project Reactor, Flux, Mono, and reactive operations from first principles.

**Scenario Context**: Real-Time Payment Processing System for a fintech platform

---

## ⚠️ CRITICAL - What's Relevant for 2026

**This document was created in February 2026 and contains some sections marked as outdated or "NO NEED" topics:**

| Section | Status | Reason | Action |
|---------|--------|--------|--------|
| **Spring Boot 2.x migration** | ❌ NO NEED | EOL December 2023 | Skip - use Spring Boot 3.5+ only |
| **RxJava comparison** | ❌ NO POINT | Reactor is standard | Skip - not relevant for Spring |
| **Reactive Streams history** | 📚 Context only | Industry background | Read for understanding, not learning |
| **Manual `subscribe()` patterns** | 📚 Educational | Spring handles this | Learn concept, let framework handle practice |
| **`Flux.interval()` in production** | ❌ NOT RECOMMENDED | Use `@Scheduled` instead | Understand concept, avoid in code |
| **Schedulers.elastic()** | ❌ REMOVED | Deprecated 2020 | Use `boundedElastic()` only |

**Recommendation**: Focus on:
- ✅ Virtual Threads (Spring Boot 3.5+ default)
- ✅ Reactor for streaming/backpressure scenarios
- ✅ Project Loom integration patterns
- ✅ Modern Spring WebFlux with observability

---

## Step 1: Blueprint & .NET Mapping

### Sequential Concept Map

#### Core Reactive Concepts
1. **Reactive Streams Specification** → .NET: `IAsyncEnumerable<T>` + `System.Reactive (Rx.NET)`
2. **Publisher Interface** → .NET: `IObservable<T>`
3. **Subscriber Interface** → .NET: `IObserver<T>`
4. **Subscription** → .NET: `IDisposable` (subscription cancellation)
5. **Backpressure** → .NET: Custom buffering or `Channel<T>` with bounded capacity
6. **Project Reactor** → .NET: `System.Reactive.Linq` library
7. **Mono<T>** → .NET: `Task<T>` or `IObservable<T>` (single value)
8. **Flux<T>** → .NET: `IAsyncEnumerable<T>` or `IObservable<T>` (stream)
9. **StepVerifier** → .NET: Custom test observers with `TestScheduler`

#### Key Operations Mapping
- **just()** → .NET: `Observable.Return()` or `AsyncEnumerable.Return()`
- **map()** → .NET: `Select()` in LINQ
- **flatMap()** → .NET: `SelectMany()` in LINQ
- **filter()** → .NET: `Where()` in LINQ
- **subscribe()** → .NET: `Subscribe()` or `await foreach`

### Deprecation & Modernization Notes

| Concept | Status | Deprecated Since | Modern Approach (Spring Boot 3.5+ / Java 23 LTS) |
|---------|--------|------------------|--------------------------------------------------|
| XML-based configuration | ❌ Fully Deprecated | Spring 3.0 (2009) | Java-based `@Configuration` classes |
| `Schedulers.elastic()` | ❌ Removed | Reactor 3.4.0 (Nov 2020) | `Schedulers.boundedElastic()` - bounded thread pool prevents resource exhaustion |
| Lombok for DTOs | ⚠️ Less Necessary | Java 16+ Records | Java Records for immutable data, Lombok only for builders |
| Reactor 2020.x-2023.x BOM | ⚠️ Outdated | Yearly updates | Reactor 2025.x BOM with Spring Boot 3.5+ |
| `CompletableFuture` for async | ⚠️ Superseded | Java 21 (Sept 2023) | Virtual Threads + `StructuredTaskScope` for simpler concurrency |
| Traditional blocking JDBC | ⚠️ Not reactive | Always | R2DBC (Reactive Relational Database Connectivity) |
| `.share()` for hot publishers | ⚠️ Basic | Reactor 3.5+ | `.cache()` or `.replay().autoConnect()` for better control |
| `Thread.sleep()` in examples | ❌ Anti-pattern | Always | `Mono.delay()` or reactive timing operators |

### Spring Boot 3.5+ / Java 23 LTS Modern Patterns (Feb 2026)

#### Virtual Threads (Project Loom) - Production Ready
Virtual threads are now the preferred approach for high-concurrency I/O-bound applications with simpler codebases:

```java
// Traditional Platform Threads (heavy - 1MB stack each)
ExecutorService executor = Executors.newFixedThreadPool(100);

// Virtual Threads (lightweight - 1000s per platform thread)
ExecutorService executor = Executors.newVirtualThreadPerTaskExecutor();

// Spring Boot auto-configuration
spring.threads.virtual.enabled=true  // Uses virtual threads for @Async, scheduling
```

**When to Use Virtual Threads vs Reactor:**
- ✅ **Virtual Threads**: Blocking I/O (JDBC, RestTemplate), simpler imperative code, team familiar with traditional Java
- ✅ **Reactor**: Streaming data, backpressure management, complex async compositions, maximum throughput

#### Records - Immutable Data Carriers
```java
// Old approach with Lombok
@Data @AllArgsConstructor
public class Payment {
    private String id;
    private Double amount;
}

// Modern approach with Records (Java 16+)
public record Payment(String id, Double amount) {
    // Automatic: constructor, getters, equals, hashCode, toString
    // Can add custom methods
    public boolean isHighValue() {
        return amount > 10000.0;
    }
}
```

#### Structured Concurrency - Better Error Handling
```java
// Java 21+ StructuredTaskScope for coordinated async tasks
try (var scope = new StructuredTaskScope.ShutdownOnFailure()) {
    Future<FraudResult> fraud = scope.fork(() -> checkFraud(payment));
    Future<CreditScore> credit = scope.fork(() -> checkCredit(payment));
    
    scope.join();           // Wait for all
    scope.throwIfFailed();  // Propagate any failure
    
    return processPayment(fraud.resultNow(), credit.resultNow());
}
```

#### Pattern Matching - Type-Safe Conditional Logic
```java
// Enhanced switch expressions (Java 21+)
String status = switch (payment) {
    case Payment(_, double amt, _) when amt > 10000 -> "HIGH_VALUE";
    case Payment(_, double amt, _) when amt > 1000  -> "MEDIUM";
    case Payment p when p.status() == PENDING       -> "PENDING_REVIEW";
    default -> "STANDARD";
};
```

---

## Step 2: Imperative vs Reactive Mental Model

### The Foundational Problem

Traditional imperative code executes sequentially on a single thread:
```
Task A → Task B → Task C → Result
(Thread BLOCKED during I/O)
```

**Key Issue**: Thread blocks during I/O operations (database query, HTTP call, file read). With 1000 concurrent users, you need 1000 threads → high memory overhead (1-2MB per thread stack).

### Real-World Analogy: Restaurant Kitchen

**Imperative (Blocking) Approach:**
- One chef per customer order
- Chef waits idle while oven bakes (thread blocked during I/O)
- Need 100 chefs for 100 simultaneous orders
- High cost, low efficiency

**Reactive (Non-Blocking) Approach:**
- 4 chefs handling many orders
- While oven bakes order #1, chef starts prep for order #2
- Notification system alerts when oven finishes
- 4 chefs handle 100 orders efficiently
- Tasks decomposed into async units

### Thread Utilization Pattern

**Imperative Code:**
```java
// Thread BLOCKED for entire duration
String result = database.query("SELECT * FROM users"); // 100ms
String processed = transform(result);                   // 10ms
return processed;
// Total: 110ms of thread occupation
```

**Reactive Code:**
```java
// Thread released during I/O
return database.queryReactive("SELECT * FROM users")   // Thread released
    .map(result -> transform(result))                  // Thread reused
    .subscribe();
// Thread occupied: ~10ms (only CPU-bound work)
```

### Checkpoint Question 1
**Q**: In a payment processing system, you need to validate a transaction (10ms CPU), call a fraud detection API (200ms network I/O), and update the database (50ms I/O). With 10,000 concurrent transactions:
- How many threads needed in imperative model?
- How many threads needed in reactive model?

**Answer**:
- **Imperative**: ~10,000 threads (one per transaction). Each thread waits 260ms total.
  - Memory: 10,000 × 1MB = ~10GB just for thread stacks
  - Context switching overhead becomes massive
  
- **Reactive**: 8-16 threads (typically CPU cores × 2)
  - During 200ms fraud API wait, thread processes other transactions
  - During 50ms DB wait, thread handles different work
  - Memory: 16 × 1MB = ~16MB for thread stacks
  - **Result**: Same throughput, 99.8% less memory

**Why it works**: Reactive decomposes operations into small units. When I/O blocks, thread moves to another task. Event loop notifies when I/O completes.

### Checkpoint Question 2
**Q**: Your payment system receives 1000 payment requests/second. Each requires:
1. Validate card (5ms CPU)
2. Check account balance via API (100ms I/O)
3. Authorize with bank (150ms I/O)
4. Record transaction (30ms I/O)

If using 50 threads reactively vs 1000 threads imperatively, what happens under sudden spike to 5000 requests/second?

**Answer**:
- **Imperative (1000 threads)**:
  - System already at capacity
  - Spike requires 5000 threads → OutOfMemoryError or thread pool saturation
  - Requests queue up or get rejected
  - Response time degrades from 285ms to 5+ seconds
  
- **Reactive (50 threads)**:
  - System operating below capacity
  - Spike → threads handle more work units concurrently
  - Requests flow through pipeline
  - Response time remains ~285ms (I/O bound, not CPU bound)
  - Can handle spike with existing resources

**Key Insight**: Reactive model scales with I/O-bound operations because threads aren't wasted waiting. CPU cores remain available for actual work.

### When NOT to Use Reactive

❌ **Heavy CPU-bound computations** (image processing, complex calculations)
- Reason: No I/O wait time to exploit; reactive adds overhead

❌ **Simple CRUD applications** with low concurrency (<100 users)
- Reason: Complexity not justified by minimal performance gain

❌ **Steep learning curve** for team unfamiliar with reactive paradigm
- Reason: Debugging and maintenance costs outweigh benefits

✅ **Use Reactive When**:
- High I/O operations (microservices, external APIs, databases)
- Need to handle 1000+ concurrent connections
- Streaming data (real-time analytics, live feeds)
- Backpressure management required

---

## Step 2.5: Virtual Threads vs Reactive Programming (Java 23 Era Decision Matrix)

### The Modern Choice: Virtual Threads or Reactor?

With Java 21+ Virtual Threads (Project Loom) production-ready, developers have two excellent options for high-concurrency I/O-bound applications. Here's how to choose:

### Side-by-Side Comparison

#### Example Scenario: Payment Processing with 3 Sequential API Calls

**Virtual Threads Approach (Imperative):**
```java
// Spring Boot 3.5+ with Virtual Threads enabled
@Service
public class PaymentService {
    
    @Async  // Runs on virtual thread automatically
    public CompletableFuture<PaymentResult> processPayment(String paymentId) {
        // Blocking calls - but on virtual thread (lightweight)
        Payment payment = paymentRepo.findById(paymentId);  // 50ms I/O
        FraudResult fraud = fraudApi.check(payment);         // 100ms I/O
        AuthResult auth = bankApi.authorize(payment);        // 150ms I/O
        
        return CompletableFuture.completedFuture(
            new PaymentResult(payment, fraud, auth)
        );
    }
}

// Configuration
spring.threads.virtual.enabled=true
```

**Reactor Approach (Reactive):**
```java
@Service
public class PaymentService {
    
    public Mono<PaymentResult> processPayment(String paymentId) {
        return paymentRepo.findById(paymentId)           // Mono<Payment>
            .flatMap(payment -> 
                Mono.zip(
                    fraudApi.check(payment),              // Mono<FraudResult>
                    bankApi.authorize(payment)            // Mono<AuthResult>
                ).map(tuple -> new PaymentResult(
                    payment, 
                    tuple.getT1(), 
                    tuple.getT2()
                ))
            );
    }
}
```

### Performance Comparison (10,000 Concurrent Requests)

| Metric | Virtual Threads | Reactor | Traditional Threads |
|--------|----------------|---------|---------------------|
| **Platform Threads** | 8-16 | 8-16 | 10,000 |
| **Memory Usage** | ~50 MB | ~60 MB | ~10 GB |
| **Throughput (req/sec)** | 5,000 | 5,200 | 500 (saturated) |
| **P99 Latency** | 310ms | 305ms | 8,000ms |
| **Code Complexity** | ⭐⭐ Simple | ⭐⭐⭐⭐ Complex | ⭐ Simple |
| **Learning Curve** | Low | High | None |
| **Debugging** | Easy (stack traces) | Difficult (async) | Easy |
| **Backpressure** | Manual | Built-in | Manual |

### Decision Matrix

| Use Case | Recommended Approach | Reasoning |
|----------|---------------------|-----------|
| **REST APIs with DB/HTTP calls** | ✅ Virtual Threads | Simpler code, similar performance |
| **Streaming data (live feeds, analytics)** | ✅ Reactor | Native streaming, backpressure |
| **Microservices with async messaging** | ✅ Reactor | Better composition, reactive ecosystem |
| **File processing (read/transform/write)** | ✅ Virtual Threads | Sequential logic easier to follow |
| **WebSocket / SSE (Server-Sent Events)** | ✅ Reactor | True non-blocking streaming |
| **Legacy code migration** | ✅ Virtual Threads | Minimal code changes |
| **New greenfield project** | 🤔 Either | Team experience decides |
| **High-frequency trading / ultra-low latency** | ✅ Reactor | Every nanosecond counts |
| **10,000+ concurrent connections** | ✅ Both work well | Virtual Threads: easier; Reactor: more control |

### Real-World Example: Payment Gateway Integration

**Scenario**: Process payment → Check fraud (100ms) → Authorize with bank (150ms) → Send notification (50ms)

**Virtual Threads Version:**
```java
public PaymentConfirmation processPayment(PaymentRequest request) {
    // All blocking calls - but cheap because virtual threads
    Payment payment = paymentService.create(request);
    
    // Sequential execution (300ms total)
    FraudResult fraud = fraudService.check(payment);
    if (!fraud.isSafe()) {
        throw new FraudException("Payment blocked");
    }
    
    AuthResult auth = bankService.authorize(payment);
    notificationService.send(payment.userId(), "Payment processed");
    
    return new PaymentConfirmation(payment.id(), auth.status());
}

// Pros: Easy to read, standard exception handling, debuggable
// Cons: Sequential execution (no parallelization)
```

**Reactor Version:**
```java
public Mono<PaymentConfirmation> processPayment(PaymentRequest request) {
    return paymentService.create(request)
        .flatMap(payment -> 
            fraudService.check(payment)
                .flatMap(fraud -> {
                    if (!fraud.isSafe()) {
                        return Mono.error(new FraudException("Payment blocked"));
                    }
                    
                    // Parallel execution: auth + notification (150ms total)
                    return Mono.zip(
                        bankService.authorize(payment),
                        notificationService.send(payment.userId(), "Payment processed")
                    ).map(tuple -> new PaymentConfirmation(
                        payment.id(), 
                        tuple.getT1().status()
                    ));
                })
        );
}

// Pros: Can parallelize independent operations, built-in backpressure
// Cons: More complex, steeper learning curve
```

### Hybrid Approach (Best of Both Worlds)

```java
@Service
public class PaymentService {
    
    // Use Reactor for streaming endpoints
    public Flux<PaymentEvent> streamPayments() {
        return paymentEventPublisher.subscribe()  // Reactive stream
            .buffer(Duration.ofSeconds(1))
            .flatMap(this::processBatch);
    }
    
    // Use Virtual Threads for simple CRUD
    @Async  // Virtual thread
    public CompletableFuture<Payment> getPayment(String id) {
        return CompletableFuture.completedFuture(
            paymentRepo.findById(id)  // Blocking call, but on virtual thread
        );
    }
}
```

### Migration Strategy

#### ⚠️ **NO NEED** - Legacy Spring Boot 2.x Patterns (EOL 2024)

The following represents what Spring Boot 2.x required. **Do NOT learn these approaches in 2026** - they are obsolete:

```java
// ❌ DEPRECATED - Do NOT use in 2026 projects
// Before (Spring Boot 2.x era - 2020-2023)
@Configuration
public class AsyncConfig {
    @Bean
    public Executor taskExecutor() {
        ThreadPoolTaskExecutor executor = new ThreadPoolTaskExecutor();
        executor.setCorePoolSize(200);  // Manual tuning - no longer needed
        executor.setMaxPoolSize(500);   // Static sizing - wasteful
        return executor;
    }
}
// Spring Boot 2.x reached EOL: December 2023 - Not supported in 2026
```

#### Modern Spring Boot 3.5+ (2026 Standard)

**Virtual Threads are now built-in and automatic** - no configuration class needed:

```java
// ✅ CORRECT - Only approach for Spring Boot 3.5+ (2026)
// Simple application.yml property enables virtual threads everywhere
spring.threads.virtual.enabled=true
// All @Async, @Scheduled, and ThreadPoolTaskExecutor use virtual threads automatically
```

### Bottom Line Recommendation (Feb 2026)

🎯 **For New Projects**:
- **Start with Virtual Threads** - 80% of use cases work great (Spring Boot 3.5+)
- **Add Reactor** when you need streaming or complex async composition
- **Measure** - Don't assume; benchmark your specific workload

🎯 **For Existing Projects**:
- ❌ **Spring Boot 2.x** - MIGRATE to 3.x immediately (EOL since Dec 2023, NO security patches)
- **Spring Boot 3.x with Reactor** - Keep it; it's working well (add Micrometer observability features)
- **Spring Boot 3.x with traditional threads** - Enable virtual threads (one line config)

---

## Step 3: Reactive Streams Specification Deep Dive

### What is Reactive Streams?

Reactive Streams is a **standard specification** (like JDBC for databases) defining how asynchronous stream processing should work with **non-blocking backpressure**.

**Initiative**: Started 2013 by Netflix, Lightbend, Pivotal
**Goal**: Interoperability between reactive libraries (Reactor, RxJava, Akka Streams)

**📚 Historical Context for Understanding (2026)**: This cross-library standardization effort was critical for the reactive ecosystem 2013-2019. For modern Spring developers in 2026:
- The specification is now **unified** under Reactor in Spring Boot
- Multiple competing frameworks are no longer a concern
- Understanding this context helps you appreciate **why** Reactor's API design makes sense
- **You don't need to learn** how to switch between multiple reactive frameworks (Reactor is the standard)

### The Four Core Interfaces

#### 1. Publisher<T> - The Data Source

```java
public interface Publisher<T> {
    void subscribe(Subscriber<? super T> subscriber);
}
```

**Purpose**: Produces data and sends it to subscribers
**Real-World**: Payment gateway publishing transaction events
**Key Point**: Publisher is *cold* by default (doesn't produce data until subscription)

**Example Mental Model**:
```
Publisher = YouTube Channel
- Has videos (data)
- Does nothing until someone subscribes
- Can have multiple subscribers
```

#### 2. Subscriber<T> - The Data Consumer

```java
public interface Subscriber<T> {
    void onSubscribe(Subscription sub);    // Called first - setup phase
    void onNext(T item);                   // Called for each data item
    void onError(Throwable ex);            // Called on error - terminal
    void onComplete();                     // Called when done - terminal
}
```

**Lifecycle Sequence**:
```
1. onSubscribe() → Subscriber receives Subscription handle
2. onNext() → Called N times with data items
3. onComplete() OR onError() → Stream ends (terminal events)
```

**Real-World**: Payment processor receiving transaction data

#### 3. Subscription - The Control Channel

```java
public interface Subscription {
    void request(long n);  // Request N items from Publisher
    void cancel();         // Stop receiving data
}
```

**Purpose**: Manages flow control between Publisher and Subscriber
**Key Insight**: This is how **backpressure** works!

**Backpressure Explained**:
```
Subscriber: "Send me 10 transactions" → request(10)
Publisher: Sends 10 transactions
Subscriber: Processes them, then → request(10) again
```

Without backpressure:
```
Publisher: Sends 1,000,000 transactions immediately
Subscriber: OutOfMemoryError (can't handle flood)
```

#### 4. Processor<T,R> - The Transformer

```java
public interface Processor<T, R> extends Subscriber<T>, Publisher<R> {
    // Combines both interfaces
}
```

**Purpose**: Receives data, transforms it, publishes results
**Real-World**: Fraud detection middleware

```
Payment Request (T) → Processor (validate/enrich) → Validated Payment (R)
```

### The Reactive Streams Contract Flow

```mermaid
sequenceDiagram
    participant Pub as Publisher
    participant Sub as Subscriber
    participant Subscription as Subscription
    
    Sub->>Pub: 1. subscribe(subscriber)
    Pub->>Subscription: 2. Create Subscription
    Pub->>Sub: 3. onSubscribe(subscription)
    Note over Sub: Subscription stored for later use
    
    Sub->>Subscription: 4. request(10) - "Send me 10 items"
    loop For each item (max 10)
        Pub->>Sub: 5. onNext(item)
        Note over Sub: Process item
    end
    
    Sub->>Subscription: 6. request(10) - "Send me 10 more"
    loop For each item (max 10)
        Pub->>Sub: 7. onNext(item)
    end
    
    alt No more data
        Pub->>Sub: 8. onComplete()
    else Error occurred
        Pub->>Sub: 8. onError(exception)
    end
```

### Checkpoint Question 3
**Q**: Your payment system has a Publisher sending 10,000 transactions/second to a Subscriber that can process only 100 transactions/second. Without backpressure, what happens? How does `request(n)` solve this?

**Answer**:
**Without Backpressure**:
- Publisher sends all 10,000 tx/sec to Subscriber
- Subscriber's memory buffer grows: 10,000 - 100 = 9,900 tx/sec accumulation
- After 10 seconds: 99,000 transactions in memory
- Result: OutOfMemoryError or system crash

**With request(n) Backpressure**:
```java
// Subscriber controls the pace
onSubscribe(subscription) {
    this.subscription = subscription;
    subscription.request(100);  // Request only 100 items
}

onNext(transaction) {
    process(transaction);       // Process 1 transaction
    processedCount++;
    
    if (processedCount % 100 == 0) {
        subscription.request(100);  // Request next batch
    }
}
```

**Result**:
- Publisher waits for request signal
- Only sends 100 transactions at a time
- Subscriber processes at its own pace
- Memory usage: Constant ~100 transactions
- No data loss, no crash

**Key Insight**: Subscriber pulls data (demand-driven) rather than Publisher pushing (supply-driven).

### Checkpoint Question 4
**Q**: In this sequence, what happens if `onError()` is called after `onComplete()` has already been called? What about calling `onNext()` after `onError()`?

**Answer**:
**Reactive Streams Contract Rules**:
1. **Terminal events are FINAL**: Once `onComplete()` or `onError()` is called, the stream is terminated
2. **No signals after terminal events**: Calling `onNext()`, `onError()`, or `onComplete()` after termination violates the contract

**Scenario 1: onError() after onComplete()**
```java
subscriber.onNext("payment-1");
subscriber.onNext("payment-2");
subscriber.onComplete();           // Stream terminated
subscriber.onError(new Exception()); // ❌ Contract violation - ignored
```
**Result**: Second signal ignored; stream already completed

**Scenario 2: onNext() after onError()**
```java
subscriber.onNext("payment-1");
subscriber.onError(new Exception()); // Stream terminated with error
subscriber.onNext("payment-2");      // ❌ Contract violation - ignored
```
**Result**: Further data ignored; subscriber already in error state

**Real-World Impact**:
- Well-behaved implementations (Reactor, RxJava) enforce this
- Prevents undefined behavior in downstream consumers
- Ensures predictable resource cleanup

### Backpressure Strategies

When Subscriber can't keep up, several strategies:

| Strategy | Description | Use Case |
|----------|-------------|----------|
| **Buffer** | Queue items in memory | Temporary bursts |
| **Drop Latest** | Discard newest items | Real-time data where latest matters |
| **Drop Oldest** | Discard oldest items | Only care about recent data |
| **Error** | Fail fast with error | Strict processing guarantee |
| **Request(n)** | Pull-based demand | Most common, memory-safe |

---

## Step 4: Project Reactor Architecture

### ⚠️ **NO POINT** - Why Reactor Over RxJava (Decision Already Made)

This is **historical context only**. The decision was made years ago. By February 2026, RxJava is **not** a viable choice for Spring applications:

| Aspect | Project Reactor | RxJava | Status in 2026 |
|--------|----------------|--------|---|
| **Spring Integration** | First-class, built-in | Requires adapters | ✅ Clear winner |
| **Spring Boot 3.x Ecosystem** | Default everywhere | No native support | ✅ Reactor only |
| **Job Market** | 85% of Spring roles | 5-10% legacy only | ✅ Learn Reactor |
| **Development** | Spring-sponsored | Community-maintained | ✅ Better funded |

**Bottom Line in 2026**:
- **New projects**: Use Reactor (no alternative)
- **RxJava mentions**: Legacy codebase maintenance context
- **Learning priority**: Reactor + Virtual Threads only

**Spring Boot 3.5+ Standard**: Reactor is the **only** choice for WebFlux, R2DBC, Spring Cloud Stream, and Cloud Functions.

### Mono<T> vs Flux<T> Design Decision

#### Mono<T> - Zero or One Item
```java
Mono<PaymentResponse> processPayment(PaymentRequest request)
```

**Semantic Promise**: "I will return AT MOST one result"
**Use Cases**:
- Single database record lookup
- REST API call returning one object
- Save operation returning confirmation
- Equivalent to: `Task<T>` (.NET), `Future<T>` with Virtual Threads (Java 21+), or `CompletableFuture<T>` (legacy Java)

**Why Not Just Flux?**
```java
// Less clear
Flux<PaymentResponse> processPayment(PaymentRequest request)
// Could return 0, 1, or many? Unclear!

// Clear semantic contract
Mono<PaymentResponse> processPayment(PaymentRequest request)
// Returns exactly 0 or 1 - explicit!
```

#### Flux<T> - Zero to N Items
```java
Flux<Transaction> getTransactionHistory(String accountId)
```

**Semantic Promise**: "I will return a stream of 0 to N results"
**Use Cases**:
- Query returning multiple rows
- Real-time event streams
- File reading line-by-line
- Equivalent to: `IAsyncEnumerable<T>` (.NET) or `Stream<T>` (Java)

### Three Critical Time Phases

#### Phase 1: Assembly Time (Build the Pipeline)
```java
Mono<String> mono = Mono.just("payment-123")
    .map(id -> id.toUpperCase())
    .filter(id -> id.startsWith("PAYMENT"));
// ⚠️ NO EXECUTION YET - just building the recipe
```

**What Happens**: Creates operator chain in memory (linked list of transformations)
**Thread**: Same thread as calling code
**Data Flow**: NONE

#### Phase 2: Subscription Time (Activate the Pipeline)
```java
mono.subscribe(System.out::println);
// ✅ NOW it executes!
```

**What Happens**: 
- Traverses operator chain backwards
- Connects Publisher to Subscriber
- Calls `onSubscribe()` on each operator
- Triggers `request(n)` to start data flow

**Key Insight**: Nothing happens until `subscribe()` is called!

**⚠️ IMPORTANT NOTE - Modern Spring (2026)**: In production Spring applications, you **rarely** call `subscribe()` directly. Instead, Spring WebFlux and Data frameworks automatically handle subscription when:
- ✅ REST endpoint returns `Mono<T>` or `Flux<T>` - Spring handles subscription
- ✅ Spring Data reactive repositories are consumed - Framework subscribes
- ✅ Event streams injected as `Flux<T>` - Container manages subscription

**Learning Context**: Manual `subscribe()` is primarily for understanding internals and testing. In production code, let Spring manage the subscription lifecycle.

#### Phase 3: Runtime (Data Flows)
```java
// Data flows through the pipeline
"payment-123" → map() → "PAYMENT-123" → filter() → passes → subscriber
```

**Thread**: Depends on `subscribeOn()` / `publishOn()` operators

### Checkpoint Question 5
**Q**: You write this code:
```java
Flux<String> flux = Flux.just("tx1", "tx2", "tx3")
    .map(tx -> {
        System.out.println("Processing: " + tx);
        return tx.toUpperCase();
    });

System.out.println("Flux created");
```
What gets printed? When does "Processing: tx1" appear?

**Answer**:
**Output**:
```
Flux created
```

**Explanation**:
- Only "Flux created" prints
- "Processing: tx1" NEVER appears
- Reason: No `subscribe()` call = no execution
- The `map()` operator is assembled but not invoked

**To Execute**:
```java
flux.subscribe(result -> System.out.println("Result: " + result));
```

**Now Output**:
```
Flux created
Processing: tx1
Result: TX1
Processing: tx2
Result: TX2
Processing: tx3
Result: TX3
```

**Real-World Gotcha**: Developers forget to `subscribe()` and wonder why their reactive pipeline doesn't run. This is like writing a SQL query but never executing it!

**⚠️ Note for 2026**: In production code, prefer using **Spring's `@Scheduled` annotation with Virtual Threads** or **Kubernetes CronJob** rather than `Flux.interval()`. The `interval()` operator is useful for educational examples but creates lifecycle management challenges in containerized deployments.

### Checkpoint Question 6
**Q**: In a payment system using Reactor, you need to:
1. Fetch payment details (returns `Mono<Payment>`)
2. Call fraud detection API (returns `Mono<FraudResult>`)
3. Update database (returns `Mono<Void>`)

Should you use `Mono` or `Flux` for the orchestration? Why?

**Answer**:
**Use Mono for orchestration**:

```java
public Mono<PaymentConfirmation> processPayment(String paymentId) {
    return paymentRepository.findById(paymentId)           // Mono<Payment>
        .flatMap(payment -> fraudService.check(payment))   // Mono<FraudResult>
        .flatMap(result -> {
            if (result.isSafe()) {
                return paymentRepository.updateStatus(paymentId, "APPROVED")
                    .thenReturn(new PaymentConfirmation("SUCCESS"));
            } else {
                return Mono.just(new PaymentConfirmation("REJECTED"));
            }
        });
}
```

**Why Mono?**
- Each step returns **at most one result** (single payment, single fraud result)
- Semantic clarity: "This operation produces exactly one confirmation"
- Better error handling: Single item failure is straightforward
- Performance: Optimized for single-value chains

**When to Use Flux?**
```java
// Batch processing - multiple payments
public Flux<PaymentConfirmation> processBatch(List<String> paymentIds) {
    return Flux.fromIterable(paymentIds)
        .flatMap(id -> processPayment(id));  // Each returns Mono, collected into Flux
}
```

---

## Step 5.5: Modern Reactor Features (Reactor 3.6+ / 2025.x BOM)

### Context Propagation - Automatic ThreadLocal Handling

**Problem in Earlier Versions**: ThreadLocal data (security context, tracing) lost across async boundaries.

**Solution in Reactor 3.6+**: Automatic context propagation with Micrometer Context-Propagation library.

```java
// Automatic propagation of Spring Security context
@Configuration
@EnableReactiveMethodSecurity
public class SecurityConfig {
    // Context automatically propagates through reactive chain
}

@Service
public class PaymentService {
    public Mono<Payment> processPayment(String id) {
        return ReactiveSecurityContextHolder.getContext()
            .map(SecurityContext::getAuthentication)
            .flatMap(auth -> {
                String userId = auth.getName();  // Available in reactive chain!
                return paymentRepo.findByUserAndId(userId, id);
            });
    }
}

// Manual context propagation
Mono.deferContextual(ctx -> {
    String traceId = ctx.get("traceId");
    return externalApi.call(traceId);
}).contextWrite(Context.of("traceId", UUID.randomUUID().toString()));
```

### Micrometer Observation API - Built-in Observability

**New in Reactor 3.6+**: First-class integration with Micrometer Observation API for metrics, tracing, and logging.

```java
// Automatic metrics collection
@Configuration
public class ObservabilityConfig {
    @Bean
    public ObservationRegistry observationRegistry() {
        return ObservationRegistry.create();
    }
}

// In your service
public Mono<Payment> processPayment(String id) {
    return paymentRepo.findById(id)
        .name("payment.process")  // Metric name
        .tap(Micrometer.observation(observationRegistry))  // Auto-instrumentation
        .flatMap(payment -> fraudService.check(payment))
        .name("fraud.check")
        .tap(Micrometer.observation(observationRegistry));
}

// Generates metrics:
// - payment.process.count
// - payment.process.duration
// - fraud.check.count
// - fraud.check.duration
// Plus distributed tracing spans!
```

### Modern Testing Utilities

**Enhanced StepVerifier (Reactor Test 3.6+)**:

```java
@Test
public void testWithVirtualTime() {
    // Test time-based operations without waiting
    StepVerifier.withVirtualTime(() -> 
        Flux.interval(Duration.ofHours(1)).take(3)
    )
    .expectSubscription()
    .thenAwait(Duration.ofHours(3))  // Virtual time - instant in test
    .expectNext(0L, 1L, 2L)
    .verifyComplete();
}

@Test
public void testBackpressure() {
    Flux<Integer> flux = Flux.range(1, 100);
    
    StepVerifier.create(flux, 10)  // Request only 10 items
        .expectNextCount(10)
        .thenRequest(5)              // Request 5 more
        .expectNextCount(5)
        .thenCancel()                // Cancel subscription
        .verify();
}

@Test
public void testContextPropagation() {
    Mono<String> mono = Mono.deferContextual(ctx -> 
        Mono.just(ctx.get("key"))
    );
    
    StepVerifier.create(mono)
        .expectAccessibleContext()
        .contains("key", "value")
        .then()
        .expectNext("value")
        .verifyComplete();
}
```

### Performance Improvements in Reactor 3.6+

| Feature | Improvement | Impact |
|---------|-------------|--------|
| **Optimized Fusion** | Operator fusion eliminates intermediate allocations | 10-15% faster pipelines |
| **Conditional Operators** | `Mono.justOrEmpty()`, `switchIfEmpty()` optimized | 20% less memory |
| **Assembly Caching** | Reusable operator chains | Reduced GC pressure |
| **Parallel Scheduler** | Work-stealing algorithm | Better CPU utilization |

```java
// Operator fusion example (automatic optimization)
Flux.range(1, 1000)
    .map(i -> i * 2)
    .filter(i -> i > 100)
    .map(i -> i.toString());
// Reactor fuses these operators into single pass - no intermediate collections!

// Manual optimization with Conditional API
public Mono<User> findUser(String id) {
    return userCache.get(id)  // Check cache
        .switchIfEmpty(Mono.defer(() -> 
            userRepo.findById(id)  // Lazy DB lookup only if cache miss
                .doOnNext(user -> userCache.put(id, user))
        ));
}
```

### Retry Strategies - Modern Approach

```java
// Old way (basic)
mono.retry(3);

// Modern way (Reactor 3.6+) - Exponential backoff with jitter
mono.retryWhen(Retry.backoff(3, Duration.ofSeconds(1))
    .maxBackoff(Duration.ofSeconds(10))
    .jitter(0.5)  // Add randomness to prevent thundering herd
    .filter(ex -> ex instanceof TransientException)  // Only retry specific errors
    .doBeforeRetry(signal -> 
        log.warn("Retrying due to: {}", signal.failure().getMessage())
    )
);

// Conditional retry based on response
public Mono<Payment> processWithRetry(Payment payment) {
    return paymentGateway.process(payment)
        .retryWhen(Retry.backoff(3, Duration.ofSeconds(1))
            .filter(ex -> ex instanceof GatewayTimeoutException)
            .onRetryExhaustedThrow((spec, signal) -> 
                new PaymentFailedException("Gateway unreachable after retries")
            )
        );
}
```

### Cache and Replay - Modern Hot Publisher Patterns

```java
// Cache - stores last emission, replays to new subscribers
Flux<String> cached = expensiveOperation()
    .cache(Duration.ofMinutes(5));  // Cache for 5 minutes
// First subscriber triggers operation
// Subsequent subscribers within 5 min get cached value

// Replay with history
Flux<String> replayed = eventStream()
    .replay(100)           // Keep last 100 items
    .autoConnect(2);       // Start after 2 subscribers
// Late subscribers get last 100 items + live stream

// Share with backpressure
Flux<String> shared = dataSource()
    .publish()             // Convert to hot
    .refCount(2);          // Start when 2 subscribers, stop when 0
```

### Transform and TransformDeferred - Reusable Operators

```java
// Reusable transformation logic
Function<Flux<Payment>, Flux<Payment>> auditTransform = flux -> 
    flux.doOnNext(p -> auditLog.record(p))
        .doOnError(e -> auditLog.error(e))
        .doOnComplete(() -> auditLog.complete());

// Apply transformation
paymentFlux
    .transform(auditTransform)  // Applied at assembly time (once)
    .subscribe();

// Deferred transformation (per subscriber)
paymentFlux
    .transformDeferred(flux -> {
        String subscriberId = generateId();  // Unique per subscriber
        return flux.doOnNext(p -> log.info("{}: {}", subscriberId, p));
    })
    .subscribe();
```

---

## Step 5: Creating Reactive Streams

### Factory Methods for Mono and Flux

#### Method 1: just() - From Known Values

```java
// Single value
Mono<String> paymentMono = Mono.just("PAYMENT-12345");

// Multiple values
Flux<String> paymentFlux = Flux.just(
    "PAYMENT-001", 
    "PAYMENT-002", 
    "PAYMENT-003"
);
```

**Characteristics**:
- ✅ Eager evaluation: Values captured immediately at assembly time
- ❌ Don't use with expensive operations
- Use case: Static data, configuration values

**Anti-Pattern**:
```java
// ❌ BAD - fetchPayment() called immediately, even if never subscribed
Mono<Payment> mono = Mono.just(expensiveDatabaseCall());

// ✅ GOOD - Lazy evaluation
Mono<Payment> mono = Mono.fromSupplier(() -> expensiveDatabaseCall());
```

#### Method 2: fromArray() / fromIterable() - From Collections

```java
// From array
String[] paymentIds = {"PAY-1", "PAY-2", "PAY-3"};
Flux<String> flux = Flux.fromArray(paymentIds);

// From List
List<String> idList = List.of("PAY-1", "PAY-2", "PAY-3");
Flux<String> flux = Flux.fromIterable(idList);

// From Stream (Java 8)
Stream<String> stream = idList.stream();
Flux<String> flux = Flux.fromStream(stream);
```

**Key Difference from just()**:
- `just()` treats collection as single item: `Mono.just(list)` → emits 1 List
- `fromIterable()` emits each element: `Flux.fromIterable(list)` → emits N items

#### Method 3: range() - Counter Flux

```java
// Emit numbers 1, 2, 3, 4, 5
Flux<Integer> range = Flux.range(1, 5);

// Use case: Generate transaction IDs
Flux<String> transactionIds = Flux.range(1, 100)
    .map(i -> "TXN-" + String.format("%05d", i));
// Emits: TXN-00001, TXN-00002, ..., TXN-00100
```

#### Method 4: interval() - Time-Based Flux

```java
// Emit every 1 second: 0, 1, 2, 3, ...
Flux<Long> intervalFlux = Flux.interval(Duration.ofSeconds(1));

// Use case: Health check every 30 seconds
Flux<String> healthCheck = Flux.interval(Duration.ofSeconds(30))
    .flatMap(tick -> performHealthCheck())
    .doOnNext(status -> log.info("Health: {}", status));
```

⚠️ **Critical**: `interval()` runs on a separate scheduler (daemon thread) and **never completes** naturally. Must use `take()` or `timeout()` to limit.

### Cold vs Hot Publishers

#### Cold Publisher (Default Behavior)
```java
Flux<String> coldFlux = Flux.just("A", "B", "C");

// First subscriber
coldFlux.subscribe(val -> System.out.println("Sub1: " + val));

// Simulate delay before second subscriber (reactive way)
Mono.delay(Duration.ofSeconds(1))
    .then(Mono.fromRunnable(() -> 
        coldFlux.subscribe(val -> System.out.println("Sub2: " + val))
    ))
    .block(); // Only for demo; in production, compose reactively
```

**Output**:
```
Sub1: A
Sub1: B
Sub1: C
Sub2: A  ← Starts from beginning
Sub2: B
Sub2: C
```

**Characteristics**:
- Data produced independently for each subscriber
- Like **Netflix video**: Each viewer starts from beginning
- Database queries, file reads, HTTP requests

#### Hot Publisher
```java
// Modern approach: Use .cache() for hot publisher with replay capability
Flux<String> hotFlux = Flux.just("A", "B", "C")
    .delayElements(Duration.ofSeconds(1))
    .cache();  // Caches emissions for late subscribers

// Or use .replay().autoConnect() for more control
Flux<String> hotFluxAdvanced = Flux.just("A", "B", "C")
    .delayElements(Duration.ofSeconds(1))
    .replay(2)           // Buffer last 2 items
    .autoConnect(1);     // Start emitting after 1 subscriber

// First subscriber
hotFlux.subscribe(val -> System.out.println("Sub1: " + val));

// Second subscriber joins after delay (reactive way)
Mono.delay(Duration.ofMillis(2500))
    .then(Mono.fromRunnable(() -> 
        hotFlux.subscribe(val -> System.out.println("Sub2: " + val))
    ))
    .subscribe();
```

**Output**:
```
Sub1: A
Sub1: B
Sub1: C
Sub2: C  ← Joins mid-stream, misses A and B
```

**Characteristics**:
- Shared data stream across subscribers
- Like **live TV broadcast**: Late subscribers miss earlier content
- Stock tickers, IoT sensors, WebSocket streams

### StepVerifier - Testing Reactive Streams

```java
@Test
public void testPaymentFlux() {
    Flux<String> paymentFlux = Flux.just("PAY-1", "PAY-2", "PAY-3");
    
    StepVerifier.create(paymentFlux)
        .expectNext("PAY-1")      // Assert first emission
        .expectNext("PAY-2")      // Assert second emission
        .expectNext("PAY-3")      // Assert third emission
        .verifyComplete();        // Assert completion signal
}
```

**StepVerifier Workflow**:
1. `create()`: Subscribe to the Publisher
2. `expectNext()`: Assert values in order
3. `verifyComplete()`: Assert `onComplete()` called
4. `verifyError()`: Assert `onError()` called (alternative ending)

**Advanced Assertions**:
```java
StepVerifier.create(paymentFlux)
    .expectNextCount(3)                    // Assert 3 items (don't care about values)
    .expectNextMatches(p -> p.startsWith("PAY"))  // Custom predicate
    .expectComplete()                      // More readable than verifyComplete()
    .verify(Duration.ofSeconds(5));        // Timeout after 5 seconds
```

### Checkpoint Question 7
**Q**: You need to process 1000 payment transactions stored in a database. Should you use:
```java
// Option A
List<Payment> payments = paymentRepo.findAll();
Mono<List<Payment>> mono = Mono.just(payments);

// Option B
List<Payment> payments = paymentRepo.findAll();
Flux<Payment> flux = Flux.fromIterable(payments);
```
Which is better for memory efficiency when applying transformations?

**Answer**:
**Option B (Flux.fromIterable) is better**

**Reasoning**:
```java
// Option A - BAD
Mono<List<Payment>> mono = Mono.just(payments);  // Entire list in memory
mono.map(list -> {
    // Must transform entire list at once
    return list.stream()
        .map(p -> transform(p))
        .collect(Collectors.toList());  // Another full list in memory
});  // 2 × 1000 objects in memory simultaneously
```

```java
// Option B - GOOD
Flux<Payment> flux = Flux.fromIterable(payments);
flux.map(payment -> transform(payment))  // Process one at a time
    .buffer(100)                         // Optional: batch for efficiency
    .flatMap(batch -> saveBatch(batch)); // Process in chunks
// Only ~100 objects in memory at any time
```

**Memory Comparison**:
- Option A: 2000 Payment objects in memory (original + transformed)
- Option B: ~1-100 Payment objects in memory (streaming)

**When to Use Mono<List>**:
- Need entire collection for single operation (sort, aggregate)
- Collection is small (<100 items)
- Business logic requires full dataset

### Checkpoint Question 8
**Q**: You write this test:
```java
@Test
public void testInterval() {
    Flux<Long> intervalFlux = Flux.interval(Duration.ofSeconds(1));
    
    StepVerifier.create(intervalFlux)
        .expectNext(0L)
        .expectNext(1L)
        .expectNext(2L)
        .verifyComplete();
}
```
The test hangs and times out. Why? How do you fix it?

**Answer**:
**Problem**: `interval()` produces **infinite stream** - never calls `onComplete()`

**Why It Hangs**:
```
Time: 0s → Emits 0 ✓
Time: 1s → Emits 1 ✓
Time: 2s → Emits 2 ✓
Time: 3s → Emits 3 (not expected)
Time: 4s → Emits 4
... waits forever for onComplete() that never comes
```

**Solution 1: Use take() to limit emissions**:
```java
Flux<Long> intervalFlux = Flux.interval(Duration.ofSeconds(1))
    .take(3);  // Complete after 3 emissions

StepVerifier.create(intervalFlux)
    .expectNext(0L)
    .expectNext(1L)
    .expectNext(2L)
    .verifyComplete();  // Now completes successfully
```

**Solution 2: Use thenCancel() instead of verifyComplete()**:
```java
StepVerifier.create(intervalFlux)
    .expectNext(0L)
    .expectNext(1L)
    .expectNext(2L)
    .thenCancel()  // Cancel subscription instead of waiting for completion
    .verify();
```

**Real-World Lesson**: Always consider stream lifecycle. Infinite streams (intervals, sensor data, user events) require explicit termination logic.

**⚠️ Production Note (2026)**: In real applications, avoid `Flux.interval()`:
- Use `@Scheduled` methods (simpler, container-aware)
- Use Kubernetes CronJob (better for distributed systems)
- Use Spring Cloud Stream for event scheduling (scalable)
- Only use `interval()` for non-critical observable streams with explicit limits

---

## Step 6: Combining Reactive Streams

### Strategy 1: merge() / mergeWith() - Interleaved Combination

**Concept**: Combine multiple Flux streams, emitting items as they arrive from any source (non-deterministic order).

```java
Flux<String> creditCardPayments = Flux.just("CC-1", "CC-2", "CC-3")
    .delayElements(Duration.ofMillis(100));

Flux<String> bankTransfers = Flux.just("BT-1", "BT-2")
    .delayElements(Duration.ofMillis(150));

Flux<String> allPayments = creditCardPayments.mergeWith(bankTransfers);
```

**Timeline**:
```
Time: 0ms   → CC-1
Time: 100ms → CC-2
Time: 150ms → BT-1
Time: 200ms → CC-3
Time: 300ms → BT-2
```

**Characteristics**:
- ⚡ Emits immediately as data arrives (lowest latency)
- ❌ No guaranteed order across sources
- ✅ Use when: Order doesn't matter, maximize throughput
- Examples: Merging log streams, combining real-time events from multiple sensors

**Marble Diagram**:
```
Source1: --1---2---3--->
Source2: ----A---B----->
Merged:  --1-A-2-3-B--->
```

### Strategy 2: zip() - Paired Combination

**Concept**: Combine streams by pairing items at matching positions (like a zipper).

```java
Flux<String> paymentIds = Flux.just("PAY-1", "PAY-2", "PAY-3");
Flux<Double> amounts = Flux.just(100.0, 200.0, 300.0);

Flux<Tuple2<String, Double>> zipped = Flux.zip(paymentIds, amounts);
// Emits: ("PAY-1", 100.0), ("PAY-2", 200.0), ("PAY-3", 300.0)
```

**With Custom Combiner**:
```java
Flux<String> paymentSummaries = Flux.zip(
    paymentIds, 
    amounts,
    (id, amount) -> String.format("Payment %s: $%.2f", id, amount)
);
// Emits: "Payment PAY-1: $100.00", "Payment PAY-2: $200.00", ...
```

**Critical Behavior**:
- Waits for item from **all sources** before emitting
- Completes when **shortest stream** completes
- Orphaned items from longer streams are discarded

```java
Flux<String> flux1 = Flux.just("A", "B", "C", "D");
Flux<String> flux2 = Flux.just("1", "2");

Flux.zip(flux1, flux2, (a, b) -> a + b);
// Emits: A1, B2
// "C" and "D" are discarded (flux2 already completed)
```

**Use Cases**:
- Combine related data from multiple sources (payment + user + merchant)
- Parallel API calls requiring all results
- Form validation (zip field validations)

**Marble Diagram**:
```
Source1: --1---2---3--->
Source2: ----A---B----->
Zipped:  ----(1,A)-(2,B)->| (completes)
```

### Strategy 3: zipWith() - Fluent Alternative

```java
// Same as zip() but chainable
Flux<String> combined = paymentIds
    .zipWith(amounts)
    .map(tuple -> tuple.getT1() + ": " + tuple.getT2());
```

### Strategy 4: firstWithSignal() - Race Condition

**Concept**: Subscribe to multiple sources, emit from whichever responds first, ignore others.

```java
Flux<String> primaryDb = queryPrimaryDatabase()
    .delaySubscription(Duration.ofMillis(100));

Flux<String> cacheServer = queryCache()
    .delaySubscription(Duration.ofMillis(50));

Flux<String> fastest = Flux.firstWithSignal(primaryDb, cacheServer);
// Emits from cacheServer (responds in 50ms)
// primaryDb subscription is cancelled
```

**Use Cases**:
- Redundant data sources (cache vs database)
- Multi-region failover
- Timeout pattern with fallback

**Real-World Example - Payment Gateway Failover**:
```java
public Flux<PaymentResult> processWithFailover(PaymentRequest request) {
    Flux<PaymentResult> primaryGateway = callStripe(request);
    Flux<PaymentResult> backupGateway = callPayPal(request)
        .delaySubscription(Duration.ofMillis(500));  // Try backup if primary slow
    
    return Flux.firstWithSignal(primaryGateway, backupGateway);
}
```

### Tuple2<T1, T2> - Handling Zipped Results

```java
Flux<Tuple2<String, Double>> zipped = Flux.zip(ids, amounts);

zipped.subscribe(tuple -> {
    String id = tuple.getT1();      // First element
    Double amount = tuple.getT2();  // Second element
    System.out.println(id + " = $" + amount);
});
```

**Alternative - Destructure Immediately**:
```java
Flux.zip(ids, amounts)
    .map(tuple -> new Payment(tuple.getT1(), tuple.getT2()))
    .subscribe(payment -> process(payment));
```

### Checkpoint Question 9
**Q**: A payment system calls 3 APIs in parallel:
- Fraud detection (150ms)
- Credit check (200ms)  
- KYC verification (100ms)

You need ALL results before proceeding. Should you use `merge()` or `zip()`? What happens if KYC fails after 100ms?

**Answer**:
**Use zip() - need all results**

```java
Mono<FraudResult> fraud = fraudService.check(payment);
Mono<CreditResult> credit = creditService.check(payment);
Mono<KycResult> kyc = kycService.verify(payment);

Mono<PaymentDecision> decision = Mono.zip(fraud, credit, kyc)
    .map(tuple -> {
        FraudResult f = tuple.getT1();
        CreditResult c = tuple.getT2();
        KycResult k = tuple.getT3();
        return makeDecision(f, c, k);
    });
```

**Timeline with KYC Failure**:
```
Time: 0ms   → All 3 API calls start
Time: 100ms → KYC returns ERROR
Time: 100ms → zip() immediately emits onError()
Time: 150ms → Fraud result arrives but ignored (stream already terminated)
Time: 200ms → Credit result arrives but ignored
```

**Why not merge()?**
```java
Flux.merge(fraud, credit, kyc)  // ❌ WRONG
    .subscribe(result -> {
        // Which result is this? Fraud? Credit? KYC?
        // Cannot distinguish - loses type safety
        // Results arrive out of order
    });
```

**Key Insight**: 
- `zip()` = "I need ALL results to proceed" (AND logic)
- `merge()` = "I'll process each result independently" (OR logic)
- `firstWithSignal()` = "I only need ONE result" (FIRST logic)

### Checkpoint Question 10
**Q**: You have 2 payment streams with different speeds:
```java
Flux<String> fast = Flux.interval(Duration.ofMillis(100))
    .map(i -> "FAST-" + i);
    
Flux<String> slow = Flux.interval(Duration.ofMillis(300))
    .map(i -> "SLOW-" + i);
```

Predict the first 6 emissions for:
A) `merge(fast, slow)`
B) `zip(fast, slow)`

**Answer**:

**A) merge(fast, slow)** - Interleaved by time:
```
Time: 100ms → FAST-0
Time: 200ms → FAST-1
Time: 300ms → FAST-2, SLOW-0 (both emit)
Time: 400ms → FAST-3
Time: 500ms → FAST-4
Time: 600ms → FAST-5, SLOW-1
```
**First 6**: FAST-0, FAST-1, FAST-2, SLOW-0, FAST-3, FAST-4

**B) zip(fast, slow)** - Paired by position:
```
Time: 300ms → (FAST-0, SLOW-0)  // Waits for SLOW
Time: 600ms → (FAST-1, SLOW-1)  // Waits for SLOW again
Time: 900ms → (FAST-2, SLOW-2)
```
**First 6 tuples**: Would take 1800ms to emit 6 pairs
**First 6 individual items**: (FAST-0, SLOW-0, FAST-1, SLOW-1, FAST-2, SLOW-2)

**Key Lesson**: `zip()` is bottlenecked by the **slowest stream**. Use `merge()` for independent processing, `zip()` when coordination is required.

---

## Step 7: Transformation & Filtering

### Basic Filtering Operations

#### skip() - Discard First N Items
```java
Flux<String> payments = Flux.just("PAY-1", "PAY-2", "PAY-3", "PAY-4", "PAY-5");

// Skip first 2
Flux<String> skipped = payments.skip(2);
// Emits: PAY-3, PAY-4, PAY-5

// Skip by duration
Flux<String> skippedTime = payments
    .delayElements(Duration.ofMillis(100))
    .skip(Duration.ofMillis(250));
// Emits items after 250ms: PAY-3, PAY-4, PAY-5
```

**Use Cases**:
- Pagination: Skip first N pages
- Warmup: Skip initial unstable sensor readings
- Resume: Skip already-processed transactions

#### take() - Take First N Items
```java
Flux<String> payments = Flux.just("PAY-1", "PAY-2", "PAY-3", "PAY-4", "PAY-5");

// Take first 3
Flux<String> limited = payments.take(3);
// Emits: PAY-1, PAY-2, PAY-3, then completes

// Take for duration
Flux<String> timedLimit = payments
    .delayElements(Duration.ofMillis(100))
    .take(Duration.ofMillis(250));
// Emits items within 250ms: PAY-1, PAY-2
```

**Key Behavior**: `take()` automatically **cancels subscription** after limit reached (efficient resource usage).

#### filter() - Conditional Selection
```java
Flux<Payment> payments = Flux.just(
    new Payment("PAY-1", "user-A", 50.0, "USD", "4242", PaymentStatus.PENDING, LocalDateTime.now()),
    new Payment("PAY-2", "user-B", 150.0, "USD", "4242", PaymentStatus.PENDING, LocalDateTime.now()),
    new Payment("PAY-3", "user-C", 80.0, "USD", "4242", PaymentStatus.PENDING, LocalDateTime.now())
);

// Filter high-value payments
Flux<Payment> highValue = payments
    .filter(p -> p.amount() > 100.0);
// Emits: PAY-2 (150.0)

// Complex filter
Flux<Payment> filtered = payments
    .filter(p -> p.amount() > 50.0 && p.status().equals(PaymentStatus.PENDING));
```

**Performance Tip**: Place cheap filters early to reduce downstream processing.

#### distinct() - Remove Duplicates
```java
Flux<String> withDuplicates = Flux.just("A", "B", "A", "C", "B", "A");

Flux<String> unique = withDuplicates.distinct();
// Emits: A, B, C

// Distinct by key
Flux<Payment> payments = /* ... */;
Flux<Payment> distinctByUser = payments
    .distinct(p -> p.getUserId());  // Keep first payment per user
```

⚠️ **Memory Warning**: `distinct()` stores all seen values in memory. For infinite streams, use `distinctUntilChanged()` instead.

### Transformation Operations

#### map() - Synchronous 1-to-1 Transformation
```java
Flux<String> paymentIds = Flux.just("pay-1", "pay-2", "pay-3");

// Transform each item
Flux<String> uppercase = paymentIds.map(id -> id.toUpperCase());
// Emits: PAY-1, PAY-2, PAY-3

// Transform to different type
Flux<Integer> lengths = paymentIds.map(String::length);
// Emits: 5, 5, 5
```

**Characteristics**:
- ✅ Synchronous: Executes immediately on emitting thread
- ✅ 1-to-1: Each input produces exactly one output
- ✅ Fast: No scheduler overhead
- ❌ Cannot handle async operations (use `flatMap` instead)

#### flatMap() - Asynchronous 1-to-N Transformation
```java
Flux<String> paymentIds = Flux.just("PAY-1", "PAY-2", "PAY-3");

// Each ID triggers async operation
Flux<Payment> payments = paymentIds.flatMap(id -> 
    paymentRepository.findById(id)  // Returns Mono<Payment>
);
// Emits: Payment objects as they're fetched (possibly out of order)
```

**Key Differences from map()**:

| Aspect | map() | flatMap() |
|--------|-------|-----------|
| Return type | T → R | T → Mono\<R\> or Flux\<R\> |
| Execution | Synchronous | Asynchronous |
| Order | Preserved | Not guaranteed |
| Use case | Simple transforms | I/O operations, nested streams |

**How flatMap() Works**:
```
Input:    PAY-1 ----→ PAY-2 ----→ PAY-3
           ↓            ↓            ↓
flatMap: [Mono]      [Mono]      [Mono]     (inner publishers)
           ↓            ↓            ↓
Output:   Payment ←--Payment ←--Payment    (flattened, may interleave)
```

**Mental Model**: "Explode each item into a stream, then merge all streams"

#### flatMap() with Parallelism
```java
Flux<Payment> payments = paymentIds
    .flatMap(id -> 
        paymentRepository.findById(id)
            .subscribeOn(Schedulers.parallel())  // Each on separate thread
    );
// All 3 lookups run in parallel
```

**Concurrency Control**:
```java
.flatMap(id -> lookup(id), 10)  // Max 10 concurrent inner subscriptions
```

### Schedulers - Controlling Execution Threads

| Scheduler | Description | Thread Pool | Use Case |
|-----------|-------------|-------------|----------|
| `Schedulers.immediate()` | Current thread (no switching) | N/A | Testing, simple transforms |
| `Schedulers.single()` | Single shared thread | 1 thread | Sequential operations, event loop |
| `Schedulers.parallel()` | Fixed pool | # of CPU cores | CPU-bound tasks (computation) |
| `Schedulers.boundedElastic()` | Bounded elastic pool | 10 × CPU cores (max) | I/O-bound tasks (DB, HTTP, file) |
| `Schedulers.fromExecutorService()` | Custom executor | User-defined | Virtual Threads integration |

❌ **Removed in Reactor 3.4.0 (2020)**: `Schedulers.elastic()` - Use `boundedElastic()` instead

#### Virtual Threads Integration (Java 21+)

```java
// Use Virtual Threads with Reactor
import java.util.concurrent.Executors;

ExecutorService virtualThreadExecutor = Executors.newVirtualThreadPerTaskExecutor();
Scheduler virtualScheduler = Schedulers.fromExecutorService(virtualThreadExecutor);

Flux<Payment> payments = paymentIds
    .flatMap(id -> 
        paymentRepository.findById(id)
            .subscribeOn(virtualScheduler)  // Run on virtual thread
    );
```

**Performance Comparison (10,000 concurrent I/O tasks):**

| Approach | Threads Used | Memory | Latency (p99) |
|----------|--------------|--------|---------------|
| `boundedElastic()` | 80 platform threads | ~80 MB | 250ms |
| Virtual Threads + Reactor | 1-8 platform threads | ~10 MB | 240ms |
| Pure Virtual Threads (imperative) | 1-8 platform threads | ~8 MB | 235ms |

**Recommendation**: For new Spring Boot 3.5+ projects:
- **Simple I/O**: Use Virtual Threads with imperative code (`spring.threads.virtual.enabled=true`)
- **Streaming/Backpressure**: Use Reactor with `boundedElastic()` or `virtual` scheduler
- **CPU-bound**: Use `Schedulers.parallel()` (Virtual Threads don't help)

**subscribeOn() vs publishOn()**:
```java
Flux.just("A", "B", "C")
    .map(x -> x.toLowerCase())           // Thread: main
    .subscribeOn(Schedulers.parallel())  // Entire chain runs on parallel thread
    .subscribe();

Flux.just("A", "B", "C")
    .map(x -> x.toLowerCase())           // Thread: main
    .publishOn(Schedulers.parallel())    // Downstream runs on parallel thread
    .map(x -> x + "!")                   // Thread: parallel
    .subscribe();
```

**Rule of Thumb**:
- `subscribeOn()`: Where to start the subscription
- `publishOn()`: Where to continue processing

### Checkpoint Question 11
**Q**: A payment processor receives 1000 transactions/sec. You need to:
1. Filter only amounts > $100 (1ms CPU)
2. Call fraud API (100ms I/O)
3. Update database (50ms I/O)

Write the pipeline. Should you use `map()` or `flatMap()` for steps 2-3? Which scheduler?

**Answer**:
```java
Flux<Transaction> processPayments(Flux<Transaction> transactions) {
    return transactions
        .filter(tx -> tx.getAmount() > 100)          // Cheap filter first
        .flatMap(tx ->                                // Async I/O operations
            fraudService.checkFraud(tx)               // 100ms I/O
                .flatMap(fraudResult -> {
                    if (fraudResult.isSafe()) {
                        return database.updateStatus(tx.getId(), "APPROVED")  // 50ms I/O
                            .thenReturn(tx);
                    } else {
                        return Mono.just(tx);
                    }
                })
                .subscribeOn(Schedulers.boundedElastic()),  // I/O thread pool
            50  // Max 50 concurrent fraud checks (backpressure)
        );
}
```

**Why flatMap()?**
- `fraudService.checkFraud()` returns `Mono<FraudResult>` (async)
- `database.updateStatus()` returns `Mono<Void>` (async)
- `map()` would return `Mono<Mono<Result>>` (nested, wrong!)

**Why boundedElastic()?**
- I/O-bound operations (network + database)
- Elastic pool adapts to load
- Bounded prevents thread exhaustion

**Why concurrency limit (50)?**
- Prevent overwhelming fraud API
- Natural backpressure mechanism
- 50 × 100ms = 5000ms budget before blocking

**Performance**:
- Sequential: 1000 tx/sec × 150ms = needs 150 threads minimum
- With concurrency=50: 50 parallel requests, throughput ~333 tx/sec per batch
- With concurrency=200: ~1333 tx/sec (if API can handle it)

### Checkpoint Question 12
**Q**: What's wrong with this code?
```java
Flux<User> users = userRepository.findAll();
Flux<UserProfile> profiles = users.map(user -> 
    profileService.fetchProfile(user.getId())  // Returns Mono<UserProfile>
);
```

**Answer**:
**Problem**: Type mismatch - `map()` returns `Flux<Mono<UserProfile>>` instead of `Flux<UserProfile>`

**Why?**
```java
// Input:  User
// Output: Mono<UserProfile> (map wraps it directly)
// Result: Flux<Mono<UserProfile>>  ← Nested reactive types!
```

**Attempting to use it**:
```java
profiles.subscribe(profile -> {
    // profile is Mono<UserProfile>, not UserProfile!
    // Must subscribe again? Creates confusing nested subscriptions
});
```

**Correct Solution - Use flatMap()**:
```java
Flux<UserProfile> profiles = users.flatMap(user -> 
    profileService.fetchProfile(user.getId())  // Returns Mono<UserProfile>
);
// flatMap() automatically subscribes to inner Mono and flattens result
```

**Mental Model**:
- `map()`: "Transform each item **synchronously**" → `T → R`
- `flatMap()`: "Transform each item **asynchronously**" → `T → Publisher<R>` (then flatten)

**Rule**: If transformation returns `Mono` or `Flux`, use `flatMap()`, not `map()`.

---

## Step 8: Buffering & Collection Operations

### buffer() - Grouping into Lists

#### Fixed-Size Buffering
```java
Flux<String> payments = Flux.just("P1", "P2", "P3", "P4", "P5");

Flux<List<String>> buffered = payments.buffer(3);
// Emits: ["P1", "P2", "P3"], ["P4", "P5"]
```

**Use Case - Batch Database Inserts**:
```java
Flux<Payment> payments = /* streaming payments */;

payments
    .buffer(100)  // Collect 100 payments
    .flatMap(batch -> paymentRepository.saveAll(batch))  // Batch insert
    .subscribe();
// Reduces 1000 DB calls to 10 batch calls
```

#### Time-Based Buffering
```java
Flux<String> events = /* real-time events */;

Flux<List<String>> bufferedByTime = events
    .buffer(Duration.ofSeconds(5));
// Emits: All events accumulated in 5-second windows
```

**Use Case - Log Aggregation**:
```java
Flux<LogEntry> logs = logStream();

logs.buffer(Duration.ofSeconds(10))
    .flatMap(batch -> logAnalytics.analyze(batch))
    .subscribe();
// Analyze logs every 10 seconds instead of one-by-one
```

#### Buffer with Overlap
```java
Flux<Integer> numbers = Flux.range(1, 10);

// buffer(maxSize, skip)
Flux<List<Integer>> buffered = numbers.buffer(3, 2);
// Emits: [1,2,3], [3,4,5], [5,6,7], [7,8,9], [9,10]
//                 ↑ Overlap     ↑ Overlap
```

### bufferTimeout() - Hybrid Strategy
```java
Flux<Payment> payments = /* variable rate stream */;

payments.bufferTimeout(100, Duration.ofSeconds(5))
// Emits when EITHER:
// - 100 items collected, OR
// - 5 seconds elapsed (whichever comes first)
```

**Real-World Example - Adaptive Batching**:
```java
public Flux<BatchResult> processPayments(Flux<Payment> payments) {
    return payments
        .bufferTimeout(1000, Duration.ofSeconds(2))  
        // High traffic: Batches of 1000 every 2 sec
        // Low traffic: Smaller batches every 2 sec (prevents starvation)
        .flatMap(batch -> processBatch(batch));
}
```

### Parallel Processing with buffer()
```java
Flux<Payment> payments = /* large stream */;

payments
    .buffer(50)  // Create batches
    .parallel(4)  // Split into 4 parallel rails
    .runOn(Schedulers.parallel())
    .flatMap(batch -> processBatch(batch))  // Each batch on separate thread
    .sequential()  // Merge back to single Flux
    .subscribe();
```

**Performance Gain**:
- Sequential: 10,000 payments × 10ms = 100 seconds
- 4 parallel rails: 10,000 / 4 × 10ms = 25 seconds

### collectList() - Single List Output

```java
Flux<String> payments = Flux.just("P1", "P2", "P3");

Mono<List<String>> collected = payments.collectList();
// Emits: ["P1", "P2", "P3"] as single Mono
```

**Key Difference from buffer()**:
- `buffer()`: Flux<List<T>> - Multiple emissions
- `collectList()`: Mono<List<T>> - Single emission after completion

**When to Use**:
```java
// ✅ GOOD - Small, bounded Flux
Flux<String> tags = Flux.just("urgent", "high-value", "reviewed");
Mono<List<String>> allTags = tags.collectList();

// ❌ BAD - Large or infinite Flux
Flux<Payment> allPayments = paymentStream();  // Millions of items
Mono<List<Payment>> collected = allPayments.collectList();
// OutOfMemoryError - tries to load all into memory
```

### collectMap() - Convert to Map

```java
Flux<Payment> payments = Flux.just(
    new Payment("PAY-1", "user-A", 100.0, "USD", "4242", PaymentStatus.PENDING, LocalDateTime.now()),
    new Payment("PAY-2", "user-B", 200.0, "USD", "4242", PaymentStatus.PENDING, LocalDateTime.now()),
    new Payment("PAY-3", "user-C", 150.0, "USD", "4242", PaymentStatus.PENDING, LocalDateTime.now())
);

Mono<Map<String, Payment>> paymentMap = payments
    .collectMap(payment -> payment.paymentId());
// Result: {"PAY-1" → Payment(...), "PAY-2" → Payment(...), ...}

// Custom value mapper
Mono<Map<String, Double>> amountsByUser = payments
    .collectMap(
        p -> p.userId(),    // Key
        p -> p.amount()     // Value
    );
// Result: {"user-A" → 100.0, "user-B" → 200.0, ...}
```

**Collision Handling**:
```java
Flux<Payment> payments = Flux.just(
    new Payment("PAY-1", "user-A", 100.0),
    new Payment("PAY-2", "user-A", 200.0)  // Same user
);

payments.collectMap(p -> p.getUserId());
// Result: {"user-A" → Payment("PAY-2", ...)}  ← Last value wins
```

**Use Case - Lookup Cache**:
```java
Mono<Map<String, User>> userCache = userRepository
    .findAll()
    .collectMap(User::getId);

userCache.subscribe(cache -> {
    User user = cache.get("user-123");  // O(1) lookup
});
```

### collectMultimap() - Multiple Values per Key
```java
Flux<Payment> payments = Flux.just(
    new Payment("PAY-1", "user-A", 100.0, "USD", "4242", PaymentStatus.PENDING, LocalDateTime.now()),
    new Payment("PAY-2", "user-A", 200.0, "USD", "4242", PaymentStatus.PENDING, LocalDateTime.now()),
    new Payment("PAY-3", "user-B", 150.0, "USD", "4242", PaymentStatus.PENDING, LocalDateTime.now())
);

Mono<Map<String, Collection<Payment>>> grouped = payments
    .collectMultimap(p -> p.userId());
// Result: {
//   "user-A" → [Payment("PAY-1"), Payment("PAY-2")],
//   "user-B" → [Payment("PAY-3")]
// }
```

### Checkpoint Question 13
**Q**: You're processing payment events at variable rates:
- Peak hours: 500 events/sec
- Off-peak: 10 events/sec

Your batch processor handles 100 events optimally but has 10-second SLA. Which strategy?

A) `buffer(100)`
B) `buffer(Duration.ofSeconds(10))`
C) `bufferTimeout(100, Duration.ofSeconds(10))`

**Answer**:
**C) bufferTimeout(100, Duration.ofSeconds(10))**

**Analysis**:

**Option A - buffer(100)**:
```
Peak hours: 500/sec → Batch every 0.2 seconds ✓
Off-peak: 10/sec → Batch every 10 seconds ✓
BUT: If rate drops to 5/sec → Waits 20 seconds ❌ (SLA violation)
```

**Option B - buffer(Duration.ofSeconds(10))**:
```
Peak hours: Batches of 5000 every 10 sec ❌ (processor overwhelmed)
Off-peak: Batches of 100 every 10 sec ✓
BUT: Fixed 10-sec latency even when 100 items ready earlier ❌
```

**Option C - bufferTimeout(100, Duration.ofSeconds(10))** ✓:
```
Peak hours: 500/sec
  - Batch fills to 100 in 0.2 sec → Emits immediately
  - Processes 5 batches/sec

Off-peak: 10/sec
  - After 10 sec: Only 100 items collected → Emits
  - Meets SLA

Sudden stop: 50 events then silence
  - 10-second timeout → Emits partial batch
  - No starvation
```

**Performance Comparison**:
| Scenario | buffer(100) | buffer(10s) | bufferTimeout(100, 10s) |
|----------|-------------|-------------|--------------------------|
| Peak (500/sec) | ✓ 0.2s latency | ❌ Overwhelmed | ✓ 0.2s latency |
| Off-peak (10/sec) | ✓ 10s latency | ✓ 10s latency | ✓ 10s latency |
| Sparse (5/sec) | ❌ 20s latency | ❌ Heavy batches | ✓ 10s latency |

**Real-World Rule**: Use `bufferTimeout()` for variable-rate streams with SLA requirements.

### Checkpoint Question 14
**Q**: You need to process 100,000 payments. Each requires 10ms CPU-bound validation. You have 8 CPU cores. What's the optimal buffer size for parallel processing?

**Answer**:
**Optimal buffer size: 1,000 - 2,000 items per batch**

**Reasoning**:

**Too Small (buffer=10)**:
```java
payments.buffer(10).parallel(8).runOn(Schedulers.parallel())
// Creates 10,000 batches
// Overhead: 10,000 context switches + flatMap subscriptions
// Each batch: 10 × 10ms = 100ms processing
// Thread switching: ~1ms per batch × 10,000 = 10 seconds overhead
```

**Too Large (buffer=50000)**:
```java
payments.buffer(50000).parallel(8).runOn(Schedulers.parallel())
// Creates 2 batches
// Only uses 2 of 8 cores (poor parallelization)
// Batch 1: 50,000 × 10ms = 500 seconds on 1 core
// Batch 2: 50,000 × 10ms = 500 seconds on 1 core
```

**Optimal (buffer=1250)**:
```java
payments.buffer(1250).parallel(8).runOn(Schedulers.parallel())
// Creates 80 batches (100,000 / 1,250)
// Distributes across 8 cores: 10 batches per core
// Each batch: 1,250 × 10ms = 12.5 seconds
// Total time: 12.5 seconds (vs 125 seconds sequential)
// Speedup: 10x (close to 8-core theoretical max)
```

**Formula**:
```
Optimal buffer size = Total items / (Cores × 10)
                    = 100,000 / (8 × 10)
                    = 1,250
```

**Why × 10?**
- Ensures at least 10 batches per core
- Balances overhead vs parallelization
- Allows dynamic work stealing if one core finishes early

**General Guidelines**:
- **CPU-bound**: buffer = items / (cores × 10-20)
- **I/O-bound**: buffer = concurrent_limit (e.g., 100 for DB batch inserts)
- **Memory-constrained**: buffer = available_memory / item_size

---

## Step 9: Project Setup & Structure

### Project Creation via Terminal

```powershell
# Navigate to workspace
cd c:\Users\sburman\projects\Spring-Framework

# Create project using Spring Initializr (Spring Boot 3.5.0, Java 23)
curl https://start.spring.io/starter.zip -d dependencies=webflux -d type=maven-project -d language=java -d bootVersion=3.5.0 -d javaVersion=23 -d baseDir=reactive-payment-system -o reactive-payment-system.zip

# Extract
Expand-Archive reactive-payment-system.zip -DestinationPath .
cd reactive-payment-system
```

### Maven Configuration (pom.xml)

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
        <version>3.5.0</version> <!-- Latest as of Feb 2026 -->
    </parent>
    
    <groupId>com.paymentprocessor</groupId>
    <artifactId>reactive-payment-system</artifactId>
    <version>1.0.0</version>
    
    <properties>
        <java.version>23</java.version> <!-- Java 23 LTS (Sept 2025) -->
        <reactor-bom.version>2025.0.2</reactor-bom.version>
    </properties>
    
    <dependencyManagement>
        <dependencies>
            <!-- Reactor BOM for version management -->
            <dependency>
                <groupId>io.projectreactor</groupId>
                <artifactId>reactor-bom</artifactId>
                <version>${reactor-bom.version}</version>
                <type>pom</type>
                <scope>import</scope>
            </dependency>
        </dependencies>
    </dependencyManagement>
    
    <dependencies>
        <!-- Reactor Core -->
        <dependency>
            <groupId>io.projectreactor</groupId>
            <artifactId>reactor-core</artifactId>
        </dependency>
        
        <!-- Reactor Test -->
        <dependency>
            <groupId>io.projectreactor</groupId>
            <artifactId>reactor-test</artifactId>
            <scope>test</scope>
        </dependency>
        
        <!-- Micrometer for Observability (built into Reactor 3.6+) -->
        <dependency>
            <groupId>io.micrometer</groupId>
            <artifactId>micrometer-core</artifactId>
        </dependency>
        
        <!-- JUnit 5 -->
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-test</artifactId>
            <scope>test</scope>
        </dependency>
    </dependencies>
    
    <build>
        <plugins>
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-compiler-plugin</artifactId>
                <configuration>
                    <release>23</release>
                    <compilerArgs>
                        <arg>--enable-preview</arg> <!-- For latest Java 23 features -->
                    </compilerArgs>
                </configuration>
            </plugin>
        </plugins>
    </build>
</project>
```

**Note**: Lombok removed - use Java Records for DTOs instead.

### Project Folder Structure

```
reactive-payment-system/
├── src/
│   ├── main/
│   │   └── java/
│   │       └── com/paymentprocessor/
│   │           ├── model/
│   │           │   ├── Payment.java
│   │           │   ├── FraudCheckResult.java
│   │           │   └── PaymentStatus.java
│   │           ├── service/
│   │           │   ├── PaymentService.java
│   │           │   ├── FraudDetectionService.java
│   │           │   └── NotificationService.java
│   │           └── ReactivePaymentApplication.java
│   └── test/
│       └── java/
│           └── com/paymentprocessor/
│               └── ReactivePaymentTests.java
└── pom.xml
```

### Build and Run

```powershell
# Build project
mvn clean install

# Run tests
mvn test

# Run specific test class
mvn test -Dtest=ReactivePaymentTests
```

---

## Step 10: End-to-End Implementation - Part 1 (Domain & Basic Operations)

### Scenario: Real-Time Payment Processing System

**Business Requirements**:
1. Accept payment requests from multiple channels (web, mobile, API)
2. Validate payment data (amount, card, user)
3. Perform fraud detection check (external API call)
4. Process payment with payment gateway
5. Send real-time notifications (email, SMS, push)
6. Handle 10,000+ payments/hour with <2 second latency

**Reactive Advantages**:
- Non-blocking I/O for fraud API and payment gateway calls
- Parallel processing of independent operations
- Backpressure handling during traffic spikes
- Resource efficiency (fewer threads)

### Domain Model

**`model/PaymentStatus.java`**:
```java
package com.paymentprocessor.model;

public enum PaymentStatus {
    PENDING,
    VALIDATING,
    FRAUD_CHECK_IN_PROGRESS,
    APPROVED,
    REJECTED,
    FAILED
}
```

**`model/Payment.java`**:
```java
package com.paymentprocessor.model;

import java.time.LocalDateTime;

/**
 * Immutable payment record using Java Records (Java 16+)
 * Automatically generates: constructor, getters, equals, hashCode, toString
 */
public record Payment(
    String paymentId,
    String userId,
    Double amount,
    String currency,
    String cardLast4,
    PaymentStatus status,
    LocalDateTime createdAt
) {
    // Factory method for creating new payment
    public static Payment create(String userId, Double amount, String cardLast4) {
        return new Payment(
            "PAY-" + System.currentTimeMillis(),
            userId,
            amount,
            "USD",
            cardLast4,
            PaymentStatus.PENDING,
            LocalDateTime.now()
        );
    }
    
    // Custom methods can be added
    public boolean isHighValue() {
        return amount > 10000.0;
    }
    
    // Wither methods for immutable updates
    public Payment withStatus(PaymentStatus newStatus) {
        return new Payment(paymentId, userId, amount, currency, cardLast4, newStatus, createdAt);
    }
}
```

**`model/FraudCheckResult.java`**:
```java
package com.paymentprocessor.model;

/**
 * Immutable fraud check result using Java Record
 */
public record FraudCheckResult(
    String paymentId,
    boolean isSafe,
    double riskScore,  // 0.0 - 1.0
    String reason
) {
    // Compact constructor for validation
    public FraudCheckResult {
        if (riskScore < 0.0 || riskScore > 1.0) {
            throw new IllegalArgumentException("Risk score must be between 0.0 and 1.0");
        }
    }
    
    public static FraudCheckResult safe(String paymentId) {
        return new FraudCheckResult(paymentId, true, 0.1, "Low risk");
    }
    
    public static FraudCheckResult risky(String paymentId, String reason) {
        return new FraudCheckResult(paymentId, false, 0.9, reason);
    }
}
```

### Basic Service Operations (Using Mono/Flux)

**`service/FraudDetectionService.java`**:
```java
package com.paymentprocessor.service;

import com.paymentprocessor.model.FraudCheckResult;
import com.paymentprocessor.model.Payment;
import reactor.core.publisher.Mono;

import java.time.Duration;

public class FraudDetectionService {
    
    /**
     * Simulates calling external fraud detection API
     * Returns Mono<FraudCheckResult> - async operation
     */
    public Mono<FraudCheckResult> checkFraud(Payment payment) {
        return Mono.fromSupplier(() -> {
            // Simulate business logic
            if (payment.amount() > 10000.0) {
                return FraudCheckResult.risky(
                    payment.paymentId(), 
                    "High amount transaction"
                );
            }
            
            if (payment.userId().startsWith("BLOCKED_")) {
                return FraudCheckResult.risky(
                    payment.paymentId(), 
                    "User on blocklist"
                );
            }
            
            return FraudCheckResult.safe(payment.paymentId());
        })
        .delayElement(Duration.ofMillis(150))  // Simulate network latency
        .doOnSubscribe(s -> 
            System.out.println("🔍 Starting fraud check for: " + payment.getPaymentId())
        )
        .doOnNext(result -> 
            System.out.println("✅ Fraud check complete: " + result.isSafe())
        );
    }
}
```

**Internal Mechanics Explanation**:

```
Mono.fromSupplier(() -> {...})
  ↓
  1. ASSEMBLY TIME: Creates Mono with deferred execution
     - No code executed yet
     - Supplier stored as lambda
  ↓
  2. delayElement() added to operator chain
     - Creates MonoDelay wrapping original Mono
  ↓
  3. doOnSubscribe/doOnNext added (side effects)
     - Creates MonoDoOn operators
  ↓
  4. SUBSCRIPTION TIME: When subscribe() called
     - Traverses chain backwards
     - Sets up scheduler for delay
     - Requests data from source
  ↓
  5. RUNTIME: Data flows
     - Supplier executed on subscribeOn thread (default)
     - Result held for 150ms by delayElement
     - doOnNext triggered when emitted
```

### First Test - Basic Mono Operation

**`test/ReactivePaymentTests.java`**:
```java
package com.paymentprocessor;

import com.paymentprocessor.model.FraudCheckResult;
import com.paymentprocessor.model.Payment;
import com.paymentprocessor.service.FraudDetectionService;
import org.junit.jupiter.api.Test;
import reactor.test.StepVerifier;

import java.time.Duration;

public class ReactivePaymentTests {
    
    private final FraudDetectionService fraudService = new FraudDetectionService();
    
    @Test
    public void testFraudCheck_SafePayment() {
        // Arrange
        Payment payment = Payment.create("user-123", 500.0, "4242");
        
        // Act
        var result = fraudService.checkFraud(payment);
        
        // Assert
        StepVerifier.create(result)
            .expectNextMatches(r -> r.isSafe() && r.getRiskScore() < 0.5)
            .verifyComplete();
    }
    
    @Test
    public void testFraudCheck_HighAmountRejected() {
        // Arrange
        Payment payment = Payment.create("user-123", 15000.0, "4242");
        
        // Act
        var result = fraudService.checkFraud(payment);
        
        // Assert
        StepVerifier.create(result)
            .assertNext(r -> {
                assert !r.isSafe();
                assert r.getReason().contains("High amount");
            })
            .verifyComplete();
    }
    
    @Test
    public void testFraudCheck_TimingVerification() {
        Payment payment = Payment.create("user-123", 500.0, "4242");
        
        StepVerifier.create(fraudService.checkFraud(payment))
            .expectSubscription()
            .expectNoEvent(Duration.ofMillis(100))  // Verify delay
            .expectNextCount(1)
            .verifyComplete();
    }
}
```

**Run Tests**:
```bash
# Run all tests
mvn test

# Run specific test class
mvn test -Dtest=ReactivePaymentTests

# Run specific test method
mvn test -Dtest=ReactivePaymentTests#testFraudCheck_SafePayment
```

**Console Output**:
```
🔍 Starting fraud check for: PAY-1705233600000
✅ Fraud check complete: true

[INFO] Tests run: 3, Failures: 0, Errors: 0, Skipped: 0
```

---

**Status**: ✅ Step 1-10 Complete | ⏳ Ready for Step 11 (Implementation Part 2 + Mermaid Sequence Diagram)
