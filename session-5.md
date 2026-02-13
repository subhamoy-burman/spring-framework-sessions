# Session 5: Working with Configuration Properties

## Step 1: The Blueprint - Concept Mapping & Table of Contents

### 🗺️ Concept Map: Spring → .NET Translation

| **Spring Concept** | **.NET/ASP.NET Core Equivalent** | **Notes** |
|-------------------|----------------------------------|-----------|
| `@ConfigurationProperties` | `IOptions<T>`, `IConfiguration` binding | Spring binds to POJOs; .NET uses options pattern |
| `application.yml` / `application.properties` | `appsettings.json` | Both support hierarchical config |
| Spring Environment Abstraction | `IConfiguration` interface | Central config access point |
| Property Sources (JVM, env vars, files) | Configuration Providers (JSON, env, cmd) | Similar layered approach |
| `@Profile` | Environment-based `appsettings.{env}.json` | Both enable env-specific config |
| `@Validated` on config properties | `IValidateOptions<T>` | Spring uses JSR-380; .NET uses DataAnnotations |
| `server.port` | `Kestrel:Endpoints:Http:Url` | Web server configuration |
| Embedded Tomcat/Jetty configuration | Kestrel configuration | Both embedded web servers |
| Logback configuration | Serilog/NLog/ILogger | Logging abstraction layers |
| `spring.datasource.*` | Connection strings in config | Database connection setup |

### 📚 Sequential Learning Path

**Foundation Layer:**
1. **Configuration Types** - Bean wiring vs. property injection
2. **Spring Environment** - Property source abstraction and hierarchy
3. **Property Resolution** - How Spring resolves config from multiple sources

**Autoconfiguration Fine-Tuning:**
4. **DataSource Properties** - Database configuration without explicit beans
5. **Embedded Server** - Port, SSL, and server tuning
6. **Logging Framework** - Logback levels and file output

**Custom Configuration:**
7. **@ConfigurationProperties** - Creating your own configurable beans
8. **Holder Pattern** - Separating config from business logic
9. **Metadata** - IDE support and documentation

**Environment Management:**
10. **Spring Profiles** - Environment-specific configurations
11. **Profile Activation** - Runtime profile selection
12. **Conditional Beans** - Profile-based bean creation

### ⚠️ Deprecation & Modernization Notes

**Deprecated/Legacy Approaches:**
- ❌ **XML Configuration** (`applicationContext.xml`) - Still supported but discouraged in Boot 3.x
- ❌ **Spring Boot 2.x `@ConfigurationPropertiesBinding`** - Simplified in 3.x
- ❌ **`spring.profiles` (singular)** in YAML - Use `spring.config.activate.on-profile` in Boot 2.4+

**Modern Spring Boot 3.3+ / Java 21+ Approaches:**
- ✅ **Java Records for Config Properties** - Immutable config with less boilerplate
- ✅ **Constructor Binding** - Preferred over setter injection for immutability
- ✅ **Virtual Threads** - Configure with `spring.threads.virtual.enabled=true`
- ✅ **Native Hints** - GraalVM native image configuration
- ✅ **Observability** - Built-in metrics and tracing properties

---

## Step 2: Bean Wiring vs Property Injection - The Foundation

### 🎯 Core Distinction

Think of building a house:
- **Bean Wiring** = Deciding WHAT rooms exist and HOW they connect (architecture)
- **Property Injection** = Choosing paint colors, furniture, and fixtures (customization)

### Bean Wiring: Structural Configuration

**Definition:** Declares which components exist in the application context and their dependencies.

**Pre-Boot Example:**
```java
@Bean
public DataSource dataSource() {
    return new EmbeddedDatabaseBuilder()
        .setType(H2)
        .addScript("taco_schema.sql")
        .build();
}
```

Here we:
1. Create a DataSource bean
2. Wire it to use H2
3. Set schema scripts

**Spring Boot Autoconfiguration:** Boot detects H2 on classpath and creates this bean automatically—no wiring needed.

### Property Injection: Behavioral Configuration

**Definition:** Sets VALUES on existing beans without declaring the bean itself.

**With Boot:**
```yaml
spring:
  datasource:
    schema: taco_schema.sql
```

The DataSource already exists (autowired); we just tune its behavior.

### 🏥 Real-World Analogy: Hospital System

**Scenario:** You're building a patient records system.

**Bean Wiring:**
- "We need a Database component"
- "We need a SecurityManager component"
- "SecurityManager depends on Database"

**Property Injection:**
- "Database should connect to `jdbc:mysql://prod-db:3306/patients`"
- "SecurityManager should require 2FA"
- "Session timeout = 30 minutes"

### ✅ Checkpoint Question 1

**Q:** Your team has an existing `EmailService` bean. You need to configure SMTP server details differently for dev and prod. Should you use bean wiring or property injection?

**A:** **Property Injection.** The EmailService bean structure doesn't change—only its configuration values do. Define `email.smtp.host`, `email.smtp.port` properties and inject them.

Bean wiring would mean creating separate `@Bean` methods for each environment—unnecessary duplication.

---

## Step 3: Spring Environment Abstraction - The Configuration Hub

### 🌐 The Central Property Dispatcher

The **Spring Environment** is like a master switchboard—it collects configuration from multiple sources and routes values to beans that need them.

### From First Principles: The Problem

Your app needs configuration. But configuration comes from everywhere:
- Files (`application.yml`)
- Environment variables (`DB_PASSWORD=secret`)
- Command-line args (`--server.port=8080`)
- JVM properties (`-Dspring.profiles.active=prod`)

**Challenge:** How does a bean know where to look? Checking all sources manually = chaos.

**Solution:** The Environment abstraction provides ONE unified interface.

### Property Source Hierarchy (Precedence Order - Highest to Lowest)

1. **Command-line arguments** (`--server.port=9090`)
2. **JVM system properties** (`-Dserver.port=9090`)
3. **OS environment variables** (`SERVER_PORT=9090`)
4. **Profile-specific files** (`application-prod.yml`)
5. **Default application file** (`application.yml`)

**Rule:** Higher sources override lower ones.

### 🏥 Healthcare Example

Your patient system needs a database URL:

```yaml
# application.yml (lowest priority)
spring:
  datasource:
    url: jdbc:h2:mem:testdb
```

**Scenario 1 - Development:** No overrides → uses H2 in-memory

**Scenario 2 - Production:** Set env variable
```bash
export SPRING_DATASOURCE_URL=jdbc:mysql://prod-db/patients
```
Result: MySQL overrides H2

### ✅ Checkpoint Question 2

**Q:** Your prod server has `SPRING_DATASOURCE_URL` env var set. A developer runs the app locally with `--spring.datasource.url=jdbc:h2:mem:dev`. Which wins?

**A:** **Command-line argument wins.** It has higher precedence than environment variables. The developer's local H2 will be used, not the prod MySQL. This is intentional—allows local testing without changing env vars.

---

## Step 4: Fine-Tuning Autoconfiguration - DataSource Configuration

### 🗄️ Configuring Database Without Explicit Beans

**The Old Way (Pre-Boot):**
```java
@Bean
public DataSource dataSource() {
    DriverManagerDataSource ds = new DriverManagerDataSource();
    ds.setUrl("jdbc:mysql://localhost/mydb");
    ds.setUsername("user");
    ds.setPassword("pass");
    return ds;
}
```

**The Boot Way:** Let autoconfiguration create the bean; you provide values.

### Essential DataSource Properties

```yaml
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/patients_db
    username: healthcare_user
    password: secure_password
    driver-class-name: com.mysql.cj.jdbc.Driver  # Usually auto-detected
```

### Connection Pooling - Performance Critical

Spring Boot auto-selects a connection pool (priority order):
1. **HikariCP** (default, fastest)
2. Tomcat JDBC Pool
3. Apache DBCP2

**HikariCP Configuration:**
```yaml
spring:
  datasource:
    hikari:
      maximum-pool-size: 10
      minimum-idle: 5
      connection-timeout: 30000
      idle-timeout: 600000
```

### Schema Initialization

```yaml
spring:
  datasource:
    schema:
      - schema/patient_table.sql
      - schema/appointment_table.sql
    data:
      - data/initial_patients.sql
```

**Order:** `schema` runs first (CREATE TABLE), then `data` (INSERT).

### JNDI Data Source (Enterprise Container)

```yaml
spring:
  datasource:
    jndi-name: java:/comp/env/jdbc/PatientsDS
```

When `jndi-name` is set, other properties (url, username) are ignored—container manages the connection.

### ✅ Checkpoint Question 3

**Q:** Your hospital app connects to MySQL in prod but H2 for local dev. How do you configure this without changing code?

**A:** Use profiles:
```yaml
# application-dev.yml
spring:
  datasource:
    url: jdbc:h2:mem:testdb

# application-prod.yml
spring:
  datasource:
    url: jdbc:mysql://prod-db:3306/patients
    username: prod_user
    password: ${DB_PASSWORD}  # From env var
```

Activate with `--spring.profiles.active=dev` or `prod`. The bean is the same; only properties differ.

---

## Step 5: Embedded Server Configuration

### 🌐 Tuning the Servlet Container

Spring Boot embeds Tomcat (default), Jetty, or Undertow. No separate server installation needed.

### Port Configuration

**Basic:**
```yaml
server:
  port: 8080  # Default
```

**Random Port (Testing):**
```yaml
server:
  port: 0  # Assigns random available port
```

**Why?** Integration tests running in parallel shouldn't clash on hardcoded ports. Each test gets a unique port.

### HTTPS/SSL Configuration

**Step 1 - Generate Keystore:**
```bash
keytool -keystore mykeys.jks -genkey -alias tomcat -keyalg RSA
```
Enter password (e.g., `letmein`).

**Step 2 - Configure Server:**
```yaml
server:
  port: 8443
  ssl:
    key-store: classpath:keystore/mykeys.jks
    key-store-password: letmein
    key-password: letmein
    key-store-type: JKS
```

**Result:** App listens on HTTPS at `https://localhost:8443`

### Additional Server Tuning

```yaml
server:
  tomcat:
    threads:
      max: 200           # Max concurrent requests
      min-spare: 10      # Minimum idle threads
    connection-timeout: 20000
  compression:
    enabled: true        # Gzip responses
    min-response-size: 1024
```

### 🏥 Healthcare Scenario

Patient portal requires HTTPS (HIPAA compliance). Development uses HTTP, production uses SSL.

```yaml
# application-dev.yml
server:
  port: 8080

# application-prod.yml
server:
  port: 8443
  ssl:
    key-store: file:///etc/certs/prod.jks
    key-store-password: ${SSL_KEYSTORE_PASSWORD}
```

### ✅ Checkpoint Question 4

**Q:** Your integration tests keep failing with "Address already in use." Three test suites run concurrently. What's the fix?

**A:** Set `server.port=0` in test configuration. Each test instance will bind to a random available port, eliminating conflicts. Access actual port via `@LocalServerPort` in tests.

---

## Step 6: Logging Configuration

### 📋 Default Logging Stack

Spring Boot uses **Logback** by default:
- Console output
- INFO level
- Pattern: `timestamp [thread] level logger - message`

### Setting Log Levels

```yaml
logging:
  level:
    root: WARN                              # Everything defaults to WARN
    com.healthcare.patients: DEBUG          # Our app: DEBUG
    org.springframework.web: INFO           # Spring web: INFO
    org.hibernate.SQL: DEBUG                # Show SQL queries
```

**Shorthand:**
```yaml
logging:
  level:
    root: WARN
    com.healthcare: DEBUG
```

### File-Based Logging

```yaml
logging:
  file:
    name: /var/logs/healthcare-app.log      # Specific file
    path: /var/logs/                        # Directory (creates spring.log)
  logback:
    rollingpolicy:
      max-file-size: 10MB                   # Rotate at 10MB
      max-history: 30                       # Keep 30 days
```

### Custom Pattern

```yaml
logging:
  pattern:
    console: "%d{HH:mm:ss.SSS} [%thread] %-5level %logger{36} - %msg%n"
    file: "%d{yyyy-MM-dd HH:mm:ss} - %msg%n"
```

### Full Control: logback-spring.xml

Place in `src/main/resources`:
```xml
<configuration>
    <appender name="FILE" class="ch.qos.logback.core.FileAppender">
        <file>logs/app.log</file>
        <encoder>
            <pattern>%d{HH:mm:ss} %-5level %logger{35} - %msg%n</pattern>
        </encoder>
    </appender>
    <root level="INFO">
        <appender-ref ref="FILE"/>
    </root>
</configuration>
```

### ✅ Checkpoint Question 5

**Q:** Production logs are filled with DEBUG messages from Spring Framework, but your app logs are at INFO. How do you reduce noise?

**A:**
```yaml
logging:
  level:
    root: INFO                    # Keep app at INFO
    org.springframework: WARN     # Reduce Spring to WARN
    org.hibernate: WARN           # Reduce Hibernate too
```

Target broad packages to reduce verbosity without affecting your code.

---

## Step 7: Creating Custom Configuration Properties

### 🎨 Making Your Beans Configurable

**Scenario:** Patient list shows 20 recent appointments by default. Operations team wants to tune this without redeployment.

### The @ConfigurationProperties Annotation

**Before - Hardcoded:**
```java
@Controller
public class AppointmentController {
    
    @GetMapping("/appointments")
    public String list(Model model) {
        Pageable pageable = PageRequest.of(0, 20);  // Hardcoded!
        model.addAttribute("appointments", 
            appointmentRepo.findRecent(pageable));
        return "appointments";
    }
}
```

**After - Configurable:**
```java
@Controller
@ConfigurationProperties(prefix = "healthcare.appointments")
public class AppointmentController {
    
    private int pageSize = 20;  // Default

    public void setPageSize(int pageSize) {
        this.pageSize = pageSize;
    }
    
    @GetMapping("/appointments")
    public String list(Model model) {
        Pageable pageable = PageRequest.of(0, pageSize);
        model.addAttribute("appointments", 
            appointmentRepo.findRecent(pageable));
        return "appointments";
    }
}
```

**Configuration:**
```yaml
healthcare:
  appointments:
    pageSize: 15  # Override default
```

### Adding Validation

```java
@ConfigurationProperties(prefix = "healthcare.appointments")
@Validated
public class AppointmentController {
    
    @Min(5)
    @Max(100)
    private int pageSize = 20;
    
    // setter...
}
```

**Invalid Config:**
```yaml
healthcare:
  appointments:
    pageSize: 200  # FAILS: exceeds @Max(100)
```

Application won't start—immediate feedback.

### ✅ Checkpoint Question 6

**Q:** You add `@ConfigurationProperties(prefix="app")` and property `app.maxRetries=5` in YAML. App starts but value isn't injected. Why?

**A:** Missing setter method. Spring requires `setMaxRetries(int value)` for property binding. Add:
```java
public void setMaxRetries(int maxRetries) {
    this.maxRetries = maxRetries;
}
```

Or use constructor binding (modern approach).

---

## Step 8: Configuration Property Holders Pattern

### 📦 Separating Configuration from Logic

**Problem:** Mixing configuration with business logic clutters controllers.

**Solution:** Extract to dedicated configuration holder beans.

### Creating a Holder Class

```java
@Component
@ConfigurationProperties(prefix = "healthcare.appointments")
@Validated
@Data  // Lombok: generates getters/setters
public class AppointmentProperties {
    
    @Min(5)
    @Max(100)
    private int pageSize = 20;
    
    @Min(1)
    private int cacheTimeoutMinutes = 30;
    
    private boolean enableReminders = true;
}
```

### Injecting the Holder

```java
@Controller
public class AppointmentController {
    
    private final AppointmentProperties props;
    
    public AppointmentController(AppointmentProperties props) {
        this.props = props;
    }
    
    @GetMapping("/appointments")
    public String list(Model model) {
        Pageable pageable = PageRequest.of(0, props.getPageSize());
        model.addAttribute("appointments", 
            appointmentRepo.findRecent(pageable));
        return "appointments";
    }
}
```

### Benefits

1. **Reusability** - Multiple classes can inject `AppointmentProperties`
2. **Testability** - Easy to mock or set values in tests
3. **Maintainability** - All appointment config in one place
4. **Type Safety** - Compile-time checking vs string property names

### Modern Approach: Java Records (Boot 3+)

```java
@ConfigurationProperties(prefix = "healthcare.appointments")
public record AppointmentProperties(
    @Min(5) @Max(100) int pageSize,
    @Min(1) int cacheTimeoutMinutes,
    boolean enableReminders
) {
    // Constructor binding - immutable
}
```

No `@Component` needed—register via `@EnableConfigurationProperties(AppointmentProperties.class)` on main class.

### ✅ Checkpoint Question 7

**Q:** Should you use holder classes for every property, even single values like `app.name`?

**A:** No. Holders make sense when you have **multiple related properties** forming logical groups. For single properties, inject directly via `@Value("${app.name}")` or access from Environment. Overhead isn't worth it.

---

## Step 9: Configuration Property Metadata

### 📝 IDE Support Through Metadata

**Problem:** Custom properties show warnings in IDE. No autocomplete or documentation.

**Solution:** Create metadata file.

### Creating Metadata

**Location:** `src/main/resources/META-INF/additional-spring-configuration-metadata.json`

```json
{
  "properties": [
    {
      "name": "healthcare.appointments.page-size",
      "type": "java.lang.Integer",
      "description": "Maximum number of appointments to display per page",
      "defaultValue": 20
    },
    {
      "name": "healthcare.appointments.enable-reminders",
      "type": "java.lang.Boolean",
      "description": "Whether to send appointment reminder notifications",
      "defaultValue": true
    }
  ]
}
```

### IDE Benefits

1. **Autocomplete** - Type `healthcare.` and see suggestions
2. **Documentation** - Hover to see descriptions
3. **Type Checking** - IDE warns if you set string for integer property
4. **Deprecation Notices** - Mark old properties

### Quick Fix in Spring Tool Suite

1. Cursor on property with warning
2. Press `Ctrl+1` (Windows/Linux) or `Cmd+1` (Mac)
3. Select "Create Metadata for..."
4. Edit generated file

### Property Naming Conventions

Spring relaxes naming:
- `pageSize` (camelCase in Java)
- `page-size` (kebab-case in YAML)
- `page_size` (snake_case)
- `PAGESIZE` (uppercase)

All equivalent! Use kebab-case in YAML (community standard).

### ✅ Checkpoint Question 8

**Q:** You add metadata but autocomplete still doesn't work. What's missing?

**A:** Metadata file must be in the **compiled output**. Check `target/classes/META-INF/`. If missing, rebuild project. Also ensure Spring Boot Configuration Processor dependency is in pom.xml/build.gradle.

---

## Step 10: Spring Profiles - Environment-Specific Configuration

### 🌍 The Multi-Environment Challenge

**Reality:** Your app runs in multiple environments with different needs:
- **Dev** - H2 database, DEBUG logging, mock services
- **Staging** - MySQL, INFO logging, real external services
- **Production** - MySQL cluster, WARN logging, monitoring enabled

**Bad Solution:** Manually edit config before deployment 🚫

**Good Solution:** Spring Profiles 🎯

### What Are Profiles?

Profiles are **named configurations** that activate conditionally. Think of them as configuration "modes."

### Profile-Specific Property Files

**File naming:** `application-{profile}.yml`

```
src/main/resources/
  ├── application.yml           # Common to all
  ├── application-dev.yml       # Dev-specific
  ├── application-staging.yml   # Staging-specific
  └── application-prod.yml      # Production-specific
```

**application.yml** (defaults):
```yaml
healthcare:
  appointments:
    pageSize: 20

logging:
  level:
    root: INFO
```

**application-dev.yml**:
```yaml
spring:
  datasource:
    url: jdbc:h2:mem:testdb

logging:
  level:
    com.healthcare: DEBUG
```

**application-prod.yml**:
```yaml
spring:
  datasource:
    url: jdbc:mysql://prod-cluster/patients
    username: prod_user
    password: ${DB_PASSWORD}

logging:
  level:
    root: WARN
```

### Multi-Document YAML (Alternative)

Single `application.yml` with sections:

```yaml
# Common properties
logging:
  level:
    root: INFO

---
spring:
  config:
    activate:
      on-profile: dev
  datasource:
    url: jdbc:h2:mem:testdb

---
spring:
  config:
    activate:
      on-profile: prod
  datasource:
    url: jdbc:mysql://prod-cluster/patients
```

**Note:** Boot 2.4+ uses `spring.config.activate.on-profile` (not `spring.profiles`).

### ✅ Checkpoint Question 9

**Q:** You have `application.yml` with `server.port=8080` and `application-prod.yml` with `server.port=443`. When prod profile is active, which port is used?

**A:** **Port 443.** Profile-specific properties **override** default properties. The resolution order: prod profile → default profile.

---

## Step 11: Activating and Managing Profiles

### 🎛️ Making Profiles Active

Profiles are dormant until activated. Multiple activation methods exist.

### Method 1: Environment Variable (Recommended for Production)

```bash
export SPRING_PROFILES_ACTIVE=prod
java -jar healthcare-app.jar
```

**Why recommended?** Doesn't require code/config changes. Infrastructure controls environment.

### Method 2: Command-Line Argument

```bash
java -jar healthcare-app.jar --spring.profiles.active=dev
```

**Use case:** Quick local testing with different profiles.

### Method 3: Application Properties (Discouraged)

```yaml
spring:
  profiles:
    active: prod
```

**Problem:** Makes prod the default everywhere. Defeats the purpose of profiles.

### Multiple Active Profiles

You can activate several profiles simultaneously:

```bash
export SPRING_PROFILES_ACTIVE=prod,monitoring,audit
```

Properties merge. Later profiles override earlier ones if conflicts exist.

**Example:**
- `application-prod.yml`: `server.port=443`
- `application-monitoring.yml`: `server.port=8443`

Result: Port 8443 (monitoring wins, it's last)

### Profile Groups (Boot 2.4+)

Group related profiles:

```yaml
spring:
  profiles:
    group:
      production:
        - prod
        - monitoring
        - metrics
```

Activate with:
```bash
--spring.profiles.active=production
```

All three profiles (prod, monitoring, metrics) become active.

### Cloud Platform Auto-Activation

Cloud Foundry automatically activates the `cloud` profile when detecting that environment.

### ✅ Checkpoint Question 10

**Q:** You set `SPRING_PROFILES_ACTIVE=staging` on the server, but run locally with `--spring.profiles.active=dev`. Which profile is used?

**A:** **Dev profile.** Command-line arguments have higher precedence than environment variables. This allows developers to override server defaults for local testing.

---

## Step 12: Conditional Bean Creation with @Profile

### 🔀 Profile-Specific Beans

Sometimes you need entirely different beans per environment—not just different property values.

### Basic Bean Profiling

```java
@Configuration
public class DataLoaderConfig {
    
    @Bean
    @Profile("dev")
    public CommandLineRunner loadTestData(PatientRepository repo) {
        return args -> {
            repo.save(new Patient("John Doe", "123-45-6789"));
            repo.save(new Patient("Jane Smith", "987-65-4321"));
            System.out.println("Test data loaded for DEV");
        };
    }
    
    @Bean
    @Profile("prod")
    public CommandLineRunner validateProduction() {
        return args -> {
            System.out.println("Production mode - no test data");
        };
    }
}
```

**Result:**
- Dev: Test patients created
- Prod: Only validation message

### Multiple Profiles

```java
@Bean
@Profile({"dev", "staging"})
public EmailService mockEmailService() {
    return new MockEmailService();  // Logs instead of sending
}

@Bean
@Profile("prod")
public EmailService realEmailService() {
    return new SendGridEmailService();  // Actually sends emails
}
```

### Profile Negation

```java
@Bean
@Profile("!prod")  // Active UNLESS prod is active
public CommandLineRunner debugInfo() {
    return args -> {
        System.out.println("Debug information enabled");
    };
}
```

Runs in dev, staging, test—any profile except prod.

### Class-Level Profiling

```java
@Configuration
@Profile("dev")
public class DevSecurityConfig {
    
    @Bean
    public SecurityFilterChain devSecurity(HttpSecurity http) {
        return http
            .authorizeHttpRequests(auth -> auth.anyRequest().permitAll())
            .csrf().disable()
            .build();
    }
}

@Configuration
@Profile("prod")
public class ProdSecurityConfig {
    
    @Bean
    public SecurityFilterChain prodSecurity(HttpSecurity http) {
        return http
            .authorizeHttpRequests(auth -> auth.anyRequest().authenticated())
            .oauth2Login()
            .build();
    }
}
```

Entire config classes can be profile-specific.

### ✅ Checkpoint Question 11

**Q:** You have `@Profile("!prod && !staging")`. Does this work?

**A:** **No.** Spring doesn't support `&&` operators in `@Profile`. Use separate annotations:
```java
@Profile("!prod")
@Profile("!staging")
```

Or combine with profile expressions in Boot 3+:
```java
@Profile("!prod & !staging")
```

Note: `&` (single) for AND, `|` for OR, `!` for NOT.

---

---

# PART II: SCENARIO-DRIVEN IMPLEMENTATION

## Healthcare Patient Management System

### 📋 Use Case Overview

**System:** Digital Health Records Platform
**Core Features:**
- Patient registration and profile management
- Appointment scheduling
- Medical history tracking
- Prescription management

**Configuration Requirements:**
- **Dev:** In-memory H2, mock notifications, debug logging
- **Staging:** MySQL, test email server, info logging
- **Production:** MySQL cluster, real email/SMS, warn logging, SSL enabled

---

## VS Code Setup - From Scratch

### Prerequisites Installation

1. **Install JDK 21:**
   - Download from [Adoptium](https://adoptium.net/)
   - Verify: `java -version`

2. **Install Maven:**
   - Download from [maven.apache.org](https://maven.apache.org/)
   - Verify: `mvn -version`

3. **Install VS Code Extensions:**
   - **Extension Pack for Java** (Microsoft)
   - **Spring Boot Extension Pack** (VMware)
   - **Lombok Annotations Support**

### Project Initialization

**Open VS Code Terminal:**

```bash
# Navigate to workspace
cd C:\dev\projects

# Generate Spring Boot project
mvn archetype:generate \
  -DgroupId=com.healthcare \
  -DartifactId=patient-management \
  -DarchetypeArtifactId=maven-archetype-quickstart \
  -DinteractiveMode=false

cd patient-management
```

**Or use Spring Initializr:**
1. Press `Ctrl+Shift+P`
2. Type "Spring Initializr: Create a Maven Project"
3. Select:
   - Spring Boot 3.3.x
   - Java 21
   - Dependencies: Spring Web, Spring Data JPA, H2, MySQL, Lombok, Validation

### Folder Structure

```
patient-management/
├── src/
│   ├── main/
│   │   ├── java/com/healthcare/
│   │   │   ├── PatientManagementApplication.java
│   │   │   ├── config/
│   │   │   │   ├── AppProperties.java
│   │   │   │   ├── DevDataLoader.java
│   │   │   │   └── SecurityConfig.java
│   │   │   ├── domain/
│   │   │   │   ├── Patient.java
│   │   │   │   └── Appointment.java
│   │   │   ├── repository/
│   │   │   │   ├── PatientRepository.java
│   │   │   │   └── AppointmentRepository.java
│   │   │   ├── service/
│   │   │   │   ├── PatientService.java
│   │   │   │   └── NotificationService.java
│   │   │   └── controller/
│   │   │       └── PatientController.java
│   │   └── resources/
│   │       ├── application.yml
│   │       ├── application-dev.yml
│   │       ├── application-staging.yml
│   │       ├── application-prod.yml
│   │       ├── META-INF/
│   │       │   └── additional-spring-configuration-metadata.json
│   │       └── schema/
│   │           └── schema.sql
│   └── test/
│       └── java/com/healthcare/
├── pom.xml
└── README.md
```

---

## Implementation: Step-by-Step

### 1. Configuration Properties Holder

**File:** `src/main/java/com/healthcare/config/AppProperties.java`

```java
package com.healthcare.config;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import lombok.Data;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;
import org.springframework.validation.annotation.Validated;

@Component
@ConfigurationProperties(prefix = "healthcare")
@Validated
@Data
public class AppProperties {
    
    private PatientSettings patients = new PatientSettings();
    private AppointmentSettings appointments = new AppointmentSettings();
    private NotificationSettings notifications = new NotificationSettings();
    
    @Data
    public static class PatientSettings {
        @Min(5)
        @Max(100)
        private int listPageSize = 20;
        
        private boolean enableAudit = true;
    }
    
    @Data
    public static class AppointmentSettings {
        @Min(1)
        @Max(60)
        private int reminderHoursBefore = 24;
        
        @Min(15)
        private int minimumDurationMinutes = 30;
    }
    
    @Data
    public static class NotificationSettings {
        @NotBlank
        private String emailProvider = "mock";
        
        private boolean enableSms = false;
    }
}
```

### 2. Domain Entities

**File:** `src/main/java/com/healthcare/domain/Patient.java`

```java
package com.healthcare.domain;

import jakarta.persistence.*;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.time.LocalDate;

@Entity
@Table(name = "patients")
@Data
@NoArgsConstructor
public class Patient {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(nullable = false)
    private String firstName;
    
    @Column(nullable = false)
    private String lastName;
    
    @Column(unique = true, nullable = false)
    private String ssn;
    
    private LocalDate dateOfBirth;
    
    @Column(length = 500)
    private String medicalHistory;
    
    public Patient(String firstName, String lastName, String ssn) {
        this.firstName = firstName;
        this.lastName = lastName;
        this.ssn = ssn;
    }
}
```

**File:** `src/main/java/com/healthcare/domain/Appointment.java`

```java
package com.healthcare.domain;

import jakarta.persistence.*;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.time.LocalDateTime;

@Entity
@Table(name = "appointments")
@Data
@NoArgsConstructor
public class Appointment {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @ManyToOne
    @JoinColumn(name = "patient_id", nullable = false)
    private Patient patient;
    
    @Column(nullable = false)
    private LocalDateTime scheduledTime;
    
    private Integer durationMinutes;
    
    private String reason;
    
    @Enumerated(EnumType.STRING)
    private AppointmentStatus status = AppointmentStatus.SCHEDULED;
    
    public enum AppointmentStatus {
        SCHEDULED, COMPLETED, CANCELLED, NO_SHOW
    }
}
```

---

### 3. Repositories

**File:** `src/main/java/com/healthcare/repository/PatientRepository.java`

```java
package com.healthcare.repository;

import com.healthcare.domain.Patient;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

public interface PatientRepository extends JpaRepository<Patient, Long> {
    Page<Patient> findByLastNameContainingIgnoreCase(String lastName, Pageable pageable);
}
```

### 4. Service Layer with Configuration

**File:** `src/main/java/com/healthcare/service/PatientService.java`

```java
package com.healthcare.service;

import com.healthcare.config.AppProperties;
import com.healthcare.domain.Patient;
import com.healthcare.repository.PatientRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
@Slf4j
public class PatientService {
    
    private final PatientRepository patientRepository;
    private final AppProperties appProperties;
    
    public Page<Patient> findPatients(String lastName, int page) {
        int pageSize = appProperties.getPatients().getListPageSize();
        
        if (appProperties.getPatients().isEnableAudit()) {
            log.info("Fetching patients - page: {}, size: {}, filter: {}", 
                     page, pageSize, lastName);
        }
        
        PageRequest pageable = PageRequest.of(page, pageSize);
        return patientRepository.findByLastNameContainingIgnoreCase(
            lastName != null ? lastName : "", pageable);
    }
    
    public Patient savePatient(Patient patient) {
        Patient saved = patientRepository.save(patient);
        
        if (appProperties.getPatients().isEnableAudit()) {
            log.info("Patient saved: {} {} (ID: {})", 
                     saved.getFirstName(), saved.getLastName(), saved.getId());
        }
        
        return saved;
    }
}
```

**File:** `src/main/java/com/healthcare/service/NotificationService.java`

```java
package com.healthcare.service;

import com.healthcare.config.AppProperties;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
@Slf4j
public class NotificationService {
    
    private final AppProperties appProperties;
    
    public void sendAppointmentReminder(String patientEmail, String details) {
        String provider = appProperties.getNotifications().getEmailProvider();
        
        if ("mock".equals(provider)) {
            log.info("[MOCK EMAIL] To: {} | Subject: Appointment Reminder | Body: {}", 
                     patientEmail, details);
        } else {
            // Real email logic here
            log.info("Sending real email via {} to {}", provider, patientEmail);
        }
        
        if (appProperties.getNotifications().isEnableSms()) {
            log.info("[SMS] Reminder sent to patient");
        }
    }
}
```

---

### 5. Controller

**File:** `src/main/java/com/healthcare/controller/PatientController.java`

```java
package com.healthcare.controller;

import com.healthcare.domain.Patient;
import com.healthcare.service.PatientService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/patients")
@RequiredArgsConstructor
public class PatientController {
    
    private final PatientService patientService;
    
    @GetMapping
    public ResponseEntity<Page<Patient>> listPatients(
            @RequestParam(required = false) String lastName,
            @RequestParam(defaultValue = "0") int page) {
        
        return ResponseEntity.ok(patientService.findPatients(lastName, page));
    }
    
    @PostMapping
    public ResponseEntity<Patient> createPatient(@RequestBody Patient patient) {
        return ResponseEntity.ok(patientService.savePatient(patient));
    }
}
```

---

### 6. Profile-Specific Configuration

**File:** `src/main/resources/application.yml` (Defaults)

```yaml
spring:
  application:
    name: patient-management-system

healthcare:
  patients:
    listPageSize: 20
    enableAudit: true
  appointments:
    reminderHoursBefore: 24
    minimumDurationMinutes: 30
  notifications:
    emailProvider: mock
    enableSms: false

logging:
  level:
    root: INFO
    com.healthcare: INFO
```

**File:** `src/main/resources/application-dev.yml`

```yaml
spring:
  datasource:
    url: jdbc:h2:mem:healthcare_dev
    driverClassName: org.h2.Driver
    username: sa
    password:
  h2:
    console:
      enabled: true
      path: /h2-console
  jpa:
    hibernate:
      ddl-auto: create-drop
    show-sql: true

server:
  port: 8080

healthcare:
  patients:
    enableAudit: true
  notifications:
    emailProvider: mock

logging:
  level:
    com.healthcare: DEBUG
    org.hibernate.SQL: DEBUG
```

**File:** `src/main/resources/application-staging.yml`

```yaml
spring:
  datasource:
    url: jdbc:mysql://staging-db:3306/healthcare_staging
    username: staging_user
    password: ${DB_PASSWORD}
    hikari:
      maximum-pool-size: 10
  jpa:
    hibernate:
      ddl-auto: validate
    show-sql: false

server:
  port: 8080

healthcare:
  patients:
    listPageSize: 15
  notifications:
    emailProvider: sendgrid-test
    enableSms: false

logging:
  level:
    com.healthcare: INFO
```

**File:** `src/main/resources/application-prod.yml`

```yaml
spring:
  datasource:
    url: jdbc:mysql://prod-cluster:3306/healthcare_prod
    username: prod_user
    password: ${DB_PASSWORD}
    hikari:
      maximum-pool-size: 20
      minimum-idle: 5
  jpa:
    hibernate:
      ddl-auto: none
    show-sql: false

server:
  port: 8443
  ssl:
    enabled: true
    key-store: classpath:keystore/prod.jks
    key-store-password: ${SSL_PASSWORD}
    key-store-type: JKS

healthcare:
  patients:
    listPageSize: 10
    enableAudit: false
  notifications:
    emailProvider: sendgrid
    enableSms: true

logging:
  level:
    root: WARN
    com.healthcare: INFO
  file:
    name: /var/logs/healthcare-app.log
```

---

### 7. Dev Profile Data Loader

**File:** `src/main/java/com/healthcare/config/DevDataLoader.java`

```java
package com.healthcare.config;

import com.healthcare.domain.Patient;
import com.healthcare.repository.PatientRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;

import java.time.LocalDate;

@Configuration
@Profile("dev")
@RequiredArgsConstructor
@Slf4j
public class DevDataLoader {
    
    @Bean
    public CommandLineRunner loadTestData(PatientRepository patientRepo) {
        return args -> {
            log.info("===== LOADING TEST DATA FOR DEV PROFILE =====");
            
            Patient p1 = new Patient("John", "Doe", "123-45-6789");
            p1.setDateOfBirth(LocalDate.of(1985, 5, 15));
            p1.setMedicalHistory("Hypertension");
            
            Patient p2 = new Patient("Jane", "Smith", "987-65-4321");
            p2.setDateOfBirth(LocalDate.of(1990, 8, 22));
            p2.setMedicalHistory("Diabetes Type 2");
            
            Patient p3 = new Patient("Bob", "Johnson", "555-12-3456");
            p3.setDateOfBirth(LocalDate.of(1978, 3, 10));
            
            patientRepo.save(p1);
            patientRepo.save(p2);
            patientRepo.save(p3);
            
            log.info("===== TEST DATA LOADED: {} patients =====", 
                     patientRepo.count());
        };
    }
}
```

---

### 8. Configuration Metadata

**File:** `src/main/resources/META-INF/additional-spring-configuration-metadata.json`

```json
{
  "properties": [
    {
      "name": "healthcare.patients.list-page-size",
      "type": "java.lang.Integer",
      "description": "Maximum number of patients to display per page in list views",
      "defaultValue": 20
    },
    {
      "name": "healthcare.patients.enable-audit",
      "type": "java.lang.Boolean",
      "description": "Enable audit logging for patient operations",
      "defaultValue": true
    },
    {
      "name": "healthcare.appointments.reminder-hours-before",
      "type": "java.lang.Integer",
      "description": "Number of hours before appointment to send reminder",
      "defaultValue": 24
    },
    {
      "name": "healthcare.notifications.email-provider",
      "type": "java.lang.String",
      "description": "Email service provider (mock, sendgrid, ses)",
      "defaultValue": "mock"
    },
    {
      "name": "healthcare.notifications.enable-sms",
      "type": "java.lang.Boolean",
      "description": "Enable SMS notifications for appointments",
      "defaultValue": false
    }
  ]
}
```

---

### 9. Main Application Class

**File:** `src/main/java/com/healthcare/PatientManagementApplication.java`

```java
package com.healthcare;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class PatientManagementApplication {
    
    public static void main(String[] args) {
        SpringApplication.run(PatientManagementApplication.class, args);
    }
}
```

---

### 10. Running the Application

**Development Mode:**
```bash
mvn spring-boot:run -Dspring-boot.run.profiles=dev
```

**Staging Mode:**
```bash
export DB_PASSWORD=staging_password
mvn spring-boot:run -Dspring-boot.run.profiles=staging
```

**Production Mode:**
```bash
export DB_PASSWORD=prod_secure_password
export SSL_PASSWORD=ssl_keystore_password
export SPRING_PROFILES_ACTIVE=prod
java -jar target/patient-management-0.0.1-SNAPSHOT.jar
```

---

### 11. Testing the Application

**Create a Patient:**
```bash
curl -X POST http://localhost:8080/api/patients \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "Alice",
    "lastName": "Williams",
    "ssn": "111-22-3333",
    "dateOfBirth": "1995-07-14"
  }'
```

**List Patients (Page 0):**
```bash
curl http://localhost:8080/api/patients?page=0
```

**Search by Last Name:**
```bash
curl "http://localhost:8080/api/patients?lastName=Doe&page=0"
```

---

---

# PART III: INTERNAL VIEW - UNDER THE HOOD

## How Configuration Properties Work at Runtime

### Sequence Diagram: Property Resolution & Bean Creation

```mermaid
sequenceDiagram
    participant JVM
    participant SpringApp as Spring Application
    participant Env as Environment Abstraction
    participant PS as Property Sources
    participant AC as ApplicationContext
    participant CP as @ConfigurationProperties Processor
    participant Bean as AppProperties Bean

    JVM->>SpringApp: java -jar app.jar --spring.profiles.active=prod
    SpringApp->>Env: Initialize Environment
    
    Note over Env,PS: Property Source Registration Phase
    Env->>PS: Register Command-line Args (Highest Priority)
    Env->>PS: Register JVM System Properties
    Env->>PS: Register OS Environment Variables
    Env->>PS: Load application.yml (Default)
    Env->>PS: Check Active Profiles
    PS-->>Env: Profiles: [prod]
    Env->>PS: Load application-prod.yml
    
    Note over Env: Property sources ordered by precedence
    
    SpringApp->>AC: Create ApplicationContext
    AC->>AC: Component Scan
    AC->>Bean: Detect @Component @ConfigurationProperties
    
    AC->>CP: Process @ConfigurationProperties
    CP->>Env: Request property "healthcare.patients.listPageSize"
    
    Note over Env,PS: Property Resolution
    Env->>PS: Check command-line (not found)
    Env->>PS: Check JVM props (not found)
    Env->>PS: Check env vars (not found)
    Env->>PS: Check application-prod.yml
    PS-->>Env: Found: 10
    Env-->>CP: Return: 10
    
    CP->>Bean: setListPageSize(10)
    Bean-->>CP: Property bound
    
    CP->>Env: Request "healthcare.notifications.emailProvider"
    Env->>PS: Resolve through hierarchy
    PS-->>Env: "sendgrid"
    Env-->>CP: Return: "sendgrid"
    
    CP->>Bean: setEmailProvider("sendgrid")
    CP->>Bean: Validate with @Validated
    Bean-->>CP: Validation passed
    
    CP-->>AC: AppProperties bean ready
    AC->>AC: Inject AppProperties into dependent beans
    
    Note over AC: PatientService receives AppProperties
    AC-->>SpringApp: Context fully initialized
    SpringApp-->>JVM: Application started
```

### Key Internal Mechanisms

#### 1. Property Source Hierarchy Resolution

When Spring needs a property value:

1. **PropertySourcesPropertyResolver** iterates through sources in order
2. First match wins (no further searching)
3. Placeholder resolution: `${DB_PASSWORD}` triggers recursive lookup
4. Type conversion: String → Integer/Boolean via ConversionService

#### 2. @ConfigurationProperties Binding

**ConfigurationPropertiesBindingPostProcessor** (a BeanPostProcessor):

```java
// Simplified internal logic
public Object postProcessBeforeInitialization(Object bean, String beanName) {
    ConfigurationProperties annotation = 
        bean.getClass().getAnnotation(ConfigurationProperties.class);
    
    if (annotation != null) {
        String prefix = annotation.prefix();  // "healthcare"
        
        // Bind properties from Environment
        Binder binder = Binder.get(environment);
        binder.bind(prefix, Bindable.ofInstance(bean));
        
        // Validate if @Validated present
        if (bean.getClass().isAnnotationPresent(Validated.class)) {
            validator.validate(bean);
        }
    }
    
    return bean;
}
```

#### 3. Profile Activation Mechanism

During startup:

1. **SpringApplication** reads `spring.profiles.active` from all property sources
2. **Environment** marks profiles as active
3. **@Profile** conditions are evaluated via **ProfileCondition**:
   ```java
   public boolean matches(ConditionContext context, AnnotatedTypeMetadata metadata) {
       MultiValueMap<String, Object> attrs = metadata.getAllAnnotationAttributes(Profile.class.getName());
       String[] profiles = (String[]) attrs.getFirst("value");
       return context.getEnvironment().acceptsProfiles(profiles);
   }
   ```
4. Beans with non-matching profiles are **skipped** during component scan

#### 4. Property Placeholder Resolution

`${spring.datasource.url}` resolution:

1. **PropertySourcesPlaceholderConfigurer** processes `@Value` annotations
2. Recursively resolves: `${DB_HOST}` → `prod-db.example.com`
3. Supports defaults: `${missing.prop:default-value}`
4. Throws exception if required property missing (no default)

---

---

# PART IV: SENIOR JAVA ENGINEER INTERVIEW CHECKPOINTS

## Scenario-Based Questions with Detailed Answers

### Question 1: Property Source Conflict Resolution

**Scenario:** Your production server has these configurations:
- Environment variable: `SPRING_DATASOURCE_URL=jdbc:mysql://env-db:3306/db`
- application-prod.yml: `spring.datasource.url: jdbc:mysql://yaml-db:3306/db`
- JVM system property: `-Dspring.datasource.url=jdbc:mysql://jvm-db:3306/db`

At runtime, you notice the app connects to a fourth database you didn't configure. How is this possible?

**Answer:**

The fourth source is **command-line arguments**, which have the **highest precedence**. Someone likely started the app with:
```bash
java -jar app.jar --spring.datasource.url=jdbc:mysql://cli-db:3306/db
```

**Precedence order (highest → lowest):**
1. Command-line arguments ✅ (This one wins)
2. JVM system properties
3. OS environment variables
4. Profile-specific files (application-prod.yml)
5. Default application.yml

**Debugging approach:**
```java
@Component
public class ConfigDebugger implements CommandLineRunner {
    @Autowired Environment env;
    
    public void run(String... args) {
        System.out.println("DataSource URL: " + 
            env.getProperty("spring.datasource.url"));
        
        // Print all property sources
        ((ConfigurableEnvironment) env).getPropertySources().forEach(ps -> 
            System.out.println("Source: " + ps.getName()));
    }
}
```

**Best Practice:** In production, avoid command-line overrides unless intentional. Use environment variables or external config servers (Spring Cloud Config).

---

### Question 2: Profile-Specific Bean Injection Failure

**Scenario:** You have two `NotificationService` implementations:

```java
@Service
@Profile("dev")
public class MockNotificationService implements NotificationService { }

@Service
@Profile("prod")
public class EmailNotificationService implements NotificationService { }
```

In staging (profile=staging), the app fails to start with:
```
NoSuchBeanDefinitionException: No qualifying bean of type 'NotificationService'
```

What's wrong? How do you fix it without creating a staging-specific bean?

**Answer:**

**Root Cause:** Neither bean matches the `staging` profile, so no `NotificationService` bean exists in the context.

**Solution 1 - Default Profile:**
```java
@Service
@Profile("!prod")  // Active in all profiles EXCEPT prod
public class MockNotificationService implements NotificationService { }
```

Now `staging` uses mock, `prod` uses real email.

**Solution 2 - Multiple Profiles:**
```java
@Service
@Profile({"dev", "staging"})
public class MockNotificationService implements NotificationService { }
```

**Solution 3 - Profile Groups (Boot 2.4+):**
```yaml
# application.yml
spring:
  profiles:
    group:
      non-production:
        - dev
        - staging
```

```java
@Service
@Profile("non-production")
public class MockNotificationService implements NotificationService { }
```

**Best Practice:** Use profile negation (`!prod`) or profile groups for shared non-production behavior.

---

### Question 3: Configuration Property Binding Failure

**Scenario:** You create a config class:

```java
@ConfigurationProperties(prefix = "app.security")
public class SecurityProperties {
    private int sessionTimeoutMinutes;
    private boolean enableTwoFactor;
    
    // No setters
}
```

YAML configuration:
```yaml
app:
  security:
    sessionTimeoutMinutes: 30
    enableTwoFactor: true
```

App starts successfully but values remain null/default. Why? Give three solutions.

**Answer:**

**Problem:** No setters → Spring can't inject properties (JavaBean binding requires setters).

**Solution 1 - Add Setters:**
```java
@ConfigurationProperties(prefix = "app.security")
@Data  // Lombok generates setters
public class SecurityProperties {
    private int sessionTimeoutMinutes;
    private boolean enableTwoFactor;
}
```

**Solution 2 - Constructor Binding (Immutable, Modern):**
```java
@ConfigurationProperties(prefix = "app.security")
public class SecurityProperties {
    private final int sessionTimeoutMinutes;
    private final boolean enableTwoFactor;
    
    public SecurityProperties(int sessionTimeoutMinutes, boolean enableTwoFactor) {
        this.sessionTimeoutMinutes = sessionTimeoutMinutes;
        this.enableTwoFactor = enableTwoFactor;
    }
    
    // Getters only
}
```

Register with:
```java
@SpringBootApplication
@EnableConfigurationProperties(SecurityProperties.class)
public class Application { }
```

**Solution 3 - Java Records (Boot 3+ / Java 17+):**
```java
@ConfigurationProperties(prefix = "app.security")
public record SecurityProperties(
    int sessionTimeoutMinutes,
    boolean enableTwoFactor
) { }
```

**Best Practice:** Use constructor binding or records for immutable configuration (preferred in modern Spring Boot).

---

### Question 4: Validation Not Enforced

**Scenario:** Configuration with validation:

```java
@Component
@ConfigurationProperties(prefix = "healthcare")
@Validated
public class HealthcareProperties {
    @Min(1)
    @Max(100)
    private int maxPatients = 50;
    
    public void setMaxPatients(int maxPatients) {
        this.maxPatients = maxPatients;
    }
}
```

You set `healthcare.maxPatients=500` in YAML. App starts without errors. The value 500 is used despite violating `@Max(100)`. Why?

**Answer:**

**Missing Dependency:** JSR-380 validation implementation not on classpath.

**Solution - Add Validation Dependency:**

Maven:
```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-validation</artifactId>
</dependency>
```

Gradle:
```gradle
implementation 'org.springframework.boot:spring-boot-starter-validation'
```

**Verification:** After adding dependency, app will fail to start with:
```
BindValidationException: Binding validation errors on healthcare
- Field error: maxPatients must be less than or equal to 100
```

**Additional Considerations:**

1. **Custom Validators:**
```java
@Target(ElementType.FIELD)
@Retention(RetentionPolicy.RUNTIME)
@Constraint(validatedBy = PortRangeValidator.class)
public @interface ValidPortRange {
    String message() default "Invalid port range";
    Class<?>[] groups() default {};
    Class<? extends Payload>[] payload() default {};
}
```

2. **Nested Object Validation:**
```java
@ConfigurationProperties(prefix = "app")
@Validated
public class AppProperties {
    @Valid  // Required for nested validation
    private Database database = new Database();
    
    @Data
    public static class Database {
        @NotNull
        private String url;
    }
}
```

**Best Practice:** Always include `spring-boot-starter-validation` in production apps for fail-fast configuration errors.

---

### Question 5: Production Deployment Configuration Strategy

**Scenario:** You're deploying a Spring Boot microservice to Kubernetes. The app needs:
- Database credentials (sensitive)
- Feature flags (change frequently)
- Service URLs (environment-specific)
- Logging levels (adjust without restart)

How do you externalize configuration following 12-factor app principles? Provide a complete strategy.

**Answer:**

**Multi-Layered Configuration Strategy:**

#### Layer 1: Embedded Defaults (application.yml)
```yaml
# Non-sensitive defaults
app:
  features:
    enableNewUI: false
  pagination:
    defaultPageSize: 20

logging:
  level:
    root: INFO
```

#### Layer 2: Environment Variables (Kubernetes ConfigMap)
```yaml
# configmap.yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: app-config
data:
  SPRING_PROFILES_ACTIVE: "prod"
  APP_FEATURES_ENABLENEWUI: "true"
  DOWNSTREAM_SERVICE_URL: "http://billing-service:8080"
```

#### Layer 3: Secrets (Kubernetes Secrets)
```yaml
# secret.yaml
apiVersion: v1
kind: Secret
metadata:
  name: app-secrets
type: Opaque
data:
  SPRING_DATASOURCE_PASSWORD: <base64-encoded>
  JWT_SIGNING_KEY: <base64-encoded>
```

#### Layer 4: Spring Cloud Config (Optional - Centralized)
```yaml
# Bootstrap config
spring:
  cloud:
    config:
      uri: http://config-server:8888
      name: patient-service
      profile: ${SPRING_PROFILES_ACTIVE}
```

Config server serves:
- Versioned configuration
- Encryption/decryption
- Dynamic refresh via `/actuator/refresh`

#### Layer 5: Runtime Overrides (Emergency)
```bash
kubectl set env deployment/app \
  LOGGING_LEVEL_COM_HEALTHCARE=DEBUG
```

**Implementation in Spring Boot:**

```java
@ConfigurationProperties(prefix = "app")
@RefreshScope  // Enables runtime refresh from config server
public class AppProperties {
    private Features features = new Features();
    private Pagination pagination = new Pagination();
    
    @Data
    public static class Features {
        private boolean enableNewUI;
    }
}
```

**Best Practices:**

1. **Never hardcode secrets** - use env vars or secret management (Vault, AWS Secrets Manager)
2. **Separate config by sensitivity:**
   - Public → application.yml
   - Environment-specific → ConfigMaps
   - Sensitive → Secrets
3. **Enable Actuator endpoints** for runtime inspection:
   ```yaml
   management:
     endpoints:
       web:
         exposure:
           include: health,info,env,configprops
   ```
4. **Use profile naming convention:**
   - `dev`, `staging`, `prod` (environment)
   - `feature-x` (feature flags)
   - Activate multiple: `prod,feature-x,monitoring`

5. **Implement graceful degradation:**
   ```java
   @Value("${downstream.service.url:http://fallback-service}")
   private String serviceUrl;  // Falls back if property missing
   ```

6. **Monitor configuration changes:**
   ```java
   @EventListener
   public void handleRefresh(EnvironmentChangeEvent event) {
       log.info("Configuration refreshed: {}", event.getKeys());
   }
   ```

**12-Factor Compliance Checklist:**
- ✅ Config in environment, not code
- ✅ Strict separation dev/staging/prod
- ✅ No secrets in version control
- ✅ Same codebase runs everywhere (profiles control behavior)

---

---

# SUMMARY & KEY TAKEAWAYS

## What We Covered

### Core Concepts
1. **Bean Wiring vs Property Injection** - Structural vs behavioral configuration
2. **Spring Environment Abstraction** - Unified property source management
3. **Property Source Hierarchy** - Command-line > JVM > Environment > Files
4. **Autoconfiguration Fine-Tuning** - Configure Spring beans without explicit declarations

### Practical Skills
5. **DataSource Configuration** - Connection pooling, initialization scripts
6. **Embedded Server Setup** - Ports, SSL, thread tuning
7. **Logging Configuration** - Levels, file output, Logback customization
8. **Custom Configuration Properties** - @ConfigurationProperties on your beans
9. **Property Holder Pattern** - Separating configuration from business logic
10. **Configuration Metadata** - IDE autocomplete and documentation

### Environment Management
11. **Spring Profiles** - Environment-specific configurations
12. **Profile Activation** - Multiple methods with precedence rules
13. **Conditional Beans** - Profile-based bean creation with @Profile

### Advanced Topics
14. **Property Resolution Internals** - How Spring binds properties to beans
15. **Production Strategies** - 12-factor app configuration in Kubernetes

## Key Patterns for .NET Developers

| **Pattern** | **Spring** | **.NET Equivalent** |
|-------------|-----------|---------------------|
| Configuration binding | @ConfigurationProperties | IOptions<T> |
| Environment-specific config | Profiles + application-{profile}.yml | appsettings.{env}.json |
| Property validation | @Validated + JSR-380 | IValidateOptions<T> |
| Conditional beans | @Profile | Manual registration in Startup |
| Property precedence | Environment abstraction | Configuration providers order |

## Production Readiness Checklist

✅ **Configuration:**
- [ ] Sensitive data in environment variables/secrets
- [ ] Profile-specific files for each environment
- [ ] Validation on all configuration properties
- [ ] Metadata for custom properties

✅ **Observability:**
- [ ] Appropriate log levels per environment
- [ ] File-based logging in production
- [ ] Actuator endpoints exposed (selectively)

✅ **Security:**
- [ ] SSL enabled in production profile
- [ ] Database credentials externalized
- [ ] No secrets in version control

✅ **Operational:**
- [ ] Health checks configured
- [ ] Graceful shutdown enabled
- [ ] Connection pool tuning
- [ ] Thread pool sizing

## Common Pitfalls to Avoid

1. **Hardcoding Configuration** - Always externalize environment-specific values
2. **Ignoring Property Precedence** - Know which source wins
3. **Missing Validation Dependencies** - Add spring-boot-starter-validation
4. **Forgetting Setters** - Required for JavaBean property binding
5. **Activating Profiles in Code** - Use environment variables instead
6. **Over-Profiling** - Don't create profiles for every minor variation
7. **Missing @Component on Holders** - @ConfigurationProperties needs component scanning
8. **Not Testing Profile Activation** - Verify correct profiles in each environment

## Next Steps

With configuration mastered, you're ready to:
- **Session 6**: REST API design with Spring MVC
- **Session 7**: Data persistence patterns (JPA, transactions)
- **Session 8**: Security with Spring Security
- **Session 9**: Testing strategies (unit, integration, slices)
- **Session 10**: Reactive programming with WebFlux

---

**Session 5 Complete!** 🎉

You now understand Spring Boot's configuration system from first principles and can confidently:
- Configure applications for multiple environments
- Create custom configurable components
- Manage profiles for dev/staging/prod
- Debug configuration issues in production
- Apply 12-factor app principles with Spring Boot
