# Session 10: Spring Integration - Enterprise Integration Patterns

**Scenario**: Payment Gateway Integration System  
**Date**: December 31, 2025  
**Focus**: Message-driven architecture, Integration flows, Channel-based communication

---

## Step 1: The Blueprint - Spring Integration Core Concepts

### Table of Contents (Foundation → Advanced)

1. **Enterprise Integration Patterns (EIP)** - Catalog of messaging patterns
2. **Message-Driven Architecture** - Event-based communication model
3. **Spring Integration Framework** - Implementation of EIP in Spring
4. **Message Anatomy** - Headers + Payload structure
5. **Channel Concept** - Pipe connecting components
6. **Integration Flow** - Pipeline of processing steps
7. **Gateway Pattern** - Entry point to integration flow
8. **Transformer Pattern** - Message conversion
9. **Router Pattern** - Conditional message routing
10. **Service Activator** - Bridge to business logic
11. **Channel Adapter** - External system connector

### .NET to Spring Integration Mapping

| Spring Integration | .NET / ASP.NET Core Equivalent | Notes |
|-------------------|--------------------------------|-------|
| `@MessagingGateway` | `MassTransit IRequestClient`, `MediatR IRequest` | Interface-based message entry |
| `IntegrationFlow` | `MassTransit Pipeline`, `Azure Durable Functions` | Message processing pipeline |
| `MessageChannel` | `System.Threading.Channels.Channel<T>`, `IObservable<T>` | In-memory message conduit |
| `DirectChannel` | `Channel.CreateUnbounded()` | Direct, synchronous delivery |
| `QueueChannel` | `Channel.CreateBounded()` + BlockingCollection | Queued, async consumption |
| `@Transformer` | `MassTransit ITransform`, LINQ `Select()` | Message transformation |
| `@Router` | `MassTransit Routing Slip`, Pattern matching | Conditional routing |
| `@ServiceActivator` | `MassTransit Consumer`, `IHostedService` | Message handler |
| `@InboundChannelAdapter` | `IHostedService` polling, `FileSystemWatcher` | External data ingestion |
| `@Filter` | LINQ `Where()`, `MassTransit Filter` | Conditional message passing |
| XML Config | `Startup.cs` (legacy .NET Core 2.x) | **DEPRECATED** |
| Java DSL | Fluent API, `WebApplication.CreateBuilder()` | **MODERN APPROACH** |
| Spring Integration + Boot 3.x | Minimal APIs + Channels + MediatR | Current standard |

### Deprecation & Modernization Check

#### ❌ **Legacy Patterns (Avoid)**
- **XML Configuration** (`<int:channel>`, `<int:transformer>`)
  - Used until Spring 3.x/4.x
  - Verbose, hard to refactor
  - **Modern**: Java DSL with `IntegrationFlows`

- **Annotation-heavy Java Config** (`@Bean` for every component)
  - Spring Boot 2.x style
  - Still works but verbose
  - **Modern**: Functional DSL in single method

#### ✅ **Spring Boot 3.3+ / Java 21+ Modern Approach**
- **Java DSL as Primary**: `IntegrationFlows.from(...).transform(...).handle(...)`
- **Records for Messages**: `record PaymentRequest(String id, BigDecimal amount) {}`
- **Virtual Threads**: For blocking I/O in channels (Project Loom)
- **Observability**: Micrometer tracing built-in
- **Native Compilation**: GraalVM support for integration flows

---

### Real-World Context: Why Spring Integration?

**Scenario**: Payment Gateway Aggregator

**Problem**: 
- Payment requests arrive via REST API, Kafka, SFTP files, email
- Each payment type (Credit Card, ACH, Crypto) needs different validation
- Route to appropriate processor (Stripe, PayPal, Coinbase)
- Handle async responses, retries, dead letters

**Without Spring Integration**:
```java
// Tightly coupled, hard to test, no reusability
@RestController
public class PaymentController {
    public ResponseEntity<?> processPayment(PaymentRequest req) {
        if (req.getType().equals("CARD")) {
            // Call Stripe
            // Handle errors
            // Log
            // Send notification
        } else if (req.getType().equals("ACH")) {
            // Call PayPal
            // Different validation
            // Different error handling
        }
        // Repeated code for Kafka consumer, File processor...
    }
}
```

**With Spring Integration**:
```java
@Bean
public IntegrationFlow paymentFlow() {
    return IntegrationFlows
        .from("paymentInputChannel")              // Any source
        .filter(this::isValid)                    // Validation
        .transform(this::enrichWithMetadata)       // Add data
        .route(PaymentRequest::getType,           // Route by type
            m -> m.channelMapping("CARD", "stripeChannel")
                  .channelMapping("ACH", "paypalChannel"))
        .get();
}
```

**Benefits**:
- **Decoupled**: Each component isolated
- **Reusable**: Same flow for REST/Kafka/File
- **Testable**: Mock channels easily
- **Scalable**: Add new processors without changing core logic

---

### Checkpoint Question 1

**Q**: Your payment system receives requests from 3 sources: REST API (immediate response needed), Kafka (async), and SFTP files (batch, every hour). How would you design the integration without duplicating validation/routing logic?

**Answer**:
Use **3 separate inbound channel adapters** converging to a **single integration flow**:

```java
// All sources feed into same channel
@Bean
public IntegrationFlow restApiFlow() {
    return IntegrationFlows.from("restInputChannel")
        .channel("commonPaymentChannel")  // Converge here
        .get();
}

@Bean
public IntegrationFlow kafkaFlow() {
    return IntegrationFlows.from(Kafka.messageDrivenChannelAdapter(...))
        .channel("commonPaymentChannel")  // Same channel
        .get();
}

@Bean
public IntegrationFlow fileFlow() {
    return IntegrationFlows.from(Files.inboundAdapter(...),
        e -> e.poller(Pollers.fixedRate(3600000))) // Hourly
        .channel("commonPaymentChannel")  // Same channel
        .get();
}

// Single flow handles all
@Bean
public IntegrationFlow commonPaymentFlow() {
    return IntegrationFlows.from("commonPaymentChannel")
        .filter(this::validate)      // Shared validation
        .route(this::determineType)   // Shared routing
        .get();
}
```

**Key Insight**: Channels act as **convergence points** - multiple producers, single consumer flow.

---

### Checkpoint Question 2

**Q**: In .NET, you'd use `IHostedService` for background processing or `MediatR` for in-process messaging. When would you choose Spring Integration over these simpler approaches?

**Answer**:

Choose **Spring Integration** when you need:

1. **Multiple Input Sources**: 
   - .NET: Separate `IHostedService` for each (File watcher, Kafka consumer, HTTP polling)
   - Spring Integration: Single flow, multiple `@InboundChannelAdapter`

2. **Complex Routing Logic**:
   - .NET: Manual `switch` statements or strategy pattern
   - Spring Integration: Declarative routers with SpEL

3. **Message Transformation Chains**:
   - .NET: Nested method calls or pipeline pattern
   - Spring Integration: Fluent `.transform().enrich().convert()` chain

4. **Enterprise Patterns** (Splitter, Aggregator, Content-Based Router):
   - .NET: Custom implementation
   - Spring Integration: Built-in components

**Use MediatR/Simple approach when**:
- Single input source
- Simple request/response
- No external system integration
- Synchronous processing only

**Use Spring Integration when**:
- Multi-source integration (REST + MQ + Files)
- Async processing with backpressure
- Need retry, circuit breaker, dead letter patterns
- Legacy system integration (FTP, Email, JMS)

---

### Foundation Laid ✅

**You now understand**:
- Spring Integration = implementation of Enterprise Integration Patterns
- Message-driven ≠ REST (async, decoupled, multi-source)
- Channels = pipes connecting components
- Modern approach = Java DSL over XML/heavy annotations
- When to use Integration vs simple MediatR-style patterns

**Next**: Step 2 - Message & Channel foundations (what IS a Message, really?)

---

## Step 2: Message & Channel Foundations

### What is a Message? (First Principles)

In Spring Integration, a **Message** is an immutable data structure with two parts:

```java
public interface Message<T> {
    T getPayload();              // The actual data
    MessageHeaders getHeaders(); // Metadata about the data
}
```

**Real-world analogy**: Think of sending a physical package:
- **Payload** = the item inside (laptop, documents, gift)
- **Headers** = shipping label, tracking number, priority flag, sender info

### Message Anatomy Deep Dive

#### 1. Payload (The Data)
The business data being transferred. Can be **any Java object**:

```java
// Simple payload
Message<String> msg1 = MessageBuilder.withPayload("Hello").build();

// Complex payload
PaymentRequest payment = new PaymentRequest("12345", new BigDecimal("100.00"));
Message<PaymentRequest> msg2 = MessageBuilder.withPayload(payment).build();

// Collection payload
List<Transaction> batch = fetchTransactions();
Message<List<Transaction>> msg3 = MessageBuilder.withPayload(batch).build();
```

**Key Point**: Payload is **immutable**. To change it, create a new Message.

#### 2. Headers (The Metadata)
Key-value pairs providing context. Spring provides standard headers:

```java
Message<PaymentRequest> message = MessageBuilder
    .withPayload(payment)
    .setHeader("transactionId", UUID.randomUUID().toString())
    .setHeader("priority", "HIGH")
    .setHeader("timestamp", System.currentTimeMillis())
    .setHeader("source", "REST_API")
    .setHeader("userId", "user123")
    .build();

// Access headers
String txnId = (String) message.getHeaders().get("transactionId");
String priority = (String) message.getHeaders().get("priority");
```

#### Standard Spring Integration Headers

| Header | Constant | Purpose | Example |
|--------|----------|---------|---------|
| `id` | `MessageHeaders.ID` | Unique identifier | UUID |
| `timestamp` | `MessageHeaders.TIMESTAMP` | Creation time | millis |
| `correlationId` | `CORRELATION_ID` | Group messages | Order ID |
| `sequenceNumber` | `SEQUENCE_NUMBER` | Order in sequence | 1, 2, 3 |
| `sequenceSize` | `SEQUENCE_SIZE` | Total in sequence | 10 |
| `priority` | `PRIORITY` | Processing priority | 0-10 |

**Payment Gateway Example**:
```java
// Splitting batch payment
Message<Transaction> txn1 = MessageBuilder
    .withPayload(transaction1)
    .setHeader(CORRELATION_ID, batchMsg.getHeaders().getId())
    .setHeader(SEQUENCE_NUMBER, 1)
    .setHeader(SEQUENCE_SIZE, 10)
    .build();
```

---

### Message Channels: The Pipes

A **MessageChannel** is a pipe that:
1. Accepts messages via `send(Message<?> message)`
2. Routes to subscribers
3. Manages delivery semantics (sync/async)

```java
public interface MessageChannel {
    boolean send(Message<?> message);
    boolean send(Message<?> message, long timeout);
}
```

#### Channel Types & Use Cases

### 1. DirectChannel (Default)
**Synchronous, single subscriber, same thread**

```java
@Bean
public MessageChannel paymentChannel() {
    return new DirectChannel();
}
```

**Use when**: Transaction propagation needed, fast in-memory processing

**Payment Example**: Validation must complete before REST returns
```java
paymentGateway.submit(payment); // Same thread validates
```

---

### 2. PublishSubscribeChannel
**Broadcast to ALL subscribers**

```java
@Bean
public MessageChannel eventChannel() {
    return new PublishSubscribeChannel();
}
```

**Payment Example**: Payment success → notify audit + email + analytics
```java
@Bean
public PublishSubscribeChannel successChannel(TaskExecutor executor) {
    return new PublishSubscribeChannel(executor); // Async broadcast
}
```

---

### 3. QueueChannel
**Asynchronous, buffered, FIFO**

```java
@Bean
public MessageChannel asyncChannel() {
    return new QueueChannel(100); // Buffer 100
}
```

**Requires poller**:
```java
@ServiceActivator(inputChannel = "asyncChannel",
    poller = @Poller(fixedDelay = "1000"))
public void process(Payment p) { }
```

**Use when**: High throughput, rate limiting, async processing

---

### 4. PriorityChannel
**Queue with priority ordering**

```java
@Bean
public PriorityChannel priorityChannel() {
    return new PriorityChannel(100, (m1, m2) -> {
        Integer p1 = (Integer) m1.getHeaders().get("priority");
        Integer p2 = (Integer) m2.getHeaders().get("priority");
        return Integer.compare(p2, p1);
    });
}
```

**Payment Example**: VIP payments process first

---

### Channel Selection Decision Tree

```
Transaction propagation needed?
├─ YES → DirectChannel
└─ NO → Continue

All consumers need message?
├─ YES → PublishSubscribeChannel
└─ NO → Continue

Need buffering/async?
├─ YES → Priority needed?
│   ├─ YES → PriorityChannel
│   └─ NO → QueueChannel
└─ NO → DirectChannel
```

---

### Checkpoint Question 3

**Q**: Requirements:
1. VIP payments process first
2. Queue during peak hours (max 1000)
3. REST returns immediately

Which channel?

**Answer**: **PriorityChannel with poller**

```java
@Bean
public PriorityChannel paymentQueue() {
    return new PriorityChannel(1000, (m1, m2) -> {
        Integer p1 = (Integer) m1.getHeaders().getOrDefault("priority", 5);
        Integer p2 = (Integer) m2.getHeaders().getOrDefault("priority", 5);
        return Integer.compare(p2, p1);
    });
}

@Bean
public IntegrationFlow flow() {
    return IntegrationFlows
        .from("paymentQueue", e -> e.poller(Pollers.fixedDelay(100)))
        .handle(processor)
        .get();
}
```

**Why**: Async (REST returns fast), priority ordering, buffering.

---

### Checkpoint Question 4

**Q**: Send payment confirmation to Email (3s), SMS (100ms), Push (50ms). How prevent blocking?

**Answer**: **PublishSubscribeChannel with async executor**

```java
@Bean
public PublishSubscribeChannel confirmChannel(TaskExecutor executor) {
    return new PublishSubscribeChannel(executor);
}

@ServiceActivator(inputChannel = "confirmChannel")
public void sendEmail(Conf c) { } // Runs in thread pool

@ServiceActivator(inputChannel = "confirmChannel")
public void sendSMS(Conf c) { }   // Parallel

@ServiceActivator(inputChannel = "confirmChannel")
public void sendPush(Conf c) { }  // Parallel
```

**Result**: All parallel, ~3s total (not 3.15s sequential)

---

### Modern Enhancement: Virtual Threads (Java 21)

**Problem**: QueueChannel pollers waste real threads

**Solution**:
```java
@Bean
public TaskExecutor virtualExecutor() {
    SimpleAsyncTaskExecutor executor = new SimpleAsyncTaskExecutor();
    executor.setVirtualThreads(true);
    return executor;
}
```

**Benefit**: 10,000+ pollers without exhausting OS threads

---

### Summary ✅

**You now understand**:
- Message = Payload + Headers (immutable)
- Headers for routing, correlation, priority
- DirectChannel = sync, transaction-safe
- PublishSubscribeChannel = broadcast
- QueueChannel = async, buffered
- PriorityChannel = priority ordering
- Channel selection based on requirements

**Next**: Step 3 - Integration Flow Lifecycle (@MessagingGateway magic)

---

## Step 3: Integration Flow Lifecycle - From Gateway to Handler

### The @MessagingGateway Magic (Proxy Generation)

When you write:
```java
@MessagingGateway(defaultRequestChannel = "paymentInputChannel")
public interface PaymentGateway {
    void submitPayment(PaymentRequest request);
}
```

**Spring Integration creates a proxy at runtime**. Let's understand how.

### First Principles: What is a Proxy?

A **proxy** is an object that intercepts method calls and adds behavior.

**Analogy**: Hotel concierge (proxy) vs direct room service (actual implementation)
- You call concierge: "I need towels"
- Concierge translates to: Radio housekeeping, log request, track completion
- You never talk to housekeeping directly

**Java Dynamic Proxy**:
```java
// You define interface
interface Calculator {
    int add(int a, int b);
}

// Java creates proxy that intercepts calls
Calculator proxy = (Calculator) Proxy.newProxyInstance(
    Calculator.class.getClassLoader(),
    new Class[] { Calculator.class },
    (proxyObj, method, args) -> {
        System.out.println("Method called: " + method.getName());
        return (Integer)args[0] + (Integer)args[1]; // Actual logic
    }
);

proxy.add(5, 3); // Prints "Method called: add", returns 8
```

### How @MessagingGateway Works (Step-by-Step)

#### Phase 1: Application Startup

```
Spring Boot Application Starts
  ↓
@ComponentScan finds @MessagingGateway interfaces
  ↓
GatewayProxyFactoryBean creates proxy for each
  ↓
Proxy registered in ApplicationContext as bean
  ↓
Can be @Autowired into any Spring component
```

#### Phase 2: Proxy Creation

**What Spring does**:
```java
// Spring Integration internal code (simplified)
public class GatewayProxyFactoryBean implements FactoryBean<Object> {
    
    private Class<?> gatewayInterface; // Your interface
    private String defaultRequestChannel;
    
    @Override
    public Object getObject() {
        return Proxy.newProxyInstance(
            gatewayInterface.getClassLoader(),
            new Class[] { gatewayInterface },
            new GatewayInvocationHandler(defaultRequestChannel)
        );
    }
}

class GatewayInvocationHandler implements InvocationHandler {
    private MessageChannel requestChannel;
    
    @Override
    public Object invoke(Object proxy, Method method, Object[] args) {
        // 1. Convert method arguments to Message
        Message<?> message = convertToMessage(args);
        
        // 2. Send to channel
        requestChannel.send(message);
        
        // 3. If return type is void, return null
        // 4. Otherwise, wait for reply channel
        if (method.getReturnType() == void.class) {
            return null;
        } else {
            return waitForReply();
        }
    }
}
```

#### Phase 3: Runtime Invocation

**Your code**:
```java
@RestController
public class PaymentController {
    @Autowired
    private PaymentGateway gateway; // Injected proxy
    
    @PostMapping("/pay")
    public void pay(@RequestBody PaymentRequest req) {
        gateway.submitPayment(req); // Proxy intercepts this
    }
}
```

**What happens internally**:

```
1. gateway.submitPayment(req) called
   ↓
2. Proxy's invoke() method intercepts
   ↓
3. Create Message from PaymentRequest
   ↓
4. Add headers (@Header annotations processed)
   ↓
5. Send to "paymentInputChannel"
   ↓
6. Return control to caller (if void)
```

---

### Payment Gateway Example (End-to-End)

```java
@MessagingGateway(defaultRequestChannel = "paymentInputChannel",
                  defaultReplyChannel = "paymentReplyChannel")
public interface PaymentGateway {
    
    // One-way (fire and forget)
    void submitPayment(PaymentRequest request);
    
    // Two-way (request-reply)
    PaymentResponse processPayment(PaymentRequest request);
    
    // With custom headers
    void submitWithPriority(
        @Header("priority") int priority,
        @Payload PaymentRequest request
    );
}
```

**Generated proxy behavior**:

#### Method 1: `void submitPayment(PaymentRequest request)`
```java
// Proxy logic
Message<PaymentRequest> msg = MessageBuilder
    .withPayload(request)
    .build();

paymentInputChannel.send(msg); // Fire and forget
return null; // void method
```

#### Method 2: `PaymentResponse processPayment(PaymentRequest request)`
```java
// Proxy logic
Message<PaymentRequest> msg = MessageBuilder
    .withPayload(request)
    .setHeader(MessageHeaders.REPLY_CHANNEL, "paymentReplyChannel")
    .build();

paymentInputChannel.send(msg);

// Wait for response
Message<?> replyMsg = paymentReplyChannel.receive(5000); // 5s timeout
return (PaymentResponse) replyMsg.getPayload();
```

#### Method 3: `void submitWithPriority(int priority, PaymentRequest request)`
```java
// Proxy logic
Message<PaymentRequest> msg = MessageBuilder
    .withPayload(request)
    .setHeader("priority", priority) // Custom header
    .build();

paymentInputChannel.send(msg);
return null;
```

---

### Annotation Deep Dive

#### @MessagingGateway Attributes

```java
@MessagingGateway(
    defaultRequestChannel = "inputChannel",    // Where to send messages
    defaultReplyChannel = "replyChannel",      // Where to receive responses
    errorChannel = "errorChannel",             // Where errors go
    defaultRequestTimeout = "5000",            // Send timeout (ms)
    defaultReplyTimeout = "5000"               // Receive timeout (ms)
)
```

#### Method-level Override

```java
@MessagingGateway(defaultRequestChannel = "paymentChannel")
public interface PaymentGateway {
    
    @Gateway(requestChannel = "cardPaymentChannel") // Override for this method
    void processCard(CardPayment payment);
    
    @Gateway(requestChannel = "achPaymentChannel")
    void processACH(ACHPayment payment);
}
```

#### @Header vs @Payload

```java
void submitPayment(
    @Header("transactionId") String txnId,  // Goes to message header
    @Header("userId") String userId,        // Goes to message header
    @Payload PaymentRequest request         // Goes to message payload
);

// Equivalent to:
Message<PaymentRequest> msg = MessageBuilder
    .withPayload(request)
    .setHeader("transactionId", txnId)
    .setHeader("userId", userId)
    .build();
```

**Default behavior** (no annotations):
- **Single parameter** → Payload
- **Multiple parameters** → All become payload (as List)

---

### Integration Flow Registration in ApplicationContext

When you define:
```java
@Configuration
public class PaymentIntegrationConfig {
    
    @Bean
    public IntegrationFlow paymentFlow() {
        return IntegrationFlows
            .from("paymentInputChannel")
            .transform(PaymentRequest.class, this::validateAndEnrich)
            .route(PaymentRequest::getType, this::routeByType)
            .get();
    }
}
```

**What Spring does**:

```
1. @Configuration class instantiated
   ↓
2. paymentFlow() method called
   ↓
3. IntegrationFlowBuilder builds flow definition
   ↓
4. Each component (.from, .transform, .route) creates IntegrationFlowDefinition
   ↓
5. .get() finalizes and returns IntegrationFlow
   ↓
6. IntegrationFlowBeanPostProcessor processes the flow
   ↓
7. Registers channels, handlers, transformers as beans
   ↓
8. Wires them together via MessageChannel subscriptions
```

**Under the hood**:
```java
// Spring Integration internal processing
StandardIntegrationFlow flow = (StandardIntegrationFlow) paymentFlow();

// Extract all components
List<Object> components = flow.getIntegrationComponents();

for (Object component : components) {
    if (component instanceof MessageChannel) {
        registerChannel((MessageChannel) component);
    } else if (component instanceof MessageHandler) {
        subscribeHandler((MessageHandler) component);
    }
}
```

---

### Bean Wiring and Autowiring

**Automatic channel creation**:
```java
@Bean
public IntegrationFlow flow() {
    return IntegrationFlows
        .from("autoCreatedChannel") // Channel created automatically
        .handle(messageHandler)
        .get();
}
```

**Behind the scenes**:
```java
// If "autoCreatedChannel" bean doesn't exist
if (!applicationContext.containsBean("autoCreatedChannel")) {
    DirectChannel channel = new DirectChannel();
    applicationContext.registerBean("autoCreatedChannel", channel);
}
```

**Explicit channel registration**:
```java
@Bean
public MessageChannel explicitChannel() {
    QueueChannel channel = new QueueChannel(50);
    channel.setComponentName("explicitChannel");
    return channel;
}

@Bean
public IntegrationFlow flow() {
    return IntegrationFlows
        .from("explicitChannel") // Uses the explicit bean
        .handle(handler)
        .get();
}
```

---

### Checkpoint Question 5

**Q**: You have this gateway:
```java
@MessagingGateway(defaultRequestChannel = "orderChannel")
public interface OrderGateway {
    OrderResponse placeOrder(Order order);
}
```

When `placeOrder()` is called, how does the proxy know where to send the response?

**Answer**:

**Default reply channel mechanism**:

1. **Proxy creates temporary reply channel**:
```java
TemporaryReplyChannel replyChannel = new TemporaryReplyChannel();
String replyChannelName = "replyChannel_" + UUID.randomUUID();
```

2. **Adds to message header**:
```java
Message<Order> msg = MessageBuilder
    .withPayload(order)
    .setHeader(MessageHeaders.REPLY_CHANNEL, replyChannel) // Reference
    .build();
```

3. **Final handler in flow must use MessageHeaders.REPLY_CHANNEL**:
```java
@ServiceActivator(inputChannel = "orderProcessingChannel")
public Message<OrderResponse> processOrder(Message<Order> msg) {
    OrderResponse response = processOrderLogic(msg.getPayload());
    
    // Spring automatically sends to reply channel from header
    return MessageBuilder
        .withPayload(response)
        .copyHeaders(msg.getHeaders()) // Preserves REPLY_CHANNEL
        .build();
}
```

4. **Proxy waits on temporary reply channel**:
```java
Message<?> replyMsg = replyChannel.receive(timeout);
return (OrderResponse) replyMsg.getPayload();
```

**Key**: REPLY_CHANNEL header must be preserved through the flow!

**Alternative**: Explicit reply channel:
```java
@MessagingGateway(defaultRequestChannel = "orderChannel",
                  defaultReplyChannel = "orderReplyChannel")
public interface OrderGateway {
    OrderResponse placeOrder(Order order);
}
```

---

### Checkpoint Question 6

**Q**: This flow doesn't work. Why?
```java
@MessagingGateway(defaultRequestChannel = "paymentChannel")
public interface PaymentGateway {
    PaymentResult process(Payment p); // Expects response
}

@Bean
public IntegrationFlow paymentFlow() {
    return IntegrationFlows
        .from("paymentChannel")
        .handle(paymentProcessor) // void handle(Payment p)
        .get();
}
```

**Answer**:

**Problem**: Gateway expects response, but handler returns `void`.

**Fixes**:

**Option 1**: Handler returns value
```java
@ServiceActivator(inputChannel = "paymentChannel")
public PaymentResult handle(Payment p) {
    return paymentProcessor.process(p); // Returns PaymentResult
}
```

**Option 2**: Use .transform() to create response
```java
@Bean
public IntegrationFlow paymentFlow() {
    return IntegrationFlows
        .from("paymentChannel")
        .handle(paymentProcessor)
        .transform(Payment.class, p -> new PaymentResult("SUCCESS"))
        .get();
}
```

**Option 3**: Make gateway method void (no response expected)
```java
@MessagingGateway(defaultRequestChannel = "paymentChannel")
public interface PaymentGateway {
    void process(Payment p); // No response
}
```

**Root cause**: **Reply channel mismatch**. Gateway creates REPLY_CHANNEL header but nothing sends to it → timeout exception.

---

### Component Scanning for Integration

**@IntegrationComponentScan** finds gateways in specific packages:

```java
@Configuration
@IntegrationComponentScan("com.payment.gateway")
public class IntegrationConfig {
    // Scans for @MessagingGateway in com.payment.gateway package
}
```

**Without it**, must be in component scan path:
```java
@SpringBootApplication // Scans current package + subpackages
public class PaymentApp {
    public static void main(String[] args) {
        SpringApplication.run(PaymentApp.class, args);
    }
}
```

---

### JVM Message Passing Mechanics

**Memory model**:
```
Heap Memory
│
├─ ApplicationContext
│  ├─ paymentInputChannel (DirectChannel)
│  ├─ paymentGateway (Proxy)
│  └─ paymentHandler (MessageHandler)
│
├─ Message Objects
│  ├─ Message #1 (Payload: PaymentRequest, Headers: Map)
│  ├─ Message #2 (Payload: PaymentRequest, Headers: Map)
│
└─ Thread Pool
   ├─ http-nio-8080-exec-1 (REST request thread)
   └─ payment-processor-1 (Handler thread if ExecutorChannel)
```

**DirectChannel (synchronous)**:
```
Thread: http-nio-8080-exec-1
│
├─ Controller.pay() calls gateway.submit(payment)
│  └─ Proxy.invoke() creates Message
│     └─ DirectChannel.send(msg)
│        └─ MessageHandler.handleMessage(msg)  // SAME THREAD
│           └─ Process payment
│              └─ Return to controller
```

**ExecutorChannel (asynchronous)**:
```
Thread: http-nio-8080-exec-1
│
├─ Controller.pay() calls gateway.submit(payment)
│  └─ Proxy.invoke() creates Message
│     └─ ExecutorChannel.send(msg)
│        └─ Submit to ThreadPoolExecutor
│           └─ RETURN TO CONTROLLER (immediately)

Thread: payment-processor-1 (from pool)
│
└─ MessageHandler.handleMessage(msg)
   └─ Process payment
```

---

### Summary ✅

**You now understand**:
- @MessagingGateway creates runtime proxy via Java Dynamic Proxy
- Proxy converts method calls → Messages → Channel.send()
- @Header goes to headers, @Payload/@single-param goes to payload
- Reply channel auto-created or explicit via defaultReplyChannel
- IntegrationFlow registered in ApplicationContext, components wired
- DirectChannel = same thread, ExecutorChannel = thread pool
- REPLY_CHANNEL header must propagate for request-reply

**Next**: Step 4 - Configuration approaches (XML vs Java vs DSL comparison)

---

## Step 4: Configuration Approaches Deep Dive

### Three Ways to Define Integration Flows

Spring Integration evolved through three configuration styles:

| Style | Era | Pros | Cons | Modern Use? |
|-------|-----|------|------|-------------|
| XML | 2008-2014 | Declarative, familiar to Spring 2.x devs | Verbose, hard to refactor, no IDE support | ❌ Legacy only |
| Java @Bean | 2014-2018 | Type-safe, refactorable | Verbose, many beans | ⚠️ For simple flows |
| Java DSL | 2016-now | Fluent, concise, readable | Learning curve | ✅ **Recommended** |

---

### Style 1: XML Configuration (Legacy - Skip Implementation)

**Example**: Payment validation flow

```xml
<?xml version="1.0" encoding="UTF-8"?>
<beans xmlns="http://www.springframework.org/schema/beans"
       xmlns:int="http://www.springframework.org/schema/integration">

    <int:channel id="paymentInputChannel"/>
    
    <int:transformer id="validateTransformer"
                     input-channel="paymentInputChannel"
                     output-channel="routingChannel"
                     expression="@validator.validate(payload)"/>
    
    <int:channel id="routingChannel"/>
    
    <int:router input-channel="routingChannel"
                expression="payload.type">
        <int:mapping value="CARD" channel="cardChannel"/>
        <int:mapping value="ACH" channel="achChannel"/>
    </int:router>
    
    <int:channel id="cardChannel"/>
    <int:channel id="achChannel"/>
</beans>
```

**Problems**:
- 20+ lines for simple flow
- No compile-time checking
- Hard to debug (runtime string references)
- Mixing Java and XML

**Modern alternative**: 5 lines of Java DSL (see below)

---

### Style 2: Java @Bean Configuration

**Same flow in Java**:

```java
@Configuration
public class PaymentIntegrationConfig {
    
    @Bean
    public MessageChannel paymentInputChannel() {
        return new DirectChannel();
    }
    
    @Bean
    @Transformer(inputChannel = "paymentInputChannel",
                 outputChannel = "routingChannel")
    public PaymentValidator validateTransformer() {
        return new PaymentValidator();
    }
    
    @Bean
    public MessageChannel routingChannel() {
        return new DirectChannel();
    }
    
    @Bean
    @Router(inputChannel = "routingChannel")
    public AbstractMessageRouter paymentRouter() {
        PayloadTypeRouter router = new PayloadTypeRouter();
        router.setChannelMapping("CARD", "cardChannel");
        router.setChannelMapping("ACH", "achChannel");
        return router;
    }
    
    @Bean
    public MessageChannel cardChannel() {
        return new DirectChannel();
    }
    
    @Bean
    public MessageChannel achChannel() {
        return new DirectChannel();
    }
}
```

**Pros**:
- Type-safe (compile errors if wrong)
- Refactorable (IDE rename support)
- Testable (can inject beans)

**Cons**:
- Still verbose (6 beans for simple flow)
- Channel names as strings (can break)
- Flow structure not clear

**When to use**:
- Simple, single-step flows
- Need explicit channel configuration
- Mixing with non-DSL components

---

### Style 3: Java DSL (Modern - Recommended)

**Same flow in DSL**:

```java
@Configuration
public class PaymentIntegrationConfig {
    
    @Bean
    public IntegrationFlow paymentFlow(PaymentValidator validator) {
        return IntegrationFlows
            .from("paymentInputChannel")
            .transform(validator::validate)
            .route(PaymentRequest::getType, mapping -> mapping
                .subFlowMapping("CARD", sf -> sf.channel("cardChannel"))
                .subFlowMapping("ACH", sf -> sf.channel("achChannel"))
            )
            .get();
    }
}
```

**Pros**:
- **Concise**: 5 lines vs 40+ (XML) or 30+ (Java)
- **Readable**: Flow is visual pipeline
- **Type-safe**: Method references checked at compile time
- **Flexible**: Can mix with @Bean for complex components

**Cons**:
- Learning curve for fluent API
- Hard to debug if you don't understand DSL builder

**When to use**: ✅ **Always for new code** (Spring Boot 3.x standard)

---

### DSL Deep Dive: Building Blocks

#### 1. Flow Entry Points: `from()`

```java
// From channel name (auto-created DirectChannel)
IntegrationFlows.from("inputChannel")

// From MessageChannel bean
IntegrationFlows.from(MessageChannels.queue("queueChannel", 100))

// From supplier (polling source)
IntegrationFlows.from(() -> LocalDateTime.now(),
    e -> e.poller(Pollers.fixedRate(1000)))

// From message source (file, http, etc)
IntegrationFlows.from(Files.inboundAdapter(new File("/data")),
    e -> e.poller(Pollers.fixedDelay(5000)))
```

#### 2. Transformations: `transform()`

```java
// Lambda
.transform(String.class, String::toUpperCase)

// Method reference
.transform(PaymentRequest.class, validator::validate)

// Transformer bean
.transform(customTransformer)

// Generic transformer
.transform(msg -> {
    PaymentRequest req = (PaymentRequest) msg.getPayload();
    return enrichWithMetadata(req);
})
```

#### 3. Routing: `route()`

```java
// By payload property
.route(PaymentRequest::getType, mapping -> mapping
    .subFlowMapping("CARD", sf -> sf.handle(cardProcessor))
    .subFlowMapping("ACH", sf -> sf.handle(achProcessor))
)

// By header
.route(Message.class, msg -> msg.getHeaders().get("region"),
    mapping -> mapping
        .channelMapping("US", "usChannel")
        .channelMapping("EU", "euChannel")
)

// By condition
.route(PaymentRequest.class,
    req -> req.getAmount().compareTo(new BigDecimal("10000")) > 0 
        ? "highValueChannel" 
        : "normalChannel"
)
```

#### 4. Filtering: `filter()`

```java
// Simple predicate
.filter(PaymentRequest.class, req -> req.getAmount().compareTo(BigDecimal.ZERO) > 0)

// Method reference
.filter(PaymentRequest.class, validator::isValid)

// With discard channel
.filter(PaymentRequest.class, 
    req -> req.getAmount().compareTo(BigDecimal.ZERO) > 0,
    e -> e.discardChannel("rejectedPaymentChannel"))
```

#### 5. Handling: `handle()`

```java
// Service activator with method reference
.handle(paymentProcessor, "process")

// Lambda handler
.handle((payload, headers) -> {
    processPayment((PaymentRequest) payload);
    return null; // End of flow
})

// MessageHandler
.handle(message -> {
    System.out.println("Received: " + message.getPayload());
})
```

#### 6. Channel Bridging: `channel()`

```java
// Insert named channel
.channel("intermediateChannel")

// Create channel inline
.channel(MessageChannels.queue(50))

// Executor channel for async
.channel(MessageChannels.executor("async", taskExecutor))
```

---

### Payment Gateway: Real Implementation Comparison

**Scenario**: Validate → Route by type → Process → Store result

#### Java DSL (Recommended)

```java
@Configuration
public class PaymentConfig {
    
    @Bean
    public IntegrationFlow paymentProcessingFlow(
            PaymentValidator validator,
            CardProcessor cardProcessor,
            ACHProcessor achProcessor,
            PaymentRepository repository) {
        
        return IntegrationFlows
            .from("paymentInputChannel")
            .filter(validator::isValid, 
                e -> e.discardChannel("invalidPaymentChannel"))
            .transform(validator::enrichMetadata)
            .route(PaymentRequest::getType, m -> m
                .subFlowMapping("CARD", sf -> sf
                    .handle(cardProcessor, "process")
                    .transform(this::toPaymentResult))
                .subFlowMapping("ACH", sf -> sf
                    .handle(achProcessor, "process")
                    .transform(this::toPaymentResult))
            )
            .handle(repository, "save")
            .get();
    }
}
```

**Lines**: 22 (including formatting)

#### Java @Bean (Verbose)

```java
@Configuration
public class PaymentConfig {
    
    @Bean
    @Filter(inputChannel = "paymentInputChannel",
            outputChannel = "validationChannel",
            discardChannel = "invalidPaymentChannel")
    public MessageSelector paymentFilter(PaymentValidator validator) {
        return message -> validator.isValid((PaymentRequest) message.getPayload());
    }
    
    @Bean
    @Transformer(inputChannel = "validationChannel",
                 outputChannel = "routingChannel")
    public GenericTransformer<PaymentRequest, PaymentRequest> enrichTransformer(
            PaymentValidator validator) {
        return validator::enrichMetadata;
    }
    
    @Bean
    @Router(inputChannel = "routingChannel")
    public AbstractMessageRouter typeRouter() {
        PayloadTypeRouter router = new PayloadTypeRouter();
        router.setChannelMapping("CARD", "cardChannel");
        router.setChannelMapping("ACH", "achChannel");
        return router;
    }
    
    @Bean
    @ServiceActivator(inputChannel = "cardChannel",
                      outputChannel = "resultChannel")
    public MessageHandler cardHandler(CardProcessor processor) {
        return message -> {
            PaymentRequest req = (PaymentRequest) message.getPayload();
            processor.process(req);
        };
    }
    
    @Bean
    @ServiceActivator(inputChannel = "achChannel",
                      outputChannel = "resultChannel")
    public MessageHandler achHandler(ACHProcessor processor) {
        return message -> {
            PaymentRequest req = (PaymentRequest) message.getPayload();
            processor.process(req);
        };
    }
    
    @Bean
    @ServiceActivator(inputChannel = "resultChannel")
    public MessageHandler saveHandler(PaymentRepository repository) {
        return message -> {
            PaymentResult result = (PaymentResult) message.getPayload();
            repository.save(result);
        };
    }
}
```

**Lines**: 54 (with formatting) - **145% more code!**

---

### When to Mix Styles

**Complex component** → @Bean, **simple flow** → DSL

```java
@Configuration
public class PaymentConfig {
    
    // Complex router as @Bean (reusable, testable)
    @Bean
    public FraudDetectionRouter fraudRouter(FraudService fraudService) {
        return new FraudDetectionRouter(fraudService);
    }
    
    // Flow uses DSL + bean reference
    @Bean
    public IntegrationFlow paymentFlow(FraudDetectionRouter fraudRouter) {
        return IntegrationFlows
            .from("paymentInputChannel")
            .route(fraudRouter) // Use complex bean
            .get();
    }
}
```

---

### Checkpoint Question 7

**Q**: Which configuration style would you choose for this requirement?

*"New payment requests from REST API → Validate amount > 0 → Send to external API → Log result"*

Options: XML, Java @Bean, Java DSL

**Answer**: **Java DSL**

```java
@Bean
public IntegrationFlow paymentFlow(RestTemplate restTemplate) {
    return IntegrationFlows
        .from("paymentInputChannel")
        .filter(PaymentRequest.class, 
            req -> req.getAmount().compareTo(BigDecimal.ZERO) > 0)
        .handle((req, headers) -> {
            return restTemplate.postForObject(
                "https://api.payment.com/process",
                req,
                PaymentResponse.class
            );
        })
        .handle((response, headers) -> {
            log.info("Payment result: {}", response);
            return null;
        })
        .get();
}
```

**Why DSL**:
- Simple, linear flow (no branching complexity)
- No reusable components needed
- Readable as pipeline
- 10 lines vs 30+ with @Bean

**Use @Bean if**: Router/transformer logic exceeds 5 lines (extract to class)

---

### Summary ✅

**You now understand**:
- XML config = legacy, avoid for new projects
- Java @Bean = verbose but explicit, good for complex components
- Java DSL = modern standard, concise, readable
- DSL building blocks: from, transform, route, filter, handle, channel
- Mix styles: complex components as @Bean, flow in DSL
- Decision: Use DSL unless component needs testing/reusability

**Next**: Step 5 - Message Transformation Pipeline (chaining, enrichment, type conversion)

---

## Step 5: Message Transformation Pipeline

### What is a Transformer?

A **transformer** modifies message content while passing it through the flow.

**Key principle**: Input Message → Processing → New Output Message (immutable)

```java
Message<Input> inputMsg = ...
Message<Output> outputMsg = transformer.transform(inputMsg);
// inputMsg unchanged (immutable)
```

### Transformation Types

| Type | Purpose | Example |
|------|---------|---------|
| **Type Conversion** | Change payload type | String → PaymentRequest |
| **Enrichment** | Add additional data | Payment → Payment + Customer info |
| **Format Change** | Restructure data | JSON → XML |
| **Extraction** | Get subset of data | Order → List<LineItem> |
| **Aggregation** | Combine data | Multiple fields → Summary |

---

### 1. Simple Transformation (Type Conversion)

**Scenario**: REST receives JSON String, convert to PaymentRequest object

```java
@Bean
public IntegrationFlow paymentFlow() {
    return IntegrationFlows
        .from("paymentJsonChannel")
        .transform(String.class, json -> {
            ObjectMapper mapper = new ObjectMapper();
            return mapper.readValue(json, PaymentRequest.class);
        })
        .handle(paymentProcessor)
        .get();
}
```

**Alternative with method reference**:
```java
@Component
public class PaymentTransformers {
    private final ObjectMapper mapper = new ObjectMapper();
    
    public PaymentRequest jsonToPayment(String json) {
        return mapper.readValue(json, PaymentRequest.class);
    }
}

@Bean
public IntegrationFlow paymentFlow(PaymentTransformers transformers) {
    return IntegrationFlows
        .from("paymentJsonChannel")
        .transform(String.class, transformers::jsonToPayment)
        .handle(paymentProcessor)
        .get();
}
```

---

### 2. Content Enrichment

**Scenario**: Payment request arrives with only userId, need to add customer details

**Before**:
```java
PaymentRequest {
    userId: "user123"
    amount: 100.00
    // Missing customer details
}
```

**After enrichment**:
```java
EnrichedPaymentRequest {
    userId: "user123"
    amount: 100.00
    customerName: "John Doe"
    customerEmail: "john@example.com"
    riskScore: 75
}
```

**Implementation**:
```java
@Bean
public IntegrationFlow paymentFlow(
        CustomerService customerService,
        FraudService fraudService) {
    
    return IntegrationFlows
        .from("paymentInputChannel")
        .transform(PaymentRequest.class, req -> {
            Customer customer = customerService.findById(req.getUserId());
            int riskScore = fraudService.calculateRisk(req, customer);
            
            return EnrichedPaymentRequest.builder()
                .userId(req.getUserId())
                .amount(req.getAmount())
                .customerName(customer.getName())
                .customerEmail(customer.getEmail())
                .riskScore(riskScore)
                .build();
        })
        .route(EnrichedPaymentRequest::getRiskScore, m -> m
            .subFlowMapping(score -> score > 80, "highRiskChannel")
            .subFlowMapping(score -> score <= 80, "normalChannel")
        )
        .get();
}
```

**Pattern**: Fetch data from external sources (DB, cache, API) and merge into payload

---

### 3. Header Enrichment

**Scenario**: Add metadata to headers without changing payload

```java
@Bean
public IntegrationFlow paymentFlow() {
    return IntegrationFlows
        .from("paymentInputChannel")
        .enrichHeaders(h -> h
            .header("timestamp", System.currentTimeMillis())
            .header("source", "REST_API")
            .header("version", "v2")
            .headerExpression("region", "payload.userId.substring(0, 2)") // SpEL
        )
        .route(Message.class, msg -> msg.getHeaders().get("region"))
        .get();
}
```

**Use case**: Add tracking metadata for logging/monitoring without touching business data

---

### 4. Chaining Transformations

**Scenario**: Multi-step transformation pipeline

```
JSON String → PaymentRequest → Validated → Enriched → Formatted
```

```java
@Bean
public IntegrationFlow paymentFlow(
        ObjectMapper mapper,
        PaymentValidator validator,
        CustomerService customerService,
        PaymentFormatter formatter) {
    
    return IntegrationFlows
        .from("paymentJsonChannel")
        // Step 1: Parse JSON
        .transform(String.class, 
            json -> mapper.readValue(json, PaymentRequest.class))
        // Step 2: Validate
        .transform(PaymentRequest.class, req -> {
            if (!validator.isValid(req)) {
                throw new ValidationException("Invalid payment");
            }
            return req;
        })
        // Step 3: Enrich with customer data
        .transform(PaymentRequest.class, req -> {
            Customer customer = customerService.findById(req.getUserId());
            return new EnrichedPayment(req, customer);
        })
        // Step 4: Format for external API
        .transform(EnrichedPayment.class, formatter::toExternalFormat)
        // Step 5: Send to processor
        .handle(externalProcessor)
        .get();
}
```

**Best practice**: Keep each transformer single-purpose (SRP - Single Responsibility Principle)

---

### 5. Splitter + Transformer Pattern

**Scenario**: Batch payment → Split into individual → Transform each

```java
@Bean
public IntegrationFlow batchPaymentFlow() {
    return IntegrationFlows
        .from("batchPaymentChannel")
        // Split batch into individual payments
        .split(BatchPayment.class, BatchPayment::getPayments)
        // Transform each payment
        .transform(PaymentRequest.class, req -> {
            return EnrichedPaymentRequest.builder()
                .from(req)
                .processedAt(LocalDateTime.now())
                .batchId(req.getBatchId()) // Preserve batch correlation
                .build();
        })
        // Process each individually
        .handle(paymentProcessor)
        .get();
}
```

**Correlation**: Use headers to track related messages
```java
.split(BatchPayment.class, batch -> {
    String batchId = UUID.randomUUID().toString();
    return batch.getPayments().stream()
        .map(payment -> MessageBuilder
            .withPayload(payment)
            .setHeader("batchId", batchId)
            .setHeader(SEQUENCE_NUMBER, index++)
            .setHeader(SEQUENCE_SIZE, batch.getPayments().size())
            .build())
        .toList();
})
```

---

### 6. Conditional Transformation

**Scenario**: Transform only if condition met

```java
@Bean
public IntegrationFlow paymentFlow() {
    return IntegrationFlows
        .from("paymentInputChannel")
        .transform(PaymentRequest.class, req -> {
            // Only enrich high-value payments
            if (req.getAmount().compareTo(new BigDecimal("1000")) > 0) {
                return enrichWithFraudCheck(req);
            }
            return req; // Pass through as-is
        })
        .handle(paymentProcessor)
        .get();
}
```

**Alternative with routing**:
```java
@Bean
public IntegrationFlow paymentFlow() {
    return IntegrationFlows
        .from("paymentInputChannel")
        .route(PaymentRequest.class,
            req -> req.getAmount().compareTo(new BigDecimal("1000")) > 0,
            mapping -> mapping
                .subFlowMapping(true, sf -> sf
                    .transform(this::enrichWithFraudCheck)
                    .handle(paymentProcessor))
                .subFlowMapping(false, sf -> sf
                    .handle(paymentProcessor)) // No transformation
        )
        .get();
}
```

---

### 7. Exception Handling in Transformers

**Problem**: Transformation fails (e.g., invalid JSON, DB down)

**Solution 1**: Error channel
```java
@Bean
public IntegrationFlow paymentFlow() {
    return IntegrationFlows
        .from("paymentInputChannel")
        .transform(String.class, this::parseJson,
            e -> e.advice(errorHandlingAdvice()))
        .handle(paymentProcessor)
        .get();
}

@Bean
public ExpressionEvaluatingRequestHandlerAdvice errorHandlingAdvice() {
    ExpressionEvaluatingRequestHandlerAdvice advice = 
        new ExpressionEvaluatingRequestHandlerAdvice();
    advice.setOnFailureExpressionString("payload");
    advice.setFailureChannel(errorChannel());
    return advice;
}

@Bean
public MessageChannel errorChannel() {
    return new DirectChannel();
}

@ServiceActivator(inputChannel = "errorChannel")
public void handleError(ErrorMessage error) {
    log.error("Transformation failed", error.getPayload());
    // Send to DLQ, alert, retry, etc.
}
```

**Solution 2**: Try-catch in transformer
```java
.transform(String.class, json -> {
    try {
        return mapper.readValue(json, PaymentRequest.class);
    } catch (JsonProcessingException e) {
        log.error("Invalid JSON: {}", json);
        return PaymentRequest.invalid(json); // Sentinel value
    }
})
.filter(PaymentRequest::isValid) // Filter out invalid
```

---

### GenericTransformer Interface

For complex transformations, implement interface:

```java
@Component
public class PaymentEnricher implements GenericTransformer<PaymentRequest, EnrichedPayment> {
    
    private final CustomerService customerService;
    private final FraudService fraudService;
    
    @Override
    public EnrichedPayment transform(PaymentRequest source) {
        Customer customer = customerService.findById(source.getUserId());
        int riskScore = fraudService.calculateRisk(source, customer);
        
        return EnrichedPayment.builder()
            .payment(source)
            .customer(customer)
            .riskScore(riskScore)
            .enrichedAt(LocalDateTime.now())
            .build();
    }
}

// Usage
@Bean
public IntegrationFlow paymentFlow(PaymentEnricher enricher) {
    return IntegrationFlows
        .from("paymentInputChannel")
        .transform(enricher) // Inject and reference
        .handle(paymentProcessor)
        .get();
}
```

---

### Checkpoint Question 8

**Q**: You receive CSV rows as Strings. Need to:
1. Parse to PaymentRequest
2. Validate amount > 0
3. If amount > 10,000, add "requiresApproval" header
4. Process

Write the transformation pipeline.

**Answer**:

```java
@Bean
public IntegrationFlow csvPaymentFlow() {
    return IntegrationFlows
        .from("csvInputChannel")
        // 1. Parse CSV to PaymentRequest
        .transform(String.class, csvRow -> {
            String[] parts = csvRow.split(",");
            return PaymentRequest.builder()
                .userId(parts[0])
                .amount(new BigDecimal(parts[1]))
                .currency(parts[2])
                .build();
        })
        // 2. Filter invalid amounts
        .filter(PaymentRequest.class,
            req -> req.getAmount().compareTo(BigDecimal.ZERO) > 0,
            e -> e.discardChannel("invalidPaymentChannel"))
        // 3. Add header for high-value payments
        .enrichHeaders(h -> h.headerFunction("requiresApproval", msg -> {
            PaymentRequest req = (PaymentRequest) msg.getPayload();
            return req.getAmount().compareTo(new BigDecimal("10000")) > 0;
        }))
        // 4. Process
        .handle((payload, headers) -> {
            boolean needsApproval = (Boolean) headers.get("requiresApproval");
            if (needsApproval) {
                return approvalService.requestApproval((PaymentRequest) payload);
            } else {
                return paymentProcessor.process((PaymentRequest) payload);
            }
        })
        .get();
}
```

**Key techniques**:
- `.transform()` for parsing
- `.filter()` with discard channel for validation
- `.enrichHeaders()` with `headerFunction` for conditional header
- `.handle()` with header-based logic

---

### Summary ✅

**You now understand**:
- Transformers create new messages (immutable)
- Types: conversion, enrichment, extraction, aggregation
- Chaining: Multiple `.transform()` steps in pipeline
- Header enrichment: Add metadata without touching payload
- Error handling: Error channels or try-catch
- GenericTransformer interface for complex logic
- Conditional transformation via routing or inline logic

**Next**: Step 6 - Routing & Content-Based Routing (PayloadTypeRouter, HeaderValueRouter, dynamic routing)

---

## Step 6: Routing & Content-Based Routing

### What is a Router?

A **router** directs messages to different channels based on criteria.

**Analogy**: Airport departures - flights route to gates based on destination, airline, terminal.

```
Message arrives → Router evaluates → Directs to appropriate channel
```

### Router Types

| Type | Routes By | Use Case |
|------|-----------|----------|
| **PayloadTypeRouter** | Payload class | Process Orders vs Payments differently |
| **HeaderValueRouter** | Header value | Route by region, priority, source |
| **RecipientListRouter** | Static list | Send to multiple channels (broadcast) |
| **ExpressionEvaluatingRouter** | SpEL expression | Complex conditional routing |
| **Custom** | Custom logic | Business-specific rules |

---

### 1. Content-Based Router (Most Common)

**Scenario**: Route payments by type (CARD, ACH, CRYPTO)

```java
@Bean
public IntegrationFlow paymentFlow(
        CardProcessor cardProcessor,
        ACHProcessor achProcessor,
        CryptoProcessor cryptoProcessor) {
    
    return IntegrationFlows
        .from("paymentInputChannel")
        .route(PaymentRequest::getType, mapping -> mapping
            .subFlowMapping("CARD", sf -> sf
                .transform(this::validateCard)
                .handle(cardProcessor, "process"))
            .subFlowMapping("ACH", sf -> sf
                .transform(this::validateACH)
                .handle(achProcessor, "process"))
            .subFlowMapping("CRYPTO", sf -> sf
                .transform(this::validateCrypto)
                .handle(cryptoProcessor, "process"))
            .defaultSubFlowMapping(sf -> sf
                .channel("unsupportedPaymentChannel"))
        )
        .get();
}
```

**Key features**:
- **subFlowMapping**: Each type gets dedicated sub-pipeline
- **defaultSubFlowMapping**: Fallback for unmapped values
- **Method reference**: `PaymentRequest::getType` extracts routing key

---

### 2. Header-Based Router

**Scenario**: Route by geographic region (from header)

```java
@Bean
public IntegrationFlow regionalPaymentFlow() {
    return IntegrationFlows
        .from("paymentInputChannel")
        .enrichHeaders(h -> h
            .headerFunction("region", msg -> {
                PaymentRequest req = (PaymentRequest) msg.getPayload();
                return determineRegion(req.getUserId());
            }))
        .route(Message.class,
            msg -> msg.getHeaders().get("region"),
            mapping -> mapping
                .channelMapping("US", "usProcessorChannel")
                .channelMapping("EU", "euProcessorChannel")
                .channelMapping("ASIA", "asiaProcessorChannel")
                .defaultOutputChannel("globalProcessorChannel")
        )
        .get();
}
```

**Use case**: Multi-tenant systems, regional compliance, language-specific processing

---

### 3. PayloadTypeRouter (Type-Based)

**Scenario**: Handle different domain objects in same channel

```java
@Bean
public IntegrationFlow mixedMessageFlow() {
    return IntegrationFlows
        .from("mixedInputChannel")
        .route(PayloadTypeRouter.class, router -> router
            .channelMapping(PaymentRequest.class.getName(), "paymentChannel")
            .channelMapping(RefundRequest.class.getName(), "refundChannel")
            .channelMapping(BalanceInquiry.class.getName(), "inquiryChannel")
        )
        .get();
}
```

**Alternative DSL shorthand**:
```java
.route(payload -> payload.getClass().getSimpleName(), mapping -> mapping
    .subFlowMapping("PaymentRequest", sf -> sf.handle(paymentHandler))
    .subFlowMapping("RefundRequest", sf -> sf.handle(refundHandler))
)
```

---

### 4. Multi-Condition Router (Complex Logic)

**Scenario**: Route based on amount + type + risk score

```java
@Bean
public IntegrationFlow complexRoutingFlow() {
    return IntegrationFlows
        .from("paymentInputChannel")
        .route(PaymentRequest.class, this::determineRoute, mapping -> mapping
            .subFlowMapping("HIGH_VALUE_HIGH_RISK", sf -> sf
                .channel("manualReviewChannel"))
            .subFlowMapping("HIGH_VALUE_LOW_RISK", sf -> sf
                .channel("expeditedProcessingChannel"))
            .subFlowMapping("LOW_VALUE", sf -> sf
                .channel("standardProcessingChannel"))
        )
        .get();
}

private String determineRoute(PaymentRequest req) {
    BigDecimal amount = req.getAmount();
    int riskScore = req.getRiskScore();
    
    if (amount.compareTo(new BigDecimal("10000")) > 0) {
        return riskScore > 70 ? "HIGH_VALUE_HIGH_RISK" : "HIGH_VALUE_LOW_RISK";
    }
    return "LOW_VALUE";
}
```

**Pattern**: Extract routing logic to separate method for testability

---

### 5. RecipientListRouter (Multi-Cast)

**Scenario**: Send payment confirmation to multiple systems

```java
@Bean
public IntegrationFlow paymentConfirmationFlow() {
    return IntegrationFlows
        .from("paymentSuccessChannel")
        .route(recipientListRouter())
        .get();
}

@Bean
public RecipientListRouter recipientListRouter() {
    RecipientListRouter router = new RecipientListRouter();
    router.setChannels(List.of(
        applicationContext.getBean("auditChannel", MessageChannel.class),
        applicationContext.getBean("emailChannel", MessageChannel.class),
        applicationContext.getBean("analyticsChannel", MessageChannel.class)
    ));
    return router;
}
```

**DSL alternative** (simpler):
```java
@Bean
public IntegrationFlow paymentConfirmationFlow() {
    return IntegrationFlows
        .from("paymentSuccessChannel")
        .publishSubscribeChannel(pubsub -> pubsub
            .subscribe(sf -> sf.channel("auditChannel"))
            .subscribe(sf -> sf.channel("emailChannel"))
            .subscribe(sf -> sf.channel("analyticsChannel"))
        )
        .get();
}
```

**Difference from PublishSubscribeChannel**: RecipientListRouter = dynamic list, PublishSubscribe = static subscribers

---

### 6. Dynamic Router (Runtime Decision)

**Scenario**: Route to processor based on database config

```java
@Bean
public IntegrationFlow dynamicPaymentFlow(PaymentRoutingService routingService) {
    return IntegrationFlows
        .from("paymentInputChannel")
        .route(Message.class, msg -> {
            PaymentRequest req = (PaymentRequest) msg.getPayload();
            // Fetch processor from DB at runtime
            return routingService.getProcessorChannel(req.getType(), req.getRegion());
        })
        .get();
}

@Service
public class PaymentRoutingService {
    private final RoutingConfigRepository repository;
    
    public String getProcessorChannel(String type, String region) {
        RoutingConfig config = repository.findByTypeAndRegion(type, region);
        return config.getChannelName(); // e.g., "stripe-us-channel"
    }
}
```

**Use case**: Multi-processor payment gateway, A/B testing, feature flags

---

### 7. Error Handling in Routers

**Problem**: No matching route found

**Solution 1**: Default channel
```java
.route(PaymentRequest::getType, mapping -> mapping
    .subFlowMapping("CARD", cardFlow)
    .subFlowMapping("ACH", achFlow)
    .defaultOutputChannel("unsupportedTypeChannel") // Catches unknowns
)
```

**Solution 2**: Null channel (discard)
```java
.defaultOutputChannel(nullChannel()) // Silently discard

@Bean
public MessageChannel nullChannel() {
    return new NullChannel();
}
```

**Solution 3**: Exception
```java
.route(PaymentRequest::getType, mapping -> mapping
    .subFlowMapping("CARD", cardFlow)
    .subFlowMapping("ACH", achFlow)
    .resolutionRequired(true) // Throw exception if no match
)
```

---

### 8. Routing + Aggregation Pattern

**Scenario**: Split batch → Route to processors → Aggregate results

```java
@Bean
public IntegrationFlow batchPaymentFlow() {
    return IntegrationFlows
        .from("batchPaymentInputChannel")
        // Split into individual payments
        .split(BatchPaymentRequest.class, BatchPaymentRequest::getPayments)
        .enrichHeaders(h -> h
            .headerExpression(CORRELATION_ID, "headers.id") // For aggregation
            .headerExpression(SEQUENCE_SIZE, "payload.size()"))
        // Route by type
        .route(PaymentRequest::getType, mapping -> mapping
            .subFlowMapping("CARD", sf -> sf
                .handle(cardProcessor)
                .channel("aggregationChannel"))
            .subFlowMapping("ACH", sf -> sf
                .handle(achProcessor)
                .channel("aggregationChannel"))
        )
        .get();
}

@Bean
public IntegrationFlow aggregationFlow() {
    return IntegrationFlows
        .from("aggregationChannel")
        .aggregate(aggregator -> aggregator
            .correlationExpression("headers['" + CORRELATION_ID + "']")
            .releaseExpression("size() == headers['" + SEQUENCE_SIZE + "']")
            .outputProcessor(group -> {
                List<PaymentResult> results = group.getMessages().stream()
                    .map(msg -> (PaymentResult) msg.getPayload())
                    .toList();
                return BatchPaymentResult.of(results);
            }))
        .handle(batchResultHandler)
        .get();
}
```

**Flow**:
```
BatchPayment
  ↓ split
Payment1, Payment2, Payment3
  ↓ route
Card → CardProcessor ──┐
ACH → ACHProcessor ────┤→ Aggregation → BatchResult
Card → CardProcessor ──┘
```

---

### Checkpoint Question 9

**Q**: Payment routing rules:
- Amount < $100 → Fast lane (no fraud check)
- $100-$10,000 → Standard (basic fraud check)
- > $10,000 → Enhanced (full fraud + manual review)
- All CRYPTO → Separate crypto processor

Write the router.

**Answer**:

```java
@Bean
public IntegrationFlow paymentRoutingFlow(
        FraudService fraudService,
        PaymentProcessor standardProcessor,
        CryptoProcessor cryptoProcessor) {
    
    return IntegrationFlows
        .from("paymentInputChannel")
        .route(PaymentRequest.class, this::determineRoute, mapping -> mapping
            .subFlowMapping("FAST_LANE", sf -> sf
                .handle(standardProcessor, "processFast"))
            .subFlowMapping("STANDARD", sf -> sf
                .transform(fraudService::basicFraudCheck)
                .handle(standardProcessor, "process"))
            .subFlowMapping("ENHANCED", sf -> sf
                .transform(fraudService::fullFraudCheck)
                .route(FraudCheckResult::isPassed, m -> m
                    .subFlowMapping(true, sf2 -> sf2.handle(standardProcessor, "process"))
                    .subFlowMapping(false, sf2 -> sf2.channel("manualReviewChannel"))))
            .subFlowMapping("CRYPTO", sf -> sf
                .handle(cryptoProcessor, "process"))
        )
        .get();
}

private String determineRoute(PaymentRequest req) {
    if ("CRYPTO".equals(req.getType())) {
        return "CRYPTO";
    }
    
    BigDecimal amount = req.getAmount();
    if (amount.compareTo(new BigDecimal("100")) < 0) {
        return "FAST_LANE";
    } else if (amount.compareTo(new BigDecimal("10000")) <= 0) {
        return "STANDARD";
    } else {
        return "ENHANCED";
    }
}
```

**Key techniques**:
- **Two-level routing**: First by amount, then by fraud result (nested route)
- **Type short-circuit**: CRYPTO bypasses amount check
- **Transform for enrichment**: Fraud check adds metadata
- **Method extraction**: `determineRoute()` testable separately

---

### Checkpoint Question 10

**Q**: Payment succeeded. Must notify:
- Customer (email)
- Accounting system (API call)
- Analytics (Kafka topic)
- Audit log (database)

All in parallel. How?

**Answer**:

**Option 1: RecipientListRouter**
```java
@Bean
public IntegrationFlow successNotificationFlow() {
    return IntegrationFlows
        .from("paymentSuccessChannel")
        .route(recipientListRouter())
        .get();
}

@Bean
public RecipientListRouter recipientListRouter() {
    RecipientListRouter router = new RecipientListRouter();
    router.setApplySequence(true); // Track in headers
    router.setChannels(List.of(
        emailChannel(),
        accountingChannel(),
        analyticsChannel(),
        auditChannel()
    ));
    return router;
}
```

**Option 2: PublishSubscribeChannel (Better)**
```java
@Bean
public IntegrationFlow successNotificationFlow(TaskExecutor executor) {
    return IntegrationFlows
        .from("paymentSuccessChannel")
        .publishSubscribeChannel(executor, pubsub -> pubsub
            .subscribe(sf -> sf
                .handle(emailService, "sendConfirmation"))
            .subscribe(sf -> sf
                .handle(accountingService, "recordPayment"))
            .subscribe(sf -> sf
                .handle(kafkaTemplate, "sendToAnalytics"))
            .subscribe(sf -> sf
                .handle(auditRepository, "save"))
        )
        .get();
}

@Bean
public TaskExecutor notificationExecutor() {
    ThreadPoolTaskExecutor executor = new ThreadPoolTaskExecutor();
    executor.setCorePoolSize(4); // One per subscriber
    executor.setMaxPoolSize(10);
    return executor;
}
```

**Why PublishSubscribeChannel**:
- **True parallel**: All execute simultaneously
- **Isolation**: One failure doesn't block others
- **Async**: With TaskExecutor, all run in thread pool

---

### Summary ✅

**You now understand**:
- Routers direct messages based on content, headers, or type
- Content-based: Route by payload property (getType, getAmount)
- Header-based: Route by metadata (region, priority)
- PayloadTypeRouter: Different classes → different channels
- RecipientListRouter: Send to multiple channels (multi-cast)
- Dynamic routing: Runtime decision from database/config
- Nested routing: Route, then route again based on result
- Error handling: Default channel, null channel, exception
- Aggregation pattern: Split → Route → Aggregate back

**Next**: Step 7 - Filtering & Splitting Messages

---

## Step 7: Filtering & Splitting Messages

### Filters: Conditional Message Passing

**Filter** = gatekeeper that allows/blocks messages based on predicate.

```
All Messages → Filter (predicate) → Pass ✅ / Discard ❌
```

### Basic Filter

**Scenario**: Only process valid payments (amount > 0)

```java
@Bean
public IntegrationFlow paymentFlow() {
    return IntegrationFlows
        .from("paymentInputChannel")
        .filter(PaymentRequest.class, 
            req -> req.getAmount().compareTo(BigDecimal.ZERO) > 0)
        .handle(paymentProcessor)
        .get();
}
```

**What happens to rejected messages?** Silently discarded (default)

### Filter with Discard Channel

**Better**: Send rejected messages elsewhere

```java
@Bean
public IntegrationFlow paymentFlow() {
    return IntegrationFlows
        .from("paymentInputChannel")
        .filter(PaymentRequest.class,
            req -> req.getAmount().compareTo(BigDecimal.ZERO) > 0,
            e -> e.discardChannel("invalidPaymentChannel"))
        .handle(paymentProcessor)
        .get();
}

@Bean
public IntegrationFlow invalidPaymentFlow() {
    return IntegrationFlows
        .from("invalidPaymentChannel")
        .handle((payload, headers) -> {
            log.error("Invalid payment: {}", payload);
            notificationService.alertAdmin((PaymentRequest) payload);
            return null;
        })
        .get();
}
```

### Multiple Filters (Chaining)

```java
@Bean
public IntegrationFlow paymentFlow() {
    return IntegrationFlows
        .from("paymentInputChannel")
        // Filter 1: Amount > 0
        .filter(PaymentRequest.class, 
            req -> req.getAmount().compareTo(BigDecimal.ZERO) > 0)
        // Filter 2: Supported currency
        .filter(PaymentRequest.class,
            req -> List.of("USD", "EUR", "GBP").contains(req.getCurrency()))
        // Filter 3: User not blacklisted
        .filter(PaymentRequest.class,
            req -> !blacklistService.isBlacklisted(req.getUserId()))
        .handle(paymentProcessor)
        .get();
}
```

**Pattern**: Fail-fast filters at pipeline start

---

### Splitters: Breaking Messages Apart

**Splitter** = breaks one message into multiple messages.

**Use cases**:
1. **Batch → Individual**: Process batch payments one-by-one
2. **Extract collection**: Order → Line items
3. **Multi-target**: Send same data to multiple processors

### Basic Splitter

**Scenario**: Batch payment → individual payments

```java
@Bean
public IntegrationFlow batchPaymentFlow() {
    return IntegrationFlows
        .from("batchPaymentInputChannel")
        .split(BatchPayment.class, BatchPayment::getPayments)
        .handle(singlePaymentProcessor)
        .get();
}

// Input: BatchPayment { payments: [p1, p2, p3] }
// Output: 3 messages with payloads p1, p2, p3
```

### Splitter with Correlation

**Problem**: How to track related split messages?

**Solution**: Correlation headers

```java
@Bean
public IntegrationFlow batchPaymentFlow() {
    return IntegrationFlows
        .from("batchPaymentInputChannel")
        .split(BatchPayment.class, 
            batch -> batch.getPayments(),
            splitter -> splitter
                .applySequence(true) // Add CORRELATION_ID, SEQUENCE_NUMBER, SEQUENCE_SIZE
        )
        .handle((payload, headers) -> {
            String correlationId = (String) headers.get(CORRELATION_ID);
            int sequenceNumber = (int) headers.get(SEQUENCE_NUMBER);
            int sequenceSize = (int) headers.get(SEQUENCE_SIZE);
            
            log.info("Processing payment {} of {} (batch: {})", 
                sequenceNumber, sequenceSize, correlationId);
            
            return paymentProcessor.process((PaymentRequest) payload);
        })
        .get();
}
```

**Headers added**:
- `CORRELATION_ID`: UUID linking all split messages
- `SEQUENCE_NUMBER`: Position in sequence (1, 2, 3...)
- `SEQUENCE_SIZE`: Total count in batch

### Splitter + Router Pattern

**Scenario**: Batch has mixed payment types → split → route by type

```java
@Bean
public IntegrationFlow batchPaymentFlow() {
    return IntegrationFlows
        .from("batchPaymentInputChannel")
        .split(BatchPayment.class, BatchPayment::getPayments)
        .route(PaymentRequest::getType, mapping -> mapping
            .subFlowMapping("CARD", sf -> sf.handle(cardProcessor))
            .subFlowMapping("ACH", sf -> sf.handle(achProcessor))
        )
        .get();
}
```

### Aggregator: Opposite of Splitter

**Aggregator** = combines multiple messages into one.

**Scenario**: After processing individual payments, combine results

```java
@Bean
public IntegrationFlow batchProcessingFlow() {
    return IntegrationFlows
        .from("batchPaymentInputChannel")
        .split(BatchPayment.class, 
            batch -> batch.getPayments(),
            s -> s.applySequence(true))
        .channel(MessageChannels.executor(taskExecutor)) // Parallel processing
        .handle(paymentProcessor)
        .aggregate(aggregator -> aggregator
            .correlationStrategy(msg -> msg.getHeaders().get(CORRELATION_ID))
            .releaseStrategy(group -> 
                group.size() == group.getMessages().get(0)
                    .getHeaders().get(SEQUENCE_SIZE))
            .outputProcessor(group -> {
                List<PaymentResult> results = group.getMessages().stream()
                    .map(msg -> (PaymentResult) msg.getPayload())
                    .collect(Collectors.toList());
                return BatchPaymentResult.of(results);
            })
        )
        .handle(batchResultHandler)
        .get();
}
```

**Aggregator components**:
- **correlationStrategy**: Which messages belong together? (by CORRELATION_ID)
- **releaseStrategy**: When is group complete? (size == SEQUENCE_SIZE)
- **outputProcessor**: How to combine? (List of results → BatchResult)

**Flow**:
```
BatchPayment {p1, p2, p3}
  ↓ split (add correlation headers)
Message(p1, correlation=ABC, seq=1/3)
Message(p2, correlation=ABC, seq=2/3)
Message(p3, correlation=ABC, seq=3/3)
  ↓ parallel processing
Result(r1), Result(r2), Result(r3)
  ↓ aggregate (wait for all 3)
BatchPaymentResult {r1, r2, r3}
```

---

### Checkpoint Question 11

**Q**: CSV file has 1000 payment rows. Requirements:
1. Skip rows with amount ≤ 0
2. Process in parallel (max 10 at a time)
3. Collect results for reporting

Write the flow.

**Answer**:

```java
@Bean
public IntegrationFlow csvPaymentFlow(TaskExecutor taskExecutor) {
    return IntegrationFlows
        .from(Files.inboundAdapter(new File("/data/payments")),
            e -> e.poller(Pollers.fixedDelay(10000)))
        // Parse CSV to List<PaymentRequest>
        .transform(File.class, this::parseCsvToPayments)
        // Split list into individual payments
        .split(List.class, list -> list, s -> s.applySequence(true))
        // Filter invalid amounts
        .filter(PaymentRequest.class,
            req -> req.getAmount().compareTo(BigDecimal.ZERO) > 0,
            e -> e.discardChannel("rejectedPaymentChannel"))
        // Parallel processing (10 threads)
        .channel(MessageChannels.executor("processChannel", taskExecutor))
        .handle(paymentProcessor)
        // Aggregate results
        .aggregate(a -> a
            .correlationStrategy(msg -> msg.getHeaders().get(CORRELATION_ID))
            .releaseStrategy(group -> 
                group.size() == (int) group.getMessages().get(0)
                    .getHeaders().get(SEQUENCE_SIZE))
            .outputProcessor(group -> {
                return group.getMessages().stream()
                    .map(msg -> (PaymentResult) msg.getPayload())
                    .collect(Collectors.toList());
            })
        )
        .handle(reportGenerator)
        .get();
}

@Bean
public TaskExecutor paymentTaskExecutor() {
    ThreadPoolTaskExecutor executor = new ThreadPoolTaskExecutor();
    executor.setCorePoolSize(10);
    executor.setMaxPoolSize(10);
    return executor;
}
```

---

### Summary ✅

- Filters: Allow/discard based on predicate, use discardChannel for rejected
- Splitters: Break batch → individual messages
- Correlation: CORRELATION_ID, SEQUENCE_NUMBER, SEQUENCE_SIZE headers
- Aggregator: Combine messages by correlation, release when complete
- Pattern: Split → Filter → Process in parallel → Aggregate

**Next**: Step 8 - Service Activators & Handlers

---

## Step 8: Service Activators & Handlers

### What is a Service Activator?

**Service Activator** = bridge between integration flow and business logic.

```
Message arrives → Service Activator → Invoke business method → Return result
```

**Analogy**: Service activator = adapter plug converting flow messages to method calls.

### Basic Service Activator

```java
@Bean
public IntegrationFlow paymentFlow() {
    return IntegrationFlows
        .from("paymentInputChannel")
        .handle(paymentProcessor, "process") // Method reference
        .get();
}

@Component
public class PaymentProcessor {
    public PaymentResult process(PaymentRequest request) {
        // Business logic
        return new PaymentResult("SUCCESS", request.getId());
    }
}
```

**What happens**:
1. Message arrives with PaymentRequest payload
2. Spring extracts payload
3. Calls `paymentProcessor.process(payload)`
4. Wraps result in new Message
5. Sends to next component (or reply channel)

### MessageHandler vs GenericHandler

**MessageHandler**: Full message access
```java
@Bean
public IntegrationFlow flow() {
    return IntegrationFlows
        .from("inputChannel")
        .handle((MessageHandler) message -> {
            Object payload = message.getPayload();
            Map<String, Object> headers = message.getHeaders();
            // Process...
        })
        .get();
}
```

**GenericHandler**: Payload + headers separately
```java
@Bean
public IntegrationFlow flow() {
    return IntegrationFlows
        .from("inputChannel")
        .<PaymentRequest>handle((payload, headers) -> {
            String userId = (String) headers.get("userId");
            return paymentProcessor.process(payload, userId);
        })
        .get();
}
```

**Use GenericHandler when**: Need both payload and headers, cleaner syntax

### Service Activator Patterns

#### 1. One-way (Fire and Forget)
```java
.handle((payload, headers) -> {
    paymentProcessor.process((PaymentRequest) payload);
    return null; // No response
})
```

#### 2. Request-Reply
```java
.handle((payload, headers) -> {
    return paymentProcessor.process((PaymentRequest) payload);
    // Returns PaymentResult → new message
})
```

#### 3. Header Manipulation
```java
.handle((payload, headers) -> {
    PaymentResult result = process((PaymentRequest) payload);
    return MessageBuilder
        .withPayload(result)
        .copyHeaders(headers)
        .setHeader("processedAt", System.currentTimeMillis())
        .build();
})
```

#### 4. Async Service Activation
```java
@Bean
public IntegrationFlow asyncPaymentFlow() {
    return IntegrationFlows
        .from("paymentInputChannel")
        .channel(MessageChannels.executor(taskExecutor))
        .handle(paymentProcessor, "processAsync")
        .get();
}
```

### @ServiceActivator Annotation

**Alternative to DSL**:
```java
@ServiceActivator(inputChannel = "paymentInputChannel",
                  outputChannel = "paymentResultChannel")
public PaymentResult processPayment(PaymentRequest request) {
    return paymentService.process(request);
}
```

**With @Header**:
```java
@ServiceActivator(inputChannel = "paymentInputChannel")
public PaymentResult processPayment(
    PaymentRequest request,
    @Header("userId") String userId,
    @Header("timestamp") long timestamp) {
    
    return paymentService.process(request, userId, timestamp);
}
```

### Error Handling in Service Activators

**Problem**: Business method throws exception

**Solution 1**: Try-catch in handler
```java
.handle((payload, headers) -> {
    try {
        return paymentProcessor.process((PaymentRequest) payload);
    } catch (PaymentException e) {
        log.error("Payment failed", e);
        return PaymentResult.failed(e.getMessage());
    }
})
```

**Solution 2**: Error channel
```java
@Bean
public IntegrationFlow paymentFlow() {
    return IntegrationFlows
        .from("paymentInputChannel")
        .handle(paymentProcessor, "process",
            e -> e.advice(errorHandlingAdvice()))
        .get();
}

@Bean
public RequestHandlerRetryAdvice errorHandlingAdvice() {
    RequestHandlerRetryAdvice advice = new RequestHandlerRetryAdvice();
    advice.setRetryTemplate(retryTemplate());
    advice.setRecoveryCallback(context -> {
        ErrorMessage error = (ErrorMessage) context.getAttribute("message");
        errorChannel.send(error);
        return null;
    });
    return advice;
}
```

---

### Checkpoint Question 12

**Q**: Service activator calls external API (slow, can fail). Add:
1. Timeout (5 seconds)
2. Retry (3 times)
3. On failure, send to dead letter queue

**Answer**:

```java
@Bean
public IntegrationFlow paymentFlow() {
    return IntegrationFlows
        .from("paymentInputChannel")
        .handle(externalApiService, "callApi",
            e -> e.advice(retryAdvice()))
        .get();
}

@Bean
public RequestHandlerRetryAdvice retryAdvice() {
    RequestHandlerRetryAdvice advice = new RequestHandlerRetryAdvice();
    
    RetryTemplate retryTemplate = RetryTemplate.builder()
        .maxAttempts(3)
        .fixedBackoff(1000)
        .retryOn(ApiException.class)
        .build();
    
    advice.setRetryTemplate(retryTemplate);
    advice.setRecoveryCallback(context -> {
        Message<?> failedMessage = (Message<?>) context.getAttribute("message");
        deadLetterChannel.send(failedMessage);
        return null;
    });
    
    return advice;
}

@Component
public class ExternalApiService {
    @Timeout(5000) // 5 second timeout
    public PaymentResult callApi(PaymentRequest request) {
        return restTemplate.postForObject(
            "https://api.payment.com/process",
            request,
            PaymentResult.class
        );
    }
}
```

---

### Summary ✅

- Service activators bridge integration flows and business logic
- MessageHandler = full message, GenericHandler = payload + headers
- Patterns: Fire-and-forget, request-reply, header manipulation
- Error handling: Try-catch, retry advice, recovery callbacks
- @ServiceActivator annotation for non-DSL style

**Next**: Step 9 - Channel Adapters (External System Integration)

---

## Step 9: Channel Adapters - External System Integration

### Inbound vs Outbound Adapters

**Inbound**: External system → Integration flow
**Outbound**: Integration flow → External system

```
File System ─(inbound)→ Channel → Flow → Channel ─(outbound)→ Database
Email ─(inbound)→ Channel → Flow → Channel ─(outbound)→ REST API
```

### Inbound Channel Adapter Pattern

**Polling-based** (most common):
```java
@Bean
public IntegrationFlow fileInboundFlow() {
    return IntegrationFlows
        .from(Files.inboundAdapter(new File("/data/input"))
            .patternFilter("*.csv"),
            e -> e.poller(Pollers.fixedDelay(5000)))
        .transform(File.class, this::parseFile)
        .handle(paymentProcessor)
        .get();
}
```

**Characteristics**:
- **Poller**: Checks source periodically
- **Message source**: Converts external data → Message

### File System Integration

**Read files**:
```java
@Bean
public IntegrationFlow fileReadFlow() {
    return IntegrationFlows
        .from(Files.inboundAdapter(new File("/data/payments"))
            .patternFilter("payment-*.json")
            .preventDuplicates(true), // Track processed files
            e -> e.poller(Pollers.fixedRate(10000)))
        .transform(File.class, file -> {
            String json = Files.readString(file.toPath());
            return objectMapper.readValue(json, PaymentRequest.class);
        })
        .handle(paymentProcessor)
        .get();
}
```

**Write files**:
```java
@Bean
public IntegrationFlow fileWriteFlow() {
    return IntegrationFlows
        .from("paymentResultChannel")
        .enrichHeaders(h -> h.header(FileHeaders.FILENAME, 
            "result-" + System.currentTimeMillis() + ".json"))
        .transform(PaymentResult.class, objectMapper::writeValueAsString)
        .handle(Files.outboundAdapter(new File("/data/output"))
            .fileExistsMode(FileExistsMode.APPEND)
            .appendNewLine(true))
        .get();
}
```

### HTTP Integration

**Inbound** (HTTP endpoint):
```java
@Bean
public IntegrationFlow httpInboundFlow() {
    return IntegrationFlows
        .from(Http.inboundGateway("/api/payments")
            .requestMapping(m -> m.methods(HttpMethod.POST))
            .requestPayloadType(PaymentRequest.class))
        .handle(paymentProcessor)
        .get();
}
```

**Outbound** (HTTP client):
```java
@Bean
public IntegrationFlow httpOutboundFlow(RestTemplate restTemplate) {
    return IntegrationFlows
        .from("paymentChannel")
        .handle(Http.outboundGateway("https://api.processor.com/charge")
            .httpMethod(HttpMethod.POST)
            .expectedResponseType(PaymentResult.class))
        .get();
}
```

### JDBC Integration

**Inbound** (polling database):
```java
@Bean
public IntegrationFlow jdbcInboundFlow(DataSource dataSource) {
    return IntegrationFlows
        .from(Jdbc.inboundAdapter(dataSource)
            .query("SELECT * FROM pending_payments WHERE processed = false")
            .updateSql("UPDATE pending_payments SET processed = true WHERE id = :id")
            .maxRows(100),
            e -> e.poller(Pollers.fixedDelay(30000)))
        .handle(paymentProcessor)
        .get();
}
```

**Outbound** (write to database):
```java
@Bean
public IntegrationFlow jdbcOutboundFlow(DataSource dataSource) {
    return IntegrationFlows
        .from("paymentResultChannel")
        .handle(Jdbc.outboundAdapter(dataSource)
            .sql("INSERT INTO payment_results (id, status, amount) VALUES (:id, :status, :amount)"))
        .get();
}
```

### JMS/Kafka Integration

**JMS Inbound**:
```java
@Bean
public IntegrationFlow jmsInboundFlow(ConnectionFactory connectionFactory) {
    return IntegrationFlows
        .from(Jms.messageDrivenChannelAdapter(connectionFactory)
            .destination("payment.queue"))
        .transform(String.class, json -> objectMapper.readValue(json, PaymentRequest.class))
        .handle(paymentProcessor)
        .get();
}
```

**Kafka Inbound**:
```java
@Bean
public IntegrationFlow kafkaInboundFlow(
        ConsumerFactory<String, String> consumerFactory) {
    return IntegrationFlows
        .from(Kafka.messageDrivenChannelAdapter(consumerFactory, "payment-topic"))
        .transform(String.class, json -> objectMapper.readValue(json, PaymentRequest.class))
        .handle(paymentProcessor)
        .get();
}
```

### Custom Adapter

**Scenario**: Poll custom REST API

```java
@Bean
public IntegrationFlow customApiPollingFlow() {
    return IntegrationFlows
        .from(() -> pollExternalApi(),
            e -> e.poller(Pollers.fixedRate(60000)))
        .split(List.class, list -> list)
        .handle(paymentProcessor)
        .get();
}

private List<PaymentRequest> pollExternalApi() {
    ResponseEntity<List<PaymentRequest>> response = restTemplate.exchange(
        "https://api.external.com/pending-payments",
        HttpMethod.GET,
        null,
        new ParameterizedTypeReference<>() {}
    );
    return response.getBody();
}
```

---

### Summary ✅

- Inbound adapters: External → Flow (file, HTTP, DB, JMS, Kafka)
- Outbound adapters: Flow → External
- Pollers: Required for inbound adapters
- File integration: Read with pattern filter, write with FileHeaders.FILENAME
- HTTP: Inbound gateway = endpoint, outbound gateway = client
- JDBC: Polling with update SQL to mark processed
- Custom adapters: Supplier function + poller

**Next**: Step 10 - VS Code Setup & Project Structure

---

## Step 10: VS Code Setup & Project Structure

### Required Extensions

**Install in VS Code**:
1. **Extension Pack for Java** (Microsoft)
   - Language Support for Java
   - Debugger for Java
   - Maven for Java
   - Test Runner for Java

2. **Spring Boot Extension Pack** (VMware)
   - Spring Boot Tools
   - Spring Initializr
   - Spring Boot Dashboard

3. **Helpful extras**:
   - Lombok Annotations Support
   - YAML (Red Hat)

**Install command**:
```bash
code --install-extension vscjava.vscode-java-pack
code --install-extension vmware.vscode-spring-boot
code --install-extension GabrielBB.vscode-lombok
```

### Project Creation

**Option 1: Spring Initializr (Web)**
1. Visit https://start.spring.io/
2. Select: Maven, Java 21, Spring Boot 3.3.x
3. Add dependencies:
   - Spring Integration
   - Spring Web
   - Lombok
   - Spring Boot DevTools
4. Generate → Extract → Open in VS Code

**Option 2: VS Code Command Palette**
1. `Ctrl+Shift+P` → "Spring Initializr: Create a Maven Project"
2. Spring Boot: 3.3.x
3. Language: Java
4. Group: com.payment
5. Artifact: gateway-integration
6. Dependencies: Integration, Web, Lombok

### Maven Dependencies

```xml
<dependencies>
    <!-- Spring Integration -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-integration</artifactId>
    </dependency>
    
    <!-- File Integration -->
    <dependency>
        <groupId>org.springframework.integration</groupId>
        <artifactId>spring-integration-file</artifactId>
    </dependency>
    
    <!-- HTTP Integration -->
    <dependency>
        <groupId>org.springframework.integration</groupId>
        <artifactId>spring-integration-http</artifactId>
    </dependency>
    
    <!-- Spring Web (for REST endpoints) -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-web</artifactId>
    </dependency>
    
    <!-- Lombok -->
    <dependency>
        <groupId>org.projectlombok</groupId>
        <artifactId>lombok</artifactId>
        <optional>true</optional>
    </dependency>
</dependencies>
```

### Project Structure

```
payment-gateway-integration/
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   └── com/payment/gateway/
│   │   │       ├── PaymentGatewayApplication.java
│   │   │       ├── config/
│   │   │       │   └── IntegrationConfig.java
│   │   │       ├── gateway/
│   │   │       │   └── PaymentGateway.java
│   │   │       ├── model/
│   │   │       │   ├── PaymentRequest.java
│   │   │       │   └── PaymentResult.java
│   │   │       ├── service/
│   │   │       │   ├── PaymentProcessor.java
│   │   │       │   ├── CardProcessor.java
│   │   │       │   └── ACHProcessor.java
│   │   │       └── transformer/
│   │   │           └── PaymentEnricher.java
│   │   └── resources/
│   │       ├── application.yml
│   │       └── logback-spring.xml
│   └── test/
│       └── java/
│           └── com/payment/gateway/
│               └── IntegrationFlowTests.java
└── pom.xml
```

### application.yml Configuration

```yaml
spring:
  application:
    name: payment-gateway-integration
  
  integration:
    endpoint:
      throw-exception-on-late-reply: true
    channel:
      auto-create: true
      max-broadcast-subscribers: 5
    
server:
  port: 8080

payment:
  file:
    input-directory: /data/payments/input
    output-directory: /data/payments/output
    poll-rate: 5000
  processor:
    card-url: https://api.stripe.com/v1/charges
    ach-url: https://api.paypal.com/v1/payments
```

### Running in VS Code

**Method 1: Spring Boot Dashboard**
1. View → Open View → Spring Boot Dashboard
2. Find your app in Apps list
3. Click ▶️ Run or 🐛 Debug

**Method 2: Command Palette**
1. `Ctrl+Shift+P` → "Spring Boot: Run"
2. Select main class

**Method 3: Terminal**
```bash
./mvnw spring-boot:run
```

### Debugging Integration Flows

**Enable debug logging** (application.yml):
```yaml
logging:
  level:
    org.springframework.integration: DEBUG
    com.payment.gateway: DEBUG
```

**Breakpoints**:
- Set in handlers: `.handle((payload, headers) -> { /* breakpoint here */ })`
- Set in transformers
- Set in service methods

**Watch expressions**:
- `payload`
- `headers`
- `message.getHeaders().get("correlationId")`

---

### Summary ✅

- Extensions: Java Pack + Spring Boot Pack
- Project: Spring Initializr with Integration dependencies
- Structure: config/, gateway/, service/, transformer/
- Configuration: application.yml for integration properties
- Running: Spring Boot Dashboard or terminal
- Debugging: Enable DEBUG logging + breakpoints

**Next**: Step 11 - End-to-End Implementation

---

## Step 11: End-to-End Implementation - Payment Processing Flow

### Complete Payment Gateway System

**Scenario**: Multi-source payment aggregator
- **Sources**: REST API, File uploads (CSV), Scheduled batch
- **Processing**: Validate → Enrich → Route by type → Process → Store
- **Outputs**: Database, success/failure notifications

### Domain Models

```java
// PaymentRequest.java
package com.payment.gateway.model;

import lombok.*;
import java.math.BigDecimal;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class PaymentRequest {
    private String id;
    private String userId;
    private String type; // CARD, ACH, CRYPTO
    private BigDecimal amount;
    private String currency;
    private String description;
}

// PaymentResult.java
@Data
@Builder
public class PaymentResult {
    private String paymentId;
    private String status; // SUCCESS, FAILED, PENDING
    private String message;
    private Long processedAt;
}

// EnrichedPayment.java
@Data
@Builder
public class EnrichedPayment {
    private PaymentRequest payment;
    private String customerName;
    private String customerEmail;
    private Integer riskScore;
    private String processorId;
}
```

### Gateway Interface

```java
// PaymentGateway.java
package com.payment.gateway.gateway;

import org.springframework.integration.annotation.Gateway;
import org.springframework.integration.annotation.MessagingGateway;

@MessagingGateway
public interface PaymentGateway {
    
    @Gateway(requestChannel = "paymentInputChannel", 
             replyChannel = "paymentReplyChannel",
             replyTimeout = 10000)
    PaymentResult submitPayment(PaymentRequest request);
    
    @Gateway(requestChannel = "batchPaymentChannel")
    void submitBatch(List<PaymentRequest> batch);
}
```

### Services

```java
// PaymentProcessor.java
package com.payment.gateway.service;

@Service
@Slf4j
public class PaymentProcessor {
    
    public EnrichedPayment enrich(PaymentRequest request) {
        // Simulate customer lookup
        return EnrichedPayment.builder()
            .payment(request)
            .customerName("Customer-" + request.getUserId())
            .customerEmail(request.getUserId() + "@example.com")
            .riskScore(calculateRisk(request))
            .build();
    }
    
    private int calculateRisk(PaymentRequest request) {
        return request.getAmount().compareTo(new BigDecimal("10000")) > 0 ? 85 : 45;
    }
}

// CardProcessor.java
@Service
@Slf4j
public class CardProcessor {
    
    public PaymentResult process(EnrichedPayment payment) {
        log.info("Processing card payment: {}", payment.getPayment().getId());
        // Simulate external API call
        return PaymentResult.builder()
            .paymentId(payment.getPayment().getId())
            .status("SUCCESS")
            .message("Card charged successfully")
            .processedAt(System.currentTimeMillis())
            .build();
    }
}

// ACHProcessor.java
@Service
@Slf4j
public class ACHProcessor {
    
    public PaymentResult process(EnrichedPayment payment) {
        log.info("Processing ACH payment: {}", payment.getPayment().getId());
        return PaymentResult.builder()
            .paymentId(payment.getPayment().getId())
            .status("PENDING")
            .message("ACH transfer initiated")
            .processedAt(System.currentTimeMillis())
            .build();
    }
}
```

### Integration Configuration

```java
// IntegrationConfig.java
package com.payment.gateway.config;

@Configuration
@EnableIntegration
@Slf4j
public class IntegrationConfig {
    
    // Main payment processing flow
    @Bean
    public IntegrationFlow paymentProcessingFlow(
            PaymentProcessor processor,
            CardProcessor cardProcessor,
            ACHProcessor achProcessor) {
        
        return IntegrationFlows
            .from("paymentInputChannel")
            // Validation filter
            .filter(PaymentRequest.class,
                req -> req.getAmount().compareTo(BigDecimal.ZERO) > 0,
                e -> e.discardChannel("invalidPaymentChannel"))
            // Enrich with customer data
            .transform(PaymentRequest.class, processor::enrich)
            // Route by payment type
            .route(EnrichedPayment.class,
                p -> p.getPayment().getType(),
                mapping -> mapping
                    .subFlowMapping("CARD", cardFlow(cardProcessor))
                    .subFlowMapping("ACH", achFlow(achProcessor))
                    .defaultOutputChannel("unsupportedTypeChannel"))
            .channel("paymentReplyChannel")
            .get();
    }
    
    private IntegrationFlowDefinition<?> cardFlow(CardProcessor processor) {
        return flow -> flow
            .handle(processor, "process")
            .enrichHeaders(h -> h.header("processorType", "CARD"));
    }
    
    private IntegrationFlowDefinition<?> achFlow(ACHProcessor processor) {
        return flow -> flow
            .handle(processor, "process")
            .enrichHeaders(h -> h.header("processorType", "ACH"));
    }
    
    // Invalid payment handler
    @Bean
    public IntegrationFlow invalidPaymentFlow() {
        return IntegrationFlows
            .from("invalidPaymentChannel")
            .handle((payload, headers) -> {
                log.error("Invalid payment: {}", payload);
                return null;
            })
            .get();
    }
    
    // File-based payment ingestion
    @Bean
    public IntegrationFlow filePaymentFlow(@Value("${payment.file.input-directory}") String inputDir) {
        return IntegrationFlows
            .from(Files.inboundAdapter(new File(inputDir))
                .patternFilter("payment-*.csv"),
                e -> e.poller(Pollers.fixedDelay(5000)))
            .transform(File.class, this::parseCsvFile)
            .split(List.class, list -> list)
            .channel("paymentInputChannel")
            .get();
    }
    
    private List<PaymentRequest> parseCsvFile(File file) {
        // Parse CSV implementation
        return List.of(); // Placeholder
    }
    
    // Batch processing flow
    @Bean
    public IntegrationFlow batchPaymentFlow() {
        return IntegrationFlows
            .from("batchPaymentChannel")
            .split(List.class, list -> list, s -> s.applySequence(true))
            .channel("paymentInputChannel")
            .get();
    }
}
```

### REST Controller

```java
// PaymentController.java
package com.payment.gateway.controller;

@RestController
@RequestMapping("/api/payments")
@RequiredArgsConstructor
@Slf4j
public class PaymentController {
    
    private final PaymentGateway gateway;
    
    @PostMapping
    public ResponseEntity<PaymentResult> submitPayment(@RequestBody PaymentRequest request) {
        log.info("Received payment request: {}", request.getId());
        PaymentResult result = gateway.submitPayment(request);
        return ResponseEntity.ok(result);
    }
    
    @PostMapping("/batch")
    public ResponseEntity<Void> submitBatch(@RequestBody List<PaymentRequest> batch) {
        log.info("Received batch of {} payments", batch.size());
        gateway.submitBatch(batch);
        return ResponseEntity.accepted().build();
    }
}
```

### Testing

```bash
# Test single payment
curl -X POST http://localhost:8080/api/payments \
  -H "Content-Type: application/json" \
  -d '{
    "id": "pay-001",
    "userId": "user123",
    "type": "CARD",
    "amount": 100.00,
    "currency": "USD"
  }'

# Test batch
curl -X POST http://localhost:8080/api/payments/batch \
  -H "Content-Type: application/json" \
  -d '[
    {"id": "pay-001", "userId": "user123", "type": "CARD", "amount": 100.00},
    {"id": "pay-002", "userId": "user456", "type": "ACH", "amount": 500.00}
  ]'
```

---

### Summary ✅

Complete working payment gateway with:
- Multi-source ingestion (REST, File, Batch)
- Validation and enrichment
- Type-based routing
- Multiple processors
- Error handling
- Production-ready structure

**Next**: Step 12 - Under the Hood (Runtime execution analysis)

---

## Step 12: Under the Hood - Runtime Execution Analysis

### ApplicationContext Integration Flow Registration

**What happens during Spring Boot startup?**

```
1. Application starts
   ↓
2. @Configuration classes scanned
   ↓
3. IntegrationFlow @Beans detected
   ↓
4. IntegrationFlowBeanPostProcessor processes each flow
   ↓
5. Flow parsed into components:
   - Channels (DirectChannel, QueueChannel, etc.)
   - Handlers (ServiceActivator, Transformer, Router)
   - Endpoints (Adapters, Gateways)
   ↓
6. Components registered in ApplicationContext
   ↓
7. Channels subscribe handlers
   ↓
8. Gateway proxies created
   ↓
9. Application ready - flows active
```

### Internal Structure

```java
// Simplified Spring Integration internals
public class IntegrationFlowBeanPostProcessor {
    
    public Object postProcessAfterInitialization(Object bean, String name) {
        if (bean instanceof IntegrationFlow) {
            StandardIntegrationFlow flow = (StandardIntegrationFlow) bean;
            
            // Extract components
            for (IntegrationComponent component : flow.getIntegrationComponents()) {
                if (component instanceof MessageChannel) {
                    registerChannel((MessageChannel) component);
                } else if (component instanceof MessageHandler) {
                    registerHandler((MessageHandler) component);
                }
            }
            
            // Wire components together
            wireComponents(flow);
        }
        return bean;
    }
}
```

### Message Creation and Header Population

**When gateway method called**:

```java
// User code
paymentGateway.submitPayment(request);

// Gateway proxy (generated by Spring)
public class PaymentGatewayProxy implements PaymentGateway {
    private MessageChannel requestChannel;
    private MessageChannel replyChannel;
    
    @Override
    public PaymentResult submitPayment(PaymentRequest request) {
        // 1. Create message
        Message<PaymentRequest> message = MessageBuilder
            .withPayload(request)
            .setHeader(MessageHeaders.ID, UUID.randomUUID())
            .setHeader(MessageHeaders.TIMESTAMP, System.currentTimeMillis())
            .setHeader(MessageHeaders.REPLY_CHANNEL, replyChannel)
            .build();
        
        // 2. Send to channel
        requestChannel.send(message);
        
        // 3. Wait for reply
        Message<?> reply = ((SubscribableChannel) replyChannel).receive(10000);
        
        // 4. Extract payload
        return (PaymentResult) reply.getPayload();
    }
}
```

### Channel Subscription and Message Dispatch

**DirectChannel example**:

```java
public class DirectChannel implements SubscribableChannel {
    private final List<MessageHandler> handlers = new CopyOnWriteArrayList<>();
    
    @Override
    public void subscribe(MessageHandler handler) {
        handlers.add(handler);
    }
    
    @Override
    public boolean send(Message<?> message) {
        for (MessageHandler handler : handlers) {
            handler.handleMessage(message); // SAME THREAD
        }
        return true;
    }
}
```

**QueueChannel example**:

```java
public class QueueChannel implements PollableChannel {
    private final Queue<Message<?>> queue = new LinkedBlockingQueue<>();
    
    @Override
    public boolean send(Message<?> message) {
        return queue.offer(message); // Non-blocking
    }
    
    @Override
    public Message<?> receive(long timeout) {
        return queue.poll(timeout, TimeUnit.MILLISECONDS); // Blocking
    }
}
```

### Thread Model

**Synchronous (DirectChannel)**:
```
Thread: http-nio-8080-exec-1
│
├─ Controller receives request
│  └─ Gateway.submitPayment(request)
│     └─ DirectChannel.send(message)
│        └─ Transformer.transform(message) [SAME THREAD]
│           └─ Router.route(message) [SAME THREAD]
│              └─ Handler.handle(message) [SAME THREAD]
│                 └─ Return to gateway
│                    └─ Return to controller
```

**Asynchronous (ExecutorChannel)**:
```
Thread: http-nio-8080-exec-1
│
├─ Controller receives request
│  └─ Gateway.submitPayment(request)
│     └─ ExecutorChannel.send(message)
│        └─ Submit to ThreadPoolExecutor
│           └─ RETURN TO CONTROLLER
│
Thread: payment-processor-1 (from pool)
│
└─ Transformer.transform(message)
   └─ Router.route(message)
      └─ Handler.handle(message)
         └─ Reply sent to replyChannel
            └─ Gateway receives reply
```

### Complete Flow Execution Sequence

```mermaid
sequenceDiagram
    participant Client
    participant Controller
    participant Gateway as PaymentGateway (Proxy)
    participant InputChannel as paymentInputChannel
    participant Filter as ValidationFilter
    participant Transformer as PaymentEnricher
    participant Router as TypeRouter
    participant CardChannel as cardChannel
    participant CardProcessor
    participant ReplyChannel as paymentReplyChannel
    
    Client->>Controller: POST /api/payments
    Controller->>Gateway: submitPayment(request)
    Gateway->>Gateway: Create Message<br/>(id, timestamp, reply-channel)
    Gateway->>InputChannel: send(message)
    InputChannel->>Filter: dispatch(message)
    
    alt Invalid (amount <= 0)
        Filter->>Filter: Discard to invalidChannel
        Filter-->>Gateway: (no response)
    else Valid
        Filter->>Transformer: pass(message)
        Transformer->>Transformer: enrich(request)
        Transformer->>Router: send(enriched)
        
        alt type == "CARD"
            Router->>CardChannel: route(message)
            CardChannel->>CardProcessor: handle(message)
            CardProcessor->>CardProcessor: process(payment)
            CardProcessor->>ReplyChannel: send(PaymentResult)
        else type == "ACH"
            Router->>Router: route to achChannel
        end
        
        ReplyChannel->>Gateway: deliver(result)
        Gateway->>Controller: return PaymentResult
        Controller->>Client: 200 OK (PaymentResult)
    end
```

### Memory and Performance

**Message Size**:
```java
// Each message allocates:
- Payload object (e.g., PaymentRequest ~200 bytes)
- Headers Map (~500 bytes with standard headers)
- Message wrapper (~100 bytes)
// Total: ~800 bytes per message
```

**Channel Buffer**:
```java
QueueChannel channel = new QueueChannel(1000);
// Buffers up to 1000 messages = ~800 KB memory
```

**Thread Pool Configuration**:
```java
@Bean
public TaskExecutor paymentExecutor() {
    ThreadPoolTaskExecutor executor = new ThreadPoolTaskExecutor();
    executor.setCorePoolSize(10);     // Min threads
    executor.setMaxPoolSize(50);      // Max threads
    executor.setQueueCapacity(100);   // Queue before rejecting
    executor.setThreadNamePrefix("payment-");
    return executor;
}
// Memory: ~1 MB per thread (stack) = 50 MB max
```

### Monitoring and Observability

**Enable metrics** (pom.xml):
```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-actuator</artifactId>
</dependency>
<dependency>
    <groupId>io.micrometer</groupId>
    <artifactId>micrometer-registry-prometheus</artifactId>
</dependency>
```

**Integration metrics** (automatic):
- `spring.integration.channels` - Channel message counts
- `spring.integration.handlers` - Handler execution times
- `spring.integration.sources` - Message source rates

**Custom metrics**:
```java
@Bean
public IntegrationFlow monitoredPaymentFlow(MeterRegistry registry) {
    return IntegrationFlows
        .from("paymentInputChannel")
        .handle((payload, headers) -> {
            registry.counter("payment.received", 
                "type", ((PaymentRequest) payload).getType()).increment();
            return payload;
        })
        .transform(processor::enrich)
        .handle((payload, headers) -> {
            Timer.Sample sample = Timer.start(registry);
            PaymentResult result = process((EnrichedPayment) payload);
            sample.stop(Timer.builder("payment.processing.time")
                .tag("type", ((EnrichedPayment) payload).getPayment().getType())
                .register(registry));
            return result;
        })
        .get();
}
```

---

### Final Summary ✅

**Session 10 Complete: Spring Integration Mastery**

**You now understand**:

1. **EIP Foundations**: Message-driven architecture, when to use vs REST
2. **Messages & Channels**: Payload + Headers, DirectChannel vs QueueChannel
3. **Gateway Magic**: Dynamic proxy creation, method → message conversion
4. **Configuration**: XML (legacy) vs Java DSL (modern)
5. **Transformations**: Type conversion, enrichment, chaining
6. **Routing**: Content-based, header-based, multi-condition, dynamic
7. **Filtering & Splitting**: Validation, batch processing, correlation
8. **Service Activators**: Bridge to business logic, error handling
9. **Channel Adapters**: File, HTTP, JDBC, JMS, Kafka integration
10. **VS Code Setup**: Extensions, project structure, debugging
11. **Complete Implementation**: Payment gateway with all patterns
12. **Under the Hood**: ApplicationContext wiring, thread model, memory

**Key Patterns**:
- **Multi-source ingestion** → Single processing flow
- **Split → Route → Aggregate** for batch processing
- **Validation filters** at pipeline entry
- **Content enrichment** before routing
- **Error channels** for failure handling
- **Parallel processing** with ExecutorChannel

**Production Readiness**:
- Retry mechanisms with RequestHandlerRetryAdvice
- Dead letter queues for failed messages
- Metrics with Micrometer
- Structured logging with correlation IDs
- Thread pool tuning for throughput

---

## Interview-Style Scenario Questions

### Question 1: High-Volume Payment Processing

**Scenario**: Your payment gateway receives 10,000 payments/second during Black Friday. Current setup uses DirectChannel → processes sequentially → maxes out at 100/sec. How do you scale?

**Answer**:

1. **Replace DirectChannel with ExecutorChannel**:
```java
@Bean
public IntegrationFlow scalablePaymentFlow(TaskExecutor executor) {
    return IntegrationFlows
        .from("paymentInputChannel")
        .channel(MessageChannels.executor("processChannel", executor))
        .handle(paymentProcessor)
        .get();
}

@Bean
public TaskExecutor paymentExecutor() {
    ThreadPoolTaskExecutor executor = new ThreadPoolTaskExecutor();
    executor.setCorePoolSize(100);
    executor.setMaxPoolSize(200);
    executor.setQueueCapacity(5000);
    return executor;
}
```

2. **Add QueueChannel for buffering**:
```java
.channel(MessageChannels.queue("bufferChannel", 10000))
```

3. **Partition by payment type** (parallel processing):
```java
.route(PaymentRequest::getType, m -> m
    .subFlowMapping("CARD", sf -> sf
        .channel(MessageChannels.executor(cardExecutor))
        .handle(cardProcessor))
    .subFlowMapping("ACH", sf -> sf
        .channel(MessageChannels.executor(achExecutor))
        .handle(achProcessor))
)
```

4. **Monitor with backpressure**:
```java
.handle((payload, headers) -> {
    if (queueChannel.getQueueSize() > 8000) {
        alertService.notify("Queue 80% full");
    }
    return payload;
})
```

---

### Question 2: Distributed Transaction

**Scenario**: Payment must succeed in both payment processor AND update database. If either fails, both must rollback. How?

**Answer**:

**Problem**: Integration flows span multiple systems - traditional @Transactional won't work across HTTP/external APIs.

**Solution**: Use **Saga pattern with compensation**:

```java
@Bean
public IntegrationFlow paymentWithCompensationFlow() {
    return IntegrationFlows
        .from("paymentInputChannel")
        // Step 1: Call payment API
        .handle((payload, headers) -> {
            PaymentRequest req = (PaymentRequest) payload;
            PaymentResult result = paymentApi.charge(req);
            
            if (!"SUCCESS".equals(result.getStatus())) {
                throw new PaymentFailedException("Charge failed");
            }
            
            return MessageBuilder
                .withPayload(result)
                .setHeader("compensationData", req) // For rollback
                .build();
        })
        // Step 2: Update database
        .handle((payload, headers) -> {
            try {
                paymentRepository.save((PaymentResult) payload);
                return payload;
            } catch (Exception e) {
                // Compensation: Refund payment
                PaymentRequest original = (PaymentRequest) headers.get("compensationData");
                paymentApi.refund(original);
                throw e;
            }
        })
        .get();
}
```

**Alternative**: Use **Outbox pattern** (database + message queue for eventual consistency).

---

### Question 3: Testing Integration Flows

**Scenario**: How do you unit test the routing logic without starting the entire integration flow?

**Answer**:

```java
@SpringBootTest
@EnableIntegration
public class PaymentRoutingTest {
    
    @Autowired
    private MessageChannel paymentInputChannel;
    
    @Autowired
    @Qualifier("cardChannel")
    private PollableChannel cardChannel;
    
    @Autowired
    @Qualifier("achChannel")
    private PollableChannel achChannel;
    
    @Test
    public void shouldRouteCardPaymentToCardChannel() {
        // Given
        PaymentRequest cardPayment = PaymentRequest.builder()
            .type("CARD")
            .amount(new BigDecimal("100"))
            .build();
        
        // When
        paymentInputChannel.send(MessageBuilder.withPayload(cardPayment).build());
        
        // Then
        Message<?> received = cardChannel.receive(1000);
        assertNotNull(received);
        assertEquals("CARD", ((PaymentRequest) received.getPayload()).getType());
        
        // ACH channel should be empty
        assertNull(achChannel.receive(100));
    }
}
```

**For isolated testing**:
```java
@Test
public void testRouterLogicOnly() {
    // Extract router logic to method
    String routingKey = determineRoute(cardPayment);
    assertEquals("CARD", routingKey);
}
```

---

**Congratulations!** 🎉 You've completed Session 10: Spring Integration mastery. Ready for reactive integration with WebFlux in future sessions!

---
