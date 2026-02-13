# Session 9: Asynchronous Messaging with Spring
## Chapter 9 - Sending Messages Asynchronously (JMS, RabbitMQ, Kafka)

---

## The Blueprint (Table of Contents)

### Foundational Concepts Required:
1. **Synchronous vs Asynchronous Communication**
   - .NET Mapping: `HttpClient` (sync) vs Azure Service Bus / MSMQ (async)
   
2. **Message Broker Architecture**
   - .NET Mapping: Azure Service Bus, RabbitMQ.Client, Confluent.Kafka

3. **Messaging Patterns: Queue vs Topic**
   - .NET Mapping: Service Bus Queue vs Service Bus Topic/Subscription

4. **JMS (Java Message Service) Standard**
   - .NET Mapping: No direct equivalent (Java-specific); closest is `System.Messaging` (MSMQ)
   - Deprecation: JMS 1.1 (old); JMS 2.0+ is modern (simpler API)

5. **Spring JmsTemplate Abstraction**
   - .NET Mapping: `IServiceBusSender`, `ServiceBusClient` in Azure.Messaging.ServiceBus

6. **Message Converters & Serialization**
   - .NET Mapping: `BinaryData`, `JsonSerializer` for message bodies

7. **AMQP (Advanced Message Queuing Protocol)**
   - .NET Mapping: Same protocol; use RabbitMQ.Client in .NET

8. **RabbitMQ Exchange Types**
   - .NET Mapping: Same concepts; Azure Service Bus uses Topics/Subscriptions (similar to fanout/topic exchanges)

9. **Spring RabbitTemplate & @RabbitListener**
   - .NET Mapping: RabbitMQ.Client `IModel.BasicPublish()` and event consumers

10. **Apache Kafka Architecture**
    - .NET Mapping: Confluent.Kafka library, Azure Event Hubs (Kafka-compatible)

11. **Spring KafkaTemplate & @KafkaListener**
    - .NET Mapping: `IProducer<TKey,TValue>`, `IConsumer<TKey,TValue>` in Confluent.Kafka

12. **Message-Driven POJOs (MDP)**
    - .NET Mapping: Background services with `IHostedService`, Azure Functions with Service Bus triggers

### Modernization Notes:
- ✅ **Spring Boot 3.x:** Uses Jakarta EE (`jakarta.jms.*` namespace)
- ⚠️ **ActiveMQ vs Artemis:** ActiveMQ 5.x is legacy; prefer Artemis (next-gen)
- ✅ **Kafka 3.x+:** KRaft mode removes ZooKeeper dependency
- ✅ **Java 21 Virtual Threads:** Improved concurrency for message listeners
- ⚠️ **XML Configuration:** Outdated; use Java Config or Spring Boot auto-configuration

---

## Step 1: Foundation - Synchronous vs Asynchronous Communication

### What is Synchronous Communication?

**Synchronous communication** means the sender **waits** for the receiver to respond before continuing. Think of a phone call:
- You dial → wait for answer → have conversation → hang up
- If no answer, you're **blocked** waiting

In software, REST APIs work this way:
```
Client → HTTP Request → Server
Client ← HTTP Response ← Server
(Client is BLOCKED during this time)
```

**Problem with Synchronous Communication:**
1. **Tight Coupling:** Client must know server's exact location (URL)
2. **Blocking:** Client thread is idle while waiting
3. **Cascading Failures:** If server is down, client fails immediately
4. **Scalability Issues:** Server must handle all requests in real-time

### Real-World Example: Healthcare Appointment Booking

**Synchronous Approach:**
```
Patient → Books Appointment (REST API) → Server
Patient ← Waits for confirmation ← Server
(Server sends SMS, Email, Updates Analytics - ALL synchronously)
Patient waits 5-10 seconds while ALL these tasks complete!
```

If the SMS service is slow or down, the patient's browser is **stuck waiting**.

### What is Asynchronous Communication?

**Asynchronous communication** means the sender **doesn't wait** for a response. Think of email:
- You send email → continue working
- Recipient reads it later → may or may not reply

In software with message brokers:
```
Producer → Sends Message → Message Broker → Queue
Producer continues immediately!

(Later...)
Consumer ← Pulls Message ← Message Broker
```

**Benefits of Asynchronous Messaging:**
1. **Loose Coupling:** Producer doesn't know consumers' locations
2. **Non-Blocking:** Producer continues immediately
3. **Resilience:** Broker stores messages if consumer is down
4. **Scalability:** Multiple consumers can process messages in parallel
5. **Decoupling:** Add/remove consumers without changing producer

### Real-World Example: Healthcare Appointment Booking (Async)

**Asynchronous Approach:**
```
Patient → Books Appointment (REST API) → Server
Server → Sends Message to Broker → Returns immediately
Patient ← Receives instant confirmation ← Server (1 second!)

(Meanwhile, independently...)
SMS Service ← Pulls message ← Broker (sends SMS)
Email Service ← Pulls message ← Broker (sends email)
Analytics Service ← Pulls message ← Broker (logs event)
```

Patient experience is **instant**. Backend services process notifications independently.

### Core Messaging Concepts

**Message Broker:** Intermediary software that routes messages from producers to consumers
- Examples: ActiveMQ, RabbitMQ, Apache Kafka, Azure Service Bus

**Producer:** Application that sends messages

**Consumer:** Application that receives messages

**Message:** Data packet containing:
- **Headers:** Metadata (timestamp, message ID, correlation ID)
- **Properties:** Custom attributes (priority, expiration)
- **Body/Payload:** Actual data (JSON, XML, binary)

### Checkpoint Question 1:
**Scenario:** You're building an e-commerce checkout system. After a customer places an order, you need to:
1. Charge their credit card
2. Send order confirmation email
3. Update inventory
4. Notify warehouse to ship

Should you use synchronous or asynchronous communication for these tasks?

**Answer:**
- **Credit Card Charging:** **SYNCHRONOUS** - Must confirm payment before completing checkout. Customer needs immediate feedback.
- **Email, Inventory, Warehouse:** **ASYNCHRONOUS** - These can happen in the background. Customer doesn't need to wait.

**Hybrid Approach:**
```java
@PostMapping("/orders")
public ResponseEntity<Order> placeOrder(@RequestBody Order order) {
    // SYNC: Charge credit card (must succeed)
    PaymentResult result = paymentService.charge(order);
    if (!result.isSuccess()) {
        return ResponseEntity.badRequest().build();
    }
    
    // Save order
    Order savedOrder = orderRepository.save(order);
    
    // ASYNC: Send messages for background tasks
    messagingService.sendOrderConfirmation(savedOrder);  // Email
    messagingService.updateInventory(savedOrder);        // Inventory
    messagingService.notifyWarehouse(savedOrder);        // Shipping
    
    return ResponseEntity.ok(savedOrder);  // Return immediately!
}
```

### Checkpoint Question 2:
**Scenario:** What happens if the email service is down when using:
a) Synchronous REST call?
b) Asynchronous messaging with a broker?

**Answer:**

**a) Synchronous REST:**
```java
// If email service is DOWN:
try {
    emailService.sendEmail(order);  // Throws exception or times out
} catch (Exception e) {
    // Order placement FAILS or user waits for timeout (30+ seconds)
    return ResponseEntity.status(500).build();
}
```
- **Impact:** Customer's order might fail entirely OR they wait 30+ seconds for timeout
- **User Experience:** Terrible

**b) Asynchronous Messaging:**
```java
// Email service is DOWN:
messagingService.sendOrderConfirmation(order);  // Message goes to broker
return ResponseEntity.ok(order);  // User gets immediate response!

// Broker stores the message in queue
// When email service comes back online, it processes queued messages
// Customer still receives email (just delayed)
```
- **Impact:** Order succeeds immediately. Email is delayed but eventually sent.
- **User Experience:** Excellent

### Message Delivery Guarantees

**At-Most-Once:**
- Message delivered **0 or 1 times**
- Fast but may lose messages
- Use case: Real-time stock prices (losing one price update is acceptable)

**At-Least-Once:**
- Message delivered **1 or more times** (duplicates possible)
- Most common guarantee
- Use case: Order notifications (duplicate email is better than no email)
- **Requires:** Consumer must be **idempotent** (handling same message twice has no side effects)

**Exactly-Once:**
- Message delivered **exactly 1 time**
- Hardest to achieve, slower
- Use case: Financial transactions (critical, no duplicates allowed)

### Checkpoint Question 3:
**Scenario:** You're sending payment confirmation emails. A message is delivered twice due to network retry. What could go wrong?

**Answer:**
**Without Idempotency:**
```java
@JmsListener(destination = "payment.confirmation")
public void sendPaymentEmail(PaymentEvent event) {
    emailService.send(event.getCustomerEmail(), "Payment confirmed!");
    // Message processed twice = Customer receives 2 emails!
}
```

**With Idempotency:**
```java
@JmsListener(destination = "payment.confirmation")
public void sendPaymentEmail(PaymentEvent event) {
    String messageId = event.getMessageId();
    
    // Check if already processed
    if (processedMessages.contains(messageId)) {
        log.info("Message {} already processed, skipping", messageId);
        return;  // Duplicate, ignore
    }
    
    emailService.send(event.getCustomerEmail(), "Payment confirmed!");
    processedMessages.add(messageId);  // Track as processed
    // Message processed twice = Customer receives 1 email (correct!)
}
```

**Solution:** Track processed message IDs in database/cache (Redis). Check before processing.

---

## Step 2: Foundation - Message Brokers & Messaging Patterns

### What is a Message Broker?

A **message broker** is middleware that acts as a **post office** for applications:
- Accepts messages from producers
- Stores them temporarily or persistently
- Delivers them to consumers

**Key Responsibilities:**
1. **Message Routing:** Directing messages to correct destinations
2. **Message Persistence:** Storing messages to prevent loss
3. **Message Transformation:** Converting message formats if needed
4. **Message Filtering:** Delivering only relevant messages to consumers
5. **Load Balancing:** Distributing messages across multiple consumers
6. **Guaranteed Delivery:** Ensuring messages reach consumers (with acknowledgments)

### Message Broker vs Database

**Why not just use a database table as a queue?**

| Aspect | Database Table | Message Broker |
|--------|----------------|----------------|
| **Performance** | Slow (SQL overhead, locking) | Fast (optimized for messaging) |
| **Acknowledgment** | Manual | Built-in |
| **Routing** | Manual queries | Automatic routing rules |
| **Scalability** | Limited | Designed for high throughput |
| **Pub/Sub** | Complex to implement | Native support |

**Database as Queue Example (Bad):**
```java
// Producer
orderRepository.save(new Order(status = "PENDING"));

// Consumer polls every 5 seconds (inefficient!)
@Scheduled(fixedDelay = 5000)
public void processOrders() {
    List<Order> pending = orderRepository.findByStatus("PENDING");
    for (Order order : pending) {
        process(order);
        order.setStatus("PROCESSED");
        orderRepository.save(order);
    }
}
// Problems: Polling delay, concurrent access, no load balancing
```

**Message Broker (Good):**
```java
// Producer
messageBroker.send("order.queue", order);  // Immediate

// Consumer receives instantly
@JmsListener(destination = "order.queue")
public void processOrder(Order order) {
    process(order);  // Auto-acknowledged
}
// Benefits: Instant delivery, load balancing, acknowledgment
```

### Two Core Messaging Patterns

### 1. Point-to-Point (Queue Pattern)

**Concept:** One message → One consumer

```
Producer → [Queue] → Consumer 1
              ↓
         (Consumer 2 waiting for next message)
```

**Characteristics:**
- Message consumed by **exactly ONE consumer**
- Multiple consumers can listen, but each message goes to only one
- **Load balancing:** Broker distributes messages across consumers
- **Use case:** Task distribution (order processing, email sending)

**Real-World Example: Healthcare Appointment SMS**
```
Appointment Service → [SMS Queue] → SMS Worker 1
                                  → SMS Worker 2
                                  → SMS Worker 3
                                  
Message 1 → Worker 1
Message 2 → Worker 2
Message 3 → Worker 3
Message 4 → Worker 1 (round-robin)
```

Each appointment confirmation is sent **once** by **one worker**.

### 2. Publish-Subscribe (Topic Pattern)

**Concept:** One message → Multiple consumers

```
Producer → [Topic] → Consumer 1 (Email Service)
              ↓
              └────→ Consumer 2 (SMS Service)
              ↓
              └────→ Consumer 3 (Analytics Service)
```

**Characteristics:**
- Message delivered to **ALL subscribers**
- Each consumer has its own **subscription**
- Consumers receive **copies** of messages
- **Use case:** Event broadcasting (user registration, order placed)

**Real-World Example: Healthcare Appointment Created**
```
Appointment Service → [appointment.created Topic]
                              ↓
                    ┌─────────┼─────────┐
                    ↓         ↓         ↓
              Email Service  SMS Service  Analytics
              (sends email)  (sends SMS)  (logs event)
```

All three services receive the **same** appointment event.

### Checkpoint Question 1:
**Scenario:** You need to process uploaded medical reports. Each report must be:
- Validated
- Stored in cloud storage
- Indexed in search engine

Should you use a Queue or Topic?

**Answer:**

**Option A: Queue (Sequential Processing)**
```java
// Single queue, sequential processing
Producer → [report.queue] → Worker 1: Validate
           [validated.queue] → Worker 2: Store
           [stored.queue] → Worker 3: Index

// SLOW: Each step waits for previous step
```

**Option B: Topic (Parallel Processing) ✓ BEST**
```java
// Topic, parallel processing
Producer → [report.uploaded Topic]
                ↓
        ┌───────┼───────┐
        ↓       ↓       ↓
    Validator  Storage  Indexer
    (parallel  (parallel (parallel
     process)   process)  process)

// FAST: All three happen simultaneously!
```

**Answer:** Use a **Topic** because validation, storage, and indexing are **independent** and can happen in **parallel**.

### Checkpoint Question 2:
**Scenario:** 10 customers place orders simultaneously. You have 3 order processing workers. Queue or Topic?

**Answer:**

**Queue ✓ CORRECT**
```
10 Orders → [order.queue] → Worker 1 (processes 3-4 orders)
                          → Worker 2 (processes 3-4 orders)
                          → Worker 3 (processes 3-4 orders)

Each order processed ONCE by ONE worker
```

**Topic ✗ WRONG**
```
10 Orders → [order.topic] → Worker 1 (processes all 10)
                         → Worker 2 (processes all 10)
                         → Worker 3 (processes all 10)

Each order processed THREE TIMES! (duplicate processing)
```

**Rule:** Use **Queue** when task should be done **once**. Use **Topic** when multiple systems need to **react** to an event.

### Message Durability

**Persistent Messages:**
- Stored on **disk** by broker
- Survive broker restart
- Slower but safer
- **Use case:** Financial transactions, orders

**Transient Messages:**
- Stored in **memory** only
- Lost if broker crashes
- Faster but risky
- **Use case:** Real-time metrics, temporary notifications

### Dead Letter Queue (DLQ)

**Problem:** What if message processing **fails repeatedly**?

**Example:**
```java
@JmsListener(destination = "order.queue")
public void processOrder(Order order) {
    externalPaymentService.charge(order);  // What if this always fails?
}
// Without DLQ: Message retries forever, blocking queue!
```

**Solution: Dead Letter Queue**
```
[order.queue] → Consumer → Processing Failed
                    ↓
              (Retry 1) → Failed
                    ↓
              (Retry 2) → Failed
                    ↓
              (Retry 3) → Failed
                    ↓
         Move to [order.dlq] (Dead Letter Queue)
```

**DLQ Configuration:**
```java
// After 3 failed attempts, move to DLQ
@JmsListener(
    destination = "order.queue",
    concurrency = "3-10"
)
public void processOrder(Order order) {
    try {
        paymentService.charge(order);
    } catch (Exception e) {
        log.error("Failed to process order: {}", order.getId(), e);
        throw e;  // Triggers retry
    }
}
```

**DLQ Monitor:**
```java
@JmsListener(destination = "order.dlq")
public void handleFailedOrders(Order order) {
    // Alert operations team
    alertService.notifyOps("Order processing failed", order);
    // Store for manual review
    failedOrderRepository.save(order);
}
```

### Message Acknowledgment Modes

**1. Auto-Acknowledge (Default)**
- Message acknowledged **immediately** after delivery
- **Risk:** If processing fails, message is **lost**

```java
@JmsListener(destination = "order.queue")
public void process(Order order) {
    // Message auto-acknowledged BEFORE this method executes
    throw new RuntimeException("Oops!");
    // Message LOST! Not redelivered.
}
```

**2. Client-Acknowledge**
- Application **explicitly** acknowledges
- **Control:** Acknowledge only after successful processing

```java
@JmsListener(destination = "order.queue")
public void process(Order order, Session session, Message message) {
    try {
        processOrder(order);
        message.acknowledge();  // Explicit acknowledgment
    } catch (Exception e) {
        // Don't acknowledge; message will be redelivered
        session.recover();
    }
}
```

**3. Dups-OK-Acknowledge**
- Lazy acknowledgment (broker batches acknowledgments)
- **Faster** but may deliver duplicates
- **Use case:** Where duplicates are acceptable

### Checkpoint Question 3:
**Scenario:** Processing a payment of $100. Message fails and is redelivered. Your code processes it again. What happens?

**Answer:**

**Without Idempotency:**
```java
@JmsListener(destination = "payment.queue")
public void processPayment(PaymentEvent event) {
    paymentService.charge(event.getCustomerId(), 100);
    // Message redelivered → Customer charged $200!
}
```

**With Idempotency:**
```java
@JmsListener(destination = "payment.queue")
public void processPayment(PaymentEvent event) {
    String paymentId = event.getPaymentId();
    
    if (paymentRepository.exists(paymentId)) {
        log.warn("Payment {} already processed", paymentId);
        return;  // Idempotent: ignore duplicate
    }
    
    paymentService.charge(event.getCustomerId(), 100);
    paymentRepository.save(new Payment(paymentId, ...));
    // Message redelivered → Customer charged $100 (correct!)
}
```

**Solution:** Always use **unique identifiers** and check if already processed before executing non-idempotent operations.

---

## Step 3: JMS Fundamentals - Java Message Service Standard

### What is JMS?

**JMS (Java Message Service)** is a **Java API specification** for messaging, similar to how JDBC is a specification for database access.

**Key Concept:** JMS is **NOT** a message broker itself. It's an **interface** that broker vendors implement.

**Analogy:**
- **JDBC** = Standard API for databases
  - Implementations: PostgreSQL JDBC driver, MySQL JDBC driver
- **JMS** = Standard API for messaging
  - Implementations: ActiveMQ, Artemis, IBM MQ, WebLogic

### JMS History & Versions

**JMS 1.0 (1998):** Original specification
**JMS 1.1 (2002):** Unified domains (Queue + Topic)
**JMS 2.0 (2013):** Simplified API, less boilerplate
**JMS 3.0 (2021):** Jakarta EE namespace change (`jakarta.jms.*`)

**Spring Boot 3.x uses JMS 3.0** with Jakarta EE namespace.

### JMS Provider Landscape

**Popular JMS Brokers:**

**1. Apache ActiveMQ 5.x**
- Legacy, widely used
- ⚠️ **Status:** Maintenance mode (use Artemis for new projects)

**2. Apache ActiveMQ Artemis** ✓ Recommended
- Next-generation ActiveMQ
- High performance, multi-protocol (JMS, AMQP, MQTT)
- Spring Boot default

**3. IBM MQ**
- Enterprise-grade, commercial
- High reliability for financial systems

**4. Oracle WebLogic JMS**
- Part of WebLogic Server
- Enterprise Java applications

### JMS Core Components

### 1. ConnectionFactory

**Purpose:** Creates connections to the JMS broker

```java
// Low-level JMS (without Spring)
ConnectionFactory factory = new ActiveMQConnectionFactory("tcp://localhost:61616");
Connection connection = factory.createConnection();
```

**Spring Boot:** Auto-configured based on dependencies
```yaml
# application.yml
spring:
  artemis:
    host: localhost
    port: 61616
# Spring creates ConnectionFactory bean automatically
```

### 2. Connection

**Purpose:** Represents a physical connection to the broker

```java
Connection connection = connectionFactory.createConnection();
connection.start();  // Must start to receive messages
```

**Lifecycle:**
- Expensive to create (TCP connection, authentication)
- Should be **pooled** and **reused**
- Spring manages this automatically

### 3. Session

**Purpose:** Context for producing/consuming messages, transaction boundary

```java
Session session = connection.createSession(
    false,  // transacted?
    Session.AUTO_ACKNOWLEDGE  // acknowledgment mode
);
```

**Acknowledgment Modes:**
- `AUTO_ACKNOWLEDGE`: Automatic (default)
- `CLIENT_ACKNOWLEDGE`: Manual acknowledgment
- `DUPS_OK_ACKNOWLEDGE`: Lazy acknowledgment (duplicates possible)

**Sessions are NOT thread-safe!** Each thread needs its own session.

### 4. Destination (Queue or Topic)

**Purpose:** Where messages are sent/received

**Queue:**
```java
Queue queue = session.createQueue("appointment.sms.queue");
```

**Topic:**
```java
Topic topic = session.createTopic("appointment.created.topic");
```

### 5. MessageProducer

**Purpose:** Sends messages to a destination

```java
MessageProducer producer = session.createProducer(queue);
TextMessage message = session.createTextMessage("Hello!");
producer.send(message);
```

### 6. MessageConsumer

**Purpose:** Receives messages from a destination

**Synchronous (Pull):**
```java
MessageConsumer consumer = session.createConsumer(queue);
Message message = consumer.receive();  // Blocks until message available
```

**Asynchronous (Push):**
```java
MessageConsumer consumer = session.createConsumer(queue);
consumer.setMessageListener(new MessageListener() {
    public void onMessage(Message message) {
        // Called when message arrives
    }
});
```

### JMS Message Structure

Every JMS message has three parts:

### 1. Headers (Required by JMS)

```java
message.getJMSMessageID();      // Unique ID: "ID:broker-12345"
message.getJMSTimestamp();      // When sent: 1704067200000
message.getJMSDestination();    // Where sent: "appointment.queue"
message.getJMSRedelivered();    // Redelivered? true/false
message.getJMSExpiration();     // When expires: 0 (never)
message.getJMSPriority();       // Priority: 0-9 (4 = default)
message.getJMSCorrelationID();  // Links related messages
message.getJMSReplyTo();        // Response destination
```

### 2. Properties (Custom Key-Value Pairs)

```java
// String properties
message.setStringProperty("orderType", "URGENT");
message.setStringProperty("customerId", "C12345");

// Other types
message.setIntProperty("priority", 5);
message.setBooleanProperty("isPaid", true);
message.setLongProperty("orderId", 987654321L);

// Reading properties
String orderType = message.getStringProperty("orderType");
```

**Use Case:** Filtering with selectors
```java
// Consumer only receives URGENT orders
String selector = "orderType = 'URGENT'";
MessageConsumer consumer = session.createConsumer(queue, selector);
```

### 3. Body (Message Payload)

JMS defines **5 message types:**

**1. TextMessage** - String content
```java
TextMessage msg = session.createTextMessage();
msg.setText("{\"appointmentId\": 123, \"patientName\": \"John\"}");
// Commonly used for JSON
```

**2. ObjectMessage** - Serializable Java object
```java
Appointment appointment = new Appointment(...);
ObjectMessage msg = session.createObjectMessage(appointment);
// ⚠️ Requires object to implement Serializable
```

**3. BytesMessage** - Raw bytes
```java
BytesMessage msg = session.createBytesMessage();
msg.writeBytes(imageBytes);
// Use for binary data (images, PDFs)
```

**4. MapMessage** - Key-value pairs
```java
MapMessage msg = session.createMapMessage();
msg.setString("patientName", "John Doe");
msg.setInt("appointmentId", 123);
msg.setLong("timestamp", System.currentTimeMillis());
// Useful for simple structured data
```

**5. StreamMessage** - Sequential primitive values
```java
StreamMessage msg = session.createStreamMessage();
msg.writeString("John Doe");
msg.writeInt(123);
msg.writeDouble(99.50);
// Rarely used; prefer JSON with TextMessage
```

### Checkpoint Question 1:
**Scenario:** You're sending appointment data between services. Which message type should you use?

**Answer:**

**Option A: ObjectMessage** ❌ Avoid
```java
ObjectMessage msg = session.createObjectMessage(appointment);
// Problems:
// 1. Requires Serializable (couples sender/receiver)
// 2. Java-only (can't consume from Python/Node.js)
// 3. Version incompatibility issues
```

**Option B: TextMessage with JSON** ✓ Best Practice
```java
String json = objectMapper.writeValueAsString(appointment);
TextMessage msg = session.createTextMessage(json);
// Benefits:
// 1. Platform-independent (any language can read JSON)
// 2. Human-readable (easy debugging)
// 3. No Serializable requirement
// 4. Version-tolerant (can ignore unknown fields)
```

**Modern Practice:** Always use **TextMessage with JSON**, never ObjectMessage.

### Complete JMS Workflow (Without Spring)

```java
// 1. Create ConnectionFactory
ConnectionFactory factory = new ActiveMQConnectionFactory("tcp://localhost:61616");

// 2. Create Connection
Connection connection = factory.createConnection();
connection.start();

// 3. Create Session
Session session = connection.createSession(false, Session.AUTO_ACKNOWLEDGE);

// 4. Create Destination
Queue queue = session.createQueue("appointment.sms.queue");

// === SENDING ===
// 5. Create Producer
MessageProducer producer = session.createProducer(queue);

// 6. Create Message
TextMessage message = session.createTextMessage();
message.setText("{\"appointmentId\": 123}");
message.setStringProperty("priority", "HIGH");

// 7. Send Message
producer.send(message);

// === RECEIVING ===
// 8. Create Consumer
MessageConsumer consumer = session.createConsumer(queue);

// 9. Receive Message
Message received = consumer.receive();  // Blocks
if (received instanceof TextMessage) {
    String text = ((TextMessage) received).getText();
    System.out.println("Received: " + text);
}

// 10. Cleanup
consumer.close();
producer.close();
session.close();
connection.close();
```

**Problem:** Too much boilerplate! 10 steps for simple send/receive.

**Spring's Solution:** JmsTemplate reduces this to 1 line!

### Checkpoint Question 2:
**Scenario:** Your application crashes after receiving a message but before processing it. What happens with AUTO_ACKNOWLEDGE vs CLIENT_ACKNOWLEDGE?

**Answer:**

**AUTO_ACKNOWLEDGE:**
```java
Session session = connection.createSession(false, Session.AUTO_ACKNOWLEDGE);
MessageConsumer consumer = session.createConsumer(queue);

Message msg = consumer.receive();
// Message acknowledged IMMEDIATELY after receive()

processAppointment(msg);  // Crash here!
// Message is LOST! Already acknowledged before processing.
```

**CLIENT_ACKNOWLEDGE:**
```java
Session session = connection.createSession(false, Session.CLIENT_ACKNOWLEDGE);
MessageConsumer consumer = session.createConsumer(queue);

Message msg = consumer.receive();
// Message NOT yet acknowledged

try {
    processAppointment(msg);
    msg.acknowledge();  // Acknowledge only after success
} catch (Exception e) {
    // Crash here!
    // Message NOT acknowledged, will be REDELIVERED
}
```

**Spring Default:** Spring's `@JmsListener` uses **transactional acknowledgment** - acknowledges only if method completes without exception.

### Checkpoint Question 3:
**Scenario:** Why can't you share a Session across multiple threads?

**Answer:**

JMS Sessions are **NOT thread-safe**:

```java
// WRONG: Multiple threads using same session
Session session = connection.createSession(false, Session.AUTO_ACKNOWLEDGE);

Thread thread1 = new Thread(() -> {
    MessageProducer producer = session.createProducer(queue);
    producer.send(session.createTextMessage("Message 1"));
});

Thread thread2 = new Thread(() -> {
    MessageProducer producer = session.createProducer(queue);
    producer.send(session.createTextMessage("Message 2"));
});

thread1.start();
thread2.start();
// Result: RACE CONDITIONS, CORRUPTED MESSAGES, EXCEPTIONS!
```

**Solution:** Each thread gets its own Session:

```java
// CORRECT: Session per thread
Connection connection = connectionFactory.createConnection();

Thread thread1 = new Thread(() -> {
    Session session1 = connection.createSession(false, Session.AUTO_ACKNOWLEDGE);
    MessageProducer producer = session1.createProducer(queue);
    producer.send(session1.createTextMessage("Message 1"));
});

Thread thread2 = new Thread(() -> {
    Session session2 = connection.createSession(false, Session.AUTO_ACKNOWLEDGE);
    MessageProducer producer = session2.createProducer(queue);
    producer.send(session2.createTextMessage("Message 2"));
});
```

**Spring's Solution:** Spring manages thread safety automatically with connection pooling and session management.

---

## Step 4: Spring JMS - JmsTemplate & Configuration

### Why Spring JMS?

Raw JMS requires 10+ lines of boilerplate for simple operations:
- Create ConnectionFactory, Connection, Session
- Handle exceptions
- Close resources in finally blocks
- Manage thread safety

**Spring's Solution:** Reduce to 1 line with JmsTemplate!

```java
// Without Spring: 15 lines
ConnectionFactory factory = new ActiveMQConnectionFactory("tcp://localhost:61616");
Connection connection = factory.createConnection();
connection.start();
Session session = connection.createSession(false, Session.AUTO_ACKNOWLEDGE);
Queue queue = session.createQueue("appointment.sms");
MessageProducer producer = session.createProducer(queue);
TextMessage message = session.createTextMessage("{\"id\": 123}");
producer.send(message);
producer.close();
session.close();
connection.close();

// With Spring: 1 line
jmsTemplate.convertAndSend("appointment.sms", appointment);
```

### Setting Up Spring JMS

### Step 1: Add Dependency

**For Artemis (Recommended):**
```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-artemis</artifactId>
</dependency>
```

**For ActiveMQ 5.x (Legacy):**
```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-activemq</artifactId>
</dependency>
```

### Step 2: Configure Broker Connection

**Artemis Configuration (application.yml):**
```yaml
spring:
  artemis:
    mode: native  # or 'embedded' for testing
    host: localhost
    port: 61616
    user: admin
    password: admin
    
  jms:
    template:
      default-destination: appointment.sms.queue
      receive-timeout: 5000  # 5 seconds
```

**ActiveMQ Configuration:**
```yaml
spring:
  activemq:
    broker-url: tcp://localhost:61616
    user: admin
    password: admin
    in-memory: false  # Important! Use external broker
    
  jms:
    template:
      default-destination: appointment.sms.queue
```

### Installing Artemis Locally

**Option 1: Docker (Easiest)**
```powershell
docker run -d \
  --name artemis \
  -p 61616:61616 \
  -p 8161:8161 \
  -e ARTEMIS_USERNAME=admin \
  -e ARTEMIS_PASSWORD=admin \
  apache/activemq-artemis:latest
```

**Access Console:** http://localhost:8161/console (admin/admin)

**Option 2: Download Binary**
1. Download from https://activemq.apache.org/components/artemis/
2. Extract and run:
```powershell
cd apache-artemis-2.x.x
bin\artemis create mybroker
cd mybroker
bin\artemis run
```

### Spring Boot Auto-Configuration

When you add `spring-boot-starter-artemis`, Spring Boot automatically creates:

**1. ConnectionFactory Bean**
```java
@Bean
public ConnectionFactory connectionFactory() {
    // Artemis ConnectionFactory configured from application.yml
    return new ActiveMQConnectionFactory(
        "tcp://localhost:61616",
        "admin",
        "admin"
    );
}
```

**2. JmsTemplate Bean**
```java
@Bean
public JmsTemplate jmsTemplate(ConnectionFactory connectionFactory) {
    JmsTemplate template = new JmsTemplate(connectionFactory);
    template.setDefaultDestinationName("appointment.sms.queue");
    template.setReceiveTimeout(5000L);
    return template;
}
```

**3. JmsListenerContainerFactory**
```java
@Bean
public JmsListenerContainerFactory<?> jmsListenerContainerFactory(
    ConnectionFactory connectionFactory) {
    DefaultJmsListenerContainerFactory factory = 
        new DefaultJmsListenerContainerFactory();
    factory.setConnectionFactory(connectionFactory);
    factory.setConcurrency("3-10");  // 3 min, 10 max consumers
    return factory;
}
```

**You don't write this code!** Spring Boot creates it automatically.

### Injecting JmsTemplate

```java
@Service
public class AppointmentMessagingService {
    
    private final JmsTemplate jmsTemplate;
    
    // Constructor injection (preferred)
    public AppointmentMessagingService(JmsTemplate jmsTemplate) {
        this.jmsTemplate = jmsTemplate;
    }
    
    public void sendSmsNotification(Appointment appointment) {
        jmsTemplate.convertAndSend("appointment.sms.queue", appointment);
    }
}
```

### Custom Configuration (Advanced)

If you need custom configuration, create a `@Configuration` class:

```java
@Configuration
@EnableJms  // Enables @JmsListener support
public class JmsConfig {
    
    @Bean
    public MessageConverter jacksonJmsMessageConverter() {
        MappingJackson2MessageConverter converter = 
            new MappingJackson2MessageConverter();
        converter.setTargetType(MessageType.TEXT);
        converter.setTypeIdPropertyName("_type");
        return converter;
    }
    
    @Bean
    public JmsListenerContainerFactory<?> customFactory(
        ConnectionFactory connectionFactory,
        MessageConverter messageConverter) {
        
        DefaultJmsListenerContainerFactory factory = 
            new DefaultJmsListenerContainerFactory();
        factory.setConnectionFactory(connectionFactory);
        factory.setMessageConverter(messageConverter);
        factory.setConcurrency("5-10");
        factory.setSessionAcknowledgeMode(Session.CLIENT_ACKNOWLEDGE);
        return factory;
    }
}
```

### Defining Destinations as Beans

Instead of hardcoding queue names, define them as beans:

```java
@Configuration
public class JmsDestinationConfig {
    
    @Bean
    public Queue smsQueue() {
        return new ActiveMQQueue("appointment.sms.queue");
    }
    
    @Bean
    public Queue emailQueue() {
        return new ActiveMQQueue("appointment.email.queue");
    }
    
    @Bean
    public Topic appointmentTopic() {
        return new ActiveMQTopic("appointment.created.topic");
    }
}
```

**Usage:**
```java
@Service
public class AppointmentMessagingService {
    
    private final JmsTemplate jmsTemplate;
    private final Queue smsQueue;
    
    public AppointmentMessagingService(JmsTemplate jmsTemplate, 
                                       Queue smsQueue) {
        this.jmsTemplate = jmsTemplate;
        this.smsQueue = smsQueue;
    }
    
    public void sendSmsNotification(Appointment appointment) {
        jmsTemplate.convertAndSend(smsQueue, appointment);
    }
}
```

### Checkpoint Question 1:
**Scenario:** You're developing locally with an embedded Artemis broker, but production uses an external broker at `artemis.hospital.com:61617`. How do you configure this?

**Answer:**

Use **Spring Profiles**:

**application.yml (default - development):**
```yaml
spring:
  artemis:
    mode: embedded  # Local embedded broker
    
  jms:
    template:
      default-destination: appointment.queue
```

**application-prod.yml (production):**
```yaml
spring:
  artemis:
    mode: native
    host: artemis.hospital.com
    port: 61617
    user: ${ARTEMIS_USER}  # From environment variable
    password: ${ARTEMIS_PASSWORD}
    
  jms:
    template:
      default-destination: appointment.queue
```

**Run with profile:**
```powershell
# Development
java -jar app.jar

# Production
java -jar app.jar --spring.profiles.active=prod
```

### Checkpoint Question 2:
**Scenario:** Your JmsTemplate is throwing "MessageConverter not found" for your custom `Appointment` class. What's wrong?

**Answer:**

By default, Spring uses **SimpleMessageConverter** which only handles:
- `String` → `TextMessage`
- `byte[]` → `BytesMessage`
- `Map` → `MapMessage`
- `Serializable` → `ObjectMessage`

**Problem:** Your `Appointment` class doesn't implement `Serializable` (and shouldn't!).

**Solution:** Configure JSON message converter:

```java
@Configuration
public class JmsConfig {
    
    @Bean
    public MessageConverter jacksonJmsMessageConverter() {
        MappingJackson2MessageConverter converter = 
            new MappingJackson2MessageConverter();
        converter.setTargetType(MessageType.TEXT);  // Use TextMessage
        converter.setTypeIdPropertyName("_type");
        return converter;
    }
}
```

Now `Appointment` is serialized to JSON automatically:
```java
jmsTemplate.convertAndSend("appointment.queue", appointment);
// Sends: TextMessage with JSON body
// {"appointmentId": 123, "patientName": "John", ...}
```

### Checkpoint Question 3:
**Scenario:** You have multiple message brokers (Artemis for orders, ActiveMQ for notifications). How do you configure multiple JmsTemplates?

**Answer:**

Create multiple `JmsTemplate` beans with different `ConnectionFactory`:

```java
@Configuration
public class MultibrokerJmsConfig {
    
    // Artemis for orders
    @Bean
    @Primary
    public ConnectionFactory artemisConnectionFactory() {
        return new ActiveMQConnectionFactory(
            "tcp://artemis.local:61616", "admin", "admin"
        );
    }
    
    @Bean
    @Primary
    public JmsTemplate artemisJmsTemplate(
        @Qualifier("artemisConnectionFactory") ConnectionFactory cf) {
        return new JmsTemplate(cf);
    }
    
    // ActiveMQ for notifications
    @Bean
    public ConnectionFactory activeMqConnectionFactory() {
        return new org.apache.activemq.ActiveMQConnectionFactory(
            "tcp://activemq.local:61616"
        );
    }
    
    @Bean
    public JmsTemplate activeMqJmsTemplate(
        @Qualifier("activeMqConnectionFactory") ConnectionFactory cf) {
        JmsTemplate template = new JmsTemplate(cf);
        template.setDefaultDestinationName("notification.queue");
        return template;
    }
}
```

**Usage with @Qualifier:**
```java
@Service
public class MessagingService {
    
    private final JmsTemplate artemisTemplate;
    private final JmsTemplate activeMqTemplate;
    
    public MessagingService(
        @Qualifier("artemisJmsTemplate") JmsTemplate artemisTemplate,
        @Qualifier("activeMqJmsTemplate") JmsTemplate activeMqTemplate) {
        this.artemisTemplate = artemisTemplate;
        this.activeMqTemplate = activeMqTemplate;
    }
    
    public void sendOrder(Order order) {
        artemisTemplate.convertAndSend("order.queue", order);
    }
    
    public void sendNotification(Notification notif) {
        activeMqTemplate.convertAndSend("notification.queue", notif);
    }
}
```

---

## Step 5: Sending Messages with JmsTemplate

### JmsTemplate Send Methods Overview

JmsTemplate offers two main method families:

**1. send()** - Send raw `Message` objects (low-level control)
**2. convertAndSend()** - Send POJOs, automatic conversion (high-level, preferred)

Each has three overloads for specifying destination:
- No destination (uses default)
- Destination name as String
- Destination object

### Method 1: send() with MessageCreator

**Signature:**
```java
void send(MessageCreator messageCreator)
void send(String destinationName, MessageCreator messageCreator)
void send(Destination destination, MessageCreator messageCreator)
```

**Use Case:** When you need fine-grained control over the Message (headers, properties).

**Example with Anonymous Inner Class:**
```java
@Service
public class AppointmentMessagingService {
    
    private final JmsTemplate jmsTemplate;
    
    public AppointmentMessagingService(JmsTemplate jmsTemplate) {
        this.jmsTemplate = jmsTemplate;
    }
    
    public void sendAppointment(Appointment appointment) {
        jmsTemplate.send("appointment.sms.queue", new MessageCreator() {
            @Override
            public Message createMessage(Session session) throws JMSException {
                TextMessage message = session.createTextMessage();
                message.setText(toJson(appointment));
                message.setStringProperty("priority", "HIGH");
                message.setStringProperty("patientId", appointment.getPatientId());
                return message;
            }
        });
    }
    
    private String toJson(Appointment appointment) {
        // Convert to JSON
    }
}
```

**Example with Lambda (Cleaner):**
```java
public void sendAppointment(Appointment appointment) {
    jmsTemplate.send("appointment.sms.queue", session -> {
        TextMessage message = session.createTextMessage(toJson(appointment));
        message.setStringProperty("priority", "HIGH");
        message.setStringProperty("patientId", appointment.getPatientId());
        return message;
    });
}
```

**With Destination Bean:**
```java
@Service
public class AppointmentMessagingService {
    
    private final JmsTemplate jmsTemplate;
    private final Queue smsQueue;
    
    public AppointmentMessagingService(JmsTemplate jmsTemplate, Queue smsQueue) {
        this.jmsTemplate = jmsTemplate;
        this.smsQueue = smsQueue;
    }
    
    public void sendAppointment(Appointment appointment) {
        jmsTemplate.send(smsQueue, session -> {
            TextMessage message = session.createTextMessage(toJson(appointment));
            message.setStringProperty("priority", "HIGH");
            return message;
        });
    }
}
```

### Method 2: convertAndSend() (Recommended)

**Signature:**
```java
void convertAndSend(Object message)
void convertAndSend(String destinationName, Object message)
void convertAndSend(Destination destination, Object message)
```

**Benefits:**
- No manual Message creation
- Automatic serialization (using MessageConverter)
- Less boilerplate

**Simple Example:**
```java
@Service
public class AppointmentMessagingService {
    
    private final JmsTemplate jmsTemplate;
    
    public AppointmentMessagingService(JmsTemplate jmsTemplate) {
        this.jmsTemplate = jmsTemplate;
    }
    
    public void sendAppointment(Appointment appointment) {
        jmsTemplate.convertAndSend("appointment.sms.queue", appointment);
        // That's it! Appointment converted to JSON automatically
    }
}
```

**Using Default Destination:**
```yaml
# application.yml
spring:
  jms:
    template:
      default-destination: appointment.sms.queue
```

```java
public void sendAppointment(Appointment appointment) {
    jmsTemplate.convertAndSend(appointment);  // Uses default destination
}
```

### Method 3: convertAndSend() with MessagePostProcessor

**Signature:**
```java
void convertAndSend(Object message, MessagePostProcessor postProcessor)
void convertAndSend(String destinationName, Object message, MessagePostProcessor postProcessor)
void convertAndSend(Destination destination, Object message, MessagePostProcessor postProcessor)
```

**Use Case:** Modify message **after** conversion but **before** sending (add headers, set properties).

**Example with Anonymous Inner Class:**
```java
public void sendUrgentAppointment(Appointment appointment) {
    jmsTemplate.convertAndSend(
        "appointment.sms.queue",
        appointment,
        new MessagePostProcessor() {
            @Override
            public Message postProcessMessage(Message message) throws JMSException {
                message.setJMSPriority(9);  // Highest priority
                message.setStringProperty("urgent", "true");
                message.setStringProperty("source", "WEB");
                return message;
            }
        }
    );
}
```

**Example with Lambda (Cleaner):**
```java
public void sendUrgentAppointment(Appointment appointment) {
    jmsTemplate.convertAndSend("appointment.sms.queue", appointment, message -> {
        message.setJMSPriority(9);
        message.setStringProperty("urgent", "true");
        message.setStringProperty("source", "WEB");
        return message;
    });
}
```

**Reusable MessagePostProcessor:**
```java
@Component
public class MessageEnricher {
    
    public Message addSourceHeader(Message message) throws JMSException {
        message.setStringProperty("source", "WEB");
        message.setLongProperty("timestamp", System.currentTimeMillis());
        return message;
    }
}

@Service
public class AppointmentMessagingService {
    
    private final JmsTemplate jmsTemplate;
    private final MessageEnricher enricher;
    
    public AppointmentMessagingService(JmsTemplate jmsTemplate, 
                                       MessageEnricher enricher) {
        this.jmsTemplate = jmsTemplate;
        this.enricher = enricher;
    }
    
    public void sendAppointment(Appointment appointment) {
        jmsTemplate.convertAndSend(
            "appointment.sms.queue",
            appointment,
            enricher::addSourceHeader  // Method reference
        );
    }
}
```

### Configuring Message Converter

By default, JmsTemplate uses **SimpleMessageConverter**:
- `String` → `TextMessage`
- `Serializable` → `ObjectMessage` (⚠️ avoid!)

**Modern Practice:** Use JSON with **MappingJackson2MessageConverter**

```java
@Configuration
public class JmsConfig {
    
    @Bean
    public MessageConverter jacksonJmsMessageConverter() {
        MappingJackson2MessageConverter converter = 
            new MappingJackson2MessageConverter();
        
        // Use TextMessage (JSON string)
        converter.setTargetType(MessageType.TEXT);
        
        // Type information in header
        converter.setTypeIdPropertyName("_type");
        
        // Custom type mappings (optional)
        Map<String, Class<?>> typeIdMappings = new HashMap<>();
        typeIdMappings.put("appointment", Appointment.class);
        typeIdMappings.put("patient", Patient.class);
        converter.setTypeIdMappings(typeIdMappings);
        
        return converter;
    }
}
```

**Why Type Mappings?**

**Without Type Mapping:**
```json
// Message header contains full class name
_type: "com.hospital.model.Appointment"

// Problem: Consumer must have EXACT same package structure
```

**With Type Mapping:**
```json
// Message header contains simple alias
_type: "appointment"

// Consumer maps "appointment" to its own class (can be different package/structure)
```

### Checkpoint Question 1:
**Scenario:** You're sending appointment reminders. Some are URGENT (same-day), others are ROUTINE (next-week). How do you prioritize?

**Answer:**

Use **JMS Priority** with MessagePostProcessor:

```java
@Service
public class AppointmentReminderService {
    
    private final JmsTemplate jmsTemplate;
    
    public void sendReminder(Appointment appointment) {
        int priority = appointment.isUrgent() ? 9 : 4;  // 9=urgent, 4=normal
        
        jmsTemplate.convertAndSend(
            "appointment.reminder.queue",
            appointment,
            message -> {
                message.setJMSPriority(priority);
                message.setStringProperty("type", 
                    appointment.isUrgent() ? "URGENT" : "ROUTINE");
                return message;
            }
        );
    }
}
```

**Broker Configuration (Artemis):**
```xml
<!-- broker.xml -->
<address-setting match="appointment.reminder.queue">
    <redelivery-delay>1000</redelivery-delay>
    <max-delivery-attempts>3</max-delivery-attempts>
    <!-- Enable priority handling -->
    <max-size-bytes>10485760</max-size-bytes>
</address-setting>
```

Urgent messages are delivered before routine ones in the queue.

### Checkpoint Question 2:
**Scenario:** Consumer reports receiving wrong object type. You're sending `Appointment` but receiver gets `LinkedHashMap`. Why?

**Answer:**

**Problem:** Type information lost during deserialization.

**Without Type Header:**
```java
// Sender
jmsTemplate.convertAndSend("appointment.queue", appointment);
// JSON sent: {"id": 123, "patientName": "John"}
// No _type header

// Receiver
@JmsListener(destination = "appointment.queue")
public void handle(Appointment appointment) {  // Expects Appointment
    // Receives LinkedHashMap instead!
}
```

**Solution:** Configure MessageConverter with type ID:

```java
@Bean
public MessageConverter jacksonJmsMessageConverter() {
    MappingJackson2MessageConverter converter = 
        new MappingJackson2MessageConverter();
    converter.setTargetType(MessageType.TEXT);
    
    // THIS IS CRUCIAL
    converter.setTypeIdPropertyName("_type");
    
    // Optional: Use simple aliases instead of full class names
    Map<String, Class<?>> typeIdMappings = new HashMap<>();
    typeIdMappings.put("appointment", Appointment.class);
    converter.setTypeIdMappings(typeIdMappings);
    
    return converter;
}
```

Now message includes type information:
```json
// Message headers
_type: "appointment"  // or full class name if no mapping

// Receiver correctly deserializes to Appointment object
```

### Checkpoint Question 3:
**Scenario:** You need to send appointment data to both SMS queue and Email queue. Should you call `convertAndSend()` twice?

**Answer:**

**Option A: Call Twice (Simple but Inefficient)**
```java
public void sendAppointmentNotification(Appointment appointment) {
    jmsTemplate.convertAndSend("appointment.sms.queue", appointment);
    jmsTemplate.convertAndSend("appointment.email.queue", appointment);
    // Works, but serializes appointment TWICE
}
```

**Option B: Use Topic (Better for Broadcasting)**
```java
public void sendAppointmentNotification(Appointment appointment) {
    // Send once to topic
    jmsTemplate.convertAndSend("appointment.created.topic", appointment);
}

// SMS service subscribes to topic
@JmsListener(destination = "appointment.created.topic", 
             subscription = "sms-subscription",
             containerFactory = "topicListenerFactory")
public void handleSmsNotification(Appointment appointment) {
    sendSms(appointment);
}

// Email service subscribes to topic
@JmsListener(destination = "appointment.created.topic",
             subscription = "email-subscription",
             containerFactory = "topicListenerFactory")
public void handleEmailNotification(Appointment appointment) {
    sendEmail(appointment);
}
```

**Topic Configuration:**
```java
@Bean
public JmsListenerContainerFactory<?> topicListenerFactory(
    ConnectionFactory connectionFactory) {
    DefaultJmsListenerContainerFactory factory = 
        new DefaultJmsListenerContainerFactory();
    factory.setConnectionFactory(connectionFactory);
    factory.setPubSubDomain(true);  // TOPIC mode
    return factory;
}
```

Use **Topic** when multiple consumers need the same message independently.

---

## Step 6: Receiving JMS Messages - Pull vs Push Models

### Two Ways to Receive Messages

**Pull Model (Synchronous):**
- Application actively **requests** messages
- Uses `receive()` or `receiveAndConvert()`
- Thread **blocks** until message arrives (or timeout)
- **Use case:** On-demand processing, batch jobs

**Push Model (Asynchronous):**
- Messages **pushed** to listener when available
- Uses `@JmsListener` annotation
- Non-blocking, event-driven
- **Use case:** Real-time processing, high-throughput

### Method 1: Pull Model with receive()

**JmsTemplate Receive Methods:**
```java
// Receive raw Message
Message receive() throws JmsException;
Message receive(String destinationName) throws JmsException;
Message receive(Destination destination) throws JmsException;

// Receive and convert to object
Object receiveAndConvert() throws JmsException;
Object receiveAndConvert(String destinationName) throws JmsException;
Object receiveAndConvert(Destination destination) throws JmsException;
```

**Example: Receiving with receive():**

```java
@Service
public class AppointmentReceiver {
    
    private final JmsTemplate jmsTemplate;
    private final MessageConverter converter;
    
    public AppointmentReceiver(JmsTemplate jmsTemplate) {
        this.jmsTemplate = jmsTemplate;
        this.converter = jmsTemplate.getMessageConverter();
    }
    
    public Appointment receiveAppointment() {
        Message message = jmsTemplate.receive("appointment.sms.queue");
        
        if (message == null) {
            return null;  // No message available
        }
        
        try {
            return (Appointment) converter.fromMessage(message);
        } catch (JMSException e) {
            throw new RuntimeException("Failed to convert message", e);
        }
    }
}
```

**Blocking Behavior:**
```java
// receive() with default timeout (0 = return immediately)
Message msg = jmsTemplate.receive("appointment.queue");
// Returns immediately, msg could be null

// receive() with custom timeout
jmsTemplate.setReceiveTimeout(30000);  // 30 seconds
Message msg = jmsTemplate.receive("appointment.queue");
// Blocks up to 30 seconds, then returns (possibly null)
```

**Configuration via Properties:**
```yaml
spring:
  jms:
    template:
      receive-timeout: 30000  # 30 seconds
```

### Method 2: Pull Model with receiveAndConvert() (Simpler)

```java
@Service
public class AppointmentReceiver {
    
    private final JmsTemplate jmsTemplate;
    
    public AppointmentReceiver(JmsTemplate jmsTemplate) {
        this.jmsTemplate = jmsTemplate;
    }
    
    public Appointment receiveAppointment() {
        // Automatic conversion!
        return (Appointment) jmsTemplate.receiveAndConvert("appointment.sms.queue");
    }
}
```

**Type-Safe Version with ParameterizedTypeReference:**

```java
public Appointment receiveAppointment() {
    return jmsTemplate.receiveAndConvert(
        "appointment.sms.queue",
        new ParameterizedTypeReference<Appointment>() {}
    );
    // No casting needed!
}
```

**Requirement:** Message converter must implement `SmartMessageConverter` (e.g., `Jackson2JsonMessageConverter`).

### Using the Pull Receiver in a Controller

```java
@RestController
@RequestMapping("/api/admin")
public class AdminController {
    
    private final AppointmentReceiver receiver;
    
    public AdminController(AppointmentReceiver receiver) {
        this.receiver = receiver;
    }
    
    @GetMapping("/pull-appointment")
    public ResponseEntity<Appointment> pullNextAppointment() {
        Appointment appointment = receiver.receiveAppointment();
        
        if (appointment == null) {
            return ResponseEntity.noContent().build();  // 204 No Content
        }
        
        return ResponseEntity.ok(appointment);  // 200 OK
    }
}
```

**Use Case:** Manual processing dashboard where admin clicks "Get Next Appointment" button.

### Checkpoint Question 1:
**Scenario:** You set `receive-timeout` to 60 seconds. What happens if no messages arrive in that time?

**Answer:**

```java
jmsTemplate.setReceiveTimeout(60000);  // 60 seconds
Appointment appointment = (Appointment) jmsTemplate
    .receiveAndConvert("appointment.queue");

// After 60 seconds of waiting:
appointment == null  // Returns null, NOT an exception!
```

**Your code must handle null:**

```java
public Appointment receiveAppointment() {
    Appointment appointment = (Appointment) jmsTemplate
        .receiveAndConvert("appointment.queue");
    
    if (appointment == null) {
        throw new NoAppointmentAvailableException("Queue is empty");
    }
    
    return appointment;
}
```

**Alternative: Loop until message arrives:**

```java
public Appointment receiveAppointmentBlocking() {
    while (true) {
        Appointment appointment = (Appointment) jmsTemplate
            .receiveAndConvert("appointment.queue");
        
        if (appointment != null) {
            return appointment;
        }
        
        // Brief pause before retry
        Thread.sleep(1000);
    }
}
```

### Method 3: Push Model with @JmsListener (Recommended)

**Message-Driven POJO:**

```java
@Component
public class AppointmentListener {
    
    private final SmsService smsService;
    
    public AppointmentListener(SmsService smsService) {
        this.smsService = smsService;
    }
    
    @JmsListener(destination = "appointment.sms.queue")
    public void handleAppointment(Appointment appointment) {
        System.out.println("Received appointment: " + appointment.getId());
        smsService.sendSms(appointment);
    }
}
```

**Key Features:**
- **No manual receive() call** - method invoked automatically
- **Automatic conversion** - receives domain object, not Message
- **Concurrent processing** - multiple listeners can process in parallel
- **Exception handling** - failed messages redelivered (configurable)

### @JmsListener Advanced Configuration

**1. Multiple Destinations:**
```java
@JmsListener(destination = "appointment.sms.queue")
public void handleSms(Appointment appointment) {
    sendSms(appointment);
}

@JmsListener(destination = "appointment.email.queue")
public void handleEmail(Appointment appointment) {
    sendEmail(appointment);
}
```

**2. Concurrency Control:**
```java
@JmsListener(
    destination = "appointment.sms.queue",
    concurrency = "3-10"  // Min 3, max 10 concurrent listeners
)
public void handleAppointment(Appointment appointment) {
    // Process in parallel with up to 10 threads
}
```

**3. Message Selectors (Filtering):**
```java
@JmsListener(
    destination = "appointment.queue",
    selector = "priority = 'HIGH'"  // Only receive HIGH priority messages
)
public void handleUrgentAppointment(Appointment appointment) {
    // Only processes messages with property priority='HIGH'
}

@JmsListener(
    destination = "appointment.queue",
    selector = "priority = 'NORMAL'"
)
public void handleNormalAppointment(Appointment appointment) {
    // Only processes messages with property priority='NORMAL'
}
```

**4. Accessing Message Metadata:**
```java
@JmsListener(destination = "appointment.sms.queue")
public void handleAppointment(
        Appointment appointment,
        @Header("JMSMessageID") String messageId,
        @Header("JMSTimestamp") long timestamp,
        @Header("priority") String priority) {
    
    log.info("Message ID: {}, Timestamp: {}, Priority: {}",
        messageId, timestamp, priority);
    
    smsService.sendSms(appointment);
}
```

**5. Accessing Full Message:**
```java
@JmsListener(destination = "appointment.sms.queue")
public void handleAppointment(Message message) throws JMSException {
    // Access headers
    String messageId = message.getJMSMessageID();
    int priority = message.getJMSPriority();
    
    // Extract payload
    if (message instanceof TextMessage textMsg) {
        String json = textMsg.getText();
        Appointment appointment = objectMapper.readValue(json, Appointment.class);
        smsService.sendSms(appointment);
    }
}
```

### Custom Listener Container Factory

**For advanced configuration:**

```java
@Configuration
@EnableJms  // Enables @JmsListener processing
public class JmsListenerConfig {
    
    @Bean
    public JmsListenerContainerFactory<?> customListenerFactory(
            ConnectionFactory connectionFactory,
            MessageConverter messageConverter) {
        
        DefaultJmsListenerContainerFactory factory = 
            new DefaultJmsListenerContainerFactory();
        
        factory.setConnectionFactory(connectionFactory);
        factory.setMessageConverter(messageConverter);
        factory.setConcurrency("5-10");  // 5 min, 10 max
        factory.setSessionAcknowledgeMode(Session.CLIENT_ACKNOWLEDGE);
        factory.setErrorHandler(t -> {
            log.error("Error in listener", t);
        });
        
        return factory;
    }
}
```

**Using custom factory:**

```java
@JmsListener(
    destination = "appointment.sms.queue",
    containerFactory = "customListenerFactory"
)
public void handleAppointment(Appointment appointment) {
    smsService.sendSms(appointment);
}
```

### Acknowledgment Modes

**AUTO_ACKNOWLEDGE (Default):**
```java
@JmsListener(destination = "appointment.queue")
public void handle(Appointment appointment) {
    // Message acknowledged BEFORE this method executes
    throw new RuntimeException("Oops!");
    // Message LOST! Not redelivered.
}
```

**CLIENT_ACKNOWLEDGE:**
```java
@Bean
public JmsListenerContainerFactory<?> clientAckFactory(ConnectionFactory cf) {
    DefaultJmsListenerContainerFactory factory = 
        new DefaultJmsListenerContainerFactory();
    factory.setConnectionFactory(cf);
    factory.setSessionAcknowledgeMode(Session.CLIENT_ACKNOWLEDGE);
    return factory;
}

@JmsListener(destination = "appointment.queue", 
             containerFactory = "clientAckFactory")
public void handle(Appointment appointment, Session session, Message message) 
        throws JMSException {
    try {
        processAppointment(appointment);
        message.acknowledge();  // Explicit acknowledgment
    } catch (Exception e) {
        session.recover();  // Requeue message
    }
}
```

**Spring's Default (Session-Transacted):**
```java
// Spring default behavior with @JmsListener
@JmsListener(destination = "appointment.queue")
public void handle(Appointment appointment) {
    processAppointment(appointment);
    // If method completes successfully → acknowledged
    // If exception thrown → message redelivered
}
```

### Checkpoint Question 2:
**Scenario:** Your @JmsListener processes 100 messages/second, but processing each message takes 2 seconds. What happens?

**Answer:**

**Problem: Message Backlog**

```java
// Single listener thread
@JmsListener(destination = "appointment.queue")
public void handle(Appointment appointment) {
    Thread.sleep(2000);  // 2 seconds processing
    // Throughput: 0.5 messages/second (1 message every 2 seconds)
}

// Messages arrive: 100/second
// Messages processed: 0.5/second
// Queue grows: 99.5 messages/second accumulate!
```

**Solution 1: Increase Concurrency**

```java
@JmsListener(
    destination = "appointment.queue",
    concurrency = "10-50"  // 10 min, 50 max threads
)
public void handle(Appointment appointment) {
    Thread.sleep(2000);  // Still 2 seconds
    // With 50 threads: 25 messages/second (50 threads / 2 sec)
    // Still not enough for 100/sec!
}
```

**Solution 2: Optimize Processing**

```java
@JmsListener(destination = "appointment.queue", concurrency = "20-50")
public void handle(Appointment appointment) {
    // Async processing - don't block listener thread
    CompletableFuture.runAsync(() -> {
        processAppointment(appointment);  // Offload to thread pool
    });
    // Listener returns immediately, can process next message
}
```

**Solution 3: Multiple Consumer Instances**

Deploy multiple instances of your application:
```
Instance 1: 10-50 concurrent listeners
Instance 2: 10-50 concurrent listeners  
Instance 3: 10-50 concurrent listeners
Total: 150 concurrent consumers → 75 messages/second capacity
```

### Checkpoint Question 3:
**Scenario:** Why would you choose Pull model over Push model when Push seems more efficient?

**Answer:**

**When Pull is Better:**

**1. Rate Limiting / Backpressure**
```java
// Pull: Control consumption rate
@Scheduled(fixedDelay = 5000)  // Process one message every 5 seconds
public void processControlled() {
    Appointment appointment = (Appointment) jmsTemplate
        .receiveAndConvert("appointment.queue");
    
    if (appointment != null) {
        // Slow external API call
        externalSystem.process(appointment);
    }
}

// Push: Messages flood in as fast as broker can send
@JmsListener(destination = "appointment.queue")
public void handle(Appointment appointment) {
    // If 1000 messages queued, listener tries to process all immediately
    // External API gets overwhelmed!
}
```

**2. Sequential Processing Required**
```java
// Pull: Guaranteed sequential order
public void processInOrder() {
    while (true) {
        Appointment appointment = (Appointment) jmsTemplate
            .receiveAndConvert("appointment.queue");
        
        if (appointment != null) {
            processStep1(appointment);
            processStep2(appointment);  // Must complete before next message
        }
    }
}

// Push: Multiple concurrent listeners = parallel processing = order not guaranteed
```

**3. On-Demand Processing**
```java
// Pull: Admin manually triggers processing
@PostMapping("/process-next")
public ResponseEntity<Appointment> processNext() {
    Appointment appointment = receiver.receiveAppointment();
    // Admin reviews and approves before processing next
    return ResponseEntity.ok(appointment);
}
```

**4. Batch Processing**
```java
// Pull: Collect batch before processing
@Scheduled(cron = "0 0 2 * * *")  // 2 AM daily
public void processBatch() {
    List<Appointment> batch = new ArrayList<>();
    
    for (int i = 0; i < 100; i++) {
        Appointment appointment = (Appointment) jmsTemplate
            .receiveAndConvert("appointment.queue");
        if (appointment == null) break;
        batch.add(appointment);
    }
    
    bulkProcessor.process(batch);  // Batch operation more efficient
}
```

**When Push is Better:**
- Real-time processing
- High throughput requirements
- Event-driven architecture
- Multiple concurrent consumers

---

## Step 7: RabbitMQ & AMQP Fundamentals

### What is AMQP?

**AMQP (Advanced Message Queuing Protocol)** is a **wire-level protocol** for messaging, unlike JMS which is a Java API.

**Key Differences from JMS:**

| Aspect | JMS | AMQP |
|--------|-----|------|
| **Type** | Java API specification | Wire-level protocol |
| **Platform** | Java only | Language-agnostic (Java, Python, Node.js, C#) |
| **Implementation** | ActiveMQ, Artemis, IBM MQ | RabbitMQ, Azure Service Bus, Apache Qpid |
| **Routing** | Simple (Queue/Topic) | Advanced (Exchanges, Bindings) |
| **Interoperability** | Java-to-Java only | Cross-platform (Java ↔ Python ↔ .NET) |

**Analogy:**
- **JMS** = Like JDBC (Java API for databases)
- **AMQP** = Like HTTP (protocol any language can implement)

### What is RabbitMQ?

**RabbitMQ** is the most popular implementation of AMQP:
- Written in **Erlang** (built for concurrency and fault tolerance)
- Open-source (Mozilla Public License)
- Supports multiple protocols: AMQP, MQTT, STOMP
- Enterprise features: Clustering, federation, management UI

### RabbitMQ Architecture: The AMQP Model

Unlike JMS's simple Queue/Topic model, RabbitMQ introduces **Exchanges** and **Bindings**:

```
Producer → Exchange → Binding → Queue → Consumer
```

**Core Components:**

**1. Producer:** Application that sends messages

**2. Exchange:** Routes messages to queues based on routing rules
- Receives messages from producers
- Routes to one or more queues
- Never stores messages (if no queue matches, message is dropped or sent to DLQ)

**3. Binding:** Link between Exchange and Queue with routing rules

**4. Queue:** Stores messages until consumed

**5. Consumer:** Application that receives messages

### Exchange Types Explained

### 1. Direct Exchange

**Routing:** Message routed to queue whose **binding key** exactly matches message's **routing key**.

```
Exchange: appointment.direct
├─ Binding Key: "sms" → Queue: sms.queue
├─ Binding Key: "email" → Queue: email.queue
└─ Binding Key: "push" → Queue: push.queue

Producer sends message with routing key "sms"
→ Routes to sms.queue only
```

**Use Case:** Simple routing based on message type

**Real-World Example:**
```java
// Producer
rabbitTemplate.convertAndSend(
    "appointment.direct",  // exchange
    "sms",                 // routing key
    appointment
);
// Routes ONLY to sms.queue

rabbitTemplate.convertAndSend(
    "appointment.direct",  // exchange
    "email",               // routing key
    appointment
);
// Routes ONLY to email.queue
```

### 2. Fanout Exchange

**Routing:** Broadcasts message to **ALL bound queues**, ignoring routing key.

```
Exchange: appointment.fanout
├─ Queue: sms.queue
├─ Queue: email.queue
└─ Queue: audit.queue

Producer sends message (routing key ignored)
→ Routes to ALL three queues
```

**Use Case:** Broadcasting events to multiple systems

**Real-World Example:**
```java
// Producer
rabbitTemplate.convertAndSend(
    "appointment.fanout",  // exchange
    "",                    // routing key ignored
    appointment
);
// Delivered to sms.queue, email.queue, AND audit.queue simultaneously
```

**Similar to:** JMS Topic (Pub/Sub)

### 3. Topic Exchange

**Routing:** Pattern matching with wildcards. Routing key is dot-separated words.

**Wildcards:**
- `*` = Matches exactly **one word**
- `#` = Matches **zero or more words**

```
Exchange: appointment.topic

Bindings:
├─ Pattern: "appointment.*.urgent" → urgent.queue
├─ Pattern: "appointment.#" → all.queue
└─ Pattern: "*.email.*" → email.queue

Examples:
"appointment.sms.urgent"  → urgent.queue, all.queue
"appointment.email.normal" → all.queue, email.queue
"appointment.sms.normal"  → all.queue only
```

**Use Case:** Complex routing based on multiple attributes

**Real-World Example:**
```java
// Producer sends with hierarchical routing key
rabbitTemplate.convertAndSend(
    "appointment.topic",
    "appointment.sms.urgent",  // dept.channel.priority
    appointment
);

// Consumers with pattern matching
@RabbitListener(queues = "urgent.queue")  // Bound to "appointment.*.urgent"
public void handleUrgent(Appointment appointment) {
    // Receives ALL urgent appointments (any channel)
}

@RabbitListener(queues = "sms.queue")  // Bound to "appointment.sms.*"
public void handleSms(Appointment appointment) {
    // Receives ALL SMS appointments (any priority)
}

@RabbitListener(queues = "all.queue")  // Bound to "appointment.#"
public void handleAll(Appointment appointment) {
    // Receives ALL appointments (audit log)
}
```

### 4. Headers Exchange

**Routing:** Based on **message headers** instead of routing key.

```
Exchange: appointment.headers

Bindings:
├─ Headers: {type: "sms", priority: "high"} → urgent.sms.queue
├─ Headers: {type: "email"} → email.queue
└─ Headers: {priority: "high"} → high.priority.queue

Match modes:
- "all" (AND): All headers must match
- "any" (OR): At least one header must match
```

**Use Case:** Complex routing based on multiple message properties

**Real-World Example:**
```java
// Producer sets headers
rabbitTemplate.convertAndSend(
    "appointment.headers",
    "",  // routing key ignored
    appointment,
    message -> {
        message.getMessageProperties().setHeader("type", "sms");
        message.getMessageProperties().setHeader("priority", "high");
        message.getMessageProperties().setHeader("department", "cardiology");
        return message;
    }
);

// Binding configuration
@Bean
public Binding urgentSmsBinding() {
    Map<String, Object> headers = new HashMap<>();
    headers.put("type", "sms");
    headers.put("priority", "high");
    headers.put("x-match", "all");  // All headers must match
    
    return BindingBuilder.bind(urgentSmsQueue())
        .to(headersExchange())
        .whereAll(headers).match();
}
```

### 5. Default Exchange

**Special exchange** created automatically by RabbitMQ:
- Name: `""` (empty string)
- Type: Direct
- **Pre-bound to all queues** with queue name as routing key

```
Default Exchange (implicit)
├─ Binding: "sms.queue" → sms.queue
├─ Binding: "email.queue" → email.queue
└─ Binding: "audit.queue" → audit.queue
```

**Use Case:** Simple send to queue by name (JMS-like behavior)

```java
// Send directly to queue without declaring exchange
rabbitTemplate.convertAndSend("sms.queue", appointment);
// Uses default exchange implicitly
```

### 6. Dead Letter Exchange (DLX)

**Purpose:** Handles messages that can't be delivered or processed.

**Messages sent to DLX when:**
- Message rejected by consumer
- Message TTL expires
- Queue length limit exceeded

```
Normal Queue → [Processing fails] → Dead Letter Exchange → Dead Letter Queue
```

**Configuration:**
```java
@Bean
public Queue appointmentQueue() {
    return QueueBuilder.durable("appointment.queue")
        .deadLetterExchange("dlx.exchange")
        .deadLetterRoutingKey("dead.appointment")
        .ttl(300000)  // 5 minutes message TTL
        .build();
}

@Bean
public Queue deadLetterQueue() {
    return new Queue("dead.letter.queue", true);
}

@Bean
public DirectExchange deadLetterExchange() {
    return new DirectExchange("dlx.exchange");
}

@Bean
public Binding dlxBinding() {
    return BindingBuilder.bind(deadLetterQueue())
        .to(deadLetterExchange())
        .with("dead.appointment");
}
```

### Checkpoint Question 1:
**Scenario:** You want to send appointment notifications to SMS, Email, and Push notification services. Each service has its own queue. Should you use Direct, Fanout, or Topic exchange?

**Answer:**

**Option A: Direct Exchange ❌**
```java
// Problem: Must send three separate messages
rabbitTemplate.convertAndSend("appointment.direct", "sms", appointment);
rabbitTemplate.convertAndSend("appointment.direct", "email", appointment);
rabbitTemplate.convertAndSend("appointment.direct", "push", appointment);
// Inefficient: Serializes appointment 3 times
```

**Option B: Fanout Exchange ✓ BEST**
```java
// Solution: Send once, delivered to all queues
rabbitTemplate.convertAndSend("appointment.fanout", "", appointment);
// Efficient: Single message, RabbitMQ handles fanout

// Configuration
@Bean
public FanoutExchange appointmentExchange() {
    return new FanoutExchange("appointment.fanout");
}

@Bean
public Binding smsBinding() {
    return BindingBuilder.bind(smsQueue()).to(appointmentExchange());
}

@Bean
public Binding emailBinding() {
    return BindingBuilder.bind(emailQueue()).to(appointmentExchange());
}

@Bean
public Binding pushBinding() {
    return BindingBuilder.bind(pushQueue()).to(appointmentExchange());
}
```

**Option C: Topic Exchange (Over-engineered for this case)**
```java
// Could work, but unnecessary complexity
rabbitTemplate.convertAndSend("appointment.topic", "appointment.#", appointment);
// Bindings with patterns, but we want ALL queues anyway
```

**Answer:** Use **Fanout Exchange** for broadcasting to all notification services.

### Checkpoint Question 2:
**Scenario:** You have appointment messages with routing keys like "cardiology.urgent.sms" and "dermatology.normal.email". How would you route all urgent messages to an urgent queue, regardless of department or channel?

**Answer:**

Use **Topic Exchange** with wildcard pattern:

```java
// Exchange
@Bean
public TopicExchange appointmentTopicExchange() {
    return new TopicExchange("appointment.topic");
}

// Urgent queue receives ALL urgent messages
@Bean
public Queue urgentQueue() {
    return new Queue("urgent.queue");
}

@Bean
public Binding urgentBinding() {
    return BindingBuilder.bind(urgentQueue())
        .to(appointmentTopicExchange())
        .with("*.urgent.*");  // * matches any word in that position
}

// Cardiology queue receives ALL cardiology messages
@Bean
public Queue cardiologyQueue() {
    return new Queue("cardiology.queue");
}

@Bean
public Binding cardiologyBinding() {
    return BindingBuilder.bind(cardiologyQueue())
        .to(appointmentTopicExchange())
        .with("cardiology.#");  // # matches zero or more words
}

// Producer
rabbitTemplate.convertAndSend(
    "appointment.topic",
    "cardiology.urgent.sms",
    appointment
);
// Routes to: urgent.queue (matches *.urgent.*) AND cardiology.queue (matches cardiology.#)
```

**Pattern Matching Examples:**

| Routing Key | Pattern: `*.urgent.*` | Pattern: `cardiology.#` | Pattern: `#.sms` |
|-------------|----------------------|------------------------|------------------|
| `cardiology.urgent.sms` | ✓ Match | ✓ Match | ✓ Match |
| `dermatology.normal.email` | ✗ No match | ✗ No match | ✗ No match |
| `cardiology.normal.email` | ✗ No match | ✓ Match | ✗ No match |
| `cardiology.urgent.email.backup` | ✗ No match | ✓ Match | ✗ No match |

### Checkpoint Question 3:
**Scenario:** A consumer crashes while processing a message. In JMS, message would be redelivered. What happens in RabbitMQ?

**Answer:**

**RabbitMQ Acknowledgment Modes:**

**1. Auto-Acknowledge (Dangerous):**
```java
@RabbitListener(queues = "appointment.queue", ackMode = "AUTO")
public void handle(Appointment appointment) {
    // Message acknowledged IMMEDIATELY upon delivery
    throw new RuntimeException("Crash!");
    // Message LOST! Not redelivered.
}
```

**2. Manual Acknowledge (Safe):**
```java
@RabbitListener(queues = "appointment.queue", ackMode = "MANUAL")
public void handle(Appointment appointment, Channel channel, 
                   @Header(AmqpHeaders.DELIVERY_TAG) long tag) 
        throws IOException {
    try {
        processAppointment(appointment);
        channel.basicAck(tag, false);  // Acknowledge success
    } catch (Exception e) {
        channel.basicNack(tag, false, true);  // Reject and requeue
        // Parameters: deliveryTag, multiple, requeue
    }
}
```

**3. Spring Default (Transaction-Based):**
```java
// Spring's default behavior
@RabbitListener(queues = "appointment.queue")
public void handle(Appointment appointment) {
    processAppointment(appointment);
    // If completes → acknowledged
    // If exception → rejected and requeued (up to retry limit)
}
```

**Redelivery with Spring:**
```yaml
spring:
  rabbitmq:
    listener:
      simple:
        retry:
          enabled: true
          max-attempts: 3
          initial-interval: 1000  # 1 second
          multiplier: 2           # Exponential backoff
          max-interval: 10000     # 10 seconds max
```

**After 3 failed attempts:**
```java
// Message sent to Dead Letter Queue if configured
@Bean
public Queue appointmentQueue() {
    return QueueBuilder.durable("appointment.queue")
        .deadLetterExchange("dlx.exchange")
        .build();
}
```

---

## Step 8: Spring AMQP - RabbitTemplate & Configuration

### Setting Up Spring AMQP

### Step 1: Add Dependency

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-amqp</artifactId>
</dependency>
```

This brings in:
- `spring-amqp` - Core AMQP abstractions
- `spring-rabbit` - RabbitMQ implementation
- `amqp-client` - RabbitMQ Java client

### Step 2: Configure Connection

**application.yml:**
```yaml
spring:
  rabbitmq:
    host: localhost
    port: 5672
    username: guest
    password: guest
    virtual-host: /
    
  # Optional: Connection pool settings
  rabbitmq:
    cache:
      connection:
        mode: channel  # or 'connection'
        size: 25       # Max cached channels
```

**Development (Local RabbitMQ):**
```yaml
spring:
  rabbitmq:
    host: localhost
    port: 5672
    username: guest
    password: guest
```

**Production:**
```yaml
spring:
  rabbitmq:
    host: rabbitmq.hospital.com
    port: 5672
    username: ${RABBITMQ_USER}
    password: ${RABBITMQ_PASSWORD}
    virtual-host: /hospital
    
    # TLS/SSL
    ssl:
      enabled: true
      algorithm: TLSv1.2
```

### Installing RabbitMQ Locally

**Option 1: Docker (Easiest)**
```powershell
docker run -d \
  --name rabbitmq \
  -p 5672:5672 \
  -p 15672:15672 \
  -e RABBITMQ_DEFAULT_USER=guest \
  -e RABBITMQ_DEFAULT_PASS=guest \
  rabbitmq:3-management
```

**Access Management Console:** http://localhost:15672 (guest/guest)

**Option 2: Download Binary**
1. Download from https://www.rabbitmq.com/download.html
2. Install Erlang (prerequisite)
3. Install RabbitMQ
4. Enable management plugin:
   ```powershell
   rabbitmq-plugins enable rabbitmq_management
   ```

### Spring Boot Auto-Configuration

When you add `spring-boot-starter-amqp`, Spring Boot automatically creates:

**1. ConnectionFactory**
```java
@Bean
public CachingConnectionFactory connectionFactory() {
    CachingConnectionFactory factory = new CachingConnectionFactory();
    factory.setHost("localhost");
    factory.setPort(5672);
    factory.setUsername("guest");
    factory.setPassword("guest");
    return factory;
}
```

**2. RabbitTemplate**
```java
@Bean
public RabbitTemplate rabbitTemplate(ConnectionFactory connectionFactory) {
    RabbitTemplate template = new RabbitTemplate(connectionFactory);
    template.setMessageConverter(jackson2JsonMessageConverter());
    return template;
}
```

**3. RabbitAdmin**
```java
@Bean
public RabbitAdmin rabbitAdmin(ConnectionFactory connectionFactory) {
    return new RabbitAdmin(connectionFactory);
}
// Automatically declares queues, exchanges, bindings defined as @Bean
```

### Declaring RabbitMQ Components

### Configuration Class Example

```java
@Configuration
public class RabbitMQConfig {
    
    // === QUEUES ===
    
    @Bean
    public Queue smsQueue() {
        return QueueBuilder.durable("appointment.sms.queue")
            .ttl(300000)  // 5 minutes message TTL
            .maxLength(10000)  // Max 10,000 messages
            .deadLetterExchange("dlx.exchange")
            .build();
    }
    
    @Bean
    public Queue emailQueue() {
        return new Queue("appointment.email.queue", true);  // durable=true
    }
    
    @Bean
    public Queue auditQueue() {
        return new Queue("appointment.audit.queue", true);
    }
    
    // === EXCHANGES ===
    
    @Bean
    public DirectExchange directExchange() {
        return new DirectExchange("appointment.direct");
    }
    
    @Bean
    public FanoutExchange fanoutExchange() {
        return new FanoutExchange("appointment.fanout");
    }
    
    @Bean
    public TopicExchange topicExchange() {
        return new TopicExchange("appointment.topic");
    }
    
    // === BINDINGS ===
    
    // Direct exchange bindings
    @Bean
    public Binding smsDirectBinding() {
        return BindingBuilder.bind(smsQueue())
            .to(directExchange())
            .with("sms");  // routing key
    }
    
    @Bean
    public Binding emailDirectBinding() {
        return BindingBuilder.bind(emailQueue())
            .to(directExchange())
            .with("email");  // routing key
    }
    
    // Fanout exchange bindings (no routing key needed)
    @Bean
    public Binding smsFanoutBinding() {
        return BindingBuilder.bind(smsQueue())
            .to(fanoutExchange());
    }
    
    @Bean
    public Binding emailFanoutBinding() {
        return BindingBuilder.bind(emailQueue())
            .to(fanoutExchange());
    }
    
    @Bean
    public Binding auditFanoutBinding() {
        return BindingBuilder.bind(auditQueue())
            .to(fanoutExchange());
    }
    
    // Topic exchange bindings (pattern matching)
    @Bean
    public Binding urgentBinding() {
        return BindingBuilder.bind(smsQueue())
            .to(topicExchange())
            .with("*.urgent.*");  // Matches: dept.urgent.channel
    }
    
    @Bean
    public Binding allAuditBinding() {
        return BindingBuilder.bind(auditQueue())
            .to(topicExchange())
            .with("#");  // Matches everything
    }
    
    // === MESSAGE CONVERTER ===
    
    @Bean
    public MessageConverter jackson2JsonMessageConverter() {
        return new Jackson2JsonMessageConverter();
    }
}
```

### Queue Builder Options

```java
@Bean
public Queue advancedQueue() {
    return QueueBuilder.durable("advanced.queue")
        // Message TTL
        .ttl(300000)  // Messages expire after 5 minutes
        
        // Queue length limit
        .maxLength(10000)  // Max 10,000 messages
        .maxLengthBytes(1048576)  // Max 1 MB total size
        
        // Message priority
        .maxPriority(10)  // Support priorities 0-10
        
        // Dead letter configuration
        .deadLetterExchange("dlx.exchange")
        .deadLetterRoutingKey("dead.advanced")
        
        // Queue expiration
        .expires(3600000)  // Queue auto-deletes after 1 hour of inactivity
        
        // Lazy queue (disk-based, lower memory)
        .lazy()
        
        // Single active consumer
        .singleActiveConsumer()
        
        .build();
}
```

### Message Converter Configuration

**Default:** `SimpleMessageConverter` (only Serializable objects)

**Modern:** `Jackson2JsonMessageConverter` (JSON)

```java
@Bean
public MessageConverter messageConverter() {
    Jackson2JsonMessageConverter converter = new Jackson2JsonMessageConverter();
    
    // Customize ObjectMapper
    ObjectMapper objectMapper = new ObjectMapper();
    objectMapper.configure(SerializationFeature.WRITE_DATES_AS_TIMESTAMPS, false);
    objectMapper.registerModule(new JavaTimeModule());
    converter.setObjectMapper(objectMapper);
    
    // Type mapping for cross-application compatibility
    converter.setClassMapper(classMapper());
    
    return converter;
}

@Bean
public DefaultClassMapper classMapper() {
    DefaultClassMapper classMapper = new DefaultClassMapper();
    Map<String, Class<?>> idClassMapping = new HashMap<>();
    idClassMapping.put("appointment", Appointment.class);
    idClassMapping.put("patient", Patient.class);
    classMapper.setIdClassMapping(idClassMapping);
    return classMapper;
}
```

### Connection Factory Customization

```java
@Bean
public ConnectionFactory connectionFactory() {
    CachingConnectionFactory factory = new CachingConnectionFactory();
    factory.setHost("localhost");
    factory.setPort(5672);
    factory.setUsername("guest");
    factory.setPassword("guest");
    
    // Connection pooling
    factory.setChannelCacheSize(25);
    factory.setConnectionCacheSize(3);
    
    // Timeouts
    factory.setConnectionTimeout(30000);  // 30 seconds
    
    // Publisher confirms (for reliability)
    factory.setPublisherConfirmType(CachingConnectionFactory.ConfirmType.CORRELATED);
    factory.setPublisherReturns(true);
    
    return factory;
}
```

### Checkpoint Question 1:
**Scenario:** You declare a Queue bean with durable=false. What happens when RabbitMQ broker restarts?

**Answer:**

```java
@Bean
public Queue temporaryQueue() {
    return new Queue("temp.queue", false);  // durable=false
}
```

**When broker restarts:**
1. **Queue is deleted** (not persisted to disk)
2. **Messages in queue are LOST**
3. **Bindings are removed**
4. **Consumers disconnected**

**Application behavior after restart:**
```java
// Spring tries to redeclare queue on startup
rabbitAdmin.declareQueue(temporaryQueue());
// Queue recreated, but old messages gone
```

**Comparison:**

| Aspect | Durable Queue | Non-Durable Queue |
|--------|---------------|-------------------|
| **Survives restart** | ✓ Yes | ✗ No |
| **Messages persist** | ✓ If messages marked persistent | ✗ All lost |
| **Use case** | Production | Testing, temporary |
| **Performance** | Slightly slower (disk writes) | Faster (memory only) |

**Production recommendation:**
```java
@Bean
public Queue productionQueue() {
    return QueueBuilder.durable("production.queue")
        .build();  // Always durable in production!
}
```

### Checkpoint Question 2:
**Scenario:** You have Queue and Exchange beans, but forgot to create a Binding. What happens when you send a message?

**Answer:**

```java
// Configuration
@Bean
public Queue myQueue() {
    return new Queue("my.queue");
}

@Bean
public DirectExchange myExchange() {
    return new DirectExchange("my.exchange");
}

// NO BINDING BEAN!

// Producer sends message
rabbitTemplate.convertAndSend("my.exchange", "my.key", appointment);
```

**What happens:**
1. **Message sent to exchange** ✓ (exchange exists)
2. **Exchange looks for matching binding** ✗ (none found)
3. **Message DROPPED** (silently lost!)
4. **No error thrown** (by default)

**Solution 1: Create Binding**
```java
@Bean
public Binding myBinding() {
    return BindingBuilder.bind(myQueue())
        .to(myExchange())
        .with("my.key");
}
```

**Solution 2: Enable Mandatory Flag (Get Notification of Dropped Messages)**
```java
@Bean
public RabbitTemplate rabbitTemplate(ConnectionFactory connectionFactory) {
    RabbitTemplate template = new RabbitTemplate(connectionFactory);
    template.setMandatory(true);  // Return unroutable messages
    
    // Set return callback
    template.setReturnsCallback(returned -> {
        log.error("Message returned: {} - {}", 
            returned.getReplyText(), 
            returned.getMessage());
        // Handle unroutable message (e.g., send to DLQ)
    });
    
    return template;
}
```

**Real-world analogy:** Mailing a letter to a building (exchange) with no apartment number listed in the directory (binding). Mail carrier (broker) can't deliver, so letter goes to lost mail.

### Checkpoint Question 3:
**Scenario:** Should you declare queues/exchanges in both producer and consumer applications?

**Answer:**

**Best Practice: Declare in BOTH**

**Why:**
1. **Idempotency:** RabbitMQ's declare operations are idempotent
   - If already exists with same settings → no-op
   - If already exists with different settings → error

2. **Startup Independence:** Either application can start first
   - Producer starts first → creates infrastructure
   - Consumer starts first → creates infrastructure

3. **Self-healing:** If queue deleted manually, recreated on app restart

**Example:**

**Producer Application:**
```java
@Configuration
public class ProducerRabbitConfig {
    @Bean
    public Queue appointmentQueue() {
        return new Queue("appointment.queue", true);
    }
    
    @Bean
    public DirectExchange appointmentExchange() {
        return new DirectExchange("appointment.exchange");
    }
    
    @Bean
    public Binding binding() {
        return BindingBuilder.bind(appointmentQueue())
            .to(appointmentExchange())
            .with("appointment");
    }
}
```

**Consumer Application:**
```java
@Configuration
public class ConsumerRabbitConfig {
    // SAME declarations
    @Bean
    public Queue appointmentQueue() {
        return new Queue("appointment.queue", true);
    }
    
    @Bean
    public DirectExchange appointmentExchange() {
        return new DirectExchange("appointment.exchange");
    }
    
    @Bean
    public Binding binding() {
        return BindingBuilder.bind(appointmentQueue())
            .to(appointmentExchange())
            .with("appointment");
    }
}
```

**Alternative: Infrastructure Management Service**
```java
// Dedicated "infrastructure" application
// Declares all queues/exchanges/bindings
// Producer/Consumer apps don't declare (assume exists)
// Used in large-scale microservices architectures
```

---

## Step 9: Sending and Receiving Messages with RabbitTemplate

### RabbitTemplate Send Methods

Similar to JmsTemplate, but with exchange and routing key parameters:

```java
// Send raw Message
void send(String exchange, String routingKey, Message message);
void send(Message message);  // Uses default exchange

// Send with conversion
void convertAndSend(String exchange, String routingKey, Object message);
void convertAndSend(Object message);  // Uses default exchange

// Send with post-processing
void convertAndSend(String exchange, String routingKey, Object message, 
                    MessagePostProcessor processor);
```

### Sending Messages - Examples

### Example 1: Simple Send to Queue (Default Exchange)

```java
@Service
public class AppointmentProducer {
    
    private final RabbitTemplate rabbitTemplate;
    
    public AppointmentProducer(RabbitTemplate rabbitTemplate) {
        this.rabbitTemplate = rabbitTemplate;
    }
    
    public void sendToQueue(Appointment appointment) {
        // Uses default exchange, routing key = queue name
        rabbitTemplate.convertAndSend("appointment.sms.queue", appointment);
    }
}
```

### Example 2: Send to Direct Exchange

```java
public void sendToDirectExchange(Appointment appointment, String notificationType) {
    rabbitTemplate.convertAndSend(
        "appointment.direct",  // exchange
        notificationType,      // routing key: "sms", "email", "push"
        appointment
    );
}

// Usage
sendToDirectExchange(appointment, "sms");    // Routes to sms.queue
sendToDirectExchange(appointment, "email");  // Routes to email.queue
```

### Example 3: Broadcast with Fanout Exchange

```java
public void broadcastAppointment(Appointment appointment) {
    rabbitTemplate.convertAndSend(
        "appointment.fanout",  // exchange
        "",                    // routing key ignored for fanout
        appointment
    );
    // Delivered to ALL bound queues (sms, email, audit)
}
```

### Example 4: Topic Exchange with Hierarchical Routing

```java
public void sendWithTopicRouting(Appointment appointment) {
    String department = appointment.getDepartment();  // "cardiology"
    String priority = appointment.isUrgent() ? "urgent" : "normal";
    String channel = "sms";
    
    String routingKey = String.format("%s.%s.%s", department, priority, channel);
    // e.g., "cardiology.urgent.sms"
    
    rabbitTemplate.convertAndSend(
        "appointment.topic",
        routingKey,
        appointment
    );
}
```

### Example 5: Adding Message Properties with MessagePostProcessor

```java
public void sendWithPriority(Appointment appointment, int priority) {
    rabbitTemplate.convertAndSend(
        "appointment.direct",
        "sms",
        appointment,
        message -> {
            message.getMessageProperties().setPriority(priority);
            message.getMessageProperties().setHeader("source", "WEB");
            message.getMessageProperties().setHeader("timestamp", 
                System.currentTimeMillis());
            message.getMessageProperties().setExpiration("300000");  // 5 min TTL
            return message;
        }
    );
}
```

### Example 6: Sending with Confirmation (Reliable Publishing)

```java
@Service
public class ReliableProducer {
    
    private final RabbitTemplate rabbitTemplate;
    
    public ReliableProducer(RabbitTemplate rabbitTemplate) {
        this.rabbitTemplate = rabbitTemplate;
        
        // Enable publisher confirms
        rabbitTemplate.setConfirmCallback((correlationData, ack, cause) -> {
            if (ack) {
                log.info("Message confirmed: {}", correlationData);
            } else {
                log.error("Message rejected: {} - {}", correlationData, cause);
            }
        });
        
        // Handle returned (unroutable) messages
        rabbitTemplate.setReturnsCallback(returned -> {
            log.error("Message returned: {} - Message: {}", 
                returned.getReplyText(), 
                returned.getMessage());
        });
    }
    
    public void sendReliably(Appointment appointment) {
        CorrelationData correlationData = 
            new CorrelationData(UUID.randomUUID().toString());
        
        rabbitTemplate.convertAndSend(
            "appointment.direct",
            "sms",
            appointment,
            correlationData
        );
    }
}
```

### Configuring Default Exchange and Routing Key

**application.yml:**
```yaml
spring:
  rabbitmq:
    template:
      exchange: appointment.direct
      routing-key: sms
```

**Usage:**
```java
// Uses default exchange and routing key
rabbitTemplate.convertAndSend(appointment);
```

### Receiving Messages - Pull Model

### Example 1: Simple Receive

```java
@Service
public class AppointmentConsumer {
    
    private final RabbitTemplate rabbitTemplate;
    
    public AppointmentConsumer(RabbitTemplate rabbitTemplate) {
        this.rabbitTemplate = rabbitTemplate;
    }
    
    public Appointment receiveAppointment() {
        return (Appointment) rabbitTemplate.receiveAndConvert("appointment.sms.queue");
        // Returns null if no message available
    }
}
```

### Example 2: Receive with Timeout

```java
public Appointment receiveWithTimeout() {
    rabbitTemplate.setReceiveTimeout(30000);  // 30 seconds
    return (Appointment) rabbitTemplate.receiveAndConvert("appointment.sms.queue");
}
```

**Configuration:**
```yaml
spring:
  rabbitmq:
    template:
      receive-timeout: 30000
```

### Example 3: Type-Safe Receive

```java
public Appointment receiveTypeSafe() {
    return rabbitTemplate.receiveAndConvert(
        "appointment.sms.queue",
        new ParameterizedTypeReference<Appointment>() {}
    );
}
```

### Receiving Messages - Push Model with @RabbitListener

### Example 1: Simple Listener

```java
@Component
public class SmsNotificationListener {
    
    private final SmsService smsService;
    
    public SmsNotificationListener(SmsService smsService) {
        this.smsService = smsService;
    }
    
    @RabbitListener(queues = "appointment.sms.queue")
    public void handleAppointment(Appointment appointment) {
        log.info("Received appointment: {}", appointment.getId());
        smsService.sendSms(appointment);
    }
}
```

### Example 2: Multiple Queues

```java
@Component
public class NotificationListener {
    
    @RabbitListener(queues = "appointment.sms.queue")
    public void handleSms(Appointment appointment) {
        sendSms(appointment);
    }
    
    @RabbitListener(queues = "appointment.email.queue")
    public void handleEmail(Appointment appointment) {
        sendEmail(appointment);
    }
    
    @RabbitListener(queues = "appointment.push.queue")
    public void handlePush(Appointment appointment) {
        sendPushNotification(appointment);
    }
}
```

### Example 3: Accessing Message Metadata

```java
@RabbitListener(queues = "appointment.sms.queue")
public void handleWithMetadata(
        Appointment appointment,
        @Header(AmqpHeaders.RECEIVED_ROUTING_KEY) String routingKey,
        @Header(AmqpHeaders.DELIVERY_TAG) long deliveryTag,
        @Header("source") String source,
        @Header(AmqpHeaders.TIMESTAMP) Date timestamp,
        Channel channel) throws IOException {
    
    log.info("Routing Key: {}, Source: {}, Time: {}", routingKey, source, timestamp);
    
    try {
        smsService.sendSms(appointment);
        channel.basicAck(deliveryTag, false);  // Manual ack
    } catch (Exception e) {
        channel.basicNack(deliveryTag, false, true);  // Reject and requeue
    }
}
```

### Example 4: Concurrency Configuration

```java
@RabbitListener(
    queues = "appointment.sms.queue",
    concurrency = "3-10"  // Min 3, max 10 concurrent consumers
)
public void handleConcurrent(Appointment appointment) {
    // Processed by up to 10 threads in parallel
    smsService.sendSms(appointment);
}
```

### Example 5: Queue Declaration with @RabbitListener

```java
@RabbitListener(queuesToDeclare = @Queue(
    name = "appointment.sms.queue",
    durable = "true",
    arguments = {
        @Argument(name = "x-message-ttl", value = "300000", type = "java.lang.Integer")
    }
))
public void handle(Appointment appointment) {
    smsService.sendSms(appointment);
}
```

### Example 6: Exchange and Binding Declaration

```java
@RabbitListener(bindings = @QueueBinding(
    value = @Queue(name = "appointment.urgent.queue", durable = "true"),
    exchange = @Exchange(name = "appointment.topic", type = ExchangeTypes.TOPIC),
    key = "*.urgent.*"
))
public void handleUrgent(Appointment appointment) {
    // Receives all urgent appointments
    log.warn("URGENT: {}", appointment);
    smsService.sendUrgentSms(appointment);
}
```

### Custom Listener Container Factory

```java
@Configuration
@EnableRabbit  // Enables @RabbitListener processing
public class RabbitListenerConfig {
    
    @Bean
    public SimpleRabbitListenerContainerFactory rabbitListenerContainerFactory(
            ConnectionFactory connectionFactory,
            MessageConverter messageConverter) {
        
        SimpleRabbitListenerContainerFactory factory = 
            new SimpleRabbitListenerContainerFactory();
        
        factory.setConnectionFactory(connectionFactory);
        factory.setMessageConverter(messageConverter);
        factory.setConcurrentConsumers(3);
        factory.setMaxConcurrentConsumers(10);
        factory.setPrefetchCount(5);  // Fetch 5 messages at a time
        
        // Retry configuration
        factory.setRetryTemplate(retryTemplate());
        factory.setRecoveryCallback(context -> {
            log.error("Message failed after retries: {}", context.getAttribute("message"));
            // Send to DLQ
            return null;
        });
        
        return factory;
    }
    
    @Bean
    public RetryTemplate retryTemplate() {
        RetryTemplate retryTemplate = new RetryTemplate();
        
        ExponentialBackOffPolicy backOffPolicy = new ExponentialBackOffPolicy();
        backOffPolicy.setInitialInterval(1000);
        backOffPolicy.setMultiplier(2.0);
        backOffPolicy.setMaxInterval(10000);
        
        SimpleRetryPolicy retryPolicy = new SimpleRetryPolicy();
        retryPolicy.setMaxAttempts(3);
        
        retryTemplate.setBackOffPolicy(backOffPolicy);
        retryTemplate.setRetryPolicy(retryPolicy);
        
        return retryTemplate;
    }
}
```

### Checkpoint Question 1:
**Scenario:** You send a message to a direct exchange with routing key "urgent", but there's no queue bound with that key. What happens?

**Answer:**

**By Default: Message Silently Dropped**

```java
rabbitTemplate.convertAndSend(
    "appointment.direct",
    "urgent",  // No queue bound with this key!
    appointment
);
// Message sent, but immediately dropped. No error!
```

**Solution: Enable Mandatory Flag**

```java
@Bean
public RabbitTemplate rabbitTemplate(ConnectionFactory connectionFactory) {
    RabbitTemplate template = new RabbitTemplate(connectionFactory);
    template.setMandatory(true);  // Return unroutable messages
    
    template.setReturnsCallback(returned -> {
        log.error("Message not routed! Exchange: {}, Routing Key: {}, Message: {}",
            returned.getExchange(),
            returned.getRoutingKey(),
            returned.getMessage());
        
        // Handle unroutable message
        // Option 1: Send to DLQ
        template.convertAndSend("dlx.queue", returned.getMessage());
        
        // Option 2: Alert monitoring
        alertService.notifyUnroutableMessage(returned);
    });
    
    return template;
}
```

**Publisher Confirms for Reliability:**

```yaml
spring:
  rabbitmq:
    publisher-confirm-type: correlated
    publisher-returns: true
```

### Checkpoint Question 2:
**Scenario:** Your @RabbitListener throws an exception. What happens to the message?

**Answer:**

**Spring's Default Behavior:**

```java
@RabbitListener(queues = "appointment.queue")
public void handle(Appointment appointment) {
    if (appointment.getDepartment() == null) {
        throw new IllegalArgumentException("Department required!");
        // What happens to message?
    }
    process(appointment);
}
```

**Outcome:**
1. **Message rejected** (basicNack sent to broker)
2. **Message requeued** (redelivered immediately)
3. **Listener invoked again** with same message
4. **Infinite loop** if error persists!

**Solution 1: Retry with Limit**

```yaml
spring:
  rabbitmq:
    listener:
      simple:
        retry:
          enabled: true
          max-attempts: 3
          initial-interval: 1000
          multiplier: 2
          max-interval: 10000
```

**After 3 attempts:**
- Message discarded (if no DLQ)
- OR sent to DLQ (if configured)

**Solution 2: Manual Acknowledge with Selective Retry**

```java
@RabbitListener(queues = "appointment.queue", ackMode = "MANUAL")
public void handle(Appointment appointment, Channel channel,
                   @Header(AmqpHeaders.DELIVERY_TAG) long tag,
                   @Header(AmqpHeaders.REDELIVERED) boolean redelivered) 
        throws IOException {
    try {
        process(appointment);
        channel.basicAck(tag, false);  // Success
    } catch (IllegalArgumentException e) {
        // Business logic error - don't retry
        log.error("Invalid appointment: {}", e.getMessage());
        channel.basicNack(tag, false, false);  // Reject, don't requeue
    } catch (Exception e) {
        // Transient error - retry once
        if (redelivered) {
            log.error("Failed after retry, sending to DLQ");
            channel.basicNack(tag, false, false);  // Don't requeue
        } else {
            log.warn("Temporary failure, will retry");
            channel.basicNack(tag, false, true);  // Requeue for retry
        }
    }
}
```

### Checkpoint Question 3:
**Scenario:** You have 10 messages in queue. Your listener has `concurrency="1-1"`. How long to process all if each takes 2 seconds?

**Answer:**

**Sequential Processing:**
```java
@RabbitListener(queues = "appointment.queue", concurrency = "1-1")
public void handle(Appointment appointment) {
    Thread.sleep(2000);  // 2 seconds processing
}

// Timeline:
// T=0s:  Message 1 starts
// T=2s:  Message 1 done, Message 2 starts
// T=4s:  Message 2 done, Message 3 starts
// ...
// T=20s: All 10 messages done

// Total time: 10 messages × 2 seconds = 20 seconds
```

**Parallel Processing:**
```java
@RabbitListener(queues = "appointment.queue", concurrency = "5-5")
public void handle(Appointment appointment) {
    Thread.sleep(2000);  // 2 seconds processing
}

// Timeline with 5 concurrent consumers:
// T=0s:  Messages 1-5 start (all 5 consumers busy)
// T=2s:  Messages 1-5 done, Messages 6-10 start
// T=4s:  Messages 6-10 done

// Total time: 10 messages / 5 consumers × 2 seconds = 4 seconds
```

**Dynamic Concurrency:**
```java
@RabbitListener(queues = "appointment.queue", concurrency = "2-10")
public void handle(Appointment appointment) {
    Thread.sleep(2000);
}

// Behavior:
// - Starts with 2 consumers
// - If messages pile up, scales up to 10 consumers
// - If queue empties, scales down to 2 consumers
// - Provides elasticity for variable load
```

**Prefetch Configuration:**
```java
factory.setPrefetchCount(5);  // Each consumer prefetches 5 messages
```

**With 5 consumers and prefetch=5:**
- Each consumer fetches 5 messages at once
- Total: 25 messages in-flight
- Reduces round-trips to broker
- Better throughput for small messages

---

## Step 10: Apache Kafka Fundamentals - Distributed Streaming Platform

### What is Apache Kafka?

**Apache Kafka** is a **distributed event streaming platform** designed for:
- High-throughput message processing (millions of messages/second)
- Fault tolerance through replication
- Horizontal scalability across clusters
- Long-term storage (messages retained for days/weeks, not just until consumed)

### Kafka vs JMS/RabbitMQ

| Aspect | JMS/RabbitMQ | Kafka |
|--------|-------------|-------|
| **Model** | Message queue/broker | Distributed log |
| **Message removal** | Deleted after consumption | Retained (time/size-based) |
| **Replay** | Not possible | Consumers can replay from any offset |
| **Throughput** | Moderate (thousands/sec) | Very high (millions/sec) |
| **Use case** | Task queues, RPC | Event streaming, analytics, logs |
| **Ordering** | Queue level | Partition level |
| **Consumer model** | Multiple independent | Consumer groups (coordinated) |

**Real-World Analogy:**
- **JMS/RabbitMQ** = Mail delivery. Once you receive a letter, it's gone from post office.
- **Kafka** = Library. Books (messages) stay on shelves. Multiple people can read the same book.

### Kafka Core Concepts

### 1. Topics

**Topic:** Named category/feed for messages (like a table in database).

```
Topic: appointment.events
├─ Message 1: Appointment created
├─ Message 2: Appointment updated
├─ Message 3: Appointment cancelled
└─ Message 4: Appointment confirmed
```

**Characteristics:**
- Messages appended to topic (append-only log)
- Messages never deleted by consumption (only by time/size policy)
- Multiple producers can write to same topic
- Multiple consumers can read from same topic

### 2. Partitions

**Partition:** Topics split into **ordered, immutable** sequences of messages.

```
Topic: appointment.events (3 partitions)

Partition 0: [Msg0, Msg3, Msg6, Msg9]
Partition 1: [Msg1, Msg4, Msg7, Msg10]
Partition 2: [Msg2, Msg5, Msg8, Msg11]
```

**Why Partitions?**

**1. Scalability:** Each partition can be on different broker
```
Broker 1: Partition 0
Broker 2: Partition 1
Broker 3: Partition 2
→ Distributes load across cluster
```

**2. Parallelism:** Multiple consumers read different partitions simultaneously
```
Consumer 1 reads Partition 0
Consumer 2 reads Partition 1
Consumer 3 reads Partition 2
→ 3x throughput
```

**3. Ordering:** Messages within partition are strictly ordered
```
Partition 0: [Msg1, Msg2, Msg3] → Order guaranteed
Cross-partition: No ordering guarantee between Msg1 (P0) and Msg4 (P1)
```

### 3. Message Keys and Partitioning Strategy

**Key determines which partition** message goes to:

```java
// Messages with same key go to same partition
producer.send(new ProducerRecord<>(
    "appointment.events",
    appointment.getPatientId(),  // KEY (important!)
    appointment                   // VALUE
));

// Patient123 messages:
PatientId: "123" → hash("123") % 3 = Partition 1
PatientId: "123" → Partition 1 (always)
PatientId: "456" → Partition 2
```

**Use Case: Ordering within entity**
- All appointments for Patient123 go to same partition
- Guarantees ordered processing for that patient
- Different patients can be processed in parallel

**If no key provided:**
```java
producer.send(new ProducerRecord<>("appointment.events", appointment));
// Round-robin distribution across partitions
```

### 4. Offsets

**Offset:** Unique sequential ID for each message within partition.

```
Partition 0:
Offset 0: Message A
Offset 1: Message B
Offset 2: Message C
Offset 3: Message D
       ↑
    Current offset (consumer position)
```

**Consumer tracks offset:**
- Last read: Offset 2
- Next read: Offset 3
- Can reset to Offset 0 (replay all messages)

### 5. Consumer Groups

**Consumer Group:** Multiple consumers coordinating to consume a topic.

```
Topic: appointment.events (3 partitions)

Consumer Group: sms-service
├─ Consumer 1 → Partition 0
├─ Consumer 2 → Partition 1
└─ Consumer 3 → Partition 2

Consumer Group: email-service (independent)
├─ Consumer A → Partition 0, 1, 2
```

**Rules:**
1. Each partition assigned to **ONE consumer** in a group
2. Each consumer can read **multiple partitions**
3. Different groups consume **independently** (each tracks own offsets)

**Rebalancing:** If consumer crashes, its partitions reassigned to others.

```
Before crash:
Consumer 1 → Partition 0
Consumer 2 → Partition 1, 2

After Consumer 2 crashes:
Consumer 1 → Partition 0, 1, 2
```

### 6. Brokers and Clusters

**Broker:** Single Kafka server that stores partitions.

```
Kafka Cluster (3 brokers)

Broker 1:
├─ Topic A, Partition 0 (Leader)
├─ Topic A, Partition 1 (Follower)
└─ Topic B, Partition 0 (Leader)

Broker 2:
├─ Topic A, Partition 1 (Leader)
├─ Topic A, Partition 2 (Follower)
└─ Topic B, Partition 1 (Leader)

Broker 3:
├─ Topic A, Partition 2 (Leader)
├─ Topic A, Partition 0 (Follower)
└─ Topic B, Partition 0 (Follower)
```

### 7. Replication

**Each partition replicated** across multiple brokers for fault tolerance.

```
Topic: appointment.events, Replication Factor: 3

Partition 0:
├─ Leader: Broker 1 (handles reads/writes)
├─ Follower: Broker 2 (syncs from leader)
└─ Follower: Broker 3 (syncs from leader)

If Broker 1 fails:
→ Broker 2 or 3 elected as new leader
→ No data loss, no downtime
```

**Replication Factor = 3** is common in production (tolerates 2 broker failures).

### 8. Log-Based Storage

Kafka stores messages as **append-only logs on disk**.

```
Partition 0 on disk:
00000000000000000000.log  (segment 0)
00000000000000100000.log  (segment 1)
00000000000000200000.log  (segment 2)

Each segment:
[Offset, Timestamp, Key Size, Value Size, Key, Value]
[Offset, Timestamp, Key Size, Value Size, Key, Value]
...
```

**Retention Policies:**
```yaml
# Time-based
log.retention.hours: 168  # 7 days

# Size-based
log.retention.bytes: 1073741824  # 1 GB per partition

# Whichever limit hit first
```

### Checkpoint Question 1:
**Scenario:** You have a topic with 3 partitions and 5 consumers in the same consumer group. How are partitions assigned?

**Answer:**

```
Topic: appointment.events (3 partitions)
Consumer Group: notification-service (5 consumers)

Partition Assignment:
Partition 0 → Consumer 1
Partition 1 → Consumer 2
Partition 2 → Consumer 3
Consumer 4 → IDLE (no partition assigned)
Consumer 5 → IDLE (no partition assigned)

Rule: More consumers than partitions = Some consumers idle
```

**To utilize all 5 consumers:**
- Increase partitions to 5 (or more)
- Topic with 6 partitions:
  ```
  Consumer 1 → Partition 0, 1
  Consumer 2 → Partition 2
  Consumer 3 → Partition 3
  Consumer 4 → Partition 4
  Consumer 5 → Partition 5
  ```

**Real-World Strategy:**
- Create topics with **more partitions than anticipated max consumers**
- Common: 10-30 partitions per topic
- Trade-off: More partitions = More overhead, but better scalability

### Checkpoint Question 2:
**Scenario:** You send 100 appointment messages for Patient123 (with Patient123 as key) to a topic with 3 partitions. Which partition receives them?

**Answer:**

**All 100 messages go to the SAME partition:**

```java
for (int i = 0; i < 100; i++) {
    Appointment appointment = new Appointment();
    appointment.setPatientId("Patient123");
    
    producer.send(new ProducerRecord<>(
        "appointment.events",
        "Patient123",  // Key
        appointment
    ));
}

// Partitioning algorithm:
partition = hash("Patient123") % 3
// e.g., hash("Patient123") = 456789
// 456789 % 3 = 0
// ALL messages → Partition 0
```

**Why this matters:**

**Ordered Processing:**
```
Partition 0: [Create, Update, Update, Cancel, Reschedule]
              ↓
Consumer processes in exact order (guaranteed)
```

**Without key (null key):**
```
Partition 0: [Create, Reschedule]
Partition 1: [Update, Cancel]
Partition 2: [Update]
              ↓
No ordering guarantee across partitions!
Consumer might process Cancel before Update
```

**Best Practice:** Use entity ID (patientId, orderId, userId) as key for related messages.

### Checkpoint Question 3:
**Scenario:** Your consumer crashes after reading Offset 100 but before processing it. After restart, what offset does it resume from?

**Answer:**

**Depends on commit strategy:**

**Auto-Commit (Default):**
```java
// Consumer config
enable.auto.commit=true
auto.commit.interval.ms=5000  // Commits every 5 seconds

Timeline:
T=0s:  Read Offset 100
T=3s:  Processing Offset 100 (crash!)
T=3s:  Offset NOT committed yet (5 sec interval not elapsed)

After restart:
→ Resumes from last committed offset: 100
→ Message 100 processed AGAIN (duplicate)
```

**Manual Commit After Processing (Recommended):**
```java
@KafkaListener(topics = "appointment.events")
public void handle(ConsumerRecord<String, Appointment> record,
                   Acknowledgment ack) {
    try {
        processAppointment(record.value());
        ack.acknowledge();  // Commit offset AFTER success
    } catch (Exception e) {
        // Don't commit, will reprocess after restart
    }
}

// Config
enable.auto.commit=false
```

**At-Least-Once Delivery:**
- Commit after processing → May process duplicate after crash
- Requires idempotent consumers (handle duplicates gracefully)

**At-Most-Once Delivery:**
- Commit before processing → May lose message if crash during processing
- Faster but risky

**Exactly-Once (Kafka Transactions):**
```java
// Advanced: Kafka transactions + idempotent producer
spring.kafka.producer.transaction-id-prefix=tx-
```

Most applications use **At-Least-Once** with idempotent consumers.

### Kafka Ecosystem Components

**1. ZooKeeper (Legacy) / KRaft (Modern):**
- Cluster coordination
- Leader election
- Configuration management
- **Kafka 3.x+**: KRaft mode (ZooKeeper-free)

**2. Kafka Connect:**
- Integration framework (database → Kafka, Kafka → S3)
- Source connectors (ingest data into Kafka)
- Sink connectors (export data from Kafka)

**3. Kafka Streams:**
- Stream processing library
- Real-time data transformations
- Stateful processing (aggregations, joins)

**4. Schema Registry:**
- Manages Avro/Protobuf schemas
- Schema evolution
- Compatibility enforcement

---

## Step 11: Spring Kafka - KafkaTemplate & @KafkaListener

### Setting Up Spring Kafka

### Step 1: Add Dependency

```xml
<dependency>
    <groupId>org.springframework.kafka</groupId>
    <artifactId>spring-kafka</artifactId>
</dependency>
```

**Note:** No Spring Boot starter (just `spring-kafka`).

### Step 2: Configure Connection

**application.yml:**
```yaml
spring:
  kafka:
    bootstrap-servers: localhost:9092
    
    # Producer configuration
    producer:
      key-serializer: org.apache.kafka.common.serialization.StringSerializer
      value-serializer: org.springframework.kafka.support.serializer.JsonSerializer
      acks: all  # Wait for all replicas
      retries: 3
      
    # Consumer configuration
    consumer:
      group-id: appointment-service
      key-deserializer: org.apache.kafka.common.serialization.StringDeserializer
      value-deserializer: org.springframework.kafka.support.serializer.JsonDeserializer
      auto-offset-reset: earliest  # or 'latest'
      enable-auto-commit: false  # Manual commit recommended
      properties:
        spring.json.trusted.packages: com.hospital.model
```

### Installing Kafka Locally

**Option 1: Docker (Easiest)**
```powershell
# Docker Compose
version: '3'
services:
  zookeeper:
    image: confluentinc/cp-zookeeper:latest
    environment:
      ZOOKEEPER_CLIENT_PORT: 2181
    ports:
      - "2181:2181"
  
  kafka:
    image: confluentinc/cp-kafka:latest
    depends_on:
      - zookeeper
    ports:
      - "9092:9092"
    environment:
      KAFKA_ZOOKEEPER_CONNECT: zookeeper:2181
      KAFKA_ADVERTISED_LISTENERS: PLAINTEXT://localhost:9092
      KAFKA_OFFSETS_TOPIC_REPLICATION_FACTOR: 1

# Run: docker-compose up -d
```

**Option 2: KRaft Mode (No ZooKeeper)**
```powershell
docker run -d \
  --name kafka \
  -p 9092:9092 \
  -e KAFKA_NODE_ID=1 \
  -e KAFKA_PROCESS_ROLES=broker,controller \
  -e KAFKA_LISTENERS=PLAINTEXT://0.0.0.0:9092 \
  -e KAFKA_ADVERTISED_LISTENERS=PLAINTEXT://localhost:9092 \
  apache/kafka:latest
```

### Sending Messages with KafkaTemplate

### KafkaTemplate Methods

```java
// Send with key and value
ListenableFuture<SendResult<K, V>> send(String topic, K key, V value);

// Send to specific partition
ListenableFuture<SendResult<K, V>> send(String topic, Integer partition, K key, V value);

// Send with timestamp
ListenableFuture<SendResult<K, V>> send(String topic, Integer partition, 
                                        Long timestamp, K key, V value);

// Send ProducerRecord
ListenableFuture<SendResult<K, V>> send(ProducerRecord<K, V> record);

// Send default topic
ListenableFuture<SendResult<K, V>> sendDefault(V value);
```

**Key Difference from JMS/RabbitMQ:** No `convertAndSend()` - KafkaTemplate is **generic typed**, handles conversion automatically.

### Example 1: Simple Send

```java
@Service
public class AppointmentProducer {
    
    private final KafkaTemplate<String, Appointment> kafkaTemplate;
    
    public AppointmentProducer(KafkaTemplate<String, Appointment> kafkaTemplate) {
        this.kafkaTemplate = kafkaTemplate;
    }
    
    public void sendAppointment(Appointment appointment) {
        kafkaTemplate.send(
            "appointment.events",              // topic
            appointment.getPatientId(),        // key (for partitioning)
            appointment                        // value
        );
    }
}
```

### Example 2: Send with Callback (Handle Success/Failure)

```java
public void sendWithCallback(Appointment appointment) {
    ListenableFuture<SendResult<String, Appointment>> future = kafkaTemplate.send(
        "appointment.events",
        appointment.getPatientId(),
        appointment
    );
    
    future.addCallback(
        result -> {
            RecordMetadata metadata = result.getRecordMetadata();
            log.info("Sent message to topic={}, partition={}, offset={}",
                metadata.topic(),
                metadata.partition(),
                metadata.offset());
        },
        ex -> {
            log.error("Failed to send message", ex);
            // Handle failure (retry, send to DLQ, alert)
        }
    );
}
```

### Example 3: Async/Await Pattern (CompletableFuture)

```java
public void sendAsync(Appointment appointment) {
    kafkaTemplate.send("appointment.events", appointment.getPatientId(), appointment)
        .addCallback(
            result -> log.info("Success: {}", result.getRecordMetadata()),
            ex -> log.error("Failed: {}", ex.getMessage())
        );
}
```

### Example 4: Send to Specific Partition

```java
public void sendToPartition(Appointment appointment, int partition) {
    kafkaTemplate.send(
        "appointment.events",  // topic
        partition,             // specific partition
        appointment.getPatientId(),
        appointment
    );
}
```

### Example 5: Send with Headers

```java
public void sendWithHeaders(Appointment appointment) {
    ProducerRecord<String, Appointment> record = new ProducerRecord<>(
        "appointment.events",
        appointment.getPatientId(),
        appointment
    );
    
    // Add headers
    record.headers().add("source", "WEB".getBytes());
    record.headers().add("version", "1.0".getBytes());
    record.headers().add("timestamp", 
        String.valueOf(System.currentTimeMillis()).getBytes());
    
    kafkaTemplate.send(record);
}
```

### Example 6: Default Topic

**Configuration:**
```yaml
spring:
  kafka:
    template:
      default-topic: appointment.events
```

**Usage:**
```java
public void sendToDefault(Appointment appointment) {
    kafkaTemplate.sendDefault(appointment.getPatientId(), appointment);
}
```

### Receiving Messages with @KafkaListener

### Example 1: Simple Listener

```java
@Component
public class AppointmentConsumer {
    
    @KafkaListener(topics = "appointment.events", groupId = "notification-service")
    public void handleAppointment(Appointment appointment) {
        log.info("Received appointment: {}", appointment.getId());
        processAppointment(appointment);
    }
}
```

### Example 2: Accessing Metadata

```java
@KafkaListener(topics = "appointment.events", groupId = "notification-service")
public void handleWithMetadata(
        ConsumerRecord<String, Appointment> record) {
    
    log.info("Topic: {}, Partition: {}, Offset: {}, Key: {}",
        record.topic(),
        record.partition(),
        record.offset(),
        record.key());
    
    Appointment appointment = record.value();
    processAppointment(appointment);
}
```

### Example 3: Accessing Headers

```java
@KafkaListener(topics = "appointment.events", groupId = "notification-service")
public void handleWithHeaders(
        Appointment appointment,
        @Header(KafkaHeaders.RECEIVED_TOPIC) String topic,
        @Header(KafkaHeaders.RECEIVED_PARTITION_ID) int partition,
        @Header(KafkaHeaders.OFFSET) long offset,
        @Header(KafkaHeaders.RECEIVED_TIMESTAMP) long timestamp,
        @Header("source") String source) {
    
    log.info("From {}: Topic={}, Partition={}, Offset={}, Time={}",
        source, topic, partition, offset, timestamp);
    
    processAppointment(appointment);
}
```

### Example 4: Manual Acknowledgment

```java
@KafkaListener(
    topics = "appointment.events",
    groupId = "notification-service",
    containerFactory = "kafkaManualAckListenerFactory"
)
public void handleWithAck(
        ConsumerRecord<String, Appointment> record,
        Acknowledgment ack) {
    
    try {
        processAppointment(record.value());
        ack.acknowledge();  // Commit offset after success
    } catch (Exception e) {
        log.error("Processing failed, will retry", e);
        // Don't acknowledge, message will be reprocessed
    }
}
```

**Configuration:**
```java
@Bean
public ConcurrentKafkaListenerContainerFactory<String, Appointment> 
        kafkaManualAckListenerFactory(ConsumerFactory<String, Appointment> consumerFactory) {
    
    ConcurrentKafkaListenerContainerFactory<String, Appointment> factory = 
        new ConcurrentKafkaListenerContainerFactory<>();
    factory.setConsumerFactory(consumerFactory);
    factory.getContainerProperties().setAckMode(AckMode.MANUAL);
    return factory;
}
```

### Example 5: Batch Listener

```java
@KafkaListener(
    topics = "appointment.events",
    groupId = "batch-processor",
    containerFactory = "batchListenerFactory"
)
public void handleBatch(List<ConsumerRecord<String, Appointment>> records) {
    log.info("Processing batch of {} messages", records.size());
    
    List<Appointment> appointments = records.stream()
        .map(ConsumerRecord::value)
        .collect(Collectors.toList());
    
    processBatch(appointments);
}
```

**Configuration:**
```java
@Bean
public ConcurrentKafkaListenerContainerFactory<String, Appointment> 
        batchListenerFactory(ConsumerFactory<String, Appointment> consumerFactory) {
    
    ConcurrentKafkaListenerContainerFactory<String, Appointment> factory = 
        new ConcurrentKafkaListenerContainerFactory<>();
    factory.setConsumerFactory(consumerFactory);
    factory.setBatchListener(true);
    factory.setConcurrency(3);
    return factory;
}
```

### Example 6: Multiple Topics

```java
@KafkaListener(
    topics = {"appointment.created", "appointment.updated", "appointment.cancelled"},
    groupId = "audit-service"
)
public void handleMultipleTopics(
        ConsumerRecord<String, Appointment> record) {
    
    log.info("Event from topic: {}", record.topic());
    auditService.log(record.topic(), record.value());
}
```

### Example 7: Topic Pattern (Regex)

```java
@KafkaListener(
    topicPattern = "appointment\\..*",  // Matches: appointment.created, appointment.updated, etc.
    groupId = "monitoring-service"
)
public void handleMatchingTopics(ConsumerRecord<String, Appointment> record) {
    log.info("Monitoring event from: {}", record.topic());
    monitoringService.track(record);
}
```

### Custom Configuration Beans

### Producer Configuration

```java
@Configuration
public class KafkaProducerConfig {
    
    @Bean
    public ProducerFactory<String, Appointment> producerFactory() {
        Map<String, Object> config = new HashMap<>();
        config.put(ProducerConfig.BOOTSTRAP_SERVERS_CONFIG, "localhost:9092");
        config.put(ProducerConfig.KEY_SERIALIZER_CLASS_CONFIG, StringSerializer.class);
        config.put(ProducerConfig.VALUE_SERIALIZER_CLASS_CONFIG, JsonSerializer.class);
        
        // Reliability
        config.put(ProducerConfig.ACKS_CONFIG, "all");  // Wait for all replicas
        config.put(ProducerConfig.RETRIES_CONFIG, 3);
        config.put(ProducerConfig.MAX_IN_FLIGHT_REQUESTS_PER_CONNECTION, 1);
        
        // Performance
        config.put(ProducerConfig.BATCH_SIZE_CONFIG, 16384);
        config.put(ProducerConfig.LINGER_MS_CONFIG, 10);
        config.put(ProducerConfig.COMPRESSION_TYPE_CONFIG, "snappy");
        
        // Idempotence
        config.put(ProducerConfig.ENABLE_IDEMPOTENCE_CONFIG, true);
        
        return new DefaultKafkaProducerFactory<>(config);
    }
    
    @Bean
    public KafkaTemplate<String, Appointment> kafkaTemplate() {
        return new KafkaTemplate<>(producerFactory());
    }
}
```

### Consumer Configuration

```java
@Configuration
@EnableKafka
public class KafkaConsumerConfig {
    
    @Bean
    public ConsumerFactory<String, Appointment> consumerFactory() {
        Map<String, Object> config = new HashMap<>();
        config.put(ConsumerConfig.BOOTSTRAP_SERVERS_CONFIG, "localhost:9092");
        config.put(ConsumerConfig.GROUP_ID_CONFIG, "notification-service");
        config.put(ConsumerConfig.KEY_DESERIALIZER_CLASS_CONFIG, StringDeserializer.class);
        config.put(ConsumerConfig.VALUE_DESERIALIZER_CLASS_CONFIG, JsonDeserializer.class);
        
        // Offset management
        config.put(ConsumerConfig.AUTO_OFFSET_RESET_CONFIG, "earliest");
        config.put(ConsumerConfig.ENABLE_AUTO_COMMIT_CONFIG, false);
        
        // Performance
        config.put(ConsumerConfig.MAX_POLL_RECORDS_CONFIG, 100);
        config.put(ConsumerConfig.FETCH_MIN_BYTES_CONFIG, 1024);
        
        // Trust packages for deserialization
        config.put(JsonDeserializer.TRUSTED_PACKAGES, "com.hospital.model");
        
        return new DefaultKafkaConsumerFactory<>(config);
    }
    
    @Bean
    public ConcurrentKafkaListenerContainerFactory<String, Appointment> 
            kafkaListenerContainerFactory() {
        
        ConcurrentKafkaListenerContainerFactory<String, Appointment> factory = 
            new ConcurrentKafkaListenerContainerFactory<>();
        factory.setConsumerFactory(consumerFactory());
        factory.setConcurrency(3);  // 3 concurrent consumers
        factory.getContainerProperties().setAckMode(AckMode.MANUAL);
        
        // Error handling
        factory.setCommonErrorHandler(new DefaultErrorHandler(
            new FixedBackOff(1000L, 3L)  // Retry 3 times with 1 sec delay
        ));
        
        return factory;
    }
}
```

### Checkpoint Question 1:
**Scenario:** You send 1000 messages without specifying a key. How are they distributed across 3 partitions?

**Answer:**

```java
for (int i = 0; i < 1000; i++) {
    kafkaTemplate.send("appointment.events", null, appointment);
    // No key specified
}
```

**Distribution: Round-Robin (Sticky Partitioning)**

```
Partition 0: ~333 messages
Partition 1: ~333 messages
Partition 2: ~334 messages

Producer batches messages and uses sticky partitioning:
- Batch 1 (100 msgs) → Partition 0
- Batch 2 (100 msgs) → Partition 0
- ...
- Batch 4 (100 msgs) → Partition 1
```

**Why Sticky?**
- Reduces latency (fewer network calls)
- Better throughput (larger batches)

**Trade-off:**
- ✅ Good load balancing
- ❌ No ordering guarantee (messages scattered across partitions)

### Checkpoint Question 2:
**Scenario:** Your @KafkaListener throws an exception. What happens?

**Answer:**

**Default Behavior (Auto-Commit Disabled):**

```java
@KafkaListener(topics = "appointment.events", groupId = "notification-service")
public void handle(Appointment appointment) {
    if (appointment.getDepartment() == null) {
        throw new IllegalArgumentException("Department required!");
    }
    process(appointment);
}
```

**What happens:**
1. **Exception thrown**
2. **Offset NOT committed** (because auto-commit=false)
3. **Consumer retries** same message immediately
4. **Infinite loop** if error persists!

**Solution 1: Configure Error Handler with Backoff**

```java
@Bean
public ConcurrentKafkaListenerContainerFactory<String, Appointment> 
        kafkaListenerContainerFactory() {
    
    ConcurrentKafkaListenerContainerFactory<String, Appointment> factory = 
        new ConcurrentKafkaListenerContainerFactory<>();
    factory.setConsumerFactory(consumerFactory());
    
    // Retry 3 times with exponential backoff
    factory.setCommonErrorHandler(new DefaultErrorHandler(
        new FixedBackOff(1000L, 3L)
    ));
    
    return factory;
}

// After 3 retries, message skipped (offset committed)
```

**Solution 2: Dead Letter Topic**

```java
@Bean
public ConcurrentKafkaListenerContainerFactory<String, Appointment> 
        kafkaListenerContainerFactory() {
    
    ConcurrentKafkaListenerContainerFactory<String, Appointment> factory = 
        new ConcurrentKafkaListenerContainerFactory<>();
    factory.setConsumerFactory(consumerFactory());
    
    // Send failed messages to DLT
    DeadLetterPublishingRecoverer recoverer = new DeadLetterPublishingRecoverer(
        kafkaTemplate(),
        (record, ex) -> new TopicPartition("appointment.events.DLT", -1)
    );
    
    factory.setCommonErrorHandler(new DefaultErrorHandler(
        recoverer,
        new FixedBackOff(1000L, 3L)
    ));
    
    return factory;
}
```

### Checkpoint Question 3:
**Scenario:** Can Kafka guarantee exactly-once delivery?

**Answer:**

**Yes, but with caveats:**

**1. Idempotent Producer (At-Least-Once → Exactly-Once)**
```yaml
spring:
  kafka:
    producer:
      enable-idempotence: true
```

**How it works:**
- Producer assigns sequence number to each message
- Broker deduplicates based on sequence number
- Handles producer retries without duplicates

**2. Kafka Transactions (Exactly-Once Across Read-Process-Write)**
```yaml
spring:
  kafka:
    producer:
      transaction-id-prefix: tx-appointment-
```

```java
@Transactional
@KafkaListener(topics = "appointment.events", groupId = "processor")
public void processAndForward(Appointment appointment) {
    // Read from appointment.events
    Appointment processed = process(appointment);
    
    // Write to processed.events
    kafkaTemplate.send("processed.events", processed);
    
    // Both read offset commit and write are transactional
    // Either both succeed or both rollback
}
```

**3. Application-Level Idempotency**
```java
@KafkaListener(topics = "appointment.events", groupId = "notification-service")
public void handle(Appointment appointment) {
    String messageId = appointment.getId();
    
    // Check if already processed
    if (processedMessageRepository.exists(messageId)) {
        log.info("Message {} already processed, skipping", messageId);
        return;
    }
    
    sendSms(appointment);
    processedMessageRepository.save(messageId);
    // Idempotent: Duplicate messages handled gracefully
}
```

**Reality:**
- **Producer → Kafka:** Exactly-once with idempotent producer
- **Kafka → Consumer:** At-least-once (consumer may read duplicate after crash)
- **End-to-End Exactly-Once:** Requires application-level idempotency OR Kafka transactions

---

## Step 12: End-to-End Implementation & Internals

### Use Case: Healthcare Appointment Notification System

**Scenario:** When a patient books an appointment:
1. **JMS (Artemis):** Send SMS notification (simple point-to-point queue)
2. **RabbitMQ:** Route email based on appointment type (direct exchange)
3. **Kafka:** Stream events for analytics and audit (distributed log)

### Project Structure in VS Code

```
appointment-messaging/
├── src/main/
│   ├── java/com/hospital/
│   │   ├── AppointmentMessagingApplication.java
│   │   ├── config/
│   │   │   ├── JmsConfig.java
│   │   │   ├── RabbitMQConfig.java
│   │   │   └── KafkaConfig.java
│   │   ├── model/
│   │   │   └── Appointment.java
│   │   ├── producer/
│   │   │   ├── JmsSmsProducer.java
│   │   │   ├── RabbitEmailProducer.java
│   │   │   └── KafkaEventProducer.java
│   │   ├── consumer/
│   │   │   ├── JmsSmsConsumer.java
│   │   │   ├── RabbitEmailConsumer.java
│   │   │   └── KafkaEventConsumer.java
│   │   ├── controller/
│   │   │   └── AppointmentController.java
│   │   └── service/
│   │       ├── SmsService.java
│   │       ├── EmailService.java
│   │       └── AnalyticsService.java
│   └── resources/
│       ├── application.yml
│       └── docker-compose.yml
└── pom.xml
```

### Complete Implementation

### 1. Domain Model

```java
package com.hospital.model;

import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.io.Serializable;
import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class Appointment implements Serializable {
    private String appointmentId;
    private String patientId;
    private String patientName;
    private String patientEmail;
    private String patientPhone;
    private String doctorName;
    private String department;
    
    @JsonFormat(pattern = "yyyy-MM-dd'T'HH:mm:ss")
    private LocalDateTime appointmentTime;
    
    private String type;  // "ROUTINE", "URGENT", "FOLLOW_UP"
    private boolean confirmed;
}
```

### 2. REST Controller

```java
package com.hospital.controller;

import com.hospital.model.Appointment;
import com.hospital.producer.JmsSmsProducer;
import com.hospital.producer.KafkaEventProducer;
import com.hospital.producer.RabbitEmailProducer;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.UUID;

@RestController
@RequestMapping("/api/appointments")
@RequiredArgsConstructor
@Slf4j
public class AppointmentController {
    
    private final JmsSmsProducer jmsSmsProducer;
    private final RabbitEmailProducer rabbitEmailProducer;
    private final KafkaEventProducer kafkaEventProducer;
    
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public ResponseEntity<Appointment> createAppointment(@RequestBody Appointment appointment) {
        // Generate ID
        appointment.setAppointmentId(UUID.randomUUID().toString());
        appointment.setConfirmed(false);
        
        log.info("Creating appointment: {}", appointment.getAppointmentId());
        
        // Send SMS notification via JMS
        jmsSmsProducer.sendSmsNotification(appointment);
        
        // Send email via RabbitMQ (routed by type)
        rabbitEmailProducer.sendEmailNotification(appointment);
        
        // Stream event to Kafka for analytics
        kafkaEventProducer.publishAppointmentCreated(appointment);
        
        return ResponseEntity.status(HttpStatus.CREATED).body(appointment);
    }
}
```

### 3. JMS Producer & Consumer

**JmsSmsProducer.java:**
```java
package com.hospital.producer;

import com.hospital.model.Appointment;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.jms.core.JmsTemplate;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
@Slf4j
public class JmsSmsProducer {
    
    private final JmsTemplate jmsTemplate;
    
    public void sendSmsNotification(Appointment appointment) {
        log.info("[JMS] Sending SMS notification for appointment: {}", 
            appointment.getAppointmentId());
        
        jmsTemplate.convertAndSend("appointment.sms.queue", appointment, message -> {
            message.setStringProperty("priority", 
                appointment.getType().equals("URGENT") ? "HIGH" : "NORMAL");
            message.setStringProperty("patientId", appointment.getPatientId());
            return message;
        });
    }
}
```

**JmsSmsConsumer.java:**
```java
package com.hospital.consumer;

import com.hospital.model.Appointment;
import com.hospital.service.SmsService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.jms.annotation.JmsListener;
import org.springframework.messaging.handler.annotation.Header;
import org.springframework.stereotype.Component;

@Component
@RequiredArgsConstructor
@Slf4j
public class JmsSmsConsumer {
    
    private final SmsService smsService;
    
    @JmsListener(destination = "appointment.sms.queue", concurrency = "3-10")
    public void handleSmsNotification(
            Appointment appointment,
            @Header("priority") String priority) {
        
        log.info("[JMS Consumer] Received SMS request for appointment: {}, Priority: {}",
            appointment.getAppointmentId(), priority);
        
        String message = String.format(
            "Appointment Confirmation: %s with Dr. %s on %s",
            appointment.getPatientName(),
            appointment.getDoctorName(),
            appointment.getAppointmentTime()
        );
        
        smsService.send(appointment.getPatientPhone(), message);
    }
}
```

### 4. RabbitMQ Producer & Consumer

**RabbitEmailProducer.java:**
```java
package com.hospital.producer;

import com.hospital.model.Appointment;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
@Slf4j
public class RabbitEmailProducer {
    
    private final RabbitTemplate rabbitTemplate;
    
    public void sendEmailNotification(Appointment appointment) {
        String routingKey = appointment.getType().toLowerCase();  // "routine", "urgent", "follow_up"
        
        log.info("[RabbitMQ] Sending email notification with routing key: {}", routingKey);
        
        rabbitTemplate.convertAndSend(
            "appointment.email.exchange",
            routingKey,
            appointment,
            message -> {
                message.getMessageProperties().setHeader("source", "WEB");
                message.getMessageProperties().setHeader("department", appointment.getDepartment());
                return message;
            }
        );
    }
}
```

**RabbitEmailConsumer.java:**
```java
package com.hospital.consumer;

import com.hospital.model.Appointment;
import com.hospital.service.EmailService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.amqp.rabbit.annotation.RabbitListener;
import org.springframework.messaging.handler.annotation.Header;
import org.springframework.stereotype.Component;

@Component
@RequiredArgsConstructor
@Slf4j
public class RabbitEmailConsumer {
    
    private final EmailService emailService;
    
    @RabbitListener(queues = "appointment.email.urgent.queue")
    public void handleUrgentEmail(
            Appointment appointment,
            @Header("department") String department) {
        
        log.info("[RabbitMQ Consumer] Processing URGENT email for appointment: {}",
            appointment.getAppointmentId());
        
        emailService.sendUrgentEmail(
            appointment.getPatientEmail(),
            "URGENT: Appointment Confirmation",
            buildEmailContent(appointment)
        );
    }
    
    @RabbitListener(queues = "appointment.email.routine.queue")
    public void handleRoutineEmail(Appointment appointment) {
        log.info("[RabbitMQ Consumer] Processing ROUTINE email for appointment: {}",
            appointment.getAppointmentId());
        
        emailService.sendEmail(
            appointment.getPatientEmail(),
            "Appointment Confirmation",
            buildEmailContent(appointment)
        );
    }
    
    private String buildEmailContent(Appointment appointment) {
        return String.format("""
            Dear %s,
            
            Your appointment has been confirmed:
            Doctor: %s
            Department: %s
            Date & Time: %s
            
            Please arrive 15 minutes early.
            
            Best regards,
            Hospital Team
            """,
            appointment.getPatientName(),
            appointment.getDoctorName(),
            appointment.getDepartment(),
            appointment.getAppointmentTime()
        );
    }
}
```

### 5. Kafka Producer & Consumer

**KafkaEventProducer.java:**
```java
package com.hospital.producer;

import com.hospital.model.Appointment;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.kafka.support.SendResult;
import org.springframework.stereotype.Service;

import java.util.concurrent.CompletableFuture;

@Service
@RequiredArgsConstructor
@Slf4j
public class KafkaEventProducer {
    
    private final KafkaTemplate<String, Appointment> kafkaTemplate;
    
    public void publishAppointmentCreated(Appointment appointment) {
        log.info("[Kafka] Publishing appointment.created event: {}", 
            appointment.getAppointmentId());
        
        CompletableFuture<SendResult<String, Appointment>> future = kafkaTemplate.send(
            "appointment.events",
            appointment.getPatientId(),  // Key for partitioning
            appointment
        );
        
        future.whenComplete((result, ex) -> {
            if (ex == null) {
                log.info("[Kafka] Event published successfully to partition {} at offset {}",
                    result.getRecordMetadata().partition(),
                    result.getRecordMetadata().offset());
            } else {
                log.error("[Kafka] Failed to publish event", ex);
            }
        });
    }
}
```

**KafkaEventConsumer.java:**
```java
package com.hospital.consumer;

import com.hospital.model.Appointment;
import com.hospital.service.AnalyticsService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.kafka.clients.consumer.ConsumerRecord;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.kafka.support.Acknowledgment;
import org.springframework.kafka.support.KafkaHeaders;
import org.springframework.messaging.handler.annotation.Header;
import org.springframework.stereotype.Component;

@Component
@RequiredArgsConstructor
@Slf4j
public class KafkaEventConsumer {
    
    private final AnalyticsService analyticsService;
    
    @KafkaListener(
        topics = "appointment.events",
        groupId = "analytics-service",
        containerFactory = "kafkaListenerContainerFactory"
    )
    public void handleAppointmentEvent(
            ConsumerRecord<String, Appointment> record,
            @Header(KafkaHeaders.RECEIVED_PARTITION_ID) int partition,
            @Header(KafkaHeaders.OFFSET) long offset,
            Acknowledgment ack) {
        
        log.info("[Kafka Consumer] Received event from partition {} at offset {}",
            partition, offset);
        
        Appointment appointment = record.value();
        
        try {
            analyticsService.trackAppointmentCreated(appointment);
            ack.acknowledge();  // Commit offset
        } catch (Exception e) {
            log.error("[Kafka Consumer] Failed to process event", e);
            // Don't acknowledge, will be retried
        }
    }
}
```

### 6. Configuration Files

**application.yml:**
```yaml
server:
  port: 8080

spring:
  application:
    name: appointment-messaging
  
  # JMS/Artemis Configuration
  artemis:
    host: localhost
    port: 61616
    user: admin
    password: admin
  
  jms:
    template:
      default-destination: appointment.sms.queue
  
  # RabbitMQ Configuration
  rabbitmq:
    host: localhost
    port: 5672
    username: guest
    password: guest
  
  # Kafka Configuration
  kafka:
    bootstrap-servers: localhost:9092
    
    producer:
      key-serializer: org.apache.kafka.common.serialization.StringSerializer
      value-serializer: org.springframework.kafka.support.serializer.JsonSerializer
      acks: all
      retries: 3
      enable-idempotence: true
    
    consumer:
      group-id: analytics-service
      key-deserializer: org.apache.kafka.common.serialization.StringDeserializer
      value-deserializer: org.springframework.kafka.support.serializer.JsonDeserializer
      auto-offset-reset: earliest
      enable-auto-commit: false
      properties:
        spring.json.trusted.packages: com.hospital.model

logging:
  level:
    com.hospital: DEBUG
```

**docker-compose.yml:**
```yaml
version: '3.8'

services:
  # Artemis (JMS)
  artemis:
    image: apache/activemq-artemis:latest
    ports:
      - "61616:61616"
      - "8161:8161"
    environment:
      ARTEMIS_USERNAME: admin
      ARTEMIS_PASSWORD: admin
  
  # RabbitMQ
  rabbitmq:
    image: rabbitmq:3-management
    ports:
      - "5672:5672"
      - "15672:15672"
    environment:
      RABBITMQ_DEFAULT_USER: guest
      RABBITMQ_DEFAULT_PASS: guest
  
  # Zookeeper (for Kafka)
  zookeeper:
    image: confluentinc/cp-zookeeper:latest
    environment:
      ZOOKEEPER_CLIENT_PORT: 2181
    ports:
      - "2181:2181"
  
  # Kafka
  kafka:
    image: confluentinc/cp-kafka:latest
    depends_on:
      - zookeeper
    ports:
      - "9092:9092"
    environment:
      KAFKA_ZOOKEEPER_CONNECT: zookeeper:2181
      KAFKA_ADVERTISED_LISTENERS: PLAINTEXT://localhost:9092
      KAFKA_OFFSETS_TOPIC_REPLICATION_FACTOR: 1
```

### Running the Application

**Step 1: Start Brokers**
```powershell
# In project root
docker-compose up -d

# Verify services
docker ps

# Access management consoles:
# Artemis: http://localhost:8161 (admin/admin)
# RabbitMQ: http://localhost:15672 (guest/guest)
```

**Step 2: Run Application**
```powershell
# In VS Code terminal
./mvnw spring-boot:run

# Or use Spring Boot Dashboard in VS Code
```

**Step 3: Test with cURL**
```powershell
curl -X POST http://localhost:8080/api/appointments \
  -H "Content-Type: application/json" \
  -d '{
    "patientName": "John Doe",
    "patientEmail": "john.doe@example.com",
    "patientPhone": "+1234567890",
    "patientId": "P123",
    "doctorName": "Dr. Smith",
    "department": "Cardiology",
    "appointmentTime": "2025-01-15T10:00:00",
    "type": "URGENT"
  }'
```

**Expected Flow:**
```
1. POST /api/appointments
2. Controller creates appointment
3. Sends to JMS queue (SMS)
4. Sends to RabbitMQ exchange (Email, routed by type)
5. Publishes to Kafka topic (Analytics)
6. Returns HTTP 201 Created

Background:
7. JMS Consumer receives → Sends SMS
8. RabbitMQ Consumer receives → Sends Email
9. Kafka Consumer receives → Logs analytics
```

### Sequence Diagram: Complete Message Flow

```mermaid
sequenceDiagram
    participant Client
    participant Controller
    participant JMSProducer as JMS Producer
    participant RabbitProducer as RabbitMQ Producer
    participant KafkaProducer as Kafka Producer
    participant Artemis as Artemis Broker
    participant RabbitMQ as RabbitMQ Broker
    participant Kafka as Kafka Cluster
    participant JMSConsumer as JMS Consumer
    participant RabbitConsumer as RabbitMQ Consumer
    participant KafkaConsumer as Kafka Consumer
    participant SMS as SMS Service
    participant Email as Email Service
    participant Analytics as Analytics Service

    Client->>Controller: POST /api/appointments
    Note over Controller: Generate appointment ID
    
    par Async Messaging
        Controller->>JMSProducer: sendSmsNotification()
        JMSProducer->>Artemis: convertAndSend(queue, appointment)
        Note over Artemis: Store in appointment.sms.queue
        
        Controller->>RabbitProducer: sendEmailNotification()
        RabbitProducer->>RabbitMQ: convertAndSend(exchange, routingKey, appointment)
        Note over RabbitMQ: Route to appropriate queue<br/>based on type
        
        Controller->>KafkaProducer: publishAppointmentCreated()
        KafkaProducer->>Kafka: send(topic, patientId, appointment)
        Note over Kafka: Append to partition<br/>(determined by patientId)
    end
    
    Controller-->>Client: HTTP 201 Created

    par Consumer Processing
        Artemis->>JMSConsumer: @JmsListener triggered
        JMSConsumer->>SMS: send(phone, message)
        SMS-->>JMSConsumer: SMS sent
        JMSConsumer->>Artemis: Acknowledge
        
        RabbitMQ->>RabbitConsumer: @RabbitListener triggered
        RabbitConsumer->>Email: sendEmail(address, content)
        Email-->>RabbitConsumer: Email sent
        RabbitConsumer->>RabbitMQ: Acknowledge
        
        Kafka->>KafkaConsumer: @KafkaListener triggered
        KafkaConsumer->>Analytics: trackAppointmentCreated()
        Analytics-->>KafkaConsumer: Event logged
        KafkaConsumer->>Kafka: Commit offset
    end
```

### Internal Architecture: Spring Messaging Components

```mermaid
graph TB
    subgraph "Spring Application Context"
        Controller[AppointmentController]
        
        subgraph "JMS Layer"
            JmsTemplate[JmsTemplate]
            JmsConnectionFactory[ConnectionFactory]
            JmsListener[JmsListenerContainer]
        end
        
        subgraph "RabbitMQ Layer"
            RabbitTemplate[RabbitTemplate]
            RabbitConnectionFactory[CachingConnectionFactory]
            RabbitListener[SimpleMessageListenerContainer]
        end
        
        subgraph "Kafka Layer"
            KafkaTemplate[KafkaTemplate]
            KafkaProducerFactory[ProducerFactory]
            KafkaConsumerFactory[ConsumerFactory]
            KafkaListener[KafkaListenerContainer]
        end
        
        Controller --> JmsTemplate
        Controller --> RabbitTemplate
        Controller --> KafkaTemplate
        
        JmsTemplate --> JmsConnectionFactory
        JmsListener --> JmsConnectionFactory
        
        RabbitTemplate --> RabbitConnectionFactory
        RabbitListener --> RabbitConnectionFactory
        
        KafkaTemplate --> KafkaProducerFactory
        KafkaListener --> KafkaConsumerFactory
    end
    
    JmsConnectionFactory -.->|TCP| ArtemisOut[Artemis :61616]
    RabbitConnectionFactory -.->|AMQP| RabbitMQOut[RabbitMQ :5672]
    KafkaProducerFactory -.->|Kafka Protocol| KafkaOut[Kafka :9092]
    KafkaConsumerFactory -.->|Kafka Protocol| KafkaOut
    
    ArtemisIn[Artemis :61616] -.->|Push| JmsListener
    RabbitMQIn[RabbitMQ :5672] -.->|Push| RabbitListener
    KafkaIn[Kafka :9092] -.->|Poll| KafkaListener
```

### Senior Java Engineer Interview Questions

### Question 1: Message Ordering Guarantee

**Scenario:** You're processing financial transactions where order matters (deposit before withdrawal). Which messaging system provides ordering, and how do you configure it?

**Answer:**

**JMS:** Queue-level ordering (FIFO within single queue)
```java
@JmsListener(destination = "transaction.queue", concurrency = "1-1")
public void processTransaction(Transaction tx) {
    // Single consumer = ordering preserved
}
// Multiple consumers = ordering NOT guaranteed
```

**RabbitMQ:** Queue-level ordering
```java
@RabbitListener(queues = "transaction.queue")
public void processTransaction(Transaction tx, Channel channel,
                                @Header(AmqpHeaders.DELIVERY_TAG) long tag) 
        throws IOException {
    processInOrder(tx);
    channel.basicAck(tag, false);
}
// Prefetch=1 ensures one message at a time
```

**Kafka:** Partition-level ordering (BEST for ordered processing)
```java
// Producer: Use account ID as key
kafkaTemplate.send("transactions", accountId, transaction);
// All transactions for accountId → same partition → ordered

// Consumer: One consumer per partition
@KafkaListener(topics = "transactions", groupId = "processor", concurrency = "3")
public void processTransaction(Transaction tx) {
    // Each partition processed sequentially by one consumer
}
```

**Recommendation: Use Kafka with entity ID as key** for scalable ordered processing.

### Question 2: Handling Broker Downtime

**Scenario:** RabbitMQ broker goes down for 30 minutes. What happens to your application, and how do you handle it?

**Answer:**

**Problem:**
```java
// Producer
rabbitTemplate.convertAndSend("exchange", "key", message);
// Throws AmqpException if broker down
// Application crashes or returns 500 to client
```

**Solution 1: Retry with Backoff**
```java
@Bean
public RabbitTemplate rabbitTemplate(ConnectionFactory connectionFactory) {
    RabbitTemplate template = new RabbitTemplate(connectionFactory);
    
    RetryTemplate retryTemplate = new RetryTemplate();
    ExponentialBackOffPolicy backOffPolicy = new ExponentialBackOffPolicy();
    backOffPolicy.setInitialInterval(1000);
    backOffPolicy.setMultiplier(2.0);
    backOffPolicy.setMaxInterval(10000);
    
    retryTemplate.setBackOffPolicy(backOffPolicy);
    template.setRetryTemplate(retryTemplate);
    
    return template;
}
```

**Solution 2: Async Send with Fallback**
```java
public void sendWithFallback(Appointment appointment) {
    try {
        rabbitTemplate.convertAndSend("exchange", "key", appointment);
    } catch (AmqpException e) {
        log.error("RabbitMQ unavailable, storing in fallback queue", e);
        fallbackQueue.add(appointment);  // In-memory or DB queue
        
        // Scheduled task retries fallback queue when broker recovers
    }
}
```

**Solution 3: Circuit Breaker**
```java
@CircuitBreaker(name = "rabbitmq", fallbackMethod = "sendToFallback")
public void sendNotification(Appointment appointment) {
    rabbitTemplate.convertAndSend("exchange", "key", appointment);
}

public void sendToFallback(Appointment appointment, Exception e) {
    log.error("Circuit open, using fallback", e);
    alternateNotificationService.send(appointment);
}
```

### Question 3: Performance Optimization

**Scenario:** Your Kafka consumer processes 100 messages/second, but you need to reach 1000/second. How do you optimize?

**Answer:**

**Current Bottleneck:**
```java
@KafkaListener(topics = "appointments", groupId = "processor")
public void handle(Appointment appointment) {
    Thread.sleep(10);  // 10ms processing time
    // Throughput: 100 msg/sec
}
```

**Optimization 1: Increase Concurrency**
```yaml
spring:
  kafka:
    listener:
      concurrency: 10  # 10 concurrent consumers

# Throughput: 10 consumers * 100 msg/sec = 1000 msg/sec
```

**Optimization 2: Batch Processing**
```java
@KafkaListener(topics = "appointments", groupId = "processor",
               containerFactory = "batchListenerFactory")
public void handleBatch(List<Appointment> appointments) {
    // Process 100 messages in one batch
    bulkProcessor.process(appointments);  // Single DB transaction
    // Reduces overhead, increases throughput
}
```

**Optimization 3: Increase Partitions**
```powershell
# Create topic with 20 partitions
kafka-topics --create --topic appointments \
  --partitions 20 \
  --replication-factor 3

# Deploy 20 consumer instances
# Total: 20 partitions * 50 msg/sec each = 1000 msg/sec
```

**Optimization 4: Async Processing**
```java
@KafkaListener(topics = "appointments", groupId = "processor")
public void handle(Appointment appointment, Acknowledgment ack) {
    CompletableFuture.runAsync(() -> {
        processAppointment(appointment);
    }, executorService);
    
    ack.acknowledge();  // Acknowledge immediately, process async
    // Consumer fetches next message without waiting
}
```

**Complete Solution:** Combine concurrency + batch processing + more partitions.

---

## Conclusion

You've mastered:
- **JMS:** Java standard for messaging (ActiveMQ, Artemis)
- **RabbitMQ/AMQP:** Advanced routing with exchanges and bindings
- **Kafka:** Distributed streaming platform with partitions and consumer groups
- **Spring Integration:** JmsTemplate, RabbitTemplate, KafkaTemplate, @Listeners
- **Production Patterns:** Error handling, retries, dead letter queues, idempotency

**Next Steps:**
- Implement distributed tracing (Zipkin/Jaeger) across messaging
- Add schema registry for Kafka (Avro/Protobuf)
- Explore Kafka Streams for real-time processing
- Implement SAGA pattern for distributed transactions

---

**Session 9 Complete! ✅**





