# Session 1: Getting Started with Spring - Foundation & Core Concepts

## 1. THE BLUEPRINT (Table of Contents)

> **Purpose**: This section maps Spring/Java concepts to their .NET equivalents and flags deprecated patterns. Use this as a mental index while learning.

---

### 1.1 Spring Framework vs Spring Boot
**What it is**: Spring Framework is the foundational DI/IoC container; Spring Boot is an opinionated, convention-over-configuration wrapper that eliminates boilerplate.

**ASP.NET Core Equivalent**: 
- **Spring Framework** ≈ `Microsoft.Extensions.DependencyInjection` + core ASP.NET libraries
- **Spring Boot** ≈ ASP.NET Core with default templates (`Program.cs` minimal hosting model)

**Deprecation Check**: ⚠️ **OUTDATED in excerpt** - Uses Spring Boot 2.5.3  
**Modern Approach (2025)**: 
- Spring Boot **3.3.x** (requires Java 17+ minimum, Java 21 recommended)
- Jakarta EE 10+ namespace (`jakarta.*` instead of `javax.*`)
- Native compilation support via GraalVM

---

### 1.2 Inversion of Control (IoC) Container
**What it is**: A runtime engine that creates objects (beans), manages their lifecycle, and injects dependencies—removing manual `new` instantiation from your code.

**ASP.NET Core Equivalent**: `IServiceCollection` + `IServiceProvider` (the built-in DI container)

**Deprecation Check**: ✅ Core concept—timeless  
**Modern Approach**: Spring's `ApplicationContext` remains central, but Spring 6+ leverages Java 17 records and pattern matching for cleaner bean definitions.

---

### 1.3 Dependency Injection (DI) Patterns
**What it is**: Constructor injection, setter injection, field injection—mechanisms to wire dependencies into beans.

**ASP.NET Core Equivalent**: 
- Constructor injection in .NET controllers/services
- `[FromServices]` attribute for action method injection

**Deprecation Check**: ⚠️ **Field injection (@Autowired on fields) discouraged**  
**Modern Approach**: 
- **Constructor injection only** (makes dependencies explicit, testable, and immutable)
- Use Java records for immutable service classes (Java 14+, finalized in 16)

---

### 1.4 Configuration Approaches

#### 1.4.1 XML Configuration (Legacy)
**What it is**: Defining beans in `applicationContext.xml` using `<bean>` tags.

**ASP.NET Core Equivalent**: Programmatic registration in `Startup.ConfigureServices()` (pre-.NET 6) or `Program.cs`

**Deprecation Check**: 🚫 **DEPRECATED** - Avoid unless maintaining legacy systems  
**Modern Approach**: Never use XML configuration in new Spring Boot projects.

#### 1.4.2 Java-based Configuration (`@Configuration`)
**What it is**: Using Java classes annotated with `@Configuration` containing `@Bean` methods.

**ASP.NET Core Equivalent**: `Startup.cs` (pre-.NET 6) or top-level statements in `Program.cs` (.NET 6+)

```csharp
// .NET equivalent
builder.Services.AddScoped<IInventoryService, InventoryService>();
builder.Services.AddScoped<IProductService, ProductService>();
```

**Deprecation Check**: ✅ Still valid, but less common with component scanning  
**Modern Approach**: 
- Use `@Configuration` for infrastructure beans (DataSource, RestTemplate, security)
- Prefer `@Component` stereotypes for business logic

#### 1.4.3 Annotation-based Configuration (`@Component`, `@Service`, etc.)
**What it is**: Marking classes with stereotype annotations for auto-detection.

**ASP.NET Core Equivalent**: .NET doesn't have auto-discovery; you manually register with `AddTransient`/`AddScoped`/`AddSingleton`

**Deprecation Check**: ✅ Primary approach in modern Spring  
**Modern Approach**: Continue using with Spring Boot 3.x

---

### 1.5 Component Scanning (`@ComponentScan`)
**What it is**: Spring automatically discovers classes annotated with `@Component`, `@Service`, `@Repository`, `@Controller` in specified packages.

**ASP.NET Core Equivalent**: No direct equivalent—.NET requires explicit registration in DI container

**Deprecation Check**: ✅ Core feature, unchanged  
**Modern Approach**: 
- `@SpringBootApplication` includes `@ComponentScan` by default (scans package of main class + subpackages)
- Use `@ComponentScan(basePackages = "...")` only for cross-package scanning

---

### 1.6 Autowiring
**What it is**: Spring automatically resolves and injects dependencies by type (or name/qualifier).

**ASP.NET Core Equivalent**: Constructor injection in .NET (DI container auto-resolves)

```csharp
// .NET - DI container injects automatically
public class ProductService
{
    private readonly IInventoryService _inventoryService;
    public ProductService(IInventoryService inventoryService) 
    {
        _inventoryService = inventoryService;
    }
}
```

**Deprecation Check**: ⚠️ Field and setter injection patterns discouraged  
**Modern Approach**: 
- **Constructor injection** (implicit autowiring in Spring 4.3+—no need for `@Autowired` on single constructor)
- Use `@Qualifier` for disambiguation when multiple beans of same type exist

---

### 1.7 Bean Scopes
**What it is**: Lifecycle boundaries for beans—singleton (default), prototype, request, session, application.

**ASP.NET Core Equivalent**:
- `AddSingleton<T>()` ≈ Spring singleton scope
- `AddScoped<T>()` ≈ Spring request scope (per HTTP request in web apps)
- `AddTransient<T>()` ≈ Spring prototype scope

**Deprecation Check**: ✅ Unchanged  
**Modern Approach**: Singleton remains default; use prototype sparingly (memory overhead)

---

### 1.8 Spring Boot Autoconfiguration
**What it is**: Spring Boot auto-detects dependencies on classpath (e.g., `spring-boot-starter-web`) and configures beans automatically (DispatcherServlet, Tomcat, Jackson, etc.).

**ASP.NET Core Equivalent**: Convention-based defaults in ASP.NET Core templates:
- `builder.Services.AddControllers()` auto-wires MVC
- `app.UseRouting()` / `app.MapControllers()` configures routing

**Deprecation Check**: ✅ Core feature  
**Modern Approach**: 
- Spring Boot 3.x autoconfiguration classes use `@AutoConfiguration` (replaces `@Configuration` + `spring.factories`)
- Review autoconfiguration with `--debug` flag or `@ConditionalOn*` annotations

---

### 1.9 Build Tools

#### 1.9.1 Maven (`pom.xml`)
**What it is**: XML-based build tool defining dependencies, plugins, build lifecycle.

**ASP.NET Core Equivalent**: `.csproj` file (MSBuild) + NuGet packages

**Deprecation Check**: ✅ Still industry standard (alongside Gradle)  
**Modern Approach**: Maven continues to dominate enterprise Java; Gradle popular for Android/Kotlin

#### 1.9.2 Starter Dependencies (`spring-boot-starter-*`)
**What it is**: Meta-packages bundling related dependencies (e.g., `spring-boot-starter-web` includes Spring MVC, Tomcat, Jackson).

**ASP.NET Core Equivalent**: Meta-packages like `Microsoft.AspNetCore.App` framework reference

**Deprecation Check**: ✅ Best practice  
**Modern Approach**: Spring Boot 3.x starters use Jakarta EE 10 dependencies

---

### 1.10 Spring Initializr (`start.spring.io`)
**What it is**: Web-based project generator for scaffolding Spring Boot projects with selected dependencies.

**ASP.NET Core Equivalent**: `dotnet new webapi` / `dotnet new mvc` CLI templates

**Deprecation Check**: ✅ Official tool, continuously updated  
**Modern Approach**: 
- Defaults to Spring Boot 3.3.x and Java 21
- Also available via CLI: `curl https://start.spring.io/starter.zip -d dependencies=web,data-jpa -o demo.zip`

---

### 1.11 Project Structure (Maven Standard Directory Layout)

```
src/
├── main/
│   ├── java/                    # Application source code
│   │   └── com/example/
│   │       └── Application.java # Bootstrap class
│   └── resources/               # Non-code resources
│       ├── static/              # CSS, JS, images
│       ├── templates/           # Server-side templates (Thymeleaf)
│       └── application.properties  # Configuration
└── test/
    └── java/                    # Test source code
```

**ASP.NET Core Equivalent**:
```
MyApp/
├── Controllers/
├── Models/
├── Views/
├── wwwroot/                     # Static files (≈ static/)
├── appsettings.json             # ≈ application.properties
└── Program.cs
```

**Deprecation Check**: ✅ Maven convention unchanged since 2004  
**Modern Approach**: Same structure; Spring Boot 3.x allows `application.yaml` (YAML preferred over properties)

---

### 1.12 Bootstrap Class (`@SpringBootApplication`)
**What it is**: Main entry point with `public static void main()` that starts the embedded server and Spring container.

**ASP.NET Core Equivalent**: `Program.cs` with `WebApplication.CreateBuilder()` and `app.Run()`

```csharp
// .NET 6+ minimal hosting
var builder = WebApplication.CreateBuilder(args);
builder.Services.AddControllers();
var app = builder.Build();
app.MapControllers();
app.Run();
```

**Deprecation Check**: ⚠️ **Excerpt uses older style**  
**Modern Approach (Spring Boot 3.x)**:
```java
@SpringBootApplication
public class Application {
    public static void main(String[] args) {
        SpringApplication.run(Application.class, args);
    }
}
```
- No changes needed, but consider Java 21 features in application code

---

### 1.13 Composite Annotations

#### 1.13.1 `@SpringBootApplication`
**What it is**: Meta-annotation combining:
- `@SpringBootConfiguration` (≈ `@Configuration`)
- `@EnableAutoConfiguration` (triggers autoconfiguration)
- `@ComponentScan` (discovers components)

**ASP.NET Core Equivalent**: No direct equivalent—closest is `WebApplication.CreateBuilder()` which sets up DI, configuration, and logging

**Deprecation Check**: ✅ Primary annotation for Boot apps  
**Modern Approach**: Unchanged in Spring Boot 3.x

---

### 1.14 Embedded Servlet Container (Tomcat)
**What it is**: Spring Boot packages Tomcat inside the JAR (no external server deployment needed).

**ASP.NET Core Equivalent**: Kestrel embedded web server in ASP.NET Core apps

**Deprecation Check**: ✅ Default approach  
**Modern Approach**: 
- Tomcat 10+ (Jakarta EE 10) in Spring Boot 3.x
- Alternative: Switch to Undertow or Jetty by excluding Tomcat dependency

---

### 1.15 Controller Layer (`@Controller`, `@RestController`)

#### 1.15.1 `@Controller`
**What it is**: Stereotype annotation marking a class as MVC controller (returns views).

**ASP.NET Core Equivalent**: `Controller` base class or POCO with `[ApiController]`

```csharp
// .NET MVC Controller
public class HomeController : Controller
{
    [HttpGet("/")]
    public IActionResult Index()
    {
        return View("Home"); // Returns view
    }
}
```

**Deprecation Check**: ✅ Still primary for server-rendered apps  
**Modern Approach**: Use `@RestController` for REST APIs (returns JSON, not views)

#### 1.15.2 `@GetMapping`, `@PostMapping`, etc.
**What it is**: HTTP method-specific request mapping annotations (shortcuts for `@RequestMapping`).

**ASP.NET Core Equivalent**: `[HttpGet]`, `[HttpPost]`, etc.

**Deprecation Check**: ✅ Introduced in Spring 4.3, now standard  
**Modern Approach**: Prefer these over `@RequestMapping(method = RequestMethod.GET)`

---

### 1.16 View Layer (Thymeleaf)
**What it is**: Server-side Java template engine for rendering HTML (processes `th:*` attributes).

**ASP.NET Core Equivalent**: Razor Views (`.cshtml` files with `@Model`, `@foreach`, etc.)

```html
<!-- Thymeleaf -->
<img th:src="@{/images/logo.png}"/>

<!-- Razor -->
<img src="~/images/logo.png" />
```

**Deprecation Check**: ⚠️ **JSP is deprecated** (mentioned in excerpt)  
**Modern Approach**: 
- **Thymeleaf 3.1+** for server-rendered HTML
- **React/Vue/Angular + REST API** for modern SPAs (Spring serves JSON only)

---

### 1.17 Static Resources (`/static`, `/public`)
**What it is**: Folders where Spring Boot serves files directly (CSS, JS, images) without controller mapping.

**ASP.NET Core Equivalent**: `wwwroot/` directory with `app.UseStaticFiles()`

**Deprecation Check**: ✅ Convention unchanged  
**Modern Approach**: 
- Default locations: `/static`, `/public`, `/resources`, `/META-INF/resources`
- Spring Boot 3.x: Consider frontend build tools (Webpack, Vite) for optimized assets

---

### 1.18 Configuration Files

#### 1.18.1 `application.properties` / `application.yaml`
**What it is**: External configuration for Spring Boot (database URLs, server port, logging levels).

**ASP.NET Core Equivalent**: `appsettings.json` / `appsettings.Development.json`

```properties
# application.properties
server.port=8080
spring.datasource.url=jdbc:mysql://localhost/db
```

```json
// appsettings.json
{
  "Kestrel": { "Endpoints": { "Http": { "Url": "http://localhost:8080" } } },
  "ConnectionStrings": { "Default": "Server=localhost;Database=db" }
}
```

**Deprecation Check**: ✅ Both formats supported  
**Modern Approach**: YAML preferred for readability; supports profiles (`application-dev.yaml`)

---

### 1.19 Testing Framework

#### 1.19.1 `@SpringBootTest`
**What it is**: Loads full Spring application context for integration tests.

**ASP.NET Core Equivalent**: `WebApplicationFactory<TProgram>` for integration testing

```csharp
// .NET integration test
public class HomeControllerTests : IClassFixture<WebApplicationFactory<Program>>
{
    private readonly HttpClient _client;
    public HomeControllerTests(WebApplicationFactory<Program> factory)
    {
        _client = factory.CreateClient();
    }
}
```

**Deprecation Check**: ✅ Primary testing annotation  
**Modern Approach**: Spring Boot 3.x uses JUnit 5 (Jupiter) by default—ensure `@ExtendWith(SpringExtension.class)` (auto-included via `@SpringBootTest`)

#### 1.19.2 `@WebMvcTest`
**What it is**: Slice test that loads only MVC components (controllers, filters) without full context—faster than `@SpringBootTest`.

**ASP.NET Core Equivalent**: `WebApplicationFactory` with custom configuration or mocking dependencies

**Deprecation Check**: ✅ Best practice for controller tests  
**Modern Approach**: 
- Use for unit tests of controllers
- Mock service layer with `@MockBean`

#### 1.19.3 `MockMvc`
**What it is**: Spring test utility to simulate HTTP requests without starting a server.

**ASP.NET Core Equivalent**: `TestServer` or `HttpClient` from `WebApplicationFactory`

**Deprecation Check**: ✅ Standard testing tool  
**Modern Approach**: Continue using; Spring 6 added WebTestClient for reactive tests

---

### 1.20 Development Tools (DevTools)
**What it is**: Dependency providing auto-restart, LiveReload, and dev-time optimizations.

**ASP.NET Core Equivalent**: Hot Reload in .NET 6+ (`dotnet watch`)

**Deprecation Check**: ✅ Active development  
**Modern Approach**: 
- **Critical**: Exclude from production builds (automatic when packaging JAR)
- Spring Boot 3.x DevTools supports Java 17+ features

---

### 1.21 Packaging & Deployment

#### 1.21.1 Executable JAR (Fat JAR)
**What it is**: Single JAR containing app code + all dependencies + embedded Tomcat—runnable via `java -jar app.jar`.

**ASP.NET Core Equivalent**: Self-contained deployment (`dotnet publish -c Release --self-contained`)

**Deprecation Check**: ✅ Default packaging  
**Modern Approach**: 
- Spring Boot 3.x: Native image compilation via GraalVM (faster startup, lower memory)
- Docker layered JARs for efficient container image caching

---

### 1.22 Maven Wrapper (`mvnw`)
**What it is**: Shell scripts that download Maven automatically if not installed (ensures consistent Maven version).

**ASP.NET Core Equivalent**: Not needed—`dotnet` CLI installed globally

**Deprecation Check**: ✅ Recommended for team consistency  
**Modern Approach**: Commit `mvnw` scripts to version control

---

## Deprecation Summary Table

| Concept | Status (2025) | Action Required |
|---------|---------------|-----------------|
| XML Configuration | 🚫 Deprecated | Migrate to Java config or annotations |
| JSP Templates | 🚫 Deprecated | Use Thymeleaf/React/Vue |
| Field Injection (`@Autowired` on fields) | ⚠️ Discouraged | Refactor to constructor injection |
| `javax.*` namespace | 🚫 Removed in Spring 6+ | Update to `jakarta.*` |
| Spring Boot 2.x | ⚠️ EOL August 2025 | Upgrade to 3.3.x |
| Java 11 | ⚠️ EOL Sept 2024 (Oracle) | Upgrade to Java 17 LTS or 21 LTS |
| JUnit 4 | ⚠️ Legacy | Migrate to JUnit 5 (Jupiter) |

---

## Modernization Checklist for Spring Boot 3.3+ (2025)

✅ **Do This:**
- Use Java 17+ (Java 21 LTS recommended for new projects)
- Spring Boot 3.3.x with Jakarta EE 10
- Constructor injection only
- `@RestController` for APIs, `@Controller` for server-rendered pages
- `application.yaml` over `.properties`
- JUnit 5 + Mockito for testing
- Docker with layered JARs
- Consider GraalVM native images for cloud deployments

❌ **Avoid This:**
- XML configuration
- Field injection
- JSP templates
- Spring Boot 2.x
- `javax.*` imports (won't compile in Boot 3+)
- Deploying to external Tomcat (use embedded server)

---

**Next Section**: End-to-End Concept Explanation from First Principles →

---

## 2. END-TO-END CONCEPT EXPLANATION FROM FIRST PRINCIPLES

> **Learning Philosophy**: We'll build understanding layer by layer, starting from fundamental problems and progressing to Spring solutions. Each concept includes real-world analogies, checkpoint questions with immediate answers, and common pitfalls.

---

### 2.1 Foundation: Why Do We Need a Framework?

#### The Manual Object Creation Problem

Imagine you're building a **Hospital Management System**. You have several components:
- `AppointmentService` - Books patient appointments
- `NotificationService` - Sends SMS/email confirmations
- `BillingService` - Generates invoices
- `PatientRepository` - Database access for patient records

**The Traditional Way (Without Framework)**:

```java
public class AppointmentService {
    private NotificationService notificationService;
    private BillingService billingService;
    private PatientRepository patientRepository;
    
    public AppointmentService() {
        // Manual object creation - tightly coupled
        this.patientRepository = new PatientRepository();
        this.notificationService = new NotificationService();
        this.billingService = new BillingService(patientRepository);
    }
    
    public void bookAppointment(Patient patient, Doctor doctor, LocalDateTime time) {
        // Business logic
        Appointment apt = new Appointment(patient, doctor, time);
        patientRepository.save(apt);
        notificationService.sendConfirmation(patient.getEmail(), apt);
        billingService.createInvoice(apt);
    }
}

// In your main application
public class HospitalApp {
    public static void main(String[] args) {
        AppointmentService service = new AppointmentService();
        service.bookAppointment(patient, doctor, time);
    }
}
```

**Problems with This Approach**:

1. **Tight Coupling**: `AppointmentService` is hardcoded to specific implementations. Can't easily swap `NotificationService` for `MockNotificationService` in tests.

2. **Dependency Chain Explosion**: If `BillingService` needs a `TaxCalculator`, which needs a `RegionalConfigService`, you must create all of them in the correct order.

3. **Testing Nightmare**: Can't unit test `AppointmentService` without involving real database and email sending.

4. **Configuration Duplication**: Every class that needs a `PatientRepository` creates its own instance—no sharing, wasted memory.

5. **No Lifecycle Management**: Who closes database connections? When are resources cleaned up?

---

#### 💡 CHECKPOINT QUESTION 1
**Scenario**: Your `AppointmentService` needs to use a `SmtpNotificationService` in production but a `MockNotificationService` in tests. With the manual creation code above, how would you achieve this without changing `AppointmentService` code every time?

**Answer**: You can't elegantly. You'd need to:
- Add constructor parameters to pass in dependencies
- Or use factory classes
- Or use conditional logic (`if (isTestMode)`)—messy and error-prone

This is where **Inversion of Control** becomes essential.

---

### 2.2 Core Concept 1: Inversion of Control (IoC)

#### What Is "Control"?

In traditional programming, **you control** when objects are created:
```java
MyService service = new MyService(); // You instantiate
service.doWork();                     // You call methods
```

#### What Is "Inversion"?

With IoC, **the framework controls** object creation and lifecycle:
```java
// You just declare what you need
@Service
public class AppointmentService {
    private final NotificationService notificationService; // Declaration only
    
    // Spring creates NotificationService and passes it here
    public AppointmentService(NotificationService notificationService) {
        this.notificationService = notificationService;
    }
}
```

**Real-World Analogy**:

**Without IoC (Traditional Restaurant)**:
- You're the chef
- You shop for ingredients
- You prepare each ingredient
- You cook the dish
- You clean up

**With IoC (Cloud Kitchen)**:
- You're the chef
- Kitchen manager provides prepped ingredients (already washed, chopped)
- You focus on cooking logic
- Manager handles cleanup

The **kitchen manager = IoC Container**. You inverted control of ingredient prep to the manager.

---

#### 💡 CHECKPOINT QUESTION 2
**Scenario**: In a payment processing system, you have `PaymentProcessor` that needs a `FraudDetectionService`. During peak hours (Black Friday), you want to use a `FastFraudDetectionService` (caches results), but during normal hours, use `StandardFraudDetectionService` (more thorough checks). How does IoC help?

**Answer**: With IoC:
1. Define both services as beans
2. Use `@Profile("peak")` on `FastFraudDetectionService`
3. Use `@Profile("standard")` on `StandardFraudDetectionService`
4. Set active profile via `application.properties` or environment variable
5. Spring's IoC container automatically injects the correct implementation—`PaymentProcessor` code stays unchanged

Without IoC, you'd need if-statements or factory classes throughout your codebase.

---

### 2.3 Core Concept 2: Dependency Injection (DI)

#### DI Is the "How" of IoC

**IoC** = Principle (framework controls object creation)  
**DI** = Technique (framework "injects" dependencies into your objects)

#### Three Types of Dependency Injection

##### 2.3.1 Constructor Injection (✅ Recommended)

```java
@Service
public class AppointmentService {
    private final NotificationService notificationService;
    private final PatientRepository patientRepository;
    
    // Spring calls this constructor and passes dependencies
    public AppointmentService(
        NotificationService notificationService,
        PatientRepository patientRepository
    ) {
        this.notificationService = notificationService;
        this.patientRepository = patientRepository;
    }
}
```

**Benefits**:
- Dependencies are **immutable** (final fields)
- Clear contract—class explicitly declares what it needs
- Easy to test—just call constructor with mock objects
- Prevents partially constructed objects

---

##### 2.3.2 Setter Injection (⚠️ Use Sparingly)

```java
@Service
public class AppointmentService {
    private NotificationService notificationService;
    
    @Autowired // Spring calls this setter after construction
    public void setNotificationService(NotificationService service) {
        this.notificationService = service;
    }
}
```

**When to Use**: Optional dependencies or when you need to change dependencies at runtime (rare).

**Drawback**: Object can be used before dependencies are set (null pointer risk).

---

##### 2.3.3 Field Injection (🚫 Avoid)

```java
@Service
public class AppointmentService {
    @Autowired // Spring uses reflection to set this field
    private NotificationService notificationService;
}
```

**Why It's Discouraged**:
- Can't create object in tests without Spring container
- Hides dependencies (not visible in constructor signature)
- Breaks encapsulation (requires non-final fields)
- Makes mocking harder

---

#### 💡 CHECKPOINT QUESTION 3
**Scenario**: You're reviewing code for a logistics system:

```java
@Service
public class ShipmentTracker {
    @Autowired
    private GpsService gpsService;
    
    @Autowired
    private RouteOptimizer routeOptimizer;
    
    @Autowired
    private WeatherService weatherService;
    
    public Route calculateRoute(Shipment shipment) {
        // Uses all three services
    }
}
```

Your tech lead says "Refactor this to constructor injection." Why? Show the refactored code.

**Answer**: 

**Why Refactor?**
1. Current code hides dependencies—readers must scan entire class to find `@Autowired` fields
2. Can't unit test without Spring (no way to pass mocks)
3. Fields aren't final—could accidentally be set to null

**Refactored Code**:

```java
@Service
public class ShipmentTracker {
    private final GpsService gpsService;
    private final RouteOptimizer routeOptimizer;
    private final WeatherService weatherService;
    
    // Constructor injection - all dependencies visible in one place
    public ShipmentTracker(
        GpsService gpsService,
        RouteOptimizer routeOptimizer,
        WeatherService weatherService
    ) {
        this.gpsService = gpsService;
        this.routeOptimizer = routeOptimizer;
        this.weatherService = weatherService;
    }
    
    public Route calculateRoute(Shipment shipment) {
        // Implementation unchanged
    }
}

// Now testable without Spring:
@Test
void testCalculateRoute() {
    GpsService mockGps = mock(GpsService.class);
    RouteOptimizer mockOptimizer = mock(RouteOptimizer.class);
    WeatherService mockWeather = mock(WeatherService.class);
    
    ShipmentTracker tracker = new ShipmentTracker(mockGps, mockOptimizer, mockWeather);
    // Test as normal
}
```

---

### 2.4 Core Concept 3: The Application Context (Spring's IoC Container)

#### What Is the Application Context?

The **Application Context** is Spring's runtime engine—a sophisticated object factory that:
1. Scans your code for beans
2. Creates instances of beans
3. Resolves dependencies between beans
4. Manages bean lifecycle (initialization, destruction)
5. Provides beans to your application code

**Real-World Analogy**:

Think of a **hospital's HR department**:
- HR maintains a registry of all staff (beans)
- When a new department needs staff, HR provides qualified people
- HR handles onboarding (bean initialization)
- HR manages retirement/termination (bean destruction)
- HR ensures departments don't hire unqualified people (type checking)

---

#### Application Context vs Bean Factory

| Feature | BeanFactory | ApplicationContext |
|---------|-------------|-------------------|
| Bean instantiation | Lazy (on-demand) | Eager (at startup) |
| Event publication | ❌ | ✅ |
| Internationalization | ❌ | ✅ |
| AOP integration | Manual | Automatic |
| **Usage** | Legacy/embedded | **Modern standard** |

**Rule of Thumb**: Always use `ApplicationContext` (it extends `BeanFactory`).

---

#### How the Application Context Is Created

```java
@SpringBootApplication // Composite annotation
public class HospitalApplication {
    public static void main(String[] args) {
        // This single line creates the ApplicationContext
        SpringApplication.run(HospitalApplication.class, args);
    }
}
```

**What Happens Internally**:
1. JVM starts and calls `main()`
2. `SpringApplication.run()` creates an `AnnotationConfigApplicationContext`
3. Context scans packages starting from `HospitalApplication`'s package
4. Context finds all `@Component`, `@Service`, `@Repository`, `@Controller` classes
5. Context creates bean definitions
6. Context resolves dependencies
7. Context instantiates beans in correct order
8. Context starts embedded Tomcat server (for web apps)
9. Application is ready to handle requests

---

#### 💡 CHECKPOINT QUESTION 4
**Scenario**: Your Spring Boot application fails at startup with this error:

```
***************************
APPLICATION FAILED TO START
***************************

Description:

Parameter 0 of constructor in com.hospital.AppointmentService required a bean of 
type 'com.hospital.NotificationService' that could not be found.

Action:

Consider defining a bean of type 'com.hospital.NotificationService' in your configuration.
```

What does this mean, and how do you fix it?

**Answer**: 

**What It Means**: 
- Spring's Application Context scanned your code
- Found `AppointmentService` with constructor requiring `NotificationService`
- Tried to create `NotificationService` bean
- **Failed**—`NotificationService` class exists but isn't registered as a bean

**Possible Causes & Fixes**:

**Cause 1**: Missing stereotype annotation
```java
// BROKEN - no annotation
public class NotificationService { }

// FIXED
@Service
public class NotificationService { }
```

**Cause 2**: Class in wrong package (outside component scan)
```
com.hospital.HospitalApplication  <-- @SpringBootApplication here
com.hospital.services.AppointmentService  <-- Scanned ✅
com.external.NotificationService  <-- NOT scanned ❌
```

**Fix**: Either:
- Move class to `com.hospital.*` package
- Or add `@ComponentScan(basePackages = {"com.hospital", "com.external"})`

**Cause 3**: Interface without implementation
```java
// AppointmentService depends on interface
public AppointmentService(NotificationService service) { }

// But no class implements it
public interface NotificationService { }
// Missing: @Service public class SmtpNotificationService implements NotificationService { }
```

---

### 2.5 Core Concept 4: Beans and Their Lifecycle

#### What Is a Bean?

A **bean** is simply an object managed by Spring's Application Context. Not all objects are beans:

```java
// This is a bean (Spring manages it)
@Service
public class AppointmentService {
    // Spring creates this, injects dependencies, manages lifecycle
}

// This is NOT a bean (you manually create it)
public class Appointment {
    private String patientName;
    private LocalDateTime time;
}

// In your service
Appointment apt = new Appointment(); // Regular object, not a Spring bean
```

**Key Distinction**: 
- **Beans** = Managed by Spring (singletons, dependencies injected, lifecycle callbacks)
- **POJOs/DTOs** = You create with `new`, Spring doesn't manage

---

#### Bean Scopes

**Singleton (Default)**: One instance per Application Context
```java
@Service // Singleton by default
public class NotificationService {
    // Spring creates ONE instance, shared by all classes that need it
}
```

**Prototype**: New instance every time requested
```java
@Service
@Scope("prototype")
public class ReportGenerator {
    // Spring creates a NEW instance each time this bean is injected
}
```

**Other Scopes** (Web Applications Only):
- **Request**: One instance per HTTP request
- **Session**: One instance per HTTP session
- **Application**: One instance per ServletContext

---

#### Bean Lifecycle Hooks

```java
@Service
public class EmailService {
    private MailSession session;
    
    @PostConstruct // Called after dependencies injected
    public void init() {
        System.out.println("Initializing mail session...");
        session = MailSession.getDefaultInstance(properties);
    }
    
    public void sendEmail(String to, String body) {
        // Business logic
    }
    
    @PreDestroy // Called before bean destroyed (app shutdown)
    public void cleanup() {
        System.out.println("Closing mail session...");
        session.close();
    }
}
```

**Full Lifecycle**:
1. Bean constructor called
2. Dependencies injected (setters or fields)
3. `@PostConstruct` method called
4. Bean ready for use
5. ... (application runs)
6. Application shutdown triggered
7. `@PreDestroy` method called
8. Bean destroyed

---

#### 💡 CHECKPOINT QUESTION 5
**Scenario**: In a streaming service app, you have a `VideoTranscoder` bean that takes 30 seconds to initialize (loads ML models). Your app startup takes 30 seconds, blocking other services. How do you fix this?

**Answer**: Use **lazy initialization**:

```java
@Service
@Lazy // Don't create until first use
public class VideoTranscoder {
    
    @PostConstruct
    public void loadModels() {
        // Expensive 30-second initialization
    }
    
    public Video transcode(Video input) { }
}
```

**Or** enable global lazy initialization (Spring Boot 2.2+):
```properties
# application.properties
spring.main.lazy-initialization=true
```

**Trade-offs**:
- ✅ Faster startup
- ❌ Errors discovered at runtime instead of startup
- ❌ First request slower (must wait for bean creation)

**Best Practice**: Lazy-load only expensive, infrequently-used beans.

---

### 2.6 Core Concept 5: Component Scanning

#### The Problem: How Does Spring Find Your Beans?

You write 50 service classes across 10 packages. How does Spring know which classes to create as beans?

**Answer**: Component Scanning—Spring automatically discovers classes annotated with stereotypes.

---

#### Stereotype Annotations

| Annotation | Purpose | Semantic Meaning |
|-----------|---------|-----------------|
| `@Component` | Generic bean | General-purpose component |
| `@Service` | Business logic | Service layer (transactions, business rules) |
| `@Repository` | Data access | DAO layer (database access) |
| `@Controller` | Web requests | MVC controller (returns views) |
| `@RestController` | REST API | REST controller (returns JSON) |

**Technically**: All are equivalent (Spring treats them the same).  
**Semantically**: Use specific annotations for clarity—helps developers understand architecture.

---

#### How Component Scanning Works

```java
@SpringBootApplication // Includes @ComponentScan
public class HospitalApplication {
    public static void main(String[] args) {
        SpringApplication.run(HospitalApplication.class, args);
    }
}
```

**Default Behavior**: 
- Scans package of `HospitalApplication` class (`com.hospital`)
- Scans all sub-packages (`com.hospital.services`, `com.hospital.repositories`, etc.)

```
com.hospital
├── HospitalApplication.java      <-- @SpringBootApplication here
├── services
│   ├── AppointmentService.java   <-- @Service found ✅
│   └── BillingService.java       <-- @Service found ✅
├── repositories
│   └── PatientRepository.java    <-- @Repository found ✅
└── controllers
    └── AppointmentController.java <-- @Controller found ✅

com.external.logging
└── LogService.java                <-- NOT scanned ❌
```

---

#### Customizing Component Scan

```java
@SpringBootApplication
@ComponentScan(basePackages = {
    "com.hospital",      // Your main package
    "com.external.logging", // Third-party package
    "com.shared.utils"   // Shared libraries
})
public class HospitalApplication { }
```

---

#### 💡 CHECKPOINT QUESTION 6
**Scenario**: You're building a multi-module payment system:

```
payment-service/
├── src/main/java/com/company/payment
│   ├── PaymentApplication.java (@SpringBootApplication)
│   ├── controllers/
│   │   └── PaymentController.java (@Controller)
│   └── services/
│       └── PaymentProcessor.java (@Service)

fraud-detection/ (separate Maven module)
├── src/main/java/com/company/fraud
│   └── FraudDetector.java (@Service)
```

Your `PaymentProcessor` tries to inject `FraudDetector`, but you get "bean not found" error. Why?

**Answer**:

**Problem**: `@SpringBootApplication` in `com.company.payment` only scans `com.company.payment.*` packages. The `FraudDetector` in `com.company.fraud` is outside scan range.

**Solution 1—Adjust Component Scan**:
```java
@SpringBootApplication
@ComponentScan(basePackages = {"com.company.payment", "com.company.fraud"})
public class PaymentApplication { }
```

**Solution 2—Use @Configuration in fraud module**:
```java
// In fraud-detection module
@Configuration
@ComponentScan(basePackages = "com.company.fraud")
public class FraudConfig { }

// In payment-service, import it
@SpringBootApplication
@Import(FraudConfig.class)
public class PaymentApplication { }
```

**Solution 3—Reorganize packages**:
```
com.company/
├── payment/ (PaymentApplication here)
│   ├── controllers/
│   └── services/
└── fraud/
    └── FraudDetector.java
```
Now both under `com.company.*` (scanned automatically).

---

### 2.7 Core Concept 6: Spring Boot Autoconfiguration

#### The Manual Configuration Burden

Before Spring Boot, you'd write configuration for every aspect:

```java
@Configuration
public class WebConfig {
    @Bean
    public ViewResolver viewResolver() { /* 10 lines */ }
    
    @Bean
    public MessageSource messageSource() { /* 8 lines */ }
    
    @Bean
    public DataSource dataSource() { /* 15 lines */ }
    
    // ... 20 more beans
}
```

**Problem**: 90% of applications need the same beans. Why manually configure?

---

#### Autoconfiguration: Convention Over Configuration

Spring Boot says: "If you have `spring-boot-starter-web` dependency, you probably want:
- DispatcherServlet (handles HTTP requests)
- Embedded Tomcat server
- JSON converter (Jackson)
- Error handling
- Static resource handling"

**So Spring Boot automatically configures them**.

---

#### How Autoconfiguration Works

```java
@SpringBootApplication // Includes @EnableAutoConfiguration
public class HospitalApplication { }
```

At startup:
1. Spring Boot scans `META-INF/spring/org.springframework.boot.autoconfigure.AutoConfiguration.imports`
2. Finds ~150 autoconfiguration classes (e.g., `DataSourceAutoConfiguration`, `WebMvcAutoConfiguration`)
3. Each autoconfiguration class has `@ConditionalOnClass` annotations:

```java
@Configuration
@ConditionalOnClass(DataSource.class) // Only if DataSource class on classpath
@ConditionalOnMissingBean(DataSource.class) // Only if you haven't defined one
public class DataSourceAutoConfiguration {
    @Bean
    public DataSource dataSource() {
        // Auto-configure with sensible defaults
    }
}
```

4. Spring creates beans **only if conditions met**
5. You can override any autoconfigured bean by defining your own

---

#### Seeing What's Autoconfigured

Run with `--debug` flag:
```bash
java -jar hospital.jar --debug
```

Output shows:
```
============================
CONDITIONS EVALUATION REPORT
============================

Positive matches:
-----------------
DataSourceAutoConfiguration matched:
   - @ConditionalOnClass found required class 'javax.sql.DataSource' (OnClassCondition)

WebMvcAutoConfiguration matched:
   - @ConditionalOnClass found required class 'org.springframework.web.servlet.DispatcherServlet'

Negative matches:
-----------------
RabbitAutoConfiguration:
   Did not match:
      - @ConditionalOnClass did not find required class 'org.springframework.amqp.rabbit.core.RabbitTemplate'
```

---

#### 💡 CHECKPOINT QUESTION 7
**Scenario**: Your Spring Boot app mysteriously uses PostgreSQL instead of MySQL, even though you specified MySQL in `application.properties`:

```properties
spring.datasource.url=jdbc:mysql://localhost/hospital
```

But logs show: `HikariPool-1 - Starting... (PostgreSQL driver)`

What happened, and how do you debug?

**Answer**:

**What Happened**: Both MySQL and PostgreSQL drivers are on classpath. Spring Boot's `DataSourceAutoConfiguration` detected PostgreSQL driver first.

**Debug Steps**:

1. **Check dependencies** (`pom.xml`):
```xml
<dependency>
    <groupId>mysql</groupId>
    <artifactId>mysql-connector-java</artifactId>
</dependency>
<dependency>
    <groupId>org.postgresql</groupId>
    <artifactId>postgresql</artifactId> <!-- Unexpected! -->
</dependency>
```

2. **Check transitive dependencies**:
```bash
mvn dependency:tree | grep postgres
```
Might reveal: `spring-boot-starter-somelib → postgresql (transitive)`

3. **Fix**: Exclude PostgreSQL:
```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-somelib</artifactId>
    <exclusions>
        <exclusion>
            <groupId>org.postgresql</groupId>
            <artifactId>postgresql</artifactId>
        </exclusion>
    </exclusions>
</dependency>
```

**Lesson**: Autoconfiguration reacts to classpath. Unexpected dependencies can trigger unintended configurations.

---

### 2.8 Core Concept 7: Spring MVC Request Handling

#### The Request Flow (What Happens When User Visits Your Site)

Let's trace an HTTP request through Spring MVC:

**User Action**: User navigates to `http://localhost:8080/appointments/book`

---

**Step 1: Embedded Tomcat Receives Request**
- Tomcat (embedded web server) listens on port 8080
- Receives HTTP GET request for `/appointments/book`
- Passes request to Spring's `DispatcherServlet`

---

**Step 2: DispatcherServlet (Front Controller)**
- Single servlet that handles **all** requests
- Consults `HandlerMapping` to find which controller method handles `/appointments/book`

```java
@Controller
@RequestMapping("/appointments")
public class AppointmentController {
    
    @GetMapping("/book") // Matches!
    public String showBookingForm(Model model) {
        model.addAttribute("doctors", doctorService.getAllDoctors());
        return "booking-form"; // Logical view name
    }
}
```

---

**Step 3: Controller Method Execution**
- Spring creates `Model` object (like a Map<String, Object>)
- Calls `showBookingForm(model)`
- Method adds data to model
- Returns `"booking-form"` (logical view name, not file path)

---

**Step 4: ViewResolver Resolves Logical View Name**
- `ViewResolver` converts `"booking-form"` → actual template path
- For Thymeleaf:
  - Prefix: `/templates/`
  - Suffix: `.html`
  - Result: `/templates/booking-form.html`

---

**Step 5: View Rendering**
- Thymeleaf template engine processes `booking-form.html`
- Replaces `th:*` attributes with data from `Model`
- Generates final HTML

---

**Step 6: Response Sent to Browser**
- Generated HTML returned to Tomcat
- Tomcat sends HTTP response to user's browser
- Browser renders page

---

#### Visual Flow

```
[Browser] 
   ↓ GET /appointments/book
[Tomcat:8080]
   ↓
[DispatcherServlet] → "Who handles /appointments/book?"
   ↓
[HandlerMapping] → "AppointmentController.showBookingForm()"
   ↓
[AppointmentController]
   ↓ Adds data to Model
   ↓ Returns "booking-form"
[ViewResolver] → "/templates/booking-form.html"
   ↓
[Thymeleaf Engine] → Processes template
   ↓ Generated HTML
[Browser] ← HTTP Response
```

---

#### 💡 CHECKPOINT QUESTION 8
**Scenario**: You create a controller:

```java
@Controller
public class DoctorController {
    
    @GetMapping("/doctors")
    public String listDoctors() {
        return "doctor-list";
    }
}
```

You create `src/main/resources/templates/doctor-list.html`.

When you visit `http://localhost:8080/doctors`, you get **404 Not Found**.

What are three possible causes?

**Answer**:

**Cause 1—Controller Not Scanned**:
```java
// If DoctorController is in package outside component scan
package com.external; // Not scanned!

// Fix: Move to scanned package (e.g., com.hospital.controllers)
```

**Cause 2—Wrong Annotation**:
```java
@Component // Wrong! Use @Controller
public class DoctorController { }

// Fix: Change to @Controller
```

**Cause 3—Typo in URL**:
```java
@GetMapping("/doctors") // Defined as /doctors

// But you visit: http://localhost:8080/doctor (no 's')
// Fix: Visit correct URL
```

**Bonus Cause—Thymeleaf Not on Classpath**:
```xml
<!-- Missing in pom.xml -->
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-thymeleaf</artifactId>
</dependency>
```
Without Thymeleaf, Spring can't resolve `"doctor-list"` to a template.

---

### 2.9 Core Concept 8: View Templates (Thymeleaf)

#### Why Server-Side Templating?

**Option 1—Pure HTML (Static)**:
```html
<h1>Welcome, John Doe</h1>
<p>Your appointments: 3</p>
```
Problem: Every user sees same content. No personalization.

**Option 2—Backend Returns JSON, Frontend Renders (SPA)**:
- Backend: REST API returns `{"name": "John Doe", "appointments": 3}`
- Frontend: React/Angular renders UI
- Good for: Complex UIs, mobile apps

**Option 3—Server-Side Rendering (Thymeleaf)**:
- Backend: Renders HTML on server, injects data
- Browser: Receives complete HTML
- Good for: SEO, simple UIs, server-driven apps

---

#### Thymeleaf Basics

**Controller**:
```java
@Controller
public class HomeController {
    
    @GetMapping("/")
    public String home(Model model) {
        model.addAttribute("username", "Dr. Smith");
        model.addAttribute("appointmentCount", 5);
        return "home";
    }
}
```

**Template** (`/templates/home.html`):
```html
<!DOCTYPE html>
<html xmlns:th="http://www.thymeleaf.org">
<head>
    <title>Hospital Dashboard</title>
</head>
<body>
    <h1>Welcome, <span th:text="${username}">Default Name</span>!</h1>
    <p>You have <span th:text="${appointmentCount}">0</span> appointments today.</p>
    
    <!-- Conditional rendering -->
    <div th:if="${appointmentCount > 0}">
        <a href="/appointments">View Appointments</a>
    </div>
    
    <!-- Loop through collections -->
    <ul th:if="${doctors}">
        <li th:each="doctor : ${doctors}" th:text="${doctor.name}">Doctor Name</li>
    </ul>
    
    <!-- Context-relative URLs -->
    <img th:src="@{/images/logo.png}" />
    <link rel="stylesheet" th:href="@{/css/styles.css}" />
</body>
</html>
```

**Rendered Output** (sent to browser):
```html
<body>
    <h1>Welcome, <span>Dr. Smith</span>!</h1>
    <p>You have <span>5</span> appointments today.</p>
    <div>
        <a href="/appointments">View Appointments</a>
    </div>
    <img src="/images/logo.png" />
    <link rel="stylesheet" href="/css/styles.css" />
</body>
```

---

#### Key Thymeleaf Attributes

| Attribute | Purpose | Example |
|-----------|---------|---------|
| `th:text` | Replace element text | `<span th:text="${name}">` |
| `th:if` | Conditional rendering | `<div th:if="${count > 0}">` |
| `th:each` | Loop/iterate | `<li th:each="item : ${items}">` |
| `th:href` | Dynamic href attribute | `<a th:href="@{/users/{id}(id=${user.id})}">` |
| `th:src` | Dynamic src attribute | `<img th:src="@{/images/${photo}}">` |
| `th:field` | Bind form field to model | `<input th:field="*{email}">` |
| `th:object` | Form backing object | `<form th:object="${user}">` |

---

#### 💡 CHECKPOINT QUESTION 9
**Scenario**: You have a list of patients in your model:

```java
@GetMapping("/patients")
public String listPatients(Model model) {
    List<Patient> patients = patientService.findAll();
    model.addAttribute("patients", patients);
    return "patient-list";
}
```

Write the Thymeleaf template to display:
- Message "No patients found" if list is empty
- Otherwise, table with patient name and email

**Answer**:

```html
<!DOCTYPE html>
<html xmlns:th="http://www.thymeleaf.org">
<head>
    <title>Patient List</title>
</head>
<body>
    <h1>Patients</h1>
    
    <!-- Show message if empty -->
    <p th:if="${#lists.isEmpty(patients)}">No patients found</p>
    
    <!-- Show table if not empty -->
    <table th:unless="${#lists.isEmpty(patients)}">
        <thead>
            <tr>
                <th>Name</th>
                <th>Email</th>
            </tr>
        </thead>
        <tbody>
            <tr th:each="patient : ${patients}">
                <td th:text="${patient.name}">John Doe</td>
                <td th:text="${patient.email}">john@example.com</td>
            </tr>
        </tbody>
    </table>
</body>
</html>
```

**Key Points**:
- `#lists.isEmpty()` is a Thymeleaf utility method
- `th:unless` is opposite of `th:if`
- `th:each` iterates, creating one `<tr>` per patient
- Text between tags (`John Doe`) is placeholder for static preview

---

### 2.10 Core Concept 9: Testing Spring Applications

#### Testing Pyramid for Spring Apps

```
         /\
        /  \    E2E Tests (Full app + database)
       /____\   
      /      \  Integration Tests (Spring context)
     /________\ 
    /          \ Unit Tests (No Spring)
   /____________\
```

---

#### Level 1: Unit Tests (No Spring Context)

**Test business logic without Spring**:

```java
public class AppointmentServiceTest {
    
    @Test
    void shouldCalculateAppointmentFee() {
        // Arrange - manually create dependencies
        PatientRepository mockRepo = mock(PatientRepository.class);
        BillingService mockBilling = mock(BillingService.class);
        
        AppointmentService service = new AppointmentService(mockRepo, mockBilling);
        
        // Act
        BigDecimal fee = service.calculateFee(appointmentType);
        
        // Assert
        assertEquals(new BigDecimal("150.00"), fee);
    }
}
```

**Benefits**: Fast (milliseconds), isolated, no external dependencies.

---

#### Level 2: Integration Tests (Spring Context Loaded)

**Test controller with Spring MVC**:

```java
@WebMvcTest(AppointmentController.class) // Load only web layer
public class AppointmentControllerTest {
    
    @Autowired
    private MockMvc mockMvc; // Simulates HTTP requests
    
    @MockBean // Mock the service layer
    private AppointmentService appointmentService;
    
    @Test
    void shouldShowBookingForm() throws Exception {
        // Arrange
        when(appointmentService.getAvailableDoctors())
            .thenReturn(List.of(new Doctor("Dr. Smith")));
        
        // Act & Assert
        mockMvc.perform(get("/appointments/book"))
            .andExpect(status().isOk())
            .andExpect(view().name("booking-form"))
            .andExpect(model().attributeExists("doctors"));
    }
}
```

**Benefits**: Tests Spring MVC integration (request mapping, model binding) without full app context.

---

#### Level 3: Full Integration Tests

```java
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT) // Full app
@AutoConfigureTestDatabase // Use test database
public class AppointmentFlowTest {
    
    @Autowired
    private TestRestTemplate restTemplate; // Makes real HTTP calls
    
    @Test
    void shouldBookAppointmentEndToEnd() {
        // Make real HTTP request
        ResponseEntity<String> response = restTemplate.postForEntity(
            "/appointments/book",
            appointmentRequest,
            String.class
        );
        
        assertEquals(HttpStatus.OK, response.getStatusCode());
        assertTrue(response.getBody().contains("Booking confirmed"));
    }
}
```

**Benefits**: Tests entire stack (controllers → services → repositories → database).  
**Drawbacks**: Slow, requires database, harder to debug.

---

#### 💡 CHECKPOINT QUESTION 10
**Scenario**: Your test fails with this error:

```
java.lang.IllegalStateException: Failed to load ApplicationContext
Caused by: UnsatisfiedDependencyException: Error creating bean 'appointmentController':
No qualifying bean of type 'com.hospital.AppointmentService'
```

Your test code:

```java
@WebMvcTest(AppointmentController.class)
public class AppointmentControllerTest {
    
    @Autowired
    private MockMvc mockMvc;
    
    // Missing something here?
    
    @Test
    void testBooking() throws Exception {
        mockMvc.perform(get("/appointments/book"))
            .andExpect(status().isOk());
    }
}
```

What's wrong and how do you fix it?

**Answer**:

**Problem**: `@WebMvcTest` loads only the web layer (controllers), not service beans. `AppointmentController` has a constructor dependency on `AppointmentService`, but Spring can't find it.

**Fix**: Mock the service:

```java
@WebMvcTest(AppointmentController.class)
public class AppointmentControllerTest {
    
    @Autowired
    private MockMvc mockMvc;
    
    @MockBean // Create a mock bean for the service
    private AppointmentService appointmentService;
    
    @Test
    void testBooking() throws Exception {
        // Stub the mock's behavior
        when(appointmentService.getAvailableDoctors())
            .thenReturn(Collections.emptyList());
        
        mockMvc.perform(get("/appointments/book"))
            .andExpect(status().isOk());
    }
}
```

**Why `@MockBean`?**
- Creates a Mockito mock
- Registers it as a bean in the test application context
- Spring injects it into `AppointmentController`

---

### 2.11 Core Concept 10: Configuration Properties

#### Externalizing Configuration

**Problem**: Hard-coded values in code:

```java
@Service
public class EmailService {
    public void sendEmail(String to, String body) {
        String smtpHost = "smtp.gmail.com"; // Hard-coded!
        int smtpPort = 587;
        // Send email...
    }
}
```

**Issues**:
- Must recompile code to change SMTP server
- Can't use different config for dev/prod environments

---

#### Solution: `application.properties`

**File**: `src/main/resources/application.properties`
```properties
# Server configuration
server.port=8080

# Email configuration
email.smtp.host=smtp.gmail.com
email.smtp.port=587
email.from=noreply@hospital.com

# Database
spring.datasource.url=jdbc:mysql://localhost:3306/hospital
spring.datasource.username=root
spring.datasource.password=secret
```

---

#### Injecting Properties

**Option 1—Direct Injection**:
```java
@Service
public class EmailService {
    
    @Value("${email.smtp.host}") // Injects value from properties
    private String smtpHost;
    
    @Value("${email.smtp.port}")
    private int smtpPort;
    
    public void sendEmail(String to, String body) {
        // Use smtpHost and smtpPort
    }
}
```

**Option 2—Configuration Properties Class** (✅ Recommended):
```java
@Configuration
@ConfigurationProperties(prefix = "email.smtp")
public class EmailProperties {
    private String host;
    private int port;
    private String from;
    
    // Getters and setters (or use Lombok @Data)
    public String getHost() { return host; }
    public void setHost(String host) { this.host = host; }
    // ...
}

@Service
public class EmailService {
    private final EmailProperties emailProperties;
    
    public EmailService(EmailProperties emailProperties) {
        this.emailProperties = emailProperties;
    }
    
    public void sendEmail(String to, String body) {
        String host = emailProperties.getHost(); // Type-safe!
    }
}
```

---

#### Environment-Specific Configuration

```
src/main/resources/
├── application.properties          # Default
├── application-dev.properties      # Development
├── application-prod.properties     # Production
└── application-test.properties     # Testing
```

**Activate profile**:
```bash
# Via command line
java -jar hospital.jar --spring.profiles.active=prod

# Or in application.properties
spring.profiles.active=prod
```

---

#### 💡 CHECKPOINT QUESTION 11
**Scenario**: Your app works locally but crashes in production with:

```
Caused by: java.lang.IllegalArgumentException: Could not resolve placeholder 
'payment.api.key' in value "${payment.api.key}"
```

Your service:
```java
@Service
public class PaymentService {
    @Value("${payment.api.key}")
    private String apiKey;
}
```

Your `application.properties`:
```properties
# Nothing here for payment.api.key
```

How do you fix this for different environments?

**Answer**:

**Problem**: Missing property causes startup failure.

**Solution 1—Provide Default**:
```java
@Value("${payment.api.key:default-test-key}") // Colon syntax for default
private String apiKey;
```

**Solution 2—Environment-Specific Files** (✅ Better):

`application-dev.properties`:
```properties
payment.api.key=test_key_123
```

`application-prod.properties`:
```properties
payment.api.key=live_key_xyz_secret
```

**Solution 3—Environment Variables** (✅ Best for secrets):
```bash
# In production
export PAYMENT_API_KEY=live_key_xyz_secret

# Spring Boot automatically converts PAYMENT_API_KEY → payment.api.key
```

**Best Practice**: Never commit production secrets to Git. Use environment variables or secret management services (AWS Secrets Manager, Azure Key Vault).

---

### 2.12 Common Roadblocks and Solutions

#### Roadblock 1: Circular Dependencies

**Symptom**:
```
The dependencies of some of the beans in the application context form a cycle:
   appointmentService defined in file [AppointmentService.class]
   ↓
   billingService defined in file [BillingService.class]
   ↓
   appointmentService
```

**Cause**:
```java
@Service
public class AppointmentService {
    private final BillingService billingService;
    
    public AppointmentService(BillingService billingService) {
        this.billingService = billingService;
    }
}

@Service
public class BillingService {
    private final AppointmentService appointmentService; // Circular!
    
    public BillingService(AppointmentService appointmentService) {
        this.appointmentService = appointmentService;
    }
}
```

**Solution 1—Redesign** (✅ Best):
Extract shared logic into a third service:
```java
@Service
public class AppointmentService {
    private final PriceCalculator priceCalculator;
}

@Service
public class BillingService {
    private final PriceCalculator priceCalculator;
}

@Service
public class PriceCalculator {
    // Shared logic
}
```

**Solution 2—Lazy Injection** (⚠️ Workaround):
```java
@Service
public class AppointmentService {
    private final BillingService billingService;
    
    public AppointmentService(@Lazy BillingService billingService) {
        this.billingService = billingService; // Proxy injected
    }
}
```

---

#### Roadblock 2: Bean Definition Overriding

**Symptom**:
```
The bean 'notificationService', defined in class path resource 
[SmsNotificationService.class], could not be registered. A bean with that name 
has already been defined in class path resource [EmailNotificationService.class]
```

**Cause**: Two beans with same name:
```java
@Service("notificationService")
public class EmailNotificationService { }

@Service("notificationService") // Duplicate!
public class SmsNotificationService { }
```

**Solution 1—Use Interfaces**:
```java
public interface NotificationService { }

@Service
public class EmailNotificationService implements NotificationService { }

@Service
public class SmsNotificationService implements NotificationService { }

// Inject with @Qualifier
@Service
public class AppointmentService {
    private final NotificationService notificationService;
    
    public AppointmentService(@Qualifier("emailNotificationService") 
                              NotificationService notificationService) {
        this.notificationService = notificationService;
    }
}
```

**Solution 2—Primary Bean**:
```java
@Service
@Primary // Use this one by default
public class EmailNotificationService implements NotificationService { }

@Service
public class SmsNotificationService implements NotificationService { }
```

---

#### Roadblock 3: NullPointerException in @PostConstruct

**Symptom**:
```java
@Service
public class ReportService {
    
    @Autowired
    private DataSource dataSource;
    
    @PostConstruct
    public void init() {
        dataSource.getConnection(); // NPE!
    }
}
```

**Cause**: Field injection + `@PostConstruct` ordering issue (rare, but possible in proxied beans).

**Solution—Constructor Injection**:
```java
@Service
public class ReportService {
    private final DataSource dataSource;
    
    public ReportService(DataSource dataSource) {
        this.dataSource = dataSource; // Guaranteed non-null
    }
    
    @PostConstruct
    public void init() {
        dataSource.getConnection(); // Safe
    }
}
```

---

### 2.13 Summary: Putting It All Together

Let's trace a complete request through our hospital system:

1. **Application Startup**:
   - JVM runs `HospitalApplication.main()`
   - `SpringApplication.run()` creates `ApplicationContext`
   - Context scans packages, finds `@Service`, `@Controller`, `@Repository` classes
   - Context creates beans: `AppointmentService`, `PatientRepository`, etc.
   - Autoconfiguration detects `spring-boot-starter-web` → configures Tomcat, DispatcherServlet
   - Tomcat starts on port 8080
   - Application ready

2. **HTTP Request Received**:
   - User visits `http://localhost:8080/appointments/book`
   - Tomcat receives request
   - Passes to `DispatcherServlet`

3. **Request Routing**:
   - `DispatcherServlet` consults `HandlerMapping`
   - Finds `AppointmentController.showBookingForm()` matches `/appointments/book`
   - Spring retrieves `AppointmentController` bean from context

4. **Dependency Injection in Action**:
   - `AppointmentController` has constructor injecting `AppointmentService`
   - `AppointmentService` has constructor injecting `PatientRepository` and `NotificationService`
   - All dependencies were resolved at startup (no creation now)

5. **Controller Execution**:
   - `showBookingForm()` called
   - Method calls `appointmentService.getAvailableDoctors()`
   - Adds doctors to `Model`
   - Returns `"booking-form"`

6. **View Resolution**:
   - `ViewResolver` converts `"booking-form"` → `/templates/booking-form.html`
   - Thymeleaf reads template file

7. **Template Rendering**:
   - Thymeleaf processes `th:each` to loop through doctors
   - Replaces `th:text="${doctor.name}"` with actual names
   - Generates HTML

8. **Response**:
   - HTML sent to browser
   - User sees booking form

---

#### 💡 FINAL CHECKPOINT QUESTION
**Scenario**: You're onboarding a junior developer who asks:

> "I see `AppointmentService` has a constructor parameter for `PatientRepository`. But I never see anyone calling `new AppointmentService(...)`. How does it get created?"

Explain the complete flow from application startup to service creation.

**Answer**:

**Step 1—Startup**:
When you run `mvn spring-boot:run`, Java executes:
```java
SpringApplication.run(HospitalApplication.class, args);
```

**Step 2—Context Creation**:
This creates an `ApplicationContext` (Spring's container).

**Step 3—Component Scanning**:
Because `HospitalApplication` has `@SpringBootApplication`, Spring scans:
```
com.hospital/  <-- HospitalApplication package
├── services/
│   └── AppointmentService.java (@Service found!)
└── repositories/
    └── PatientRepository.java (@Repository found!)
```

**Step 4—Bean Definition Registration**:
Spring creates internal "recipes" (BeanDefinitions):
- "appointmentService" → needs `PatientRepository`
- "patientRepository" → no dependencies

**Step 5—Dependency Resolution**:
Spring analyzes: "`appointmentService` needs `patientRepository`. I'll create `patientRepository` first."

**Step 6—Bean Instantiation** (in order):
```java
// Spring internally does (simplified):
PatientRepository patientRepo = new PatientRepository();
AppointmentService appointmentSvc = new AppointmentService(patientRepo);

// Stores in context:
context.register("patientRepository", patientRepo);
context.register("appointmentService", appointmentSvc);
```

**Step 7—Ready**:
When your `AppointmentController` is created:
```java
@Controller
public class AppointmentController {
    public AppointmentController(AppointmentService service) { }
}
```

Spring retrieves the **already-created** `appointmentService` bean from context and injects it.

**Key Point**: You never call `new`—Spring does it all at startup, then reuses those instances (singleton scope).

---

This completes the foundational concepts. Next, we'll build a complete application to see these in action!

---

## 3. SCENARIO-DRIVEN IMPLEMENTATION: Hospital Appointment System

> **Scenario Context**: You're building a **Hospital Management System** focusing on the appointment booking module. Patients can view available doctors, book appointments, and receive confirmations. This implementation demonstrates all Spring concepts covered in Section 2.

---

### 3.1 VS Code Environment Setup from Scratch

This section walks you through setting up a complete Spring Boot development environment in VS Code on Windows, starting from zero.

---

#### 3.1.1 Prerequisites Check

Before starting, verify your system setup:

**Step 1: Check if Java is Installed**

Open PowerShell and run:
```powershell
java -version
```

**Expected Output** (Java 17 or 21):
```
java version "21.0.1" 2023-10-17 LTS
Java(TM) SE Runtime Environment (build 21.0.1+12-LTS-29)
Java HotSpot(TM) 64-Bit Server VM (build 21.0.1+12-LTS-29, mixed mode, sharing)
```

**If Not Installed**: Download from:
- **Oracle JDK 21 LTS**: https://www.oracle.com/java/technologies/downloads/#java21
- **Or Eclipse Temurin (OpenJDK)**: https://adoptium.net/

**Installation Steps** (Oracle JDK):
1. Download Windows x64 Installer (`.msi` file)
2. Run installer with default options
3. Installer automatically sets `JAVA_HOME` and `PATH`
4. **Restart PowerShell** after installation
5. Verify: `java -version`

---

**Step 2: Verify JAVA_HOME Environment Variable**

```powershell
echo $env:JAVA_HOME
```

**Expected Output**:
```
C:\Program Files\Java\jdk-21
```

**If Empty**: Set manually:
1. Search Windows for "Environment Variables"
2. Click "Environment Variables..." button
3. Under "System variables", click "New"
4. Variable name: `JAVA_HOME`
5. Variable value: `C:\Program Files\Java\jdk-21` (your actual path)
6. Click "OK"
7. **Restart PowerShell**

---

**Step 3: Check Maven (Optional - Spring Boot includes Maven Wrapper)**

```powershell
mvn -version
```

If not installed, **don't worry**—Spring Boot projects include `mvnw.cmd` (Maven Wrapper) which downloads Maven automatically.

---

#### 3.1.2 Installing VS Code Extensions

**Step 1: Open VS Code**

Launch Visual Studio Code.

---

**Step 2: Install Extension Pack for Java**

1. Press `Ctrl+Shift+X` (opens Extensions view)
2. Search: **"Extension Pack for Java"**
3. Publisher: Microsoft
4. Click **"Install"**

**What This Installs** (6 extensions bundled):
- ✅ Language Support for Java (Red Hat) - IntelliSense, syntax highlighting
- ✅ Debugger for Java (Microsoft) - Debugging support
- ✅ Test Runner for Java (Microsoft) - Run JUnit tests
- ✅ Maven for Java (Microsoft) - Maven project support
- ✅ Project Manager for Java (Microsoft) - Project management
- ✅ IntelliCode (Microsoft) - AI-assisted code completion

**Installation Time**: ~2 minutes

---

**Step 3: Install Spring Boot Extension Pack**

1. Still in Extensions view (`Ctrl+Shift+X`)
2. Search: **"Spring Boot Extension Pack"**
3. Publisher: VMware (Pivotal)
4. Click **"Install"**

**What This Installs** (3 extensions bundled):
- ✅ Spring Boot Tools - Spring Boot support, application.properties IntelliSense
- ✅ Spring Initializr Java Support - Generate projects from VS Code
- ✅ Spring Boot Dashboard - Start/stop apps, manage running instances

---

**Step 4: Install Additional Helpful Extensions**

**Thymeleaf Support** (Optional but recommended):
1. Search: **"Thymeleaf"**
2. Publisher: "Thymeleaf"
3. Install (provides syntax highlighting for `.html` templates)

**XML Tools** (for pom.xml editing):
1. Search: **"XML"**
2. Publisher: Red Hat
3. Install (IntelliSense for Maven pom.xml)

**Live Server** (Optional - for testing static HTML):
1. Search: **"Live Server"**
2. Publisher: Ritwick Dey
3. Install

---

#### 3.1.3 Configuring VS Code for Java Development

**Step 1: Open Settings**

Press `Ctrl+,` (opens Settings)

---

**Step 2: Configure Java Home (if not auto-detected)**

1. In Settings search bar, type: `java.home`
2. Click "Edit in settings.json"
3. Add:

```json
{
    "java.configuration.runtimes": [
        {
            "name": "JavaSE-21",
            "path": "C:\\Program Files\\Java\\jdk-21",
            "default": true
        }
    ],
    "java.home": "C:\\Program Files\\Java\\jdk-21"
}
```

**Note**: Adjust path to match your JDK installation.

---

**Step 3: Configure Maven Settings (Optional)**

```json
{
    "java.configuration.maven.userSettings": "C:\\Users\\YourUsername\\.m2\\settings.xml",
    "maven.terminal.useJavaHome": true,
    "maven.executable.path": "mvn"
}
```

---

**Step 4: Enable Auto-Save (Recommended for DevTools)**

```json
{
    "files.autoSave": "afterDelay",
    "files.autoSaveDelay": 1000
}
```

**Why**: Spring Boot DevTools auto-restarts when files change. Auto-save triggers this automatically.

---

**Step 5: Configure Spring Boot Dashboard Visibility**

```json
{
    "spring-boot.ls.java.home": "C:\\Program Files\\Java\\jdk-21",
    "spring.dashboard.openWith": "external"
}
```

---

#### 3.1.4 Verifying the Setup

**Step 1: Reload VS Code**

Press `Ctrl+Shift+P` → Type "Reload Window" → Enter

---

**Step 2: Check Java Project Support**

1. Open Command Palette (`Ctrl+Shift+P`)
2. Type: **"Java: Configure Java Runtime"**
3. Press Enter
4. You should see a GUI showing detected JDKs

**Expected**:
```
Java Runtime Configuration
├── Language Server
│   └── Runtime: Java 21 (C:\Program Files\Java\jdk-21)
└── Installed JDKs
    └── JavaSE-21 (C:\Program Files\Java\jdk-21) [Default]
```

---

**Step 3: Verify Spring Boot Dashboard**

1. Look at left sidebar—you should see a Spring icon (like a green leaf)
2. Click it to open **Spring Boot Dashboard**
3. Currently empty (no projects yet)

---

**Step 4: Test Spring Initializr Integration**

1. Press `Ctrl+Shift+P`
2. Type: **"Spring Initializr: Create a Maven Project"**
3. If you see the command, integration is working ✅
4. Press `Esc` (don't create project yet—we'll do this in next section)

---

#### 3.1.5 Workspace Folder Setup

**Step 1: Create Project Directory**

Open PowerShell:

```powershell
# Create a dedicated folder for Spring projects
New-Item -ItemType Directory -Path "C:\Users\$env:USERNAME\SpringProjects" -Force

# Navigate into it
cd C:\Users\$env:USERNAME\SpringProjects
```

---

**Step 2: Open Folder in VS Code**

**Option A - From PowerShell**:
```powershell
code .
```

**Option B - From VS Code**:
1. File → Open Folder
2. Navigate to `C:\Users\YourUsername\SpringProjects`
3. Click "Select Folder"

---

**Step 3: Verify Workspace**

You should see:
- Explorer sidebar shows "SpringProjects" as root
- Terminal integrated at bottom (PowerShell)

---

#### 3.1.6 VS Code Layout Optimization for Spring Development

**Recommended Layout**:

```
┌────────────────────────────────────────────────────┐
│  Menu Bar                                          │
├───────┬────────────────────────────────────────────┤
│ 📁    │  Editor Area                               │
│ 🔍    │  (Code files open here)                    │
│ 🌿    │                                            │
│ Spring│                                            │
│ Dash  │                                            │
├───────┼────────────────────────────────────────────┤
│       │  Terminal (PowerShell / Maven output)      │
└───────┴────────────────────────────────────────────┘
```

**To Achieve This**:
1. **Explorer** (file tree): `Ctrl+Shift+E`
2. **Spring Boot Dashboard**: Click Spring icon in left sidebar
3. **Terminal**: `Ctrl+` ` (backtick key)

---

#### 3.1.7 Common Setup Issues & Solutions

| Issue | Symptom | Solution |
|-------|---------|----------|
| **Java not detected** | "Java runtime not found" error | 1. Verify `java -version` in terminal<br>2. Set `java.home` in settings.json<br>3. Reload VS Code |
| **Extensions not working** | Features missing, errors | 1. Check Extensions view for errors<br>2. Click "Reload Required" if shown<br>3. Restart VS Code |
| **Maven commands fail** | "mvn not recognized" | Use Maven Wrapper: `./mvnw` instead of `mvn` |
| **Port 8080 already in use** | Startup fails | 1. Stop other apps using port 8080<br>2. Or change port in `application.properties`:<br>`server.port=8081` |
| **Slow IntelliSense** | Typing lags | Increase memory: In settings.json:<br>`"java.jdt.ls.vmargs": "-Xmx2G"` |

---

#### 3.1.8 Optional: Installing Maven Globally (Advanced)

If you prefer global Maven:

**Step 1: Download Maven**
- Visit: https://maven.apache.org/download.cgi
- Download "Binary zip archive" (e.g., `apache-maven-3.9.6-bin.zip`)

**Step 2: Extract**
```powershell
# Extract to C:\Program Files\Maven
Expand-Archive -Path "$env:USERPROFILE\Downloads\apache-maven-3.9.6-bin.zip" -DestinationPath "C:\Program Files\Maven"
```

**Step 3: Set Environment Variables**
1. Add to `PATH`: `C:\Program Files\Maven\apache-maven-3.9.6\bin`
2. Set `MAVEN_HOME`: `C:\Program Files\Maven\apache-maven-3.9.6`
3. Restart PowerShell

**Step 4: Verify**
```powershell
mvn -version
```

---

### 3.2 Project Initialization & Structure

Now that your environment is ready, let's create the Hospital Appointment System project.

---

#### 3.2.1 Creating Project with Spring Initializr (VS Code Method)

**Step 1: Launch Spring Initializr**

1. Press `Ctrl+Shift+P`
2. Type: **"Spring Initializr: Create a Maven Project"**
3. Press Enter

---

**Step 2: Answer Project Configuration Prompts**

VS Code will ask a series of questions in the Command Palette:

**Q1: "Specify Spring Boot version"**
```
→ 3.3.0 (or latest 3.x version shown)
```

**Q2: "Specify project language"**
```
→ Java
```

**Q3: "Input Group Id"**
```
→ com.hospital
```
*This is your base package namespace (like .NET namespace)*

**Q4: "Input Artifact Id"**
```
→ appointment-system
```
*This becomes your project folder name and JAR name*

**Q5: "Specify packaging type"**
```
→ Jar
```

**Q6: "Specify Java version"**
```
→ 21 (or 17 if you installed JDK 17)
```

---

**Step 3: Choose Dependencies**

After answering questions, VS Code opens a dependency picker:

**Type and select these dependencies** (press Enter after each):

1. **Spring Web**
   - Provides: Spring MVC, REST API support, embedded Tomcat
   - Type: `web` → Select "Spring Web"

2. **Thymeleaf**
   - Provides: Server-side templating engine
   - Type: `thymeleaf` → Select "Thymeleaf"

3. **Spring Boot DevTools**
   - Provides: Auto-restart, LiveReload
   - Type: `devtools` → Select "Spring Boot DevTools"

4. **Validation**
   - Provides: Bean validation (`@NotNull`, `@Valid`)
   - Type: `validation` → Select "Validation"

**Press `Esc` when done selecting dependencies.**

---

**Step 4: Select Project Location**

VS Code asks: "Choose the target folder"

1. Navigate to `C:\Users\YourUsername\SpringProjects`
2. Click "Generate into this folder"

---

**Step 5: Open Generated Project**

VS Code prompts: "Do you want to add appointment-system to workspace?"

Click **"Add to Workspace"**

---

**Step 6: Wait for Dependencies Download**

- VS Code shows "Building workspace..." in bottom-right
- Maven downloads dependencies (first time takes 2-5 minutes)
- Watch progress in Output panel (View → Output → "Language Support for Java")

**When Complete**: You'll see "Build Success" message

---

#### 3.2.2 Alternative: Creating Project via Web (start.spring.io)

If VS Code method fails, use the web interface:

**Step 1: Open Browser**
Navigate to: https://start.spring.io

**Step 2: Configure Project**

Fill in the form:

| Field | Value |
|-------|-------|
| **Project** | Maven |
| **Language** | Java |
| **Spring Boot** | 3.3.0 (or latest) |
| **Group** | com.hospital |
| **Artifact** | appointment-system |
| **Name** | appointment-system |
| **Description** | Hospital Appointment System |
| **Package name** | com.hospital.appointmentsystem |
| **Packaging** | Jar |
| **Java** | 21 |

**Step 3: Add Dependencies**

Click "ADD DEPENDENCIES" button, search and add:
- Spring Web
- Thymeleaf
- Spring Boot DevTools
- Validation

**Step 4: Generate**

Click green "GENERATE" button → Downloads `appointment-system.zip`

**Step 5: Extract and Open**

```powershell
# Extract
Expand-Archive -Path "$env:USERPROFILE\Downloads\appointment-system.zip" -DestinationPath "C:\Users\$env:USERNAME\SpringProjects"

# Open in VS Code
cd C:\Users\$env:USERNAME\SpringProjects\appointment-system
code .
```

---

#### 3.2.3 Understanding the Generated Project Structure

After project creation, Explorer shows:

```
appointment-system/
├── .mvn/                           # Maven wrapper files
│   └── wrapper/
│       └── maven-wrapper.properties
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   └── com/
│   │   │       └── hospital/
│   │   │           └── appointmentsystem/
│   │   │               └── AppointmentSystemApplication.java  ⭐ Bootstrap class
│   │   └── resources/
│   │       ├── static/             # CSS, JS, images go here
│   │       ├── templates/          # Thymeleaf HTML templates go here
│   │       └── application.properties  ⭐ Configuration file
│   └── test/
│       └── java/
│           └── com/
│               └── hospital/
│                   └── appointmentsystem/
│                       └── AppointmentSystemApplicationTests.java  ⭐ Test class
├── .gitignore                      # Git ignore rules
├── mvnw                            # Maven wrapper (Linux/Mac)
├── mvnw.cmd                        ⭐ Maven wrapper (Windows)
├── pom.xml                         ⭐ Maven build configuration
└── HELP.md                         # Spring Boot reference docs
```

---

#### 3.2.4 Examining Key Files

**File 1: pom.xml** (Maven Build Configuration)

Open `pom.xml`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0" 
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 
         https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    
    <!-- Parent POM - provides dependency management -->
    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.3.0</version>
        <relativePath/>
    </parent>
    
    <!-- Project coordinates -->
    <groupId>com.hospital</groupId>
    <artifactId>appointment-system</artifactId>
    <version>0.0.1-SNAPSHOT</version>
    <name>appointment-system</name>
    <description>Hospital Appointment System</description>
    
    <!-- Java version -->
    <properties>
        <java.version>21</java.version>
    </properties>
    
    <!-- Dependencies -->
    <dependencies>
        <!-- Spring MVC + Tomcat -->
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
        </dependency>
        
        <!-- Thymeleaf templating -->
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-thymeleaf</artifactId>
        </dependency>
        
        <!-- Auto-restart on file changes -->
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-devtools</artifactId>
            <scope>runtime</scope>
            <optional>true</optional>
        </dependency>
        
        <!-- Bean validation -->
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-validation</artifactId>
        </dependency>
        
        <!-- Testing dependencies -->
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-test</artifactId>
            <scope>test</scope>
        </dependency>
    </dependencies>
    
    <!-- Build plugin -->
    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
            </plugin>
        </plugins>
    </build>
</project>
```

**Key Points**:
- `spring-boot-starter-parent` manages dependency versions (no need to specify versions for Spring libs)
- Each `starter` is a meta-dependency pulling multiple JARs
- `devtools` has `<optional>true</optional>` (excluded from production JAR)

---

**File 2: AppointmentSystemApplication.java** (Bootstrap Class)

Open `src/main/java/com/hospital/appointmentsystem/AppointmentSystemApplication.java`:

```java
package com.hospital.appointmentsystem;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication  // Composite: @Configuration + @EnableAutoConfiguration + @ComponentScan
public class AppointmentSystemApplication {

    public static void main(String[] args) {
        // Creates ApplicationContext, starts embedded Tomcat
        SpringApplication.run(AppointmentSystemApplication.class, args);
    }

}
```

**Explanation**:
- `@SpringBootApplication` enables all Spring Boot magic
- `main()` is entry point (like .NET's `Program.cs`)
- Component scanning starts from this package (`com.hospital.appointmentsystem`)

---

**File 3: application.properties** (Configuration)

Open `src/main/resources/application.properties`:

```properties
# Currently empty - we'll add configuration here
```

Add some basic configuration:

```properties
# Server Configuration
server.port=8080

# Application Name (appears in logs)
spring.application.name=Hospital Appointment System

# Logging Level
logging.level.com.hospital=DEBUG
logging.level.org.springframework.web=INFO

# Thymeleaf (disable cache for development)
spring.thymeleaf.cache=false

# DevTools
spring.devtools.restart.enabled=true
```

**Save the file** (`Ctrl+S`).

---

#### 3.2.5 Creating Package Structure

Spring best practice: Organize by **layer** (like .NET projects).

**Step 1: Create Package Folders**

In VS Code Explorer, under `src/main/java/com/hospital/appointmentsystem/`, create new packages:

**Method A - Right-click approach**:
1. Right-click on `appointmentsystem` folder
2. Select "New Folder"
3. Name it `controller`
4. Repeat for: `service`, `repository`, `model`

**Method B - Using PowerShell Terminal**:
```powershell
# Navigate to project
cd C:\Users\$env:USERNAME\SpringProjects\appointment-system

# Create package directories
New-Item -ItemType Directory -Path "src\main\java\com\hospital\appointmentsystem\controller" -Force
New-Item -ItemType Directory -Path "src\main\java\com\hospital\appointmentsystem\service" -Force
New-Item -ItemType Directory -Path "src\main\java\com\hospital\appointmentsystem\repository" -Force
New-Item -ItemType Directory -Path "src\main\java\com\hospital\appointmentsystem\model" -Force
```

---

**Step 2: Verify Package Structure**

Your project now looks like:

```
src/main/java/com/hospital/appointmentsystem/
├── controller/          # Web controllers (MVC layer)
├── service/             # Business logic
├── repository/          # Data access (will add later with database)
├── model/               # Domain entities (Patient, Doctor, Appointment)
└── AppointmentSystemApplication.java
```

**Package Purposes** (maps to .NET):

| Java Package | .NET Equivalent | Purpose |
|--------------|-----------------|---------|
| `controller` | `Controllers/` | Handle HTTP requests |
| `service` | `Services/` | Business logic, transactions |
| `repository` | `Repositories/` or `Data/` | Database access (DAOs) |
| `model` | `Models/` or `Entities/` | Domain objects, DTOs |

---

#### 3.2.6 Creating Static Resources Folders

**Step 1: Create Folder Structure for Frontend Assets**

Under `src/main/resources/`, create:

```powershell
# From project root
New-Item -ItemType Directory -Path "src\main\resources\static\css" -Force
New-Item -ItemType Directory -Path "src\main\resources\static\js" -Force
New-Item -ItemType Directory -Path "src\main\resources\static\images" -Force
```

**Final Structure**:
```
src/main/resources/
├── static/
│   ├── css/              # Stylesheets
│   ├── js/               # JavaScript files
│   └── images/           # Images (logos, icons)
├── templates/            # Thymeleaf HTML templates
└── application.properties
```

---

**Step 2: Add a Basic Stylesheet**

Create `src/main/resources/static/css/styles.css`:

```css
/* Basic styling for Hospital Appointment System */

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
    background-color: #f5f7fa;
    color: #333;
    line-height: 1.6;
}

.container {
    max-width: 1200px;
    margin: 0 auto;
    padding: 20px;
}

header {
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
    color: white;
    padding: 20px 0;
    margin-bottom: 30px;
    box-shadow: 0 2px 10px rgba(0,0,0,0.1);
}

header h1 {
    text-align: center;
    font-size: 2rem;
}

nav {
    text-align: center;
    margin-top: 10px;
}

nav a {
    color: white;
    text-decoration: none;
    margin: 0 15px;
    font-weight: 500;
}

nav a:hover {
    text-decoration: underline;
}

.card {
    background: white;
    border-radius: 8px;
    padding: 25px;
    margin-bottom: 20px;
    box-shadow: 0 2px 8px rgba(0,0,0,0.1);
}

.btn {
    display: inline-block;
    padding: 10px 20px;
    background: #667eea;
    color: white;
    text-decoration: none;
    border-radius: 5px;
    border: none;
    cursor: pointer;
    font-size: 1rem;
}

.btn:hover {
    background: #5568d3;
}

table {
    width: 100%;
    border-collapse: collapse;
    margin-top: 20px;
}

table th,
table td {
    padding: 12px;
    text-align: left;
    border-bottom: 1px solid #e0e0e0;
}

table th {
    background-color: #667eea;
    color: white;
    font-weight: 600;
}

table tr:hover {
    background-color: #f9f9f9;
}

.alert {
    padding: 15px;
    border-radius: 5px;
    margin-bottom: 20px;
}

.alert-success {
    background-color: #d4edda;
    color: #155724;
    border: 1px solid #c3e6cb;
}

.alert-error {
    background-color: #f8d7da;
    color: #721c24;
    border: 1px solid #f5c6cb;
}
```

---

#### 3.2.7 Understanding Maven Commands (Windows)

Since you're using Windows, you'll use `mvnw.cmd` instead of `mvn`:

| Task | Command | What It Does |
|------|---------|--------------|
| **Clean build** | `.\mvnw clean package` | Deletes `target/` folder, compiles code, runs tests, creates JAR |
| **Run application** | `.\mvnw spring-boot:run` | Compiles and starts Spring Boot app |
| **Run tests** | `.\mvnw test` | Runs all JUnit tests |
| **Compile only** | `.\mvnw compile` | Compiles Java code without packaging |
| **Skip tests** | `.\mvnw package -DskipTests` | Builds JAR without running tests |
| **Clean** | `.\mvnw clean` | Deletes generated files |

**Running from VS Code Terminal**:
```powershell
# Ensure you're in project root
cd C:\Users\$env:USERNAME\SpringProjects\appointment-system

# Run application
.\mvnw spring-boot:run
```

---

#### 3.2.8 Verifying Initial Setup (Smoke Test)

Let's verify everything works before adding code.

**Step 1: Run the Application**

In VS Code integrated terminal:
```powershell
.\mvnw spring-boot:run
```

**Expected Output** (truncated):
```
  .   ____          _            __ _ _
 /\\ / ___'_ __ _ _(_)_ __  __ _ \ \ \ \
( ( )\___ | '_ | '_| | '_ \/ _` | \ \ \ \
 \\/  ___)| |_)| | | | | || (_| |  ) ) ) )
  '  |____| .__|_| |_|_| |_\__, | / / / /
 =========|_|==============|___/=/_/_/_/
 :: Spring Boot ::                (v3.3.0)

2025-12-25T10:15:30.123  INFO 12345 --- [main] c.h.a.AppointmentSystemApplication       : Starting AppointmentSystemApplication
2025-12-25T10:15:32.456  INFO 12345 --- [main] o.s.b.w.embedded.tomcat.TomcatWebServer  : Tomcat initialized with port 8080 (http)
2025-12-25T10:15:33.789  INFO 12345 --- [main] o.s.b.w.embedded.tomcat.TomcatWebServer  : Tomcat started on port 8080 (http)
2025-12-25T10:15:33.800  INFO 12345 --- [main] c.h.a.AppointmentSystemApplication       : Started AppointmentSystemApplication in 4.567 seconds
```

**Key Indicators of Success**:
- ✅ Spring Boot ASCII art appears
- ✅ "Tomcat started on port 8080"
- ✅ "Started AppointmentSystemApplication in X seconds"
- ✅ No ERROR messages

---

**Step 2: Test in Browser**

Open browser and navigate to:
```
http://localhost:8080
```

**Expected Result**: 
- **404 Error page** (Whitelabel Error Page)
- This is **GOOD**! Means Tomcat is running, but we haven't created any controllers yet.

---

**Step 3: Stop the Application**

Back in VS Code terminal, press `Ctrl+C` to stop.

---

#### 3.2.9 VS Code Spring Boot Dashboard Usage

**Step 1: Open Spring Boot Dashboard**

- Click Spring icon in left sidebar (looks like a green leaf)

**Step 2: You Should See**:
```
APPS
└── appointment-system
```

**Step 3: Dashboard Actions**

Hover over `appointment-system` to see action buttons:

| Icon | Action | Description |
|------|--------|-------------|
| ▶️ | Start | Run the application |
| 🔄 | Start with Debug | Run in debug mode (breakpoints work) |
| ⏹️ | Stop | Stop the application |
| 🔃 | Restart | Restart the application |
| 🌐 | Open in Browser | Opens http://localhost:8080 |

---

**Step 4: Start via Dashboard**

1. Click the ▶️ (Play) icon next to `appointment-system`
2. Terminal automatically opens and runs the app
3. Wait for "Started AppointmentSystemApplication" message
4. Click 🌐 (globe) icon to open browser

---

#### 3.2.10 Project Structure Summary

You now have a fully initialized Spring Boot project:

✅ **Development Environment**:
- JDK 21 installed and configured
- VS Code with Java + Spring extensions
- Maven wrapper ready

✅ **Project Structure**:
- Maven project with Spring Boot 3.3.0
- Organized packages (controller, service, repository, model)
- Static resources folder for CSS/JS/images
- Templates folder for Thymeleaf HTML

✅ **Configuration**:
- `application.properties` configured for development
- DevTools enabled for auto-restart
- Logging configured

✅ **Verification**:
- Application starts successfully
- Tomcat listens on port 8080
- Spring Boot Dashboard functional

---

**Next Steps**: In the following section, we'll implement the complete application code—models, services, controllers, and views—demonstrating all Spring concepts in action.

---

### 3.3 Complete Application Implementation

Now we'll build the Hospital Appointment System layer by layer, demonstrating all Spring concepts from Section 2.

---

#### 3.3.1 Model/Domain Layer (Entities)

The model layer contains domain objects representing our business entities. These are **plain Java objects (not Spring beans)**—we create them with `new`, not through dependency injection.

---

##### Creating the Patient Entity

**File**: `src/main/java/com/hospital/appointmentsystem/model/Patient.java`

In VS Code:
1. Right-click on `model` package
2. Select "New File"
3. Name it: `Patient.java`
4. Add this code:

```java
package com.hospital.appointmentsystem.model;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

import java.time.LocalDate;
import java.util.Objects;

/**
 * Patient domain entity representing a hospital patient.
 * 
 * Spring Concepts Demonstrated:
 * - NOT a Spring bean (we create instances with 'new')
 * - Uses Jakarta Bean Validation annotations for input validation
 * - Immutable design with final fields (best practice)
 * 
 * .NET Equivalent: Model class with Data Annotations [Required], [EmailAddress], etc.
 */
public class Patient {
    
    private final Long id;
    
    @NotBlank(message = "Patient name is required")
    @Size(min = 2, max = 100, message = "Name must be between 2 and 100 characters")
    private final String name;
    
    @NotBlank(message = "Email is required")
    @Email(message = "Please provide a valid email address")
    private final String email;
    
    @NotBlank(message = "Phone number is required")
    @Pattern(regexp = "^\\d{10}$", message = "Phone must be 10 digits")
    private final String phone;
    
    private final LocalDate dateOfBirth;
    
    private final String address;
    
    // All-args constructor
    public Patient(Long id, String name, String email, String phone, 
                   LocalDate dateOfBirth, String address) {
        this.id = id;
        this.name = name;
        this.email = email;
        this.phone = phone;
        this.dateOfBirth = dateOfBirth;
        this.address = address;
    }
    
    // Constructor without ID (for creating new patients)
    public Patient(String name, String email, String phone, 
                   LocalDate dateOfBirth, String address) {
        this(null, name, email, phone, dateOfBirth, address);
    }
    
    // Getters only (no setters - immutable)
    public Long getId() {
        return id;
    }
    
    public String getName() {
        return name;
    }
    
    public String getEmail() {
        return email;
    }
    
    public String getPhone() {
        return phone;
    }
    
    public LocalDate getDateOfBirth() {
        return dateOfBirth;
    }
    
    public String getAddress() {
        return address;
    }
    
    // Method to create a copy with new ID (for repository save operations)
    public Patient withId(Long newId) {
        return new Patient(newId, this.name, this.email, this.phone, 
                          this.dateOfBirth, this.address);
    }
    
    // equals() and hashCode() based on id
    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        Patient patient = (Patient) o;
        return Objects.equals(id, patient.id);
    }
    
    @Override
    public int hashCode() {
        return Objects.hash(id);
    }
    
    @Override
    public String toString() {
        return "Patient{" +
                "id=" + id +
                ", name='" + name + '\'' +
                ", email='" + email + '\'' +
                ", phone='" + phone + '\'' +
                '}';
    }
}
```

**Key Learning Points**:

1. **Not a Spring Bean**: No `@Component`, `@Service`, etc. We create patients with `new Patient(...)`.

2. **Bean Validation**: Annotations like `@NotBlank`, `@Email` are processed by Spring's validator when this object is bound to a form (we'll see this in the controller).

3. **Immutability**: All fields `final`, no setters. Benefits:
   - Thread-safe
   - Prevents accidental modification
   - Clearer intent

4. **`withId()` Method**: Since fields are immutable, we need a way to create a copy with a new ID (used when "saving" to repository).

---

##### Creating the Doctor Entity

**File**: `src/main/java/com/hospital/appointmentsystem/model/Doctor.java`

```java
package com.hospital.appointmentsystem.model;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

import java.util.Objects;

/**
 * Doctor domain entity.
 * 
 * Spring Concepts:
 * - Plain Java object, not managed by Spring
 * - Uses validation annotations for data integrity
 * 
 * .NET Equivalent: Model class with [Required], [StringLength] attributes
 */
public class Doctor {
    
    private final Long id;
    
    @NotBlank(message = "Doctor name is required")
    @Size(min = 2, max = 100, message = "Name must be between 2 and 100 characters")
    private final String name;
    
    @NotBlank(message = "Specialization is required")
    private final String specialization;
    
    @Size(max = 500, message = "Qualifications cannot exceed 500 characters")
    private final String qualifications;
    
    private final int yearsOfExperience;
    
    private final boolean available;
    
    // All-args constructor
    public Doctor(Long id, String name, String specialization, 
                  String qualifications, int yearsOfExperience, boolean available) {
        this.id = id;
        this.name = name;
        this.specialization = specialization;
        this.qualifications = qualifications;
        this.yearsOfExperience = yearsOfExperience;
        this.available = available;
    }
    
    // Constructor without ID
    public Doctor(String name, String specialization, String qualifications, 
                  int yearsOfExperience, boolean available) {
        this(null, name, specialization, qualifications, yearsOfExperience, available);
    }
    
    // Getters
    public Long getId() {
        return id;
    }
    
    public String getName() {
        return name;
    }
    
    public String getSpecialization() {
        return specialization;
    }
    
    public String getQualifications() {
        return qualifications;
    }
    
    public int getYearsOfExperience() {
        return yearsOfExperience;
    }
    
    public boolean isAvailable() {
        return available;
    }
    
    // Copy with new ID
    public Doctor withId(Long newId) {
        return new Doctor(newId, this.name, this.specialization, 
                         this.qualifications, this.yearsOfExperience, this.available);
    }
    
    // Copy with updated availability
    public Doctor withAvailability(boolean newAvailability) {
        return new Doctor(this.id, this.name, this.specialization, 
                         this.qualifications, this.yearsOfExperience, newAvailability);
    }
    
    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        Doctor doctor = (Doctor) o;
        return Objects.equals(id, doctor.id);
    }
    
    @Override
    public int hashCode() {
        return Objects.hash(id);
    }
    
    @Override
    public String toString() {
        return "Doctor{" +
                "id=" + id +
                ", name='" + name + '\'' +
                ", specialization='" + specialization + '\'' +
                ", yearsOfExperience=" + yearsOfExperience +
                ", available=" + available +
                '}';
    }
}
```

---

##### Creating the Appointment Status Enum

**File**: `src/main/java/com/hospital/appointmentsystem/model/AppointmentStatus.java`

```java
package com.hospital.appointmentsystem.model;

/**
 * Enum representing the lifecycle states of an appointment.
 * 
 * Spring Concepts:
 * - Simple Java enum, not a Spring bean
 * - Can be used in @RequestParam, @PathVariable automatically
 * 
 * .NET Equivalent: enum type
 */
public enum AppointmentStatus {
    /**
     * Appointment has been scheduled but not yet confirmed
     */
    PENDING("Pending Confirmation"),
    
    /**
     * Appointment confirmed by hospital staff
     */
    CONFIRMED("Confirmed"),
    
    /**
     * Appointment in progress (patient checked in)
     */
    IN_PROGRESS("In Progress"),
    
    /**
     * Appointment completed successfully
     */
    COMPLETED("Completed"),
    
    /**
     * Appointment cancelled by patient or hospital
     */
    CANCELLED("Cancelled"),
    
    /**
     * Patient didn't show up
     */
    NO_SHOW("No Show");
    
    private final String displayName;
    
    AppointmentStatus(String displayName) {
        this.displayName = displayName;
    }
    
    public String getDisplayName() {
        return displayName;
    }
}
```

---

##### Creating the Appointment Entity

**File**: `src/main/java/com/hospital/appointmentsystem/model/Appointment.java`

```java
package com.hospital.appointmentsystem.model;

import jakarta.validation.constraints.Future;
import jakarta.validation.constraints.NotNull;

import java.time.LocalDateTime;
import java.util.Objects;

/**
 * Appointment domain entity linking a Patient with a Doctor.
 * 
 * Spring Concepts:
 * - Aggregates other domain objects (Patient, Doctor)
 * - Uses validation constraints (@NotNull, @Future)
 * - Immutable design pattern
 * 
 * .NET Equivalent: Model class with navigation properties and [Required] attributes
 */
public class Appointment {
    
    private final Long id;
    
    @NotNull(message = "Patient is required")
    private final Patient patient;
    
    @NotNull(message = "Doctor is required")
    private final Doctor doctor;
    
    @NotNull(message = "Appointment date/time is required")
    @Future(message = "Appointment must be in the future")
    private final LocalDateTime appointmentDateTime;
    
    @NotNull(message = "Status is required")
    private final AppointmentStatus status;
    
    private final String reason;
    
    private final String notes;
    
    private final LocalDateTime createdAt;
    
    // All-args constructor
    public Appointment(Long id, Patient patient, Doctor doctor, 
                       LocalDateTime appointmentDateTime, AppointmentStatus status,
                       String reason, String notes, LocalDateTime createdAt) {
        this.id = id;
        this.patient = patient;
        this.doctor = doctor;
        this.appointmentDateTime = appointmentDateTime;
        this.status = status;
        this.reason = reason;
        this.notes = notes;
        this.createdAt = createdAt;
    }
    
    // Constructor for new appointments
    public Appointment(Patient patient, Doctor doctor, 
                       LocalDateTime appointmentDateTime, String reason) {
        this(null, patient, doctor, appointmentDateTime, 
             AppointmentStatus.PENDING, reason, null, LocalDateTime.now());
    }
    
    // Getters
    public Long getId() {
        return id;
    }
    
    public Patient getPatient() {
        return patient;
    }
    
    public Doctor getDoctor() {
        return doctor;
    }
    
    public LocalDateTime getAppointmentDateTime() {
        return appointmentDateTime;
    }
    
    public AppointmentStatus getStatus() {
        return status;
    }
    
    public String getReason() {
        return reason;
    }
    
    public String getNotes() {
        return notes;
    }
    
    public LocalDateTime getCreatedAt() {
        return createdAt;
    }
    
    // Copy methods for immutability
    public Appointment withId(Long newId) {
        return new Appointment(newId, this.patient, this.doctor, 
                              this.appointmentDateTime, this.status, 
                              this.reason, this.notes, this.createdAt);
    }
    
    public Appointment withStatus(AppointmentStatus newStatus) {
        return new Appointment(this.id, this.patient, this.doctor, 
                              this.appointmentDateTime, newStatus, 
                              this.reason, this.notes, this.createdAt);
    }
    
    public Appointment withNotes(String newNotes) {
        return new Appointment(this.id, this.patient, this.doctor, 
                              this.appointmentDateTime, this.status, 
                              this.reason, newNotes, this.createdAt);
    }
    
    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        Appointment that = (Appointment) o;
        return Objects.equals(id, that.id);
    }
    
    @Override
    public int hashCode() {
        return Objects.hash(id);
    }
    
    @Override
    public String toString() {
        return "Appointment{" +
                "id=" + id +
                ", patient=" + patient.getName() +
                ", doctor=" + doctor.getName() +
                ", appointmentDateTime=" + appointmentDateTime +
                ", status=" + status +
                '}';
    }
}
```

**Key Learning Points**:

1. **Composition**: `Appointment` contains references to `Patient` and `Doctor` objects (like .NET navigation properties).

2. **Validation Cascade**: When Spring validates an `Appointment`, it also validates nested `Patient` and `Doctor` objects.

3. **`@Future` Annotation**: Ensures appointment time is in the future (runtime validation by Spring).

4. **Immutable with Copy Methods**: `withStatus()`, `withNotes()` create modified copies.

---

##### Optional: Using Java Records (Java 16+)

**Modern Alternative**: Java 17+ supports `record` types—perfect for immutable data classes.

**File**: `src/main/java/com/hospital/appointmentsystem/model/AppointmentRequest.java`

This demonstrates a **Data Transfer Object (DTO)** using a record:

```java
package com.hospital.appointmentsystem.model;

import jakarta.validation.constraints.Future;
import jakarta.validation.constraints.NotNull;

import java.time.LocalDateTime;

/**
 * DTO for appointment booking requests (form submission).
 * 
 * Spring Concepts:
 * - Java record (Java 16+) - concise immutable data carrier
 * - Automatically generates constructor, getters, equals(), hashCode(), toString()
 * - Spring can bind HTTP form data directly to records
 * 
 * .NET Equivalent: record class (C# 9+) or POCO with init-only properties
 */
public record AppointmentRequest(
        
        @NotNull(message = "Patient ID is required")
        Long patientId,
        
        @NotNull(message = "Doctor ID is required")
        Long doctorId,
        
        @NotNull(message = "Appointment date/time is required")
        @Future(message = "Appointment must be in the future")
        LocalDateTime appointmentDateTime,
        
        String reason
) {
    // Records automatically provide:
    // - Constructor: new AppointmentRequest(patientId, doctorId, ...)
    // - Getters: appointmentRequest.patientId(), appointmentRequest.doctorId()
    // - equals(), hashCode(), toString()
    
    // You can add custom methods:
    public boolean hasReason() {
        return reason != null && !reason.isBlank();
    }
}
```

**Benefits of Records**:
- Less boilerplate (no manual getters, equals, hashCode)
- Immutable by default
- Clear intent: "this is just data"
- Spring Boot 3.x fully supports binding to records

---

#### 3.3.2 Repository Layer (Data Access)

The repository layer handles data persistence. For simplicity, we'll use **in-memory storage** (no database yet). This still demonstrates Spring concepts perfectly.

---

##### Understanding the Repository Pattern

**Repository Pattern** = Abstraction over data storage, hiding implementation details.

```
Service Layer
     ↓ (calls interface)
Repository Interface (contract)
     ↓ (implemented by)
Repository Implementation (in-memory, database, etc.)
```

**Benefits**:
- Service layer doesn't know if data comes from memory, MySQL, or MongoDB
- Easy to swap implementations (in-memory for tests, database for production)
- Testable (mock the repository interface)

---

##### Creating Doctor Repository Interface

**File**: `src/main/java/com/hospital/appointmentsystem/repository/DoctorRepository.java`

```java
package com.hospital.appointmentsystem.repository;

import com.hospital.appointmentsystem.model.Doctor;

import java.util.List;
import java.util.Optional;

/**
 * Repository interface for Doctor entity data access.
 * 
 * Spring Concepts:
 * - Interface defines contract (what operations are available)
 * - Implementation will be a Spring bean (with @Repository)
 * - Service layer depends on interface, not implementation (Dependency Inversion)
 * 
 * .NET Equivalent: Repository interface (IRepository<T>)
 */
public interface DoctorRepository {
    
    /**
     * Find all doctors in the system.
     * @return List of all doctors (empty list if none found)
     */
    List<Doctor> findAll();
    
    /**
     * Find a doctor by their unique ID.
     * @param id Doctor ID
     * @return Optional containing doctor if found, empty otherwise
     */
    Optional<Doctor> findById(Long id);
    
    /**
     * Find all doctors by specialization.
     * @param specialization Medical specialization (e.g., "Cardiology")
     * @return List of doctors with matching specialization
     */
    List<Doctor> findBySpecialization(String specialization);
    
    /**
     * Find all currently available doctors.
     * @return List of available doctors
     */
    List<Doctor> findAvailableDoctors();
    
    /**
     * Save a new doctor or update an existing one.
     * @param doctor Doctor to save
     * @return Saved doctor with ID assigned
     */
    Doctor save(Doctor doctor);
    
    /**
     * Delete a doctor by ID.
     * @param id Doctor ID to delete
     */
    void deleteById(Long id);
    
    /**
     * Check if a doctor exists.
     * @param id Doctor ID
     * @return true if doctor exists, false otherwise
     */
    boolean existsById(Long id);
}
```

**Key Points**:

1. **Interface, Not Class**: Defines contract, not implementation.

2. **`Optional<Doctor>`**: Java's way of handling "might not exist" (like C#'s nullable reference types).

3. **Naming Convention**: `findById`, `findAll`, `save`—matches Spring Data JPA conventions (makes future migration easier).

---

##### Creating In-Memory Doctor Repository Implementation

**File**: `src/main/java/com/hospital/appointmentsystem/repository/InMemoryDoctorRepository.java`

```java
package com.hospital.appointmentsystem.repository;

import com.hospital.appointmentsystem.model.Doctor;
import jakarta.annotation.PostConstruct;
import org.springframework.stereotype.Repository;

import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicLong;
import java.util.stream.Collectors;

/**
 * In-memory implementation of DoctorRepository using a HashMap.
 * 
 * Spring Concepts Demonstrated:
 * - @Repository stereotype (specialized @Component for data access)
 * - Component scanning discovers this bean automatically
 * - @PostConstruct lifecycle callback for initialization
 * - Thread-safe collections (ConcurrentHashMap, AtomicLong)
 * 
 * .NET Equivalent: Repository class implementing IRepository<Doctor>
 * registered with services.AddScoped<IDoctorRepository, InMemoryDoctorRepository>()
 */
@Repository  // ⭐ Marks this as a Spring bean in the repository layer
public class InMemoryDoctorRepository implements DoctorRepository {
    
    // Thread-safe storage
    private final Map<Long, Doctor> storage = new ConcurrentHashMap<>();
    
    // Thread-safe ID generator
    private final AtomicLong idGenerator = new AtomicLong(1);
    
    /**
     * Initialize with seed data.
     * 
     * Spring Concept: @PostConstruct runs AFTER dependency injection, BEFORE bean is used.
     * 
     * Lifecycle:
     * 1. Constructor called (Spring creates instance)
     * 2. Dependencies injected (none in this case)
     * 3. @PostConstruct method called ← We seed data here
     * 4. Bean ready for use
     */
    @PostConstruct
    public void init() {
        System.out.println("🏥 Initializing Doctor Repository with seed data...");
        
        // Create sample doctors
        save(new Doctor("Dr. Sarah Johnson", "Cardiology", 
                       "MD, FACC - Harvard Medical School", 15, true));
        
        save(new Doctor("Dr. Michael Chen", "Neurology", 
                       "MD, PhD - Johns Hopkins University", 12, true));
        
        save(new Doctor("Dr. Emily Rodriguez", "Pediatrics", 
                       "MD - Stanford School of Medicine", 8, true));
        
        save(new Doctor("Dr. James Wilson", "Orthopedics", 
                       "MD, FAAOS - Mayo Clinic", 20, true));
        
        save(new Doctor("Dr. Priya Patel", "Dermatology", 
                       "MD, FAAD - Columbia University", 10, true));
        
        save(new Doctor("Dr. Robert Lee", "General Practice", 
                       "MD - University of California", 18, false)); // Not available
        
        System.out.println("✅ Loaded " + storage.size() + " doctors into repository");
    }
    
    @Override
    public List<Doctor> findAll() {
        return new ArrayList<>(storage.values());
    }
    
    @Override
    public Optional<Doctor> findById(Long id) {
        return Optional.ofNullable(storage.get(id));
    }
    
    @Override
    public List<Doctor> findBySpecialization(String specialization) {
        return storage.values().stream()
                .filter(doctor -> doctor.getSpecialization().equalsIgnoreCase(specialization))
                .collect(Collectors.toList());
    }
    
    @Override
    public List<Doctor> findAvailableDoctors() {
        return storage.values().stream()
                .filter(Doctor::isAvailable)
                .collect(Collectors.toList());
    }
    
    @Override
    public Doctor save(Doctor doctor) {
        if (doctor.getId() == null) {
            // New doctor - assign ID
            Long newId = idGenerator.getAndIncrement();
            Doctor doctorWithId = doctor.withId(newId);
            storage.put(newId, doctorWithId);
            return doctorWithId;
        } else {
            // Update existing doctor
            storage.put(doctor.getId(), doctor);
            return doctor;
        }
    }
    
    @Override
    public void deleteById(Long id) {
        storage.remove(id);
    }
    
    @Override
    public boolean existsById(Long id) {
        return storage.containsKey(id);
    }
}
```

**Key Learning Points**:

1. **`@Repository` Annotation**:
   - Specialized `@Component` for data access layer
   - Spring's component scanning auto-discovers this class
   - Creates singleton bean in Application Context
   - Future: Spring adds exception translation (converts database exceptions to Spring's DataAccessException)

2. **`@PostConstruct`**:
   - Runs after bean created and dependencies injected
   - Perfect for initialization logic (seed data, connection pooling)
   - Equivalent to constructor logic, but with guarantee that DI is complete

3. **Thread Safety**:
   - `ConcurrentHashMap` - thread-safe storage
   - `AtomicLong` - thread-safe ID generation
   - Necessary because Spring beans are singletons (shared across all requests)

4. **Dependency Inversion**:
   ```
   Service depends on → DoctorRepository (interface)
                              ↑
                    Implemented by InMemoryDoctorRepository
   ```
   Service doesn't know about in-memory implementation—could swap with database version.

---

##### Creating Patient Repository

**File**: `src/main/java/com/hospital/appointmentsystem/repository/PatientRepository.java`

```java
package com.hospital.appointmentsystem.repository;

import com.hospital.appointmentsystem.model.Patient;

import java.util.List;
import java.util.Optional;

/**
 * Repository interface for Patient data access.
 */
public interface PatientRepository {
    
    List<Patient> findAll();
    
    Optional<Patient> findById(Long id);
    
    Optional<Patient> findByEmail(String email);
    
    List<Patient> findByName(String name);
    
    Patient save(Patient patient);
    
    void deleteById(Long id);
    
    boolean existsById(Long id);
    
    boolean existsByEmail(String email);
}
```

---

**File**: `src/main/java/com/hospital/appointmentsystem/repository/InMemoryPatientRepository.java`

```java
package com.hospital.appointmentsystem.repository;

import com.hospital.appointmentsystem.model.Patient;
import jakarta.annotation.PostConstruct;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicLong;
import java.util.stream.Collectors;

/**
 * In-memory Patient repository implementation.
 * 
 * Spring Concept: Another @Repository bean, auto-discovered by component scanning.
 */
@Repository
public class InMemoryPatientRepository implements PatientRepository {
    
    private final Map<Long, Patient> storage = new ConcurrentHashMap<>();
    private final AtomicLong idGenerator = new AtomicLong(1);
    
    @PostConstruct
    public void init() {
        System.out.println("🏥 Initializing Patient Repository with seed data...");
        
        // Create sample patients
        save(new Patient("John Smith", "john.smith@email.com", "5551234567", 
                        LocalDate.of(1985, 3, 15), "123 Main St, Cityville"));
        
        save(new Patient("Emma Johnson", "emma.j@email.com", "5552345678", 
                        LocalDate.of(1990, 7, 22), "456 Oak Ave, Townsburg"));
        
        save(new Patient("Michael Brown", "mbrown@email.com", "5553456789", 
                        LocalDate.of(1978, 11, 8), "789 Pine Rd, Villageton"));
        
        save(new Patient("Sophia Davis", "sophia.d@email.com", "5554567890", 
                        LocalDate.of(1995, 2, 14), "321 Elm St, Hamletville"));
        
        System.out.println("✅ Loaded " + storage.size() + " patients into repository");
    }
    
    @Override
    public List<Patient> findAll() {
        return new ArrayList<>(storage.values());
    }
    
    @Override
    public Optional<Patient> findById(Long id) {
        return Optional.ofNullable(storage.get(id));
    }
    
    @Override
    public Optional<Patient> findByEmail(String email) {
        return storage.values().stream()
                .filter(patient -> patient.getEmail().equalsIgnoreCase(email))
                .findFirst();
    }
    
    @Override
    public List<Patient> findByName(String name) {
        return storage.values().stream()
                .filter(patient -> patient.getName().toLowerCase()
                        .contains(name.toLowerCase()))
                .collect(Collectors.toList());
    }
    
    @Override
    public Patient save(Patient patient) {
        if (patient.getId() == null) {
            Long newId = idGenerator.getAndIncrement();
            Patient patientWithId = patient.withId(newId);
            storage.put(newId, patientWithId);
            return patientWithId;
        } else {
            storage.put(patient.getId(), patient);
            return patient;
        }
    }
    
    @Override
    public void deleteById(Long id) {
        storage.remove(id);
    }
    
    @Override
    public boolean existsById(Long id) {
        return storage.containsKey(id);
    }
    
    @Override
    public boolean existsByEmail(String email) {
        return storage.values().stream()
                .anyMatch(patient -> patient.getEmail().equalsIgnoreCase(email));
    }
}
```

---

##### Creating Appointment Repository

**File**: `src/main/java/com/hospital/appointmentsystem/repository/AppointmentRepository.java`

```java
package com.hospital.appointmentsystem.repository;

import com.hospital.appointmentsystem.model.Appointment;
import com.hospital.appointmentsystem.model.AppointmentStatus;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

/**
 * Repository interface for Appointment data access.
 */
public interface AppointmentRepository {
    
    List<Appointment> findAll();
    
    Optional<Appointment> findById(Long id);
    
    List<Appointment> findByPatientId(Long patientId);
    
    List<Appointment> findByDoctorId(Long doctorId);
    
    List<Appointment> findByStatus(AppointmentStatus status);
    
    List<Appointment> findUpcomingAppointments(LocalDateTime fromDateTime);
    
    Appointment save(Appointment appointment);
    
    void deleteById(Long id);
    
    boolean existsById(Long id);
    
    /**
     * Check if doctor has conflicting appointment at given time.
     * Useful for preventing double-booking.
     */
    boolean hasDoctorConflict(Long doctorId, LocalDateTime appointmentTime);
}
```

---

**File**: `src/main/java/com/hospital/appointmentsystem/repository/InMemoryAppointmentRepository.java`

```java
package com.hospital.appointmentsystem.repository;

import com.hospital.appointmentsystem.model.Appointment;
import com.hospital.appointmentsystem.model.AppointmentStatus;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicLong;
import java.util.stream.Collectors;

/**
 * In-memory Appointment repository.
 * 
 * Spring Concept: Third @Repository bean. Spring creates singleton instances of all three
 * repositories and makes them available for injection into services.
 */
@Repository
public class InMemoryAppointmentRepository implements AppointmentRepository {
    
    private final Map<Long, Appointment> storage = new ConcurrentHashMap<>();
    private final AtomicLong idGenerator = new AtomicLong(1);
    
    // No @PostConstruct here - appointments start empty (created by users)
    
    @Override
    public List<Appointment> findAll() {
        return new ArrayList<>(storage.values());
    }
    
    @Override
    public Optional<Appointment> findById(Long id) {
        return Optional.ofNullable(storage.get(id));
    }
    
    @Override
    public List<Appointment> findByPatientId(Long patientId) {
        return storage.values().stream()
                .filter(apt -> apt.getPatient().getId().equals(patientId))
                .collect(Collectors.toList());
    }
    
    @Override
    public List<Appointment> findByDoctorId(Long doctorId) {
        return storage.values().stream()
                .filter(apt -> apt.getDoctor().getId().equals(doctorId))
                .collect(Collectors.toList());
    }
    
    @Override
    public List<Appointment> findByStatus(AppointmentStatus status) {
        return storage.values().stream()
                .filter(apt -> apt.getStatus() == status)
                .collect(Collectors.toList());
    }
    
    @Override
    public List<Appointment> findUpcomingAppointments(LocalDateTime fromDateTime) {
        return storage.values().stream()
                .filter(apt -> apt.getAppointmentDateTime().isAfter(fromDateTime))
                .filter(apt -> apt.getStatus() != AppointmentStatus.CANCELLED)
                .sorted(Comparator.comparing(Appointment::getAppointmentDateTime))
                .collect(Collectors.toList());
    }
    
    @Override
    public Appointment save(Appointment appointment) {
        if (appointment.getId() == null) {
            Long newId = idGenerator.getAndIncrement();
            Appointment appointmentWithId = appointment.withId(newId);
            storage.put(newId, appointmentWithId);
            System.out.println("✅ Saved new appointment: " + appointmentWithId);
            return appointmentWithId;
        } else {
            storage.put(appointment.getId(), appointment);
            return appointment;
        }
    }
    
    @Override
    public void deleteById(Long id) {
        storage.remove(id);
    }
    
    @Override
    public boolean existsById(Long id) {
        return storage.containsKey(id);
    }
    
    @Override
    public boolean hasDoctorConflict(Long doctorId, LocalDateTime appointmentTime) {
        // Check if doctor has appointment within 1 hour window
        LocalDateTime startWindow = appointmentTime.minusMinutes(30);
        LocalDateTime endWindow = appointmentTime.plusMinutes(30);
        
        return storage.values().stream()
                .filter(apt -> apt.getDoctor().getId().equals(doctorId))
                .filter(apt -> apt.getStatus() != AppointmentStatus.CANCELLED)
                .anyMatch(apt -> {
                    LocalDateTime existingTime = apt.getAppointmentDateTime();
                    return existingTime.isAfter(startWindow) && existingTime.isBefore(endWindow);
                });
    }
}
```

**Key Learning Point—Business Logic in Repository**:

The `hasDoctorConflict()` method contains some business logic (checking 1-hour window). 

**Best Practice Debate**:
- ✅ **Simple queries** = Repository (like `findAvailableDoctors()`)
- ❌ **Complex business rules** = Service layer

In this case, conflict checking is borderline. For a real app, consider moving to service layer.

---

##### Verifying Repository Layer (Quick Test)

Let's verify our repositories work before moving to services.

**Temporary Test Class**: Create this to test manually:

**File**: `src/main/java/com/hospital/appointmentsystem/RepositoryTestRunner.java`

```java
package com.hospital.appointmentsystem;

import com.hospital.appointmentsystem.model.Doctor;
import com.hospital.appointmentsystem.model.Patient;
import com.hospital.appointmentsystem.repository.DoctorRepository;
import com.hospital.appointmentsystem.repository.PatientRepository;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

import java.util.List;

/**
 * Temporary test runner to verify repositories work.
 * 
 * Spring Concept: CommandLineRunner
 * - Interface with run() method executed AFTER application starts
 * - Useful for testing, data initialization, or one-time tasks
 * - Multiple CommandLineRunner beans can exist (executed in order)
 * 
 * .NET Equivalent: Implementing IHostedService or using Program.cs startup code
 */
@Component  // Spring discovers this bean
public class RepositoryTestRunner implements CommandLineRunner {
    
    private final DoctorRepository doctorRepository;
    private final PatientRepository patientRepository;
    
    // Constructor injection - Spring injects both repositories
    public RepositoryTestRunner(DoctorRepository doctorRepository, 
                                PatientRepository patientRepository) {
        this.doctorRepository = doctorRepository;
        this.patientRepository = patientRepository;
    }
    
    @Override
    public void run(String... args) throws Exception {
        System.out.println("\n" + "=".repeat(50));
        System.out.println("🧪 TESTING REPOSITORY LAYER");
        System.out.println("=".repeat(50) + "\n");
        
        // Test Doctor Repository
        List<Doctor> allDoctors = doctorRepository.findAll();
        System.out.println("📋 Found " + allDoctors.size() + " doctors:");
        allDoctors.forEach(doctor -> 
            System.out.println("   - " + doctor.getName() + " (" + doctor.getSpecialization() + ")")
        );
        
        // Test finding available doctors
        List<Doctor> availableDoctors = doctorRepository.findAvailableDoctors();
        System.out.println("\n✅ Available doctors: " + availableDoctors.size());
        
        // Test Patient Repository
        List<Patient> allPatients = patientRepository.findAll();
        System.out.println("\n📋 Found " + allPatients.size() + " patients:");
        allPatients.forEach(patient -> 
            System.out.println("   - " + patient.getName() + " (" + patient.getEmail() + ")")
        );
        
        System.out.println("\n" + "=".repeat(50));
        System.out.println("✅ REPOSITORY LAYER WORKING CORRECTLY");
        System.out.println("=".repeat(50) + "\n");
    }
}
```

**Run the Application**:

In VS Code terminal:
```powershell
.\mvnw spring-boot:run
```

**Expected Output** (after Spring Boot banner):
```
🏥 Initializing Doctor Repository with seed data...
✅ Loaded 6 doctors into repository
🏥 Initializing Patient Repository with seed data...
✅ Loaded 4 patients into repository

==================================================
🧪 TESTING REPOSITORY LAYER
==================================================

📋 Found 6 doctors:
   - Dr. Sarah Johnson (Cardiology)
   - Dr. Michael Chen (Neurology)
   - Dr. Emily Rodriguez (Pediatrics)
   - Dr. James Wilson (Orthopedics)
   - Dr. Priya Patel (Dermatology)
   - Dr. Robert Lee (General Practice)

✅ Available doctors: 5

📋 Found 4 patients:
   - John Smith (john.smith@email.com)
   - Emma Johnson (emma.j@email.com)
   - Michael Brown (mbrown@email.com)
   - Sophia Davis (sophia.d@email.com)

==================================================
✅ REPOSITORY LAYER WORKING CORRECTLY
==================================================
```

**What Just Happened** (Spring's Magic):

1. **Component Scanning**: Spring found `@Repository` classes
2. **Bean Creation**: Created singleton instances of all three repositories
3. **`@PostConstruct` Execution**: Seed data loaded
4. **Dependency Injection**: Injected repositories into `RepositoryTestRunner`
5. **CommandLineRunner**: Ran test code after startup

---

##### Repository Layer Summary

**What We Built**:

| Component | Files | Spring Concepts |
|-----------|-------|----------------|
| **Interfaces** | `DoctorRepository`, `PatientRepository`, `AppointmentRepository` | Contract definition, Dependency Inversion Principle |
| **Implementations** | `InMemoryDoctorRepository`, `InMemoryPatientRepository`, `InMemoryAppointmentRepository` | `@Repository`, `@PostConstruct`, Component Scanning, Singleton beans |
| **Test Runner** | `RepositoryTestRunner` | `CommandLineRunner`, Constructor Injection |

**Spring Concepts Demonstrated**:
- ✅ `@Repository` stereotype annotation
- ✅ Component scanning auto-discovery
- ✅ Bean lifecycle with `@PostConstruct`
- ✅ Singleton scope (one instance shared across app)
- ✅ Constructor-based dependency injection
- ✅ Interface-based design (abstractions)
- ✅ Thread-safe collections for concurrent access

**Next Steps**: Build the service layer, where we'll see **heavy dependency injection** with services depending on multiple repositories.

---

#### 3.3.3 Service Layer (Business Logic with Dependency Injection)

The service layer contains business logic and orchestrates operations across multiple repositories. This is where **dependency injection shines**—services depend on repositories and other services.

---

##### Understanding the Service Layer

**Service Layer Responsibilities**:
- Business logic and validation
- Transaction coordination
- Orchestrating multiple repository calls
- Calling other services
- Exception handling and error messages

**What Services Are NOT**:
- Data access (that's repositories)
- HTTP handling (that's controllers)
- UI rendering (that's views)

**Layered Architecture**:
```
Controller Layer (HTTP handling)
      ↓
Service Layer (Business logic) ← We're implementing this
      ↓
Repository Layer (Data access)
      ↓
Database / Storage
```

---

##### Creating Notification Service (Simple Service)

Let's start with a simple service with no dependencies to demonstrate `@Service` annotation.

**File**: `src/main/java/com/hospital/appointmentsystem/service/NotificationService.java`

```java
package com.hospital.appointmentsystem.service;

import com.hospital.appointmentsystem.model.Appointment;
import org.springframework.stereotype.Service;

/**
 * Service for sending notifications (email, SMS, etc.).
 * 
 * Spring Concepts Demonstrated:
 * - @Service stereotype annotation (specialized @Component for business logic)
 * - Component scanning discovers this bean
 * - Singleton scope by default (one instance shared across application)
 * - No dependencies (standalone service)
 * 
 * .NET Equivalent: Service class registered with services.AddScoped<INotificationService, NotificationService>()
 * 
 * Real-World Note: In production, this would integrate with email providers (SendGrid, AWS SES)
 * or SMS gateways (Twilio). For learning, we'll simulate with console output.
 */
@Service  // ⭐ Marks this as a Spring-managed bean in the service layer
public class NotificationService {
    
    /**
     * Send appointment confirmation email to patient.
     * 
     * @param appointment The appointment details
     */
    public void sendAppointmentConfirmation(Appointment appointment) {
        // Simulate email sending
        System.out.println("\n📧 EMAIL NOTIFICATION");
        System.out.println("   To: " + appointment.getPatient().getEmail());
        System.out.println("   Subject: Appointment Confirmed");
        System.out.println("   Body: Dear " + appointment.getPatient().getName() + ",");
        System.out.println("         Your appointment with " + appointment.getDoctor().getName());
        System.out.println("         on " + appointment.getAppointmentDateTime());
        System.out.println("         has been confirmed.");
        System.out.println("         Reason: " + appointment.getReason());
        System.out.println("   Status: SENT ✅\n");
        
        // In production, you'd do:
        // emailClient.send(appointment.getPatient().getEmail(), subject, body);
    }
    
    /**
     * Send appointment reminder to patient.
     * 
     * @param appointment The appointment details
     */
    public void sendAppointmentReminder(Appointment appointment) {
        System.out.println("\n📱 SMS REMINDER");
        System.out.println("   To: " + appointment.getPatient().getPhone());
        System.out.println("   Message: Reminder - You have an appointment with " +
                          appointment.getDoctor().getName() + " tomorrow.");
        System.out.println("   Status: SENT ✅\n");
    }
    
    /**
     * Send cancellation notification to patient.
     * 
     * @param appointment The cancelled appointment
     */
    public void sendCancellationNotification(Appointment appointment) {
        System.out.println("\n📧 CANCELLATION EMAIL");
        System.out.println("   To: " + appointment.getPatient().getEmail());
        System.out.println("   Subject: Appointment Cancelled");
        System.out.println("   Body: Your appointment on " + appointment.getAppointmentDateTime() +
                          " has been cancelled.");
        System.out.println("   Status: SENT ✅\n");
    }
}
```

**Key Points**:

1. **`@Service` Annotation**:
   - Specialized `@Component` for business logic layer
   - Semantically clearer than generic `@Component`
   - Spring auto-discovers and creates bean
   - No functional difference from `@Component` (but best practice for services)

2. **No Dependencies**:
   - This service is self-contained
   - No constructor parameters
   - Spring creates it with no-arg constructor

3. **Singleton by Default**:
   - One instance shared across entire application
   - All controllers/services that use this will get the same instance

---

##### Creating Doctor Service (Service with Repository Dependency)

Now let's create a service that **depends on a repository**—demonstrating constructor injection.

**File**: `src/main/java/com/hospital/appointmentsystem/service/DoctorService.java`

```java
package com.hospital.appointmentsystem.service;

import com.hospital.appointmentsystem.model.Doctor;
import com.hospital.appointmentsystem.repository.DoctorRepository;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;

/**
 * Service for doctor-related business operations.
 * 
 * Spring Concepts Demonstrated:
 * - @Service with dependency injection
 * - Constructor injection (RECOMMENDED pattern)
 * - Service depends on Repository (layered architecture)
 * - Spring automatically injects DoctorRepository bean
 * 
 * .NET Equivalent: Service class with constructor injection of IDoctorRepository
 */
@Service
public class DoctorService {
    
    private final DoctorRepository doctorRepository;
    
    /**
     * Constructor injection - Spring's DI container calls this constructor
     * and passes the DoctorRepository bean.
     * 
     * How Spring Does This:
     * 1. Component scanning finds DoctorService class (has @Service)
     * 2. Spring sees constructor needs DoctorRepository parameter
     * 3. Spring looks in Application Context for DoctorRepository bean
     * 4. Spring finds InMemoryDoctorRepository (has @Repository, implements DoctorRepository)
     * 5. Spring injects that bean into this constructor
     * 6. Spring registers this DoctorService bean in context
     * 
     * Note: Since Spring 4.3+, @Autowired is optional on single constructor
     * 
     * @param doctorRepository Injected by Spring's DI container
     */
    public DoctorService(DoctorRepository doctorRepository) {
        this.doctorRepository = doctorRepository;
        System.out.println("✅ DoctorService created with DoctorRepository injected");
    }
    
    /**
     * Get all doctors in the system.
     * 
     * @return List of all doctors
     */
    public List<Doctor> getAllDoctors() {
        return doctorRepository.findAll();
    }
    
    /**
     * Get all available doctors.
     * 
     * @return List of available doctors
     */
    public List<Doctor> getAvailableDoctors() {
        return doctorRepository.findAvailableDoctors();
    }
    
    /**
     * Find doctor by ID.
     * 
     * @param id Doctor ID
     * @return Optional containing doctor if found
     */
    public Optional<Doctor> getDoctorById(Long id) {
        return doctorRepository.findById(id);
    }
    
    /**
     * Find doctors by specialization.
     * 
     * Business Logic Example: Convert input to standard format
     * 
     * @param specialization Medical specialization
     * @return List of matching doctors
     */
    public List<Doctor> getDoctorsBySpecialization(String specialization) {
        // Business logic: Normalize input (trim whitespace, handle case)
        String normalizedSpec = specialization.trim();
        return doctorRepository.findBySpecialization(normalizedSpec);
    }
    
    /**
     * Register a new doctor.
     * 
     * Business Logic: Validation before saving
     * 
     * @param doctor Doctor to register
     * @return Saved doctor with assigned ID
     * @throws IllegalArgumentException if doctor data is invalid
     */
    public Doctor registerDoctor(Doctor doctor) {
        // Business validation (beyond Bean Validation)
        if (doctor.getYearsOfExperience() < 0) {
            throw new IllegalArgumentException("Years of experience cannot be negative");
        }
        
        if (doctor.getQualifications() == null || doctor.getQualifications().isBlank()) {
            throw new IllegalArgumentException("Doctor must have qualifications listed");
        }
        
        System.out.println("🏥 Registering new doctor: " + doctor.getName());
        return doctorRepository.save(doctor);
    }
    
    /**
     * Update doctor availability status.
     * 
     * Business Logic: Coordinated update operation
     * 
     * @param doctorId Doctor ID
     * @param available New availability status
     * @return Updated doctor
     * @throws IllegalArgumentException if doctor not found
     */
    public Doctor updateDoctorAvailability(Long doctorId, boolean available) {
        Doctor doctor = doctorRepository.findById(doctorId)
                .orElseThrow(() -> new IllegalArgumentException("Doctor not found with ID: " + doctorId));
        
        Doctor updatedDoctor = doctor.withAvailability(available);
        return doctorRepository.save(updatedDoctor);
    }
}
```

**Key Learning Points**:

1. **Constructor Injection Pattern**:
   ```java
   private final DoctorRepository doctorRepository;  // Final = immutable
   
   public DoctorService(DoctorRepository doctorRepository) {  // Constructor
       this.doctorRepository = doctorRepository;  // Assignment
   }
   ```
   **Benefits**:
   - Dependencies are explicit (visible in constructor)
   - Fields can be `final` (immutable)
   - Easy to test (just call constructor with mocks)
   - Spring automatically injects (no `@Autowired` needed for single constructor)

2. **Service Layer Business Logic**:
   - Validation beyond annotations (`yearsOfExperience < 0`)
   - Data normalization (`specialization.trim()`)
   - Coordinated operations (`updateDoctorAvailability`)
   - Custom exception messages

3. **Dependency on Repository**:
   - Service doesn't know about `InMemoryDoctorRepository` implementation
   - Only knows about `DoctorRepository` interface
   - Spring resolves concrete implementation at runtime

---

##### Creating Appointment Service (Complex Dependencies)

Now the **crown jewel**—a service with **multiple dependencies** demonstrating Spring's power.

**File**: `src/main/java/com/hospital/appointmentsystem/service/AppointmentService.java`

```java
package com.hospital.appointmentsystem.service;

import com.hospital.appointmentsystem.model.Appointment;
import com.hospital.appointmentsystem.model.AppointmentStatus;
import com.hospital.appointmentsystem.model.Doctor;
import com.hospital.appointmentsystem.model.Patient;
import com.hospital.appointmentsystem.repository.AppointmentRepository;
import com.hospital.appointmentsystem.repository.DoctorRepository;
import com.hospital.appointmentsystem.repository.PatientRepository;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

/**
 * Service for appointment booking and management.
 * 
 * Spring Concepts Demonstrated:
 * - COMPLEX DEPENDENCY INJECTION (4 dependencies!)
 * - Service-to-service communication (calls NotificationService)
 * - Service-to-repository communication (calls 3 repositories)
 * - Business logic orchestration
 * - Transaction-like operations (coordinating multiple actions)
 * 
 * .NET Equivalent: Service with 4 constructor parameters, all auto-injected by DI container
 * 
 * This is the HEART of dependency injection - notice how we never call 'new'.
 * Spring creates all these dependencies and wires them together.
 */
@Service
public class AppointmentService {
    
    // Four dependencies - all injected by Spring!
    private final AppointmentRepository appointmentRepository;
    private final DoctorRepository doctorRepository;
    private final PatientRepository patientRepository;
    private final NotificationService notificationService;
    
    /**
     * Constructor with FOUR parameters - all injected by Spring.
     * 
     * How Spring Handles This (step by step):
     * 
     * 1. Component scanning finds AppointmentService (has @Service)
     * 2. Spring analyzes constructor:
     *    - Needs AppointmentRepository
     *    - Needs DoctorRepository
     *    - Needs PatientRepository
     *    - Needs NotificationService
     * 3. Spring looks in Application Context for each:
     *    - Finds InMemoryAppointmentRepository bean (@Repository)
     *    - Finds InMemoryDoctorRepository bean (@Repository)
     *    - Finds InMemoryPatientRepository bean (@Repository)
     *    - Finds NotificationService bean (@Service)
     * 4. Spring creates AppointmentService passing all 4 beans
     * 5. Spring registers this AppointmentService as a bean
     * 
     * YOU NEVER WRITE: new AppointmentService(...) anywhere!
     * Spring does this automatically.
     * 
     * @param appointmentRepository Injected by Spring
     * @param doctorRepository Injected by Spring
     * @param patientRepository Injected by Spring
     * @param notificationService Injected by Spring
     */
    public AppointmentService(
            AppointmentRepository appointmentRepository,
            DoctorRepository doctorRepository,
            PatientRepository patientRepository,
            NotificationService notificationService) {
        
        this.appointmentRepository = appointmentRepository;
        this.doctorRepository = doctorRepository;
        this.patientRepository = patientRepository;
        this.notificationService = notificationService;
        
        System.out.println("✅ AppointmentService created with 4 dependencies injected:");
        System.out.println("   - AppointmentRepository");
        System.out.println("   - DoctorRepository");
        System.out.println("   - PatientRepository");
        System.out.println("   - NotificationService");
    }
    
    /**
     * Book a new appointment.
     * 
     * Business Logic Orchestration:
     * 1. Validate patient exists
     * 2. Validate doctor exists
     * 3. Check doctor availability
     * 4. Check for scheduling conflicts
     * 5. Validate appointment time
     * 6. Create appointment
     * 7. Send notification
     * 
     * This demonstrates service layer coordinating multiple operations.
     * 
     * @param patientId Patient ID
     * @param doctorId Doctor ID
     * @param appointmentDateTime Appointment date/time
     * @param reason Reason for visit
     * @return Created appointment
     * @throws IllegalArgumentException if validation fails
     */
    public Appointment bookAppointment(Long patientId, Long doctorId, 
                                      LocalDateTime appointmentDateTime, String reason) {
        
        System.out.println("\n🏥 BOOKING APPOINTMENT...");
        
        // Step 1: Validate patient exists
        Patient patient = patientRepository.findById(patientId)
                .orElseThrow(() -> new IllegalArgumentException("Patient not found with ID: " + patientId));
        System.out.println("   ✓ Patient validated: " + patient.getName());
        
        // Step 2: Validate doctor exists
        Doctor doctor = doctorRepository.findById(doctorId)
                .orElseThrow(() -> new IllegalArgumentException("Doctor not found with ID: " + doctorId));
        System.out.println("   ✓ Doctor validated: " + doctor.getName());
        
        // Step 3: Check doctor availability
        if (!doctor.isAvailable()) {
            throw new IllegalArgumentException("Doctor " + doctor.getName() + " is not currently available");
        }
        System.out.println("   ✓ Doctor is available");
        
        // Step 4: Check for scheduling conflicts
        if (appointmentRepository.hasDoctorConflict(doctorId, appointmentDateTime)) {
            throw new IllegalArgumentException("Doctor already has an appointment at this time");
        }
        System.out.println("   ✓ No scheduling conflicts");
        
        // Step 5: Validate appointment time (must be in future)
        if (appointmentDateTime.isBefore(LocalDateTime.now())) {
            throw new IllegalArgumentException("Appointment time must be in the future");
        }
        System.out.println("   ✓ Appointment time is valid");
        
        // Step 6: Create and save appointment
        Appointment appointment = new Appointment(patient, doctor, appointmentDateTime, reason);
        Appointment savedAppointment = appointmentRepository.save(appointment);
        System.out.println("   ✓ Appointment saved with ID: " + savedAppointment.getId());
        
        // Step 7: Send notification (service-to-service call)
        notificationService.sendAppointmentConfirmation(savedAppointment);
        
        System.out.println("✅ APPOINTMENT BOOKED SUCCESSFULLY\n");
        
        return savedAppointment;
    }
    
    /**
     * Get all appointments for a specific patient.
     * 
     * @param patientId Patient ID
     * @return List of patient's appointments
     */
    public List<Appointment> getPatientAppointments(Long patientId) {
        return appointmentRepository.findByPatientId(patientId);
    }
    
    /**
     * Get all appointments for a specific doctor.
     * 
     * @param doctorId Doctor ID
     * @return List of doctor's appointments
     */
    public List<Appointment> getDoctorAppointments(Long doctorId) {
        return appointmentRepository.findByDoctorId(doctorId);
    }
    
    /**
     * Get all upcoming appointments.
     * 
     * @return List of upcoming appointments
     */
    public List<Appointment> getUpcomingAppointments() {
        return appointmentRepository.findUpcomingAppointments(LocalDateTime.now());
    }
    
    /**
     * Get appointment by ID.
     * 
     * @param appointmentId Appointment ID
     * @return Optional containing appointment if found
     */
    public Optional<Appointment> getAppointmentById(Long appointmentId) {
        return appointmentRepository.findById(appointmentId);
    }
    
    /**
     * Confirm an appointment (change status from PENDING to CONFIRMED).
     * 
     * @param appointmentId Appointment ID
     * @return Updated appointment
     * @throws IllegalArgumentException if appointment not found
     */
    public Appointment confirmAppointment(Long appointmentId) {
        Appointment appointment = appointmentRepository.findById(appointmentId)
                .orElseThrow(() -> new IllegalArgumentException("Appointment not found with ID: " + appointmentId));
        
        if (appointment.getStatus() != AppointmentStatus.PENDING) {
            throw new IllegalArgumentException("Only pending appointments can be confirmed");
        }
        
        Appointment confirmedAppointment = appointment.withStatus(AppointmentStatus.CONFIRMED);
        return appointmentRepository.save(confirmedAppointment);
    }
    
    /**
     * Cancel an appointment.
     * 
     * Business Logic:
     * 1. Update appointment status
     * 2. Send cancellation notification
     * 
     * @param appointmentId Appointment ID
     * @return Cancelled appointment
     * @throws IllegalArgumentException if appointment not found or already cancelled
     */
    public Appointment cancelAppointment(Long appointmentId) {
        Appointment appointment = appointmentRepository.findById(appointmentId)
                .orElseThrow(() -> new IllegalArgumentException("Appointment not found with ID: " + appointmentId));
        
        if (appointment.getStatus() == AppointmentStatus.CANCELLED) {
            throw new IllegalArgumentException("Appointment is already cancelled");
        }
        
        if (appointment.getStatus() == AppointmentStatus.COMPLETED) {
            throw new IllegalArgumentException("Cannot cancel a completed appointment");
        }
        
        Appointment cancelledAppointment = appointment.withStatus(AppointmentStatus.CANCELLED);
        Appointment saved = appointmentRepository.save(cancelledAppointment);
        
        // Send cancellation notification (service-to-service communication)
        notificationService.sendCancellationNotification(saved);
        
        return saved;
    }
    
    /**
     * Complete an appointment.
     * 
     * @param appointmentId Appointment ID
     * @param notes Doctor's notes
     * @return Completed appointment
     * @throws IllegalArgumentException if appointment not found
     */
    public Appointment completeAppointment(Long appointmentId, String notes) {
        Appointment appointment = appointmentRepository.findById(appointmentId)
                .orElseThrow(() -> new IllegalArgumentException("Appointment not found with ID: " + appointmentId));
        
        if (appointment.getStatus() != AppointmentStatus.CONFIRMED && 
            appointment.getStatus() != AppointmentStatus.IN_PROGRESS) {
            throw new IllegalArgumentException("Only confirmed or in-progress appointments can be completed");
        }
        
        Appointment completedAppointment = appointment
                .withStatus(AppointmentStatus.COMPLETED)
                .withNotes(notes);
        
        return appointmentRepository.save(completedAppointment);
    }
    
    /**
     * Get appointment statistics (example of business logic method).
     * 
     * @return Statistics message
     */
    public String getAppointmentStatistics() {
        List<Appointment> all = appointmentRepository.findAll();
        long pending = all.stream().filter(a -> a.getStatus() == AppointmentStatus.PENDING).count();
        long confirmed = all.stream().filter(a -> a.getStatus() == AppointmentStatus.CONFIRMED).count();
        long completed = all.stream().filter(a -> a.getStatus() == AppointmentStatus.COMPLETED).count();
        long cancelled = all.stream().filter(a -> a.getStatus() == AppointmentStatus.CANCELLED).count();
        
        return String.format("Total: %d | Pending: %d | Confirmed: %d | Completed: %d | Cancelled: %d",
                all.size(), pending, confirmed, completed, cancelled);
    }
}
```

**🎯 Key Learning Points—THIS IS THE HEART OF SPRING**:

1. **Multiple Dependencies Injected**:
   ```java
   public AppointmentService(
       AppointmentRepository appointmentRepository,  // Dep 1
       DoctorRepository doctorRepository,            // Dep 2
       PatientRepository patientRepository,          // Dep 3
       NotificationService notificationService       // Dep 4
   ) { }
   ```
   **Spring automatically**:
   - Finds all 4 beans in Application Context
   - Passes them to constructor
   - Creates `AppointmentService` bean

2. **Service-to-Service Communication**:
   ```java
   notificationService.sendAppointmentConfirmation(savedAppointment);
   ```
   - `AppointmentService` calls `NotificationService`
   - Both are Spring-managed beans
   - No manual instantiation

3. **Business Logic Orchestration**:
   - Validates across multiple entities
   - Coordinates repository operations
   - Handles errors with meaningful messages
   - Maintains business rules (can't cancel completed appointment)

4. **Transaction-Like Patterns**:
   - `bookAppointment()` performs multiple operations
   - If any step fails, exception is thrown (rollback pattern)
   - All-or-nothing semantics

---

##### Testing the Service Layer

Let's verify our services work with dependency injection.

**File**: `src/main/java/com/hospital/appointmentsystem/ServiceLayerTestRunner.java`

```java
package com.hospital.appointmentsystem;

import com.hospital.appointmentsystem.model.Appointment;
import com.hospital.appointmentsystem.model.Doctor;
import com.hospital.appointmentsystem.service.AppointmentService;
import com.hospital.appointmentsystem.service.DoctorService;
import org.springframework.boot.CommandLineRunner;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;
import java.util.List;

/**
 * Test runner for Service Layer.
 * 
 * Spring Concepts:
 * - @Order(2) - Runs after RepositoryTestRunner (which has implicit Order 0)
 * - Depends on TWO services (both injected by Spring)
 * - Demonstrates service layer in action
 */
@Component
@Order(2)  // Run second (after repository test)
public class ServiceLayerTestRunner implements CommandLineRunner {
    
    private final DoctorService doctorService;
    private final AppointmentService appointmentService;
    
    // Constructor injection - Spring injects both services
    public ServiceLayerTestRunner(DoctorService doctorService, 
                                  AppointmentService appointmentService) {
        this.doctorService = doctorService;
        this.appointmentService = appointmentService;
    }
    
    @Override
    public void run(String... args) throws Exception {
        System.out.println("\n" + "=".repeat(60));
        System.out.println("🧪 TESTING SERVICE LAYER (with Dependency Injection)");
        System.out.println("=".repeat(60) + "\n");
        
        // Test DoctorService
        System.out.println("📋 Testing DoctorService...");
        List<Doctor> availableDoctors = doctorService.getAvailableDoctors();
        System.out.println("   Available doctors: " + availableDoctors.size());
        availableDoctors.forEach(d -> 
            System.out.println("   - " + d.getName() + " (" + d.getSpecialization() + ")")
        );
        
        // Test AppointmentService - Book an appointment
        System.out.println("\n📋 Testing AppointmentService...");
        try {
            Appointment appointment = appointmentService.bookAppointment(
                1L,  // Patient ID (John Smith)
                1L,  // Doctor ID (Dr. Sarah Johnson)
                LocalDateTime.now().plusDays(7),  // Next week
                "Regular checkup"
            );
            
            System.out.println("\n📊 Appointment Statistics:");
            System.out.println("   " + appointmentService.getAppointmentStatistics());
            
        } catch (Exception e) {
            System.err.println("❌ Error booking appointment: " + e.getMessage());
        }
        
        System.out.println("\n" + "=".repeat(60));
        System.out.println("✅ SERVICE LAYER WORKING CORRECTLY");
        System.out.println("   (All dependencies injected by Spring automatically!)");
        System.out.println("=".repeat(60) + "\n");
    }
}
```

**Run the Application**:

```powershell
.\mvnw spring-boot:run
```

**Expected Output**:

```
✅ DoctorService created with DoctorRepository injected
✅ NotificationService is ready
✅ AppointmentService created with 4 dependencies injected:
   - AppointmentRepository
   - DoctorRepository
   - PatientRepository
   - NotificationService

==================================================
🧪 TESTING REPOSITORY LAYER
==================================================
[... repository tests ...]

============================================================
🧪 TESTING SERVICE LAYER (with Dependency Injection)
============================================================

📋 Testing DoctorService...
   Available doctors: 5
   - Dr. Sarah Johnson (Cardiology)
   - Dr. Michael Chen (Neurology)
   - Dr. Emily Rodriguez (Pediatrics)
   - Dr. James Wilson (Orthopedics)
   - Dr. Priya Patel (Dermatology)

📋 Testing AppointmentService...

🏥 BOOKING APPOINTMENT...
   ✓ Patient validated: John Smith
   ✓ Doctor validated: Dr. Sarah Johnson
   ✓ Doctor is available
   ✓ No scheduling conflicts
   ✓ Appointment time is valid
   ✓ Appointment saved with ID: 1

📧 EMAIL NOTIFICATION
   To: john.smith@email.com
   Subject: Appointment Confirmed
   Body: Dear John Smith,
         Your appointment with Dr. Sarah Johnson
         on 2026-01-01T10:30
         has been confirmed.
         Reason: Regular checkup
   Status: SENT ✅

✅ APPOINTMENT BOOKED SUCCESSFULLY

📊 Appointment Statistics:
   Total: 1 | Pending: 1 | Confirmed: 0 | Completed: 0 | Cancelled: 0

============================================================
✅ SERVICE LAYER WORKING CORRECTLY
   (All dependencies injected by Spring automatically!)
============================================================
```

**🎉 What Just Happened?**

1. **Spring created 7 beans**:
   - 3 repositories (InMemory implementations)
   - 3 services (Doctor, Notification, Appointment)
   - 1 test runner

2. **Spring injected dependencies**:
   - `DoctorService` ← `DoctorRepository`
   - `AppointmentService` ← `AppointmentRepository`, `DoctorRepository`, `PatientRepository`, `NotificationService`
   - `ServiceLayerTestRunner` ← `DoctorService`, `AppointmentService`

3. **We wrote ZERO instantiation code**:
   - No `new DoctorService(...)`
   - No `new AppointmentService(...)`
   - Spring handled everything!

---

##### Service Layer Summary

**What We Built**:

| Service | Dependencies | Purpose |
|---------|--------------|---------|
| `NotificationService` | None | Send emails/SMS (simulated) |
| `DoctorService` | `DoctorRepository` | Doctor business logic |
| `AppointmentService` | `AppointmentRepository`, `DoctorRepository`, `PatientRepository`, `NotificationService` | Complex appointment orchestration |

**Spring Concepts Demonstrated**:
- ✅ `@Service` stereotype annotation
- ✅ Constructor injection (single and multiple dependencies)
- ✅ Service-to-service communication
- ✅ Service-to-repository communication
- ✅ Business logic orchestration
- ✅ Complex dependency graphs resolved automatically
- ✅ No manual `new` instantiation anywhere

**Dependency Graph** (Spring resolves this automatically):

```
ServiceLayerTestRunner
├── DoctorService
│   └── DoctorRepository (InMemoryDoctorRepository)
└── AppointmentService
    ├── AppointmentRepository (InMemoryAppointmentRepository)
    ├── DoctorRepository (InMemoryDoctorRepository)  ← SAME instance as above!
    ├── PatientRepository (InMemoryPatientRepository)
    └── NotificationService
```

**Key Insight**: `DoctorRepository` is injected into **both** `DoctorService` and `AppointmentService`, but it's the **same singleton instance**. Spring reuses beans.

---

**Next Steps**: Build the controller layer to handle HTTP requests and tie everything together!

---

#### 3.3.4 Controller Layer (Web/HTTP Request Handling)

The controller layer handles HTTP requests, interacts with services, and returns views (or data). Controllers are the **entry point** for web traffic.

---

##### Understanding Spring MVC Controllers

**Controller Responsibilities**:
- Handle HTTP requests (GET, POST, PUT, DELETE)
- Extract data from requests (path variables, query params, form data)
- Call service layer for business logic
- Populate model with data for views
- Return view name or redirect

**What Controllers Are NOT**:
- Business logic (that's services)
- Data access (that's repositories)
- View rendering (that's Thymeleaf)

**Request Flow Through Layers**:
```
Browser → HTTP Request
    ↓
DispatcherServlet (Spring's front controller)
    ↓
Controller Method (@GetMapping, @PostMapping)
    ↓
Service Layer (business logic)
    ↓
Repository Layer (data access)
    ↓
Service Layer (processes result)
    ↓
Controller (adds data to Model)
    ↓
ViewResolver (finds template)
    ↓
Thymeleaf (renders HTML)
    ↓
HTTP Response → Browser
```

---

##### Creating Home Controller (Simple GET Example)

Let's start with the simplest controller—a home page.

**File**: `src/main/java/com/hospital/appointmentsystem/controller/HomeController.java`

```java
package com.hospital.appointmentsystem.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

/**
 * Controller for the application home page.
 * 
 * Spring Concepts Demonstrated:
 * - @Controller stereotype annotation (marks this as MVC controller)
 * - @GetMapping (handles HTTP GET requests)
 * - View name resolution (logical view name → template file)
 * - Component scanning discovers this bean
 * 
 * .NET Equivalent: Controller class inheriting from Controller base class
 * with [HttpGet] attribute on action methods
 */
@Controller  // ⭐ Marks this as a Spring MVC controller (specialized @Component)
public class HomeController {
    
    /**
     * Handle requests to the root path "/" (home page).
     * 
     * How This Works:
     * 1. User navigates to http://localhost:8080/
     * 2. DispatcherServlet receives request
     * 3. HandlerMapping finds this method (matches @GetMapping("/"))
     * 4. Spring invokes home() method
     * 5. Method returns "home" (logical view name)
     * 6. ViewResolver converts "home" → /templates/home.html
     * 7. Thymeleaf renders the template
     * 8. HTML sent back to browser
     * 
     * @return Logical view name (Thymeleaf template name)
     */
    @GetMapping("/")  // ⭐ Maps HTTP GET requests for "/" to this method
    public String home() {
        System.out.println("🏠 Home page requested");
        return "home";  // Returns logical view name (not file path!)
        
        // Spring Boot's ThymeleafViewResolver converts this to:
        // /templates/home.html
        
        // .NET Equivalent:
        // return View("Home");  // In ASP.NET MVC
    }
    
    /**
     * Handle requests to /about page.
     * 
     * @return View name
     */
    @GetMapping("/about")
    public String about() {
        return "about";  // → /templates/about.html
    }
}
```

**Key Learning Points**:

1. **`@Controller` Annotation**:
   - Specialized `@Component` for MVC layer
   - Component scanning auto-discovers
   - Indicates "this handles HTTP requests"
   - Different from `@RestController` (which returns JSON)

2. **`@GetMapping("/")`**:
   - Shortcut for `@RequestMapping(value = "/", method = RequestMethod.GET)`
   - Maps HTTP GET requests to this method
   - Path is relative to server root

3. **Return Value**:
   - Returns `String` = logical view name
   - **NOT** the file path
   - ViewResolver converts: `"home"` → `/templates/home.html`

4. **No Dependencies**:
   - This controller has no service dependencies
   - Just returns static view names

---

##### Creating Doctor Controller (Data Display)

Now let's create a controller that **uses services** to display data.

**File**: `src/main/java/com/hospital/appointmentsystem/controller/DoctorController.java`

```java
package com.hospital.appointmentsystem.controller;

import com.hospital.appointmentsystem.model.Doctor;
import com.hospital.appointmentsystem.service.DoctorService;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;

import java.util.List;

/**
 * Controller for doctor-related pages.
 * 
 * Spring Concepts Demonstrated:
 * - Constructor injection of service into controller
 * - @RequestMapping (base path for all methods)
 * - @PathVariable (extracting values from URL path)
 * - Model object (passing data to views)
 * - Error handling with Optional
 * 
 * .NET Equivalent: Controller with dependency injection via constructor
 */
@Controller
@RequestMapping("/doctors")  // ⭐ Base path for ALL methods in this controller
public class DoctorController {
    
    private final DoctorService doctorService;
    
    /**
     * Constructor injection - Spring injects DoctorService bean.
     * 
     * Dependency Chain:
     * DoctorController → DoctorService → DoctorRepository
     * 
     * All automatically wired by Spring's DI container.
     * 
     * @param doctorService Injected by Spring
     */
    public DoctorController(DoctorService doctorService) {
        this.doctorService = doctorService;
        System.out.println("✅ DoctorController created with DoctorService injected");
    }
    
    /**
     * List all doctors.
     * 
     * URL: http://localhost:8080/doctors
     * 
     * How Model Works:
     * - Model is like a Map<String, Object>
     * - Add data with model.addAttribute("key", value)
     * - Thymeleaf template accesses via ${key}
     * 
     * @param model Spring provides this object automatically
     * @return View name
     */
    @GetMapping  // Maps to /doctors (base path from @RequestMapping)
    public String listDoctors(Model model) {
        System.out.println("👨‍⚕️ Listing all doctors");
        
        // Call service layer to get data
        List<Doctor> doctors = doctorService.getAllDoctors();
        
        // Add data to model (available in Thymeleaf template)
        model.addAttribute("doctors", doctors);
        
        // Can add multiple attributes
        model.addAttribute("pageTitle", "Our Doctors");
        model.addAttribute("totalDoctors", doctors.size());
        
        return "doctors/list";  // → /templates/doctors/list.html
        
        // .NET Equivalent:
        // ViewBag.Doctors = doctors;
        // ViewBag.PageTitle = "Our Doctors";
        // return View("List");
    }
    
    /**
     * Show available doctors only.
     * 
     * URL: http://localhost:8080/doctors/available
     * 
     * @param model Model object
     * @return View name
     */
    @GetMapping("/available")  // Full path: /doctors/available
    public String listAvailableDoctors(Model model) {
        System.out.println("👨‍⚕️ Listing available doctors");
        
        List<Doctor> availableDoctors = doctorService.getAvailableDoctors();
        model.addAttribute("doctors", availableDoctors);
        model.addAttribute("pageTitle", "Available Doctors");
        model.addAttribute("availableOnly", true);
        
        return "doctors/list";  // Reuse same template
    }
    
    /**
     * Show details for a specific doctor.
     * 
     * URL: http://localhost:8080/doctors/1
     *      http://localhost:8080/doctors/5
     * 
     * Spring Concept: @PathVariable
     * - Extracts value from URL path
     * - {id} in mapping matches parameter name
     * - Spring automatically converts String → Long
     * 
     * @param id Doctor ID from URL path
     * @param model Model object
     * @return View name
     */
    @GetMapping("/{id}")  // ⭐ {id} is a path variable placeholder
    public String doctorDetails(
            @PathVariable Long id,  // ⭐ Extracts {id} from URL
            Model model) {
        
        System.out.println("👨‍⚕️ Showing details for doctor ID: " + id);
        
        // Get doctor from service
        return doctorService.getDoctorById(id)
                .map(doctor -> {
                    // Doctor found
                    model.addAttribute("doctor", doctor);
                    return "doctors/details";  // → /templates/doctors/details.html
                })
                .orElseGet(() -> {
                    // Doctor not found - return error page
                    model.addAttribute("errorMessage", "Doctor not found with ID: " + id);
                    return "error/404";  // → /templates/error/404.html
                });
        
        // .NET Equivalent:
        // var doctor = await _doctorService.GetDoctorByIdAsync(id);
        // if (doctor == null) return NotFound();
        // return View(doctor);
    }
    
    /**
     * Show doctors by specialization.
     * 
     * URL: http://localhost:8080/doctors/specialization/Cardiology
     * 
     * @param specialization Specialization from URL
     * @param model Model object
     * @return View name
     */
    @GetMapping("/specialization/{specialization}")
    public String doctorsBySpecialization(
            @PathVariable String specialization,
            Model model) {
        
        System.out.println("👨‍⚕️ Finding doctors in: " + specialization);
        
        List<Doctor> doctors = doctorService.getDoctorsBySpecialization(specialization);
        model.addAttribute("doctors", doctors);
        model.addAttribute("pageTitle", specialization + " Specialists");
        model.addAttribute("specialization", specialization);
        
        return "doctors/list";
    }
}
```

**Key Learning Points**:

1. **Constructor Injection in Controller**:
   ```java
   private final DoctorService doctorService;
   
   public DoctorController(DoctorService doctorService) {
       this.doctorService = doctorService;
   }
   ```
   - Spring injects `DoctorService` bean
   - Controller doesn't know about repositories (proper layering)

2. **`@RequestMapping("/doctors")`** (Class Level):
   - Base path for all methods
   - Methods append to this base
   - `@GetMapping` = `/doctors`
   - `@GetMapping("/available")` = `/doctors/available`

3. **`Model` Object**:
   - Spring provides automatically as method parameter
   - Like a `Map<String, Object>` for view data
   - `model.addAttribute("key", value)` → Thymeleaf accesses via `${key}`

4. **`@PathVariable`**:
   - Extracts dynamic parts of URL
   - `/doctors/{id}` → `@PathVariable Long id`
   - Spring converts types automatically

5. **Optional Handling**:
   - Service returns `Optional<Doctor>`
   - Use `.map()` and `.orElseGet()` for clean handling
   - Return different views based on presence

---

##### Creating Appointment Controller (Complex Forms)

Now the most complex controller—handling forms with POST requests.

**File**: `src/main/java/com/hospital/appointmentsystem/controller/AppointmentController.java`

```java
package com.hospital.appointmentsystem.controller;

import com.hospital.appointmentsystem.model.Doctor;
import com.hospital.appointmentsystem.model.Patient;
import com.hospital.appointmentsystem.model.Appointment;
import com.hospital.appointmentsystem.service.AppointmentService;
import com.hospital.appointmentsystem.service.DoctorService;
import com.hospital.appointmentsystem.service.PatientService;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;

/**
 * Controller for appointment booking and management.
 * 
 * Spring Concepts Demonstrated:
 * - Multiple service dependencies injected
 * - @GetMapping for displaying forms
 * - @PostMapping for processing form submissions
 * - @RequestParam for extracting form data
 * - RedirectAttributes for flash messages
 * - POST-REDIRECT-GET pattern (PRG)
 * - Exception handling in controllers
 * 
 * .NET Equivalent: Controller with multiple service injections,
 * [HttpGet] and [HttpPost] action methods
 */
@Controller
@RequestMapping("/appointments")
public class AppointmentController {
    
    private final AppointmentService appointmentService;
    private final DoctorService doctorService;
    private final PatientService patientService;
    
    /**
     * Constructor injection with THREE service dependencies.
     * 
     * Dependency Graph:
     * AppointmentController
     * ├── AppointmentService
     * │   ├── AppointmentRepository
     * │   ├── DoctorRepository
     * │   ├── PatientRepository
     * │   └── NotificationService
     * ├── DoctorService
     * │   └── DoctorRepository (same instance!)
     * └── PatientService
     *     └── PatientRepository (same instance!)
     * 
     * Spring resolves this entire graph automatically!
     * 
     * @param appointmentService Injected by Spring
     * @param doctorService Injected by Spring
     * @param patientService Injected by Spring (we'll create this)
     */
    public AppointmentController(
            AppointmentService appointmentService,
            DoctorService doctorService,
            PatientService patientService) {
        
        this.appointmentService = appointmentService;
        this.doctorService = doctorService;
        this.patientService = patientService;
        
        System.out.println("✅ AppointmentController created with 3 services injected");
    }
    
    /**
     * Show the appointment booking form.
     * 
     * URL: GET http://localhost:8080/appointments/book
     * 
     * This method prepares data needed for the form:
     * - List of available doctors (for dropdown)
     * - List of patients (for dropdown)
     * 
     * @param model Model for view data
     * @return View name
     */
    @GetMapping("/book")
    public String showBookingForm(Model model) {
        System.out.println("📅 Showing appointment booking form");
        
        // Get data needed for form dropdowns
        List<Doctor> availableDoctors = doctorService.getAvailableDoctors();
        List<Patient> patients = patientService.getAllPatients();
        
        // Add to model for Thymeleaf template
        model.addAttribute("doctors", availableDoctors);
        model.addAttribute("patients", patients);
        model.addAttribute("pageTitle", "Book Appointment");
        
        return "appointments/booking-form";  // → /templates/appointments/booking-form.html
    }
    
    /**
     * Process appointment booking form submission.
     * 
     * URL: POST http://localhost:8080/appointments/book
     * 
     * Spring Concepts:
     * - @PostMapping handles form submission
     * - @RequestParam extracts form field values
     * - RedirectAttributes for flash messages (survive redirect)
     * - POST-REDIRECT-GET pattern (prevents duplicate submissions)
     * - Exception handling with try-catch
     * 
     * POST-REDIRECT-GET Pattern:
     * 1. User submits form (POST)
     * 2. Server processes
     * 3. Server redirects (GET) to confirmation page
     * 4. User sees confirmation (refreshing page won't resubmit form)
     * 
     * @param patientId Patient ID from form
     * @param doctorId Doctor ID from form
     * @param appointmentDateTimeStr Appointment date/time as string
     * @param reason Reason for visit
     * @param redirectAttributes For flash messages
     * @return Redirect URL
     */
    @PostMapping("/book")  // ⭐ Handles form POST
    public String bookAppointment(
            @RequestParam("patientId") Long patientId,  // ⭐ Extracts form field
            @RequestParam("doctorId") Long doctorId,
            @RequestParam("appointmentDateTime") String appointmentDateTimeStr,
            @RequestParam("reason") String reason,
            RedirectAttributes redirectAttributes) {  // ⭐ For flash messages
        
        System.out.println("📅 Processing appointment booking...");
        System.out.println("   Patient ID: " + patientId);
        System.out.println("   Doctor ID: " + doctorId);
        System.out.println("   Date/Time: " + appointmentDateTimeStr);
        System.out.println("   Reason: " + reason);
        
        try {
            // Parse datetime string to LocalDateTime
            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm");
            LocalDateTime appointmentDateTime = LocalDateTime.parse(appointmentDateTimeStr, formatter);
            
            // Call service to book appointment
            Appointment appointment = appointmentService.bookAppointment(
                    patientId, doctorId, appointmentDateTime, reason
            );
            
            // Add success message (survives redirect)
            redirectAttributes.addFlashAttribute("successMessage", 
                    "Appointment booked successfully! ID: " + appointment.getId());
            redirectAttributes.addFlashAttribute("appointment", appointment);
            
            // Redirect to confirmation page (POST-REDIRECT-GET pattern)
            return "redirect:/appointments/confirmation";  // ⭐ Redirect, not view name
            
        } catch (IllegalArgumentException e) {
            // Business logic error (e.g., doctor not available)
            System.err.println("❌ Booking failed: " + e.getMessage());
            
            redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
            
            // Redirect back to booking form
            return "redirect:/appointments/book";
        } catch (Exception e) {
            // Unexpected error
            System.err.println("❌ Unexpected error: " + e.getMessage());
            e.printStackTrace();
            
            redirectAttributes.addFlashAttribute("errorMessage", 
                    "An unexpected error occurred. Please try again.");
            
            return "redirect:/appointments/book";
        }
        
        // .NET Equivalent:
        // [HttpPost]
        // public async Task<IActionResult> Book(AppointmentViewModel model)
        // {
        //     try {
        //         var appointment = await _service.BookAppointmentAsync(model);
        //         TempData["Success"] = "Booked!";
        //         return RedirectToAction("Confirmation");
        //     } catch (Exception ex) {
        //         TempData["Error"] = ex.Message;
        //         return RedirectToAction("Book");
        //     }
        // }
    }
    
    /**
     * Show appointment confirmation page.
     * 
     * URL: GET http://localhost:8080/appointments/confirmation
     * 
     * Receives flash attributes from redirect (successMessage, appointment)
     * 
     * @return View name
     */
    @GetMapping("/confirmation")
    public String showConfirmation() {
        // Flash attributes automatically added to model by Spring
        // No need to manually extract them
        return "appointments/confirmation";
    }
    
    /**
     * List all upcoming appointments.
     * 
     * URL: GET http://localhost:8080/appointments
     * 
     * @param model Model object
     * @return View name
     */
    @GetMapping
    public String listAppointments(Model model) {
        System.out.println("📅 Listing upcoming appointments");
        
        List<Appointment> appointments = appointmentService.getUpcomingAppointments();
        
        model.addAttribute("appointments", appointments);
        model.addAttribute("pageTitle", "Upcoming Appointments");
        model.addAttribute("statistics", appointmentService.getAppointmentStatistics());
        
        return "appointments/list";
    }
    
    /**
     * Show appointments for a specific patient.
     * 
     * URL: GET http://localhost:8080/appointments/patient/1
     * 
     * @param patientId Patient ID from URL
     * @param model Model object
     * @return View name
     */
    @GetMapping("/patient/{patientId}")
    public String patientAppointments(
            @PathVariable Long patientId,
            Model model) {
        
        System.out.println("📅 Listing appointments for patient ID: " + patientId);
        
        List<Appointment> appointments = appointmentService.getPatientAppointments(patientId);
        
        // Get patient info
        patientService.getPatientById(patientId).ifPresent(patient -> {
            model.addAttribute("patient", patient);
        });
        
        model.addAttribute("appointments", appointments);
        model.addAttribute("pageTitle", "My Appointments");
        
        return "appointments/patient-list";
    }
    
    /**
     * Cancel an appointment.
     * 
     * URL: POST http://localhost:8080/appointments/1/cancel
     * 
     * Spring Concept: @PathVariable in POST mapping
     * 
     * @param id Appointment ID
     * @param redirectAttributes Flash messages
     * @return Redirect URL
     */
    @PostMapping("/{id}/cancel")
    public String cancelAppointment(
            @PathVariable Long id,
            RedirectAttributes redirectAttributes) {
        
        System.out.println("📅 Cancelling appointment ID: " + id);
        
        try {
            Appointment cancelled = appointmentService.cancelAppointment(id);
            
            redirectAttributes.addFlashAttribute("successMessage", 
                    "Appointment cancelled successfully");
            
        } catch (IllegalArgumentException e) {
            redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
        }
        
        return "redirect:/appointments";
    }
}
```

**Key Learning Points**:

1. **Multiple Service Dependencies**:
   ```java
   public AppointmentController(
       AppointmentService appointmentService,
       DoctorService doctorService,
       PatientService patientService
   ) { }
   ```
   - Spring injects all three services
   - Complex dependency graph resolved automatically

2. **Form Handling Pattern**:
   ```java
   @GetMapping("/book")    // Show form
   public String showBookingForm(Model model) { }
   
   @PostMapping("/book")   // Process form
   public String bookAppointment(@RequestParam ...) { }
   ```

3. **`@RequestParam`**:
   - Extracts form field values
   - `@RequestParam("patientId")` matches `<input name="patientId">`
   - Spring converts types automatically

4. **POST-REDIRECT-GET Pattern**:
   ```java
   // After processing POST, redirect to GET
   return "redirect:/appointments/confirmation";
   ```
   - Prevents duplicate form submissions (F5 refresh)
   - Best practice for form handling

5. **`RedirectAttributes`**:
   - Special model for flash messages
   - Survives redirect (regular Model doesn't)
   - `.addFlashAttribute("key", value)` available after redirect

6. **Return Value Prefix**:
   - `"view-name"` → Render view
   - `"redirect:/path"` → HTTP redirect (302)
   - `"forward:/path"` → Server-side forward

---

##### Creating Patient Service (Quick Addition)

We referenced `PatientService` in the controller. Let's quickly create it.

**File**: `src/main/java/com/hospital/appointmentsystem/service/PatientService.java`

```java
package com.hospital.appointmentsystem.service;

import com.hospital.appointmentsystem.model.Patient;
import com.hospital.appointmentsystem.repository.PatientRepository;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;

/**
 * Service for patient-related operations.
 * Simple service similar to DoctorService.
 */
@Service
public class PatientService {
    
    private final PatientRepository patientRepository;
    
    public PatientService(PatientRepository patientRepository) {
        this.patientRepository = patientRepository;
        System.out.println("✅ PatientService created with PatientRepository injected");
    }
    
    public List<Patient> getAllPatients() {
        return patientRepository.findAll();
    }
    
    public Optional<Patient> getPatientById(Long id) {
        return patientRepository.findById(id);
    }
    
    public Optional<Patient> getPatientByEmail(String email) {
        return patientRepository.findByEmail(email);
    }
    
    public Patient registerPatient(Patient patient) {
        // Business validation
        if (patientRepository.existsByEmail(patient.getEmail())) {
            throw new IllegalArgumentException("Patient with this email already exists");
        }
        
        System.out.println("🏥 Registering new patient: " + patient.getName());
        return patientRepository.save(patient);
    }
}
```

---

##### Controller Layer Summary

**What We Built**:

| Controller | Dependencies | Endpoints | Purpose |
|------------|--------------|-----------|---------|
| `HomeController` | None | `GET /`, `GET /about` | Landing pages |
| `DoctorController` | `DoctorService` | `GET /doctors`, `GET /doctors/{id}`, etc. | Doctor listings |
| `AppointmentController` | `AppointmentService`, `DoctorService`, `PatientService` | `GET /appointments/book`, `POST /appointments/book`, etc. | Appointment booking |

**Spring Concepts Demonstrated**:
- ✅ `@Controller` annotation
- ✅ `@RequestMapping` (class-level base path)
- ✅ `@GetMapping`, `@PostMapping`
- ✅ `@PathVariable` (URL path extraction)
- ✅ `@RequestParam` (form data extraction)
- ✅ `Model` object (passing data to views)
- ✅ `RedirectAttributes` (flash messages)
- ✅ POST-REDIRECT-GET pattern
- ✅ Constructor injection of multiple services
- ✅ Exception handling
- ✅ Optional handling

**Layered Architecture Complete**:

```
Controllers (we just built these!)
    ↓ (depend on)
Services (built in 3.3.3)
    ↓ (depend on)
Repositories (built in 3.3.2)
    ↓ (operate on)
Models/Entities (built in 3.3.1)
```

**Request Flow Example** (Booking an Appointment):

1. User submits form → `POST /appointments/book`
2. `DispatcherServlet` routes to `AppointmentController.bookAppointment()`
3. Controller extracts `@RequestParam` values
4. Controller calls `appointmentService.bookAppointment()` (service layer)
5. Service validates patient, doctor, time (business logic)
6. Service calls `appointmentRepository.save()` (data access)
7. Service calls `notificationService.sendConfirmation()` (service-to-service)
8. Service returns `Appointment` to controller
9. Controller adds flash message to `RedirectAttributes`
10. Controller returns `"redirect:/appointments/confirmation"`
11. Spring sends HTTP 302 redirect to browser
12. Browser follows redirect → `GET /appointments/confirmation`
13. Controller method returns view name `"appointments/confirmation"`
14. Thymeleaf renders template with flash attributes
15. HTML sent to browser

**Dependency Injection in Action**:

```
AppointmentController
├── AppointmentService
│   ├── AppointmentRepository (InMemoryAppointmentRepository)
│   ├── DoctorRepository (InMemoryDoctorRepository) ← Shared!
│   ├── PatientRepository (InMemoryPatientRepository) ← Shared!
│   └── NotificationService
├── DoctorService
│   └── DoctorRepository (same instance as above) ← Singleton!
└── PatientService
    └── PatientRepository (same instance as above) ← Singleton!
```

Spring manages this entire graph—**you write zero instantiation code**!

---

**Next Steps**: Create Thymeleaf templates (views) to complete the UI layer!

---

#### 3.3.5 View Layer (Thymeleaf Templates)

The view layer renders HTML using Thymeleaf templates. Templates receive data from controllers via the `Model` object and generate dynamic HTML.

---

##### Understanding Thymeleaf

**Thymeleaf** = Java template engine for server-side HTML rendering

**Key Features**:
- Natural templates (valid HTML that can be opened in browser without server)
- `th:*` attributes add dynamic behavior
- Expression language: `${...}`, `*{...}`, `@{...}`, `#{...}`
- Integration with Spring MVC (automatic model binding)

**.NET Equivalent**: Razor Views with `@Model`, `@foreach`, `@if`

**Template Location**: `src/main/resources/templates/`

**ViewResolver Configuration** (automatic in Spring Boot):
- Prefix: `/templates/`
- Suffix: `.html`
- Controller returns `"home"` → Resolves to `/templates/home.html`

---

##### Creating Layout Fragments (Reusable Components)

First, let's create reusable header and footer fragments (like ASP.NET partial views).

**File**: `src/main/resources/templates/fragments/header.html`

```html
<!DOCTYPE html>
<html xmlns:th="http://www.thymeleaf.org">
<head>
    <!-- This file contains reusable header fragment -->
</head>
<body>

<!-- 
    Thymeleaf Fragment - Reusable component
    
    Usage in other templates:
    <div th:replace="~{fragments/header :: header}"></div>
    
    .NET Equivalent: @Html.Partial("_Header") or <partial name="_Header" />
-->
<header th:fragment="header">
    <div style="background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); 
                color: white; padding: 20px 0; margin-bottom: 30px; 
                box-shadow: 0 2px 10px rgba(0,0,0,0.1);">
        <div class="container">
            <h1 style="text-align: center; font-size: 2rem; margin-bottom: 10px;">
                🏥 Hospital Appointment System
            </h1>
            <nav style="text-align: center; margin-top: 10px;">
                <!-- 
                    th:href="@{/path}" - Context-relative URL
                    @{/} becomes http://localhost:8080/
                    @{/doctors} becomes http://localhost:8080/doctors
                    
                    Handles context path automatically (important for deployment)
                -->
                <a th:href="@{/}" style="color: white; margin: 0 15px; 
                   text-decoration: none; font-weight: 500;">Home</a>
                <a th:href="@{/doctors}" style="color: white; margin: 0 15px; 
                   text-decoration: none; font-weight: 500;">Doctors</a>
                <a th:href="@{/appointments/book}" style="color: white; margin: 0 15px; 
                   text-decoration: none; font-weight: 500;">Book Appointment</a>
                <a th:href="@{/appointments}" style="color: white; margin: 0 15px; 
                   text-decoration: none; font-weight: 500;">View Appointments</a>
                <a th:href="@{/about}" style="color: white; margin: 0 15px; 
                   text-decoration: none; font-weight: 500;">About</a>
            </nav>
        </div>
    </div>
</header>

</body>
</html>
```

**File**: `src/main/resources/templates/fragments/footer.html`

```html
<!DOCTYPE html>
<html xmlns:th="http://www.thymeleaf.org">
<head>
    <title>Footer Fragment</title>
</head>
<body>

<footer th:fragment="footer">
    <div style="background: #2d3748; color: white; padding: 20px 0; 
                margin-top: 50px; text-align: center;">
        <p style="margin: 0;">© 2025 Hospital Appointment System</p>
        <p style="margin: 5px 0; font-size: 0.9rem;">
            Built with Spring Boot 3 & Thymeleaf
        </p>
        <p style="margin: 5px 0; font-size: 0.8rem; color: #a0aec0;">
            Learning Project - Spring in Action
        </p>
    </div>
</footer>

</body>
</html>
```

---

##### Creating Home Page Template

**File**: `src/main/resources/templates/home.html`

```html
<!DOCTYPE html>
<html xmlns:th="http://www.thymeleaf.org">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hospital Appointment System - Home</title>
    
    <!-- Link to our CSS file using Thymeleaf URL expression -->
    <link rel="stylesheet" th:href="@{/css/styles.css}">
</head>
<body>

    <!-- Include header fragment -->
    <!-- th:replace replaces this div with the fragment content -->
    <div th:replace="~{fragments/header :: header}"></div>
    
    <div class="container">
        
        <!-- Welcome Card -->
        <div class="card">
            <h2>Welcome to Our Hospital</h2>
            <p>Book appointments with our experienced doctors quickly and easily.</p>
        </div>
        
        <!-- Feature Cards Grid -->
        <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); 
                    gap: 20px; margin-top: 30px;">
            
            <!-- Card 1: View Doctors -->
            <div class="card" style="text-align: center;">
                <div style="font-size: 3rem; margin-bottom: 15px;">👨‍⚕️</div>
                <h3>Our Doctors</h3>
                <p>Browse our team of experienced medical professionals.</p>
                <!-- th:href generates URL -->
                <a th:href="@{/doctors}" class="btn">View Doctors</a>
            </div>
            
            <!-- Card 2: Book Appointment -->
            <div class="card" style="text-align: center;">
                <div style="font-size: 3rem; margin-bottom: 15px;">📅</div>
                <h3>Book Appointment</h3>
                <p>Schedule a visit with your preferred doctor.</p>
                <a th:href="@{/appointments/book}" class="btn">Book Now</a>
            </div>
            
            <!-- Card 3: View Appointments -->
            <div class="card" style="text-align: center;">
                <div style="font-size: 3rem; margin-bottom: 15px;">📋</div>
                <h3>My Appointments</h3>
                <p>View and manage your upcoming appointments.</p>
                <a th:href="@{/appointments}" class="btn">View Schedule</a>
            </div>
            
        </div>
        
        <!-- Info Section -->
        <div class="card" style="margin-top: 30px; background: #edf2f7;">
            <h3 style="color: #2d3748;">Why Choose Us?</h3>
            <ul style="color: #4a5568; line-height: 1.8;">
                <li>Experienced and qualified doctors across multiple specializations</li>
                <li>Easy online appointment booking system</li>
                <li>Flexible scheduling to fit your needs</li>
                <li>Email and SMS notifications for appointments</li>
            </ul>
        </div>
        
    </div>
    
    <!-- Include footer fragment -->
    <div th:replace="~{fragments/footer :: footer}"></div>

</body>
</html>
```

**Thymeleaf Concepts in This Template**:
- `xmlns:th="http://www.thymeleaf.org"` → Enables Thymeleaf namespace
- `th:href="@{/path}"` → Context-relative URLs
- `th:replace="~{fragment :: name}"` → Include fragment

---

##### Creating Doctor List Template

**File**: `src/main/resources/templates/doctors/list.html`

```html
<!DOCTYPE html>
<html xmlns:th="http://www.thymeleaf.org">
<head>
    <meta charset="UTF-8">
    <title>Doctors - Hospital System</title>
    <link rel="stylesheet" th:href="@{/css/styles.css}">
</head>
<body>

    <div th:replace="~{fragments/header :: header}"></div>
    
    <div class="container">
        
        <!-- Page Title (from Model) -->
        <!-- 
            th:text="${pageTitle}" - Replaces element text with model attribute
            If pageTitle = "Our Doctors", renders: <h2>Our Doctors</h2>
            
            .NET Equivalent: <h2>@Model.PageTitle</h2>
        -->
        <h2 th:text="${pageTitle}">Doctors</h2>
        
        <!-- Doctor Count -->
        <p style="color: #718096; margin-bottom: 20px;">
            <!-- 
                th:text concatenates strings with model data
                ${totalDoctors} comes from: model.addAttribute("totalDoctors", doctors.size())
            -->
            <span th:text="'Total: ' + ${totalDoctors} + ' doctor(s)'">Total: 0 doctors</span>
        </p>
        
        <!-- 
            Conditional rendering with th:if
            Shows this div only if doctors list is empty
            
            #lists.isEmpty() is a Thymeleaf utility method
            
            .NET Equivalent: @if (!Model.Doctors.Any()) { }
        -->
        <div th:if="${#lists.isEmpty(doctors)}" class="card">
            <p style="text-align: center; color: #718096;">No doctors found.</p>
        </div>
        
        <!-- 
            Conditional rendering with th:unless (opposite of th:if)
            Shows this div only if doctors list is NOT empty
        -->
        <div th:unless="${#lists.isEmpty(doctors)}">
            
            <!-- 
                th:each - Iteration (like foreach in Java or @foreach in Razor)
                
                Syntax: th:each="variable : ${collection}"
                Creates one div for each doctor in the list
                
                .NET Equivalent: @foreach (var doctor in Model.Doctors) { }
            -->
            <div th:each="doctor : ${doctors}" class="card" 
                 style="margin-bottom: 20px; display: flex; gap: 20px; align-items: center;">
                
                <!-- Doctor Icon -->
                <div style="font-size: 4rem; flex-shrink: 0;">👨‍⚕️</div>
                
                <!-- Doctor Info -->
                <div style="flex-grow: 1;">
                    <!-- 
                        ${doctor.name} - Accesses getName() method on Doctor object
                        Thymeleaf uses JavaBean property access (calls getters)
                    -->
                    <h3 th:text="${doctor.name}" style="margin: 0 0 5px 0;">Doctor Name</h3>
                    
                    <!-- Specialization -->
                    <p style="color: #667eea; font-weight: 600; margin: 0 0 10px 0;">
                        <span th:text="${doctor.specialization}">Specialization</span>
                    </p>
                    
                    <!-- Qualifications -->
                    <p style="color: #718096; margin: 0 0 10px 0; font-size: 0.9rem;">
                        <strong>Qualifications:</strong> 
                        <span th:text="${doctor.qualifications}">Qualifications</span>
                    </p>
                    
                    <!-- Experience -->
                    <p style="color: #718096; margin: 0 0 10px 0; font-size: 0.9rem;">
                        <strong>Experience:</strong> 
                        <span th:text="${doctor.yearsOfExperience} + ' years'">0 years</span>
                    </p>
                    
                    <!-- 
                        Availability Badge with conditional styling
                        th:if="${doctor.available}" - Only show if available is true
                        th:unless="${doctor.available}" - Only show if available is false
                    -->
                    <div style="margin-top: 10px;">
                        <span th:if="${doctor.available}" 
                              style="background: #48bb78; color: white; padding: 5px 12px; 
                                     border-radius: 15px; font-size: 0.85rem; font-weight: 600;">
                            ✓ Available
                        </span>
                        <span th:unless="${doctor.available}" 
                              style="background: #f56565; color: white; padding: 5px 12px; 
                                     border-radius: 15px; font-size: 0.85rem; font-weight: 600;">
                            ✗ Not Available
                        </span>
                    </div>
                </div>
                
                <!-- Actions -->
                <div style="flex-shrink: 0;">
                    <!-- 
                        Dynamic URL with path variable
                        th:href="@{/doctors/{id}(id=${doctor.id})}"
                        
                        If doctor.id = 3, generates: /doctors/3
                        
                        .NET Equivalent: asp-route-id="@doctor.Id"
                    -->
                    <a th:href="@{/doctors/{id}(id=${doctor.id})}" class="btn">View Details</a>
                    
                    <!-- Only show book button if available -->
                    <a th:if="${doctor.available}" 
                       th:href="@{/appointments/book(doctorId=${doctor.id})}" 
                       class="btn" 
                       style="background: #48bb78; margin-top: 10px; display: inline-block;">
                        Book Appointment
                    </a>
                </div>
                
            </div>
            
        </div>
        
        <!-- Back to Home Link -->
        <div style="margin-top: 30px; text-align: center;">
            <a th:href="@{/}" class="btn" style="background: #718096;">← Back to Home</a>
        </div>
        
    </div>
    
    <div th:replace="~{fragments/footer :: footer}"></div>

</body>
</html>
```

**Key Thymeleaf Concepts**:
- `th:text="${variable}"` → Replace element text
- `th:each="item : ${list}"` → Iteration
- `th:if="${condition}"` → Conditional rendering (show if true)
- `th:unless="${condition}"` → Opposite of th:if (show if false)
- `${object.property}` → Calls getter method (${doctor.name} → doctor.getName())
- `th:href="@{/path/{var}(var=${value})}"` → URL with path variable

---

##### Creating Doctor Details Template

**File**: `src/main/resources/templates/doctors/details.html`

```html
<!DOCTYPE html>
<html xmlns:th="http://www.thymeleaf.org">
<head>
    <meta charset="UTF-8">
    <title th:text="${doctor.name} + ' - Details'">Doctor Details</title>
    <link rel="stylesheet" th:href="@{/css/styles.css}">
</head>
<body>

    <div th:replace="~{fragments/header :: header}"></div>
    
    <div class="container">
        
        <div class="card">
            
            <!-- Doctor Header -->
            <div style="display: flex; gap: 20px; align-items: center; 
                        padding-bottom: 20px; border-bottom: 2px solid #e2e8f0;">
                <div style="font-size: 5rem;">👨‍⚕️</div>
                <div>
                    <h2 th:text="${doctor.name}" style="margin: 0;">Doctor Name</h2>
                    <p style="color: #667eea; font-size: 1.2rem; font-weight: 600; margin: 5px 0;">
                        <span th:text="${doctor.specialization}">Specialization</span>
                    </p>
                    <div th:if="${doctor.available}" 
                         style="background: #48bb78; color: white; padding: 5px 12px; 
                                border-radius: 15px; font-size: 0.85rem; display: inline-block;">
                        ✓ Currently Available
                    </div>
                    <div th:unless="${doctor.available}" 
                         style="background: #f56565; color: white; padding: 5px 12px; 
                                border-radius: 15px; font-size: 0.85rem; display: inline-block;">
                        ✗ Currently Unavailable
                    </div>
                </div>
            </div>
            
            <!-- Doctor Details -->
            <div style="margin-top: 20px;">
                <h3>Professional Details</h3>
                
                <p><strong>Qualifications:</strong></p>
                <p th:text="${doctor.qualifications}" style="color: #4a5568;">Qualifications</p>
                
                <p style="margin-top: 15px;"><strong>Years of Experience:</strong></p>
                <p th:text="${doctor.yearsOfExperience} + ' years'" style="color: #4a5568;">0 years</p>
                
                <p style="margin-top: 15px;"><strong>Specialization:</strong></p>
                <p th:text="${doctor.specialization}" style="color: #4a5568;">Specialization</p>
            </div>
            
            <!-- Action Buttons -->
            <div style="margin-top: 30px; display: flex; gap: 10px;">
                <a th:if="${doctor.available}" 
                   th:href="@{/appointments/book(doctorId=${doctor.id})}" 
                   class="btn">
                    📅 Book Appointment
                </a>
                <a th:href="@{/doctors}" class="btn" style="background: #718096;">
                    ← Back to Doctors List
                </a>
            </div>
            
        </div>
        
    </div>
    
    <div th:replace="~{fragments/footer :: footer}"></div>

</body>
</html>
```

---

##### Creating Appointment Booking Form

**File**: `src/main/resources/templates/appointments/booking-form.html`

```html
<!DOCTYPE html>
<html xmlns:th="http://www.thymeleaf.org">
<head>
    <meta charset="UTF-8">
    <title>Book Appointment</title>
    <link rel="stylesheet" th:href="@{/css/styles.css}">
</head>
<body>

    <div th:replace="~{fragments/header :: header}"></div>
    
    <div class="container">
        
        <h2>Book an Appointment</h2>
        
        <!-- 
            Error Message (from flash attributes)
            Shows if errorMessage exists in model
        -->
        <div th:if="${errorMessage}" class="alert alert-error">
            <strong>Error:</strong> <span th:text="${errorMessage}">Error message</span>
        </div>
        
        <div class="card">
            
            <!-- 
                HTML Form
                th:action="@{/appointments/book}" - Form submission URL
                method="post" - HTTP POST
                
                Spring will:
                1. Receive POST request
                2. Extract form fields with @RequestParam
                3. Call AppointmentController.bookAppointment()
                
                .NET Equivalent: 
                <form asp-controller="Appointment" asp-action="Book" method="post">
            -->
            <form th:action="@{/appointments/book}" method="post">
                
                <!-- Patient Selection -->
                <div style="margin-bottom: 20px;">
                    <label for="patientId" style="display: block; font-weight: 600; 
                           margin-bottom: 5px; color: #2d3748;">
                        Select Patient:
                    </label>
                    <!-- 
                        Dropdown populated from model
                        th:each generates <option> for each patient
                        
                        name="patientId" matches @RequestParam("patientId") in controller
                        th:value="${patient.id}" sets option value
                        th:text="${patient.name}" sets displayed text
                    -->
                    <select id="patientId" name="patientId" required
                            style="width: 100%; padding: 10px; border: 1px solid #cbd5e0; 
                                   border-radius: 5px; font-size: 1rem;">
                        <option value="">-- Choose a Patient --</option>
                        <option th:each="patient : ${patients}" 
                                th:value="${patient.id}" 
                                th:text="${patient.name} + ' (' + ${patient.email} + ')'">
                            Patient Name
                        </option>
                    </select>
                </div>
                
                <!-- Doctor Selection -->
                <div style="margin-bottom: 20px;">
                    <label for="doctorId" style="display: block; font-weight: 600; 
                           margin-bottom: 5px; color: #2d3748;">
                        Select Doctor:
                    </label>
                    <select id="doctorId" name="doctorId" required
                            style="width: 100%; padding: 10px; border: 1px solid #cbd5e0; 
                                   border-radius: 5px; font-size: 1rem;">
                        <option value="">-- Choose a Doctor --</option>
                        <option th:each="doctor : ${doctors}" 
                                th:value="${doctor.id}" 
                                th:text="${doctor.name} + ' - ' + ${doctor.specialization}">
                            Doctor Name - Specialization
                        </option>
                    </select>
                </div>
                
                <!-- Date and Time -->
                <div style="margin-bottom: 20px;">
                    <label for="appointmentDateTime" style="display: block; font-weight: 600; 
                           margin-bottom: 5px; color: #2d3748;">
                        Appointment Date & Time:
                    </label>
                    <!-- 
                        HTML5 datetime-local input
                        name="appointmentDateTime" matches @RequestParam in controller
                    -->
                    <input type="datetime-local" 
                           id="appointmentDateTime" 
                           name="appointmentDateTime" 
                           required
                           style="width: 100%; padding: 10px; border: 1px solid #cbd5e0; 
                                  border-radius: 5px; font-size: 1rem;">
                </div>
                
                <!-- Reason for Visit -->
                <div style="margin-bottom: 20px;">
                    <label for="reason" style="display: block; font-weight: 600; 
                           margin-bottom: 5px; color: #2d3748;">
                        Reason for Visit:
                    </label>
                    <textarea id="reason" 
                              name="reason" 
                              rows="4" 
                              required
                              placeholder="Please describe your symptoms or reason for the visit..."
                              style="width: 100%; padding: 10px; border: 1px solid #cbd5e0; 
                                     border-radius: 5px; font-size: 1rem; resize: vertical;"></textarea>
                </div>
                
                <!-- Submit Button -->
                <div style="display: flex; gap: 10px;">
                    <button type="submit" class="btn">
                        📅 Book Appointment
                    </button>
                    <a th:href="@{/}" class="btn" style="background: #718096;">
                        Cancel
                    </a>
                </div>
                
            </form>
            
        </div>
        
        <!-- Help Text -->
        <div class="card" style="margin-top: 20px; background: #edf2f7;">
            <h4 style="color: #2d3748; margin-top: 0;">Booking Tips:</h4>
            <ul style="color: #4a5568; line-height: 1.8;">
                <li>Choose an available doctor from the dropdown</li>
                <li>Select a future date and time for your appointment</li>
                <li>Provide a brief description of your medical concern</li>
                <li>You will receive a confirmation email after booking</li>
            </ul>
        </div>
        
    </div>
    
    <div th:replace="~{fragments/footer :: footer}"></div>

</body>
</html>
```

**Form Handling Concepts**:
- `th:action="@{/url}"` → Form submission target
- `method="post"` → HTTP method
- `name="fieldName"` → Matches `@RequestParam("fieldName")` in controller
- `th:each` in `<option>` → Populate dropdown from model data
- `th:value` and `th:text` → Set option value and display text

---

##### Creating Appointment Confirmation Page

**File**: `src/main/resources/templates/appointments/confirmation.html`

```html
<!DOCTYPE html>
<html xmlns:th="http://www.thymeleaf.org">
<head>
    <meta charset="UTF-8">
    <title>Appointment Confirmed</title>
    <link rel="stylesheet" th:href="@{/css/styles.css}">
</head>
<body>

    <div th:replace="~{fragments/header :: header}"></div>
    
    <div class="container">
        
        <!-- 
            Success Message from RedirectAttributes
            
            Controller: redirectAttributes.addFlashAttribute("successMessage", "...");
            Template: ${successMessage} retrieves it
            
            Flash attributes survive ONE redirect (then discarded)
        -->
        <div th:if="${successMessage}" class="alert alert-success">
            <div style="font-size: 3rem; text-align: center; margin-bottom: 15px;">✅</div>
            <h2 style="text-align: center; margin-top: 0;">
                <span th:text="${successMessage}">Success</span>
            </h2>
        </div>
        
        <!-- Appointment Details (if available) -->
        <div th:if="${appointment}" class="card">
            <h3>Appointment Details</h3>
            
            <div style="margin-top: 20px;">
                <p><strong>Appointment ID:</strong></p>
                <p th:text="${appointment.id}" style="color: #4a5568;">ID</p>
                
                <p style="margin-top: 15px;"><strong>Patient:</strong></p>
                <p th:text="${appointment.patient.name}" style="color: #4a5568;">Patient Name</p>
                
                <p style="margin-top: 15px;"><strong>Doctor:</strong></p>
                <p th:text="${appointment.doctor.name} + ' (' + ${appointment.doctor.specialization} + ')'" 
                   style="color: #4a5568;">Doctor Name</p>
                
                <p style="margin-top: 15px;"><strong>Date & Time:</strong></p>
                <!-- 
                    Date Formatting with Thymeleaf
                    #temporals.format() is a utility method for date/time formatting
                -->
                <p th:text="${#temporals.format(appointment.appointmentDateTime, 'EEEE, MMMM dd, yyyy \'at\' hh:mm a')}" 
                   style="color: #4a5568;">
                    Date and Time
                </p>
                
                <p style="margin-top: 15px;"><strong>Reason:</strong></p>
                <p th:text="${appointment.reason}" style="color: #4a5568;">Reason</p>
                
                <p style="margin-top: 15px;"><strong>Status:</strong></p>
                <p style="color: #4a5568;">
                    <span style="background: #fbbf24; color: #78350f; padding: 5px 12px; 
                                 border-radius: 15px; font-weight: 600;">
                        <span th:text="${appointment.status.displayName}">PENDING</span>
                    </span>
                </p>
            </div>
        </div>
        
        <!-- Next Steps Card -->
        <div class="card" style="margin-top: 20px; background: #ebf8ff; border-left: 4px solid #4299e1;">
            <h4 style="color: #2c5282; margin-top: 0;">📧 What's Next?</h4>
            <ul style="color: #2d3748; line-height: 1.8;">
                <li>A confirmation email has been sent to your registered email address</li>
                <li>You will receive an SMS reminder 24 hours before your appointment</li>
                <li>Please arrive 15 minutes early for check-in</li>
                <li>Bring your ID and insurance card (if applicable)</li>
            </ul>
        </div>
        
        <!-- Action Buttons -->
        <div style="margin-top: 30px; text-align: center; display: flex; gap: 10px; justify-content: center;">
            <a th:href="@{/appointments}" class="btn">
                📋 View All Appointments
            </a>
            <a th:href="@{/}" class="btn" style="background: #718096;">
                🏠 Back to Home
            </a>
        </div>
        
    </div>
    
    <div th:replace="~{fragments/footer :: footer}"></div>

</body>
</html>
```

**Date Formatting**:
- `#temporals.format(date, 'pattern')` → Formats LocalDateTime
- Pattern: `'EEEE, MMMM dd, yyyy \'at\' hh:mm a'`
  - `EEEE` = Full day name (Monday)
  - `MMMM` = Full month name (January)
  - `dd` = Day of month (01)
  - `yyyy` = Year (2025)
  - `hh:mm a` = Hour:minute AM/PM (10:30 AM)

---

##### Creating Appointments List Template

**File**: `src/main/resources/templates/appointments/list.html`

```html
<!DOCTYPE html>
<html xmlns:th="http://www.thymeleaf.org">
<head>
    <meta charset="UTF-8">
    <title>Appointments</title>
    <link rel="stylesheet" th:href="@{/css/styles.css}">
</head>
<body>

    <div th:replace="~{fragments/header :: header}"></div>
    
    <div class="container">
        
        <h2>Upcoming Appointments</h2>
        
        <!-- Statistics -->
        <div th:if="${statistics}" class="card" style="background: #edf2f7; margin-bottom: 20px;">
            <p style="margin: 0; color: #2d3748; font-weight: 600;">
                📊 <span th:text="${statistics}">Statistics</span>
            </p>
        </div>
        
        <!-- No Appointments Message -->
        <div th:if="${#lists.isEmpty(appointments)}" class="card">
            <p style="text-align: center; color: #718096;">
                No upcoming appointments found.
            </p>
            <div style="text-align: center; margin-top: 20px;">
                <a th:href="@{/appointments/book}" class="btn">Book Your First Appointment</a>
            </div>
        </div>
        
        <!-- Appointments Table -->
        <div th:unless="${#lists.isEmpty(appointments)}">
            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Patient</th>
                        <th>Doctor</th>
                        <th>Date & Time</th>
                        <th>Reason</th>
                        <th>Status</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <!-- 
                        Loop through appointments
                        th:each also provides status variables (optional):
                        - iterStat.index (0-based)
                        - iterStat.count (1-based)
                        - iterStat.first (boolean)
                        - iterStat.last (boolean)
                    -->
                    <tr th:each="apt, iterStat : ${appointments}">
                        <td th:text="${apt.id}">1</td>
                        <td th:text="${apt.patient.name}">Patient</td>
                        <td>
                            <div th:text="${apt.doctor.name}" style="font-weight: 600;">Doctor</div>
                            <div th:text="${apt.doctor.specialization}" 
                                 style="font-size: 0.85rem; color: #718096;">
                                Specialization
                            </div>
                        </td>
                        <td th:text="${#temporals.format(apt.appointmentDateTime, 'MMM dd, yyyy hh:mm a')}">
                            Date
                        </td>
                        <td th:text="${apt.reason}">Reason</td>
                        <td>
                            <!-- 
                                Conditional styling based on status
                                th:style allows dynamic CSS
                            -->
                            <span th:text="${apt.status.displayName}"
                                  th:style="${apt.status.name() == 'PENDING'} ? 'background: #fbbf24; color: #78350f;' : 
                                            (${apt.status.name() == 'CONFIRMED'} ? 'background: #48bb78; color: white;' : 
                                            (${apt.status.name() == 'CANCELLED'} ? 'background: #f56565; color: white;' : 
                                            'background: #cbd5e0; color: #2d3748;'))"
                                  style="padding: 5px 12px; border-radius: 15px; font-size: 0.85rem; 
                                         font-weight: 600; white-space: nowrap;">
                                Status
                            </span>
                        </td>
                        <td>
                            <!-- Cancel button (only for pending/confirmed) -->
                            <form th:if="${apt.status.name() == 'PENDING' or apt.status.name() == 'CONFIRMED'}" 
                                  th:action="@{/appointments/{id}/cancel(id=${apt.id})}" 
                                  method="post" 
                                  style="display: inline;"
                                  onsubmit="return confirm('Are you sure you want to cancel this appointment?');">
                                <button type="submit" 
                                        style="background: #f56565; color: white; border: none; 
                                               padding: 8px 15px; border-radius: 5px; cursor: pointer; 
                                               font-size: 0.9rem;">
                                    Cancel
                                </button>
                            </form>
                        </td>
                    </tr>
                </tbody>
            </table>
        </div>
        
        <!-- Back Button -->
        <div style="margin-top: 30px; text-align: center;">
            <a th:href="@{/}" class="btn" style="background: #718096;">← Back to Home</a>
        </div>
        
    </div>
    
    <div th:replace="~{fragments/footer :: footer}"></div>

</body>
</html>
```

**Advanced Thymeleaf Features**:
- `th:each="item, iterStat : ${list}"` → Iteration with status variable
- `th:style` → Dynamic CSS styling
- Ternary operators in expressions: `${condition} ? 'value1' : 'value2'`
- Nested ternary for multiple conditions
- Forms within tables for row-specific actions

---

##### Creating About Page

**File**: `src/main/resources/templates/about.html`

```html
<!DOCTYPE html>
<html xmlns:th="http://www.thymeleaf.org">
<head>
    <meta charset="UTF-8">
    <title>About Us</title>
    <link rel="stylesheet" th:href="@{/css/styles.css}">
</head>
<body>

    <div th:replace="~{fragments/header :: header}"></div>
    
    <div class="container">
        
        <h2>About Our Hospital</h2>
        
        <div class="card">
            <p>Welcome to our state-of-the-art Hospital Appointment System, built with modern 
               Spring Boot technology to provide seamless healthcare services.</p>
        </div>
        
        <div class="card">
            <h3>Technology Stack</h3>
            <ul style="line-height: 1.8; color: #4a5568;">
                <li><strong>Spring Boot 3.3.0</strong> - Modern Java framework</li>
                <li><strong>Spring MVC</strong> - Web application architecture</li>
                <li><strong>Thymeleaf</strong> - Server-side template engine</li>
                <li><strong>Jakarta EE 10</strong> - Enterprise Java standards</li>
                <li><strong>Java 21</strong> - Latest LTS version</li>
            </ul>
        </div>
        
        <div class="card">
            <h3>Spring Concepts Demonstrated</h3>
            <ul style="line-height: 1.8; color: #4a5568;">
                <li>✅ <strong>Dependency Injection</strong> - Constructor-based DI throughout</li>
                <li>✅ <strong>IoC Container</strong> - Spring Application Context management</li>
                <li>✅ <strong>Component Scanning</strong> - Auto-discovery of beans</li>
                <li>✅ <strong>Layered Architecture</strong> - Controllers, Services, Repositories</li>
                <li>✅ <strong>MVC Pattern</strong> - Model-View-Controller separation</li>
                <li>✅ <strong>Bean Lifecycle</strong> - @PostConstruct initialization</li>
                <li>✅ <strong>Spring MVC</strong> - Request mapping and handling</li>
                <li>✅ <strong>Thymeleaf Integration</strong> - Server-side rendering</li>
            </ul>
        </div>
        
        <div style="margin-top: 30px; text-align: center;">
            <a th:href="@{/}" class="btn" style="background: #718096;">← Back to Home</a>
        </div>
        
    </div>
    
    <div th:replace="~{fragments/footer :: footer}"></div>

</body>
</html>
```

---

##### View Layer Summary

**What We Built**:

| Template | Purpose | Key Thymeleaf Features |
|----------|---------|----------------------|
| `fragments/header.html` | Reusable header | `th:fragment`, `th:href` |
| `fragments/footer.html` | Reusable footer | `th:fragment` |
| `home.html` | Landing page | `th:replace` (include fragments) |
| `doctors/list.html` | Doctor listings | `th:each`, `th:if`, `th:unless`, `th:text` |
| `doctors/details.html` | Single doctor view | Dynamic data binding |
| `appointments/booking-form.html` | Appointment form | Form handling, `th:action`, dropdowns |
| `appointments/confirmation.html` | Success page | Flash attributes, date formatting |
| `appointments/list.html` | Appointments table | Table with th:each, conditional styling |
| `about.html` | About page | Static content |

**Thymeleaf Concepts Mastered**:
- ✅ `xmlns:th` namespace declaration
- ✅ `th:text` - Replace element text
- ✅ `th:href` - Dynamic URLs with `@{...}`
- ✅ `th:each` - Iteration over collections
- ✅ `th:if` / `th:unless` - Conditional rendering
- ✅ `th:fragment` / `th:replace` - Reusable components
- ✅ `th:action` - Form submission URLs
- ✅ `th:value` - Form field values
- ✅ `${variable}` - Variable expressions (model attributes)
- ✅ `${object.property}` - Property access (calls getters)
- ✅ `#lists.isEmpty()` - Utility methods
- ✅ `#temporals.format()` - Date formatting
- ✅ Flash attributes - Survive redirects
- ✅ Dynamic styling with `th:style`
- ✅ Ternary operators in expressions

**Complete Application Architecture**:

```
Views (Thymeleaf Templates) ← We just completed this!
    ↑ (render data from)
Controllers (@Controller)
    ↓ (call)
Services (@Service)
    ↓ (call)
Repositories (@Repository)
    ↓ (operate on)
Models (Plain Java Objects)
```

**All layers are now complete!** The application is fully functional.

---

### 3.4 Running, Testing & Debugging Guide

Now that we've built the complete application, let's learn how to run, test, and debug it in VS Code.

---

#### 3.4.1 Running the Application

**Method 1: Spring Boot Dashboard (Recommended)**

1. **Open Spring Boot Dashboard**
   - Click the Spring icon in VS Code left sidebar (green leaf)
   
2. **Start Application**
   - Find `appointment-system` in the apps list
   - Click the ▶️ (Play) icon
   - Terminal opens and shows startup logs
   
3. **Wait for Startup**
   - Look for: `"Started AppointmentSystemApplication in X seconds"`
   - Look for: `"Tomcat started on port 8080 (http)"`
   
4. **Open in Browser**
   - Click the 🌐 (Globe) icon in Dashboard
   - Or manually visit: http://localhost:8080

**Method 2: Integrated Terminal**

```powershell
# Navigate to project
cd C:\Users\$env:USERNAME\SpringProjects\appointment-system

# Run with Maven wrapper
.\mvnw spring-boot:run
```

**Method 3: Run Configuration (for debugging)**

1. Press `F5` (Start Debugging)
2. VS Code may prompt to create `launch.json`
3. Select "Java" → "Spring Boot App"
4. Application starts in debug mode

---

#### 3.4.2 Testing the Application

**Manual Testing Workflow**:

1. **Home Page** (http://localhost:8080/)
   - ✅ Header and footer load
   - ✅ Navigation links work
   - ✅ Feature cards displayed

2. **View Doctors** (http://localhost:8080/doctors)
   - ✅ All 6 seed doctors listed
   - ✅ Availability badges correct
   - ✅ Click "View Details" for a doctor

3. **Doctor Details** (http://localhost:8080/doctors/1)
   - ✅ Doctor info displays
   - ✅ "Book Appointment" button visible (if available)

4. **Book Appointment** (http://localhost:8080/appointments/book)
   - ✅ Patient dropdown populated (4 patients)
   - ✅ Doctor dropdown populated (available doctors only)
   - ✅ Date/time picker works
   - Fill form and submit

5. **Confirmation Page**
   - ✅ Success message displays
   - ✅ Appointment details shown
   - ✅ Flash attribute survives redirect

6. **View Appointments** (http://localhost:8080/appointments)
   - ✅ Booked appointment appears in table
   - ✅ Status badge shows "PENDING"
   - ✅ Statistics displayed

7. **Cancel Appointment**
   - ✅ Click "Cancel" button
   - ✅ Confirmation dialog appears
   - ✅ Status changes to "CANCELLED"

**Expected Console Output**:

```
🏥 Initializing Doctor Repository with seed data...
✅ Loaded 6 doctors into repository
🏥 Initializing Patient Repository with seed data...
✅ Loaded 4 patients into repository
✅ NotificationService is ready
✅ DoctorService created with DoctorRepository injected
✅ PatientService created with PatientRepository injected
✅ AppointmentService created with 4 dependencies injected:
   - AppointmentRepository
   - DoctorRepository
   - PatientRepository
   - NotificationService
✅ DoctorController created with DoctorService injected
✅ AppointmentController created with 3 services injected

[Test runners output...]

Tomcat started on port 8080 (http)
Started AppointmentSystemApplication in 4.567 seconds

[User actions logged:]
🏠 Home page requested
👨‍⚕️ Listing all doctors
📅 Showing appointment booking form
📅 Processing appointment booking...
🏥 BOOKING APPOINTMENT...
   ✓ Patient validated: John Smith
   ✓ Doctor validated: Dr. Sarah Johnson
   ✓ Doctor is available
   ✓ No scheduling conflicts
   ✓ Appointment time is valid
   ✓ Appointment saved with ID: 1
📧 EMAIL NOTIFICATION
   To: john.smith@email.com
   Subject: Appointment Confirmed
   ...
✅ APPOINTMENT BOOKED SUCCESSFULLY
```

---

#### 3.4.3 Debugging with VS Code

**Setting Breakpoints**:

1. **Open a Java file** (e.g., `AppointmentController.java`)

2. **Set breakpoint**:
   - Click in the gutter (left of line numbers)
   - Red dot appears
   - Example: Set breakpoint on line in `bookAppointment()` method

3. **Start Debugging**:
   - Press `F5`
   - Or: Run → Start Debugging
   - Or: Click ▶️ in Spring Boot Dashboard with debug option

4. **Trigger Breakpoint**:
   - Perform action in browser (e.g., submit booking form)
   - Execution pauses at breakpoint
   - VS Code switches to Debug view

**Debug View Features**:

```
┌─ VARIABLES
│  ├─ this (AppointmentController)
│  │  ├─ appointmentService
│  │  ├─ doctorService
│  │  └─ patientService
│  ├─ patientId: 1
│  ├─ doctorId: 1
│  └─ reason: "Regular checkup"
│
├─ WATCH (add expressions)
│  └─ doctorService.getDoctorById(doctorId)
│
├─ CALL STACK
│  ├─ AppointmentController.bookAppointment() [breakpoint]
│  ├─ DispatcherServlet.doDispatch()
│  └─ [Spring framework internals...]
│
└─ BREAKPOINTS
   ├─ AppointmentController.java:123 ✅
   └─ AppointmentService.java:87 ⭕
```

**Debug Controls**:

| Button | Shortcut | Action |
|--------|----------|--------|
| Continue | `F5` | Resume execution until next breakpoint |
| Step Over | `F10` | Execute current line, don't enter methods |
| Step Into | `F11` | Enter method calls |
| Step Out | `Shift+F11` | Exit current method |
| Restart | `Ctrl+Shift+F5` | Restart application |
| Stop | `Shift+F5` | Stop debugging |

**Debug Scenario Example**:

**Problem**: Appointment booking fails with "Doctor not available"

**Debugging Steps**:

1. Set breakpoint in `AppointmentService.bookAppointment()` at line:
   ```java
   if (!doctor.isAvailable()) {
       throw new IllegalArgumentException(...);
   }
   ```

2. Submit form in browser

3. Execution pauses at breakpoint

4. **Inspect Variables**:
   - Hover over `doctor.isAvailable()`
   - See value: `false`
   
5. **Check `doctor` object**:
   - Expand in Variables panel
   - See: `available: false`

6. **Root cause found**: Selected an unavailable doctor

7. **Fix**: Update form to only show available doctors (already done in our template!)

---

#### 3.4.4 Hot Reload with DevTools

**What is DevTools?**

Spring Boot DevTools enables **automatic restart** when code changes—no manual restart needed.

**How It Works**:

1. **You edit a Java file**
   - Example: Change a controller method

2. **Save the file** (`Ctrl+S`)

3. **DevTools detects change**
   - Console shows: "Restarting due to changes..."

4. **Application restarts automatically**
   - Faster than full restart (only reloads changed classes)
   - Takes 2-3 seconds

5. **Refresh browser**
   - Changes are live!

**What Triggers Restart**:
- ✅ Java file changes (`.java`)
- ✅ Resource file changes (`.html`, `.properties`)
- ✅ Template changes (Thymeleaf `.html`)
- ❌ Dependency changes (need full restart: `Ctrl+C` then run again)

**DevTools Best Practices**:

**Enable Auto-Save** (if not already):
```json
// settings.json
{
    "files.autoSave": "afterDelay",
    "files.autoSaveDelay": 1000
}
```

**Workflow**:
1. Edit controller → Auto-save → DevTools restarts
2. Refresh browser → See changes
3. Edit template → Auto-save → DevTools restarts
4. Refresh browser → See changes

**LiveReload** (Optional Browser Extension):
- Install LiveReload browser extension
- DevTools automatically refreshes browser
- No manual refresh needed!

---

#### 3.4.5 Common Issues & Solutions

**Issue 1: Port 8080 Already in Use**

**Error**:
```
Web server failed to start. Port 8080 was already in use.
```

**Solution A**: Change port in `application.properties`:
```properties
server.port=8081
```

**Solution B**: Kill process using port 8080:
```powershell
# Find process on port 8080
netstat -ano | findstr :8080

# Kill process (replace PID with actual process ID)
taskkill /PID 12345 /F
```

---

**Issue 2: Whitelabel Error Page (404)**

**Error**: Browser shows "Whitelabel Error Page - 404 Not Found"

**Possible Causes**:

**Cause A**: URL typo
- **Fix**: Check URL matches `@GetMapping` path
- Example: `/doctors` not `/doctor`

**Cause B**: Template not found
- **Fix**: Verify template exists at correct path
- Controller returns `"doctors/list"`
- Template must be at `/templates/doctors/list.html`

**Cause C**: Controller not scanned
- **Fix**: Ensure controller is in scanned package
- Must be under `com.hospital.appointmentsystem.*`

---

**Issue 3: Template Variables Show as ${...}**

**Symptom**: Browser displays `${doctor.name}` literally (not replaced)

**Cause**: Missing Thymeleaf namespace

**Fix**: Add to `<html>` tag:
```html
<html xmlns:th="http://www.thymeleaf.org">
```

---

**Issue 4: Form Submission Doesn't Work**

**Symptom**: Clicking "Submit" does nothing or shows 405 error

**Possible Causes**:

**Cause A**: Missing `method="post"` on form
```html
<!-- WRONG -->
<form th:action="@{/appointments/book}">

<!-- RIGHT -->
<form th:action="@{/appointments/book}" method="post">
```

**Cause B**: `name` attribute doesn't match `@RequestParam`
```html
<!-- Form field -->
<input name="patientId" />

<!-- Controller parameter -->
@RequestParam("patientId") Long patientId  // ✅ Matches
@RequestParam("patient") Long patientId    // ❌ Mismatch
```

**Cause C**: Controller only has `@GetMapping`, no `@PostMapping`
```java
// Need both:
@GetMapping("/book")  // Show form
public String showBookingForm() { }

@PostMapping("/book")  // Process form
public String bookAppointment(@RequestParam ...) { }
```

---

**Issue 5: Bean Not Found Error**

**Error**:
```
UnsatisfiedDependencyException: Error creating bean with name 'appointmentController':
No qualifying bean of type 'AppointmentService'
```

**Cause**: Missing `@Service` annotation on service class

**Fix**:
```java
@Service  // ← Don't forget this!
public class AppointmentService {
    // ...
}
```

---

**Issue 6: NullPointerException in Template**

**Error**: Template fails with NPE when accessing `${model.attribute}`

**Cause**: Controller didn't add attribute to model

**Fix**:
```java
@GetMapping("/doctors")
public String listDoctors(Model model) {
    List<Doctor> doctors = doctorService.getAllDoctors();
    model.addAttribute("doctors", doctors);  // ← Don't forget this!
    return "doctors/list";
}
```

**Template Check**:
```html
<!-- Safe: Check if exists before accessing -->
<div th:if="${doctors}">
    <div th:each="doctor : ${doctors}">
        ...
    </div>
</div>
```

---

#### 3.4.6 Testing with JUnit (Unit Tests)

**Example Test**: Test `AppointmentService.bookAppointment()`

**File**: `src/test/java/com/hospital/appointmentsystem/service/AppointmentServiceTest.java`

```java
package com.hospital.appointmentsystem.service;

import com.hospital.appointmentsystem.model.*;
import com.hospital.appointmentsystem.repository.*;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.Mock;
import org.mockito.MockitoAnnotations;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

/**
 * Unit test for AppointmentService.
 * Demonstrates mocking dependencies with Mockito.
 */
class AppointmentServiceTest {
    
    @Mock
    private AppointmentRepository appointmentRepository;
    
    @Mock
    private DoctorRepository doctorRepository;
    
    @Mock
    private PatientRepository patientRepository;
    
    @Mock
    private NotificationService notificationService;
    
    private AppointmentService appointmentService;
    
    @BeforeEach
    void setUp() {
        MockitoAnnotations.openMocks(this);
        appointmentService = new AppointmentService(
            appointmentRepository, doctorRepository, patientRepository, notificationService
        );
    }
    
    @Test
    void shouldBookAppointmentSuccessfully() {
        // Arrange
        Long patientId = 1L;
        Long doctorId = 1L;
        LocalDateTime appointmentTime = LocalDateTime.now().plusDays(7);
        String reason = "Checkup";
        
        Patient patient = new Patient(patientId, "John", "john@test.com", "1234567890", 
                                      LocalDate.of(1990, 1, 1), "Address");
        Doctor doctor = new Doctor(doctorId, "Dr. Smith", "Cardiology", "MD", 10, true);
        
        when(patientRepository.findById(patientId)).thenReturn(Optional.of(patient));
        when(doctorRepository.findById(doctorId)).thenReturn(Optional.of(doctor));
        when(appointmentRepository.hasDoctorConflict(doctorId, appointmentTime)).thenReturn(false);
        when(appointmentRepository.save(any(Appointment.class))).thenAnswer(i -> {
            Appointment apt = i.getArgument(0);
            return apt.withId(1L);
        });
        
        // Act
        Appointment result = appointmentService.bookAppointment(patientId, doctorId, 
                                                                 appointmentTime, reason);
        
        // Assert
        assertNotNull(result);
        assertEquals(1L, result.getId());
        assertEquals(patient, result.getPatient());
        assertEquals(doctor, result.getDoctor());
        
        verify(appointmentRepository, times(1)).save(any(Appointment.class));
        verify(notificationService, times(1)).sendAppointmentConfirmation(any(Appointment.class));
    }
    
    @Test
    void shouldThrowExceptionWhenDoctorNotAvailable() {
        // Arrange
        Long patientId = 1L;
        Long doctorId = 1L;
        LocalDateTime appointmentTime = LocalDateTime.now().plusDays(7);
        
        Patient patient = new Patient(patientId, "John", "john@test.com", "1234567890", 
                                      LocalDate.of(1990, 1, 1), "Address");
        Doctor doctor = new Doctor(doctorId, "Dr. Smith", "Cardiology", "MD", 10, false); // Not available
        
        when(patientRepository.findById(patientId)).thenReturn(Optional.of(patient));
        when(doctorRepository.findById(doctorId)).thenReturn(Optional.of(doctor));
        
        // Act & Assert
        IllegalArgumentException exception = assertThrows(IllegalArgumentException.class, () -> {
            appointmentService.bookAppointment(patientId, doctorId, appointmentTime, "Reason");
        });
        
        assertTrue(exception.getMessage().contains("not currently available"));
        verify(appointmentRepository, never()).save(any(Appointment.class));
    }
}
```

**Running Tests**:

**Method 1**: VS Code Test Explorer
1. Open Test Explorer (beaker icon in left sidebar)
2. Tests auto-discovered
3. Click ▶️ next to test to run
4. Green ✅ = pass, Red ❌ = fail

**Method 2**: Terminal
```powershell
.\mvnw test
```

**Method 3**: Spring Boot Dashboard
- Right-click on project → "Test"

---

#### 3.4.7 Performance Tips

**Startup Optimization**:

1. **Lazy Initialization** (for faster startup):
```properties
# application.properties
spring.main.lazy-initialization=true
```
Trade-off: Faster startup, but errors discovered at runtime

2. **Exclude DevTools in Production**:
DevTools automatically excluded when packaging JAR:
```powershell
.\mvnw clean package -DskipTests
java -jar target/appointment-system-0.0.1-SNAPSHOT.jar
```

3. **Reduce Logging**:
```properties
logging.level.root=WARN
logging.level.com.hospital=INFO
```

---

#### 3.4.8 Packaging & Deployment

**Build Executable JAR**:

```powershell
# Clean and package
.\mvnw clean package

# JAR created at:
# target/appointment-system-0.0.1-SNAPSHOT.jar
```

**Run JAR**:

```powershell
java -jar target/appointment-system-0.0.1-SNAPSHOT.jar
```

**JAR Contents**:
- Your application classes
- All dependency JARs (embedded)
- Embedded Tomcat server
- Static resources
- Templates

**Single file deployment!** Just copy the JAR to any machine with Java 21+ and run.

---

### 3.4.9 Summary: Development Workflow

**Daily Development Cycle**:

1. **Start Application**
   - Spring Boot Dashboard → Click ▶️
   - Or: `.\mvnw spring-boot:run`

2. **Enable Auto-Save**
   - Files auto-save after 1 second

3. **Make Changes**
   - Edit Java files, templates, CSS
   - DevTools detects changes

4. **Auto-Restart**
   - Application restarts automatically
   - Takes 2-3 seconds

5. **Refresh Browser**
   - See changes immediately

6. **Debug Issues**
   - Set breakpoints with `F5`
   - Inspect variables
   - Step through code

7. **Run Tests**
   - `.\mvnw test`
   - Or use Test Explorer

8. **Commit Changes**
   - Git integration in VS Code
   - Source Control panel (`Ctrl+Shift+G`)

**You now have a complete, production-ready Spring Boot application with all layers implemented and tested!**

---

### 3.5 Spring Boot DevTools - Development Productivity Boost

Spring Boot DevTools provides powerful features that accelerate development by eliminating manual restarts and refreshes. This section shows how to configure and use DevTools effectively in VS Code.

---

#### 3.5.1 What is Spring Boot DevTools?

**DevTools** = Development-time utilities that make coding faster and more productive

**Key Features** (from Spring in Action):
1. ✅ **Automatic application restart** when code changes
2. ✅ **Automatic browser refresh** when browser-destined resources change (templates, CSS, JavaScript)
3. ✅ **Automatic disabling of template caches** (see changes immediately)
4. ✅ **Built-in H2 Console** (if H2 database is in use)

**.NET Equivalent**: 
```
dotnet watch run  # ASP.NET Core hot reload
Browser Sync      # LiveReload for frontend
```

---

#### 3.5.2 Setting Up DevTools in VS Code

**Step 1: Verify DevTools Dependency**

Check your `pom.xml`:

```xml
<dependencies>
    <!-- Other dependencies... -->
    
    <!-- Spring Boot DevTools -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-devtools</artifactId>
        <optional>true</optional>
        <!-- 
            <optional>true</optional> is CRITICAL!
            - DevTools available during development
            - Automatically excluded from production JAR
            - See Section 5, Question 4 for why this matters
        -->
    </dependency>
</dependencies>
```

**If missing**, add it using:

**Method A: VS Code Command Palette**
1. Press `Ctrl+Shift+P`
2. Type: "Spring: Edit Starters"
3. Select "Spring Boot DevTools" (under Developer Tools category)
4. Click "Proceed"

**Method B: Manual Edit**
- Add the XML snippet above to your `pom.xml`
- Right-click `pom.xml` → "Maven" → "Reload Project"

---

**Step 2: Configure Auto-Save in VS Code**

DevTools triggers on **file save**, so enable auto-save:

```json
// File → Preferences → Settings → search "auto save"
// Or edit .vscode/settings.json:

{
    "files.autoSave": "afterDelay",
    "files.autoSaveDelay": 1000,
    
    // Optional: Format on save
    "editor.formatOnSave": true,
    
    // Java-specific settings
    "java.autobuild.enabled": true
}
```

**Why this matters**:
- `afterDelay`: File saves 1 second after you stop typing
- DevTools detects save → Triggers restart
- You see changes in ~2-3 seconds automatically

---

**Step 3: Enable Build on Save**

VS Code must recompile Java files when they change:

1. Open **Extension Pack for Java** settings
2. Ensure these are enabled:
   - ✅ `java.autobuild.enabled`: `true`
   - ✅ `java.compile.nullAnalysis.mode`: `automatic`

**Verify**: When you save a `.java` file, you should see brief "Building..." notification in bottom-right corner.

---

**Step 4: Start Application with DevTools**

**Method A: Spring Boot Dashboard** (Recommended)
1. Click Spring icon (🌱) in left sidebar
2. Find `appointment-system`
3. Click ▶️ (Run)
4. Look for DevTools confirmation in terminal:

```
  .   ____          _            __ _ _
 /\\ / ___'_ __ _ _(_)_ __  __ _ \ \ \ \
( ( )\___ | '_ | '_| | '_ \/ _` | \ \ \ \
 \\/  ___)| |_)| | | | | || (_| |  ) ) ) )
  '  |____| .__|_| |_|_| |_\__, | / / / /
 =========|_|==============|___/=/_/_/_/
 :: Spring Boot ::                (v3.3.0)

INFO  : Starting AppointmentSystemApplication using Java 21
INFO  : No active profile set, falling to 1 default profile: "default"
INFO  : Devtools property defaults active! Set 'spring.devtools.add-properties' to 'false' to disable
                                    ↑
                        ✅ DevTools is ACTIVE!
```

**Method B: Terminal**
```powershell
cd C:\Users\$env:USERNAME\SpringProjects\appointment-system
.\mvnw spring-boot:run
```

---

#### 3.5.3 Feature 1: Automatic Application Restart

**How It Works**:

```
You edit a Java file (e.g., add new controller method)
    ↓
Save file (auto-save or Ctrl+S)
    ↓
VS Code compiles Java file (.class updated)
    ↓
DevTools detects .class file change
    ↓
Application RESTARTS automatically (2-3 seconds)
    ↓
New code is live!
```

---

**Example Walkthrough**:

**Step 1**: Application is running (http://localhost:8080)

**Step 2**: Open `HomeController.java` and add new endpoint:

```java
@Controller
public class HomeController {
    
    @GetMapping("/")
    public String home() {
        return "home";
    }
    
    @GetMapping("/about")
    public String about() {
        return "about";
    }
    
    // ✏️ ADD THIS NEW METHOD:
    @GetMapping("/contact")
    public String contact(Model model) {
        model.addAttribute("email", "info@hospital.com");
        model.addAttribute("phone", "1-800-HOSPITAL");
        return "contact";
    }
}
```

**Step 3**: Save file (`Ctrl+S` or auto-save)

**Step 4**: Watch terminal output:

```
INFO  : Restarting due to 1 class path changed (0 directories, 1 file)
INFO  : Stopped AppointmentSystemApplication in 0.234 seconds
  .   ____          _            __ _ _
[Spring Boot banner again]
INFO  : Started AppointmentSystemApplication in 2.456 seconds (process running for 123.789)
```

**Step 5**: Create template `src/main/resources/templates/contact.html`:

```html
<!DOCTYPE html>
<html xmlns:th="http://www.thymeleaf.org">
<head>
    <title>Contact Us</title>
    <link rel="stylesheet" th:href="@{/css/styles.css}">
</head>
<body>
    <div th:replace="~{fragments/header :: header}"></div>
    
    <div class="container">
        <h2>Contact Us</h2>
        <div class="card">
            <p><strong>Email:</strong> <span th:text="${email}">Email</span></p>
            <p><strong>Phone:</strong> <span th:text="${phone}">Phone</span></p>
        </div>
    </div>
    
    <div th:replace="~{fragments/footer :: footer}"></div>
</body>
</html>
```

**Step 6**: Save template file → DevTools restarts again

**Step 7**: Visit http://localhost:8080/contact in browser

**Result**: New page works immediately! No manual restart needed! 🎉

---

**What Triggers Restart?**

✅ **Triggers Restart**:
- `.java` file changes (controllers, services, repositories)
- `.class` file changes (compiled output)
- `application.properties` changes
- Adding/removing dependencies in `pom.xml` (requires reload)

❌ **Does NOT Trigger Restart**:
- Template changes (`.html`) in `src/main/resources/templates/` → Just refreshes view
- Static resources (`.css`, `.js`) in `src/main/resources/static/` → Just refreshes view
- Comment changes (no bytecode change)

---

**Two-Classloader Strategy**:

DevTools uses two classloaders for fast restarts:

```
┌─────────────────────────────────────┐
│ BASE CLASSLOADER                    │
│ (Spring Framework JARs)             │
│ - Never changes during development  │
│ - Stays loaded                      │
└─────────────────────────────────────┘
            ↓
┌─────────────────────────────────────┐
│ RESTART CLASSLOADER                 │
│ (Your application code)             │
│ - Changes frequently               │
│ - Gets discarded and recreated     │
└─────────────────────────────────────┘
```

**Result**: Restart takes 2-3 seconds instead of full 5-8 second cold start!

**.NET Equivalent**: `dotnet watch` does similar "hot reload" by recompiling changed files.

---

#### 3.5.4 Feature 2: Automatic Browser Refresh (LiveReload)

**What It Does**: Browser automatically refreshes when you change templates, CSS, or JavaScript—no need to press F5!

---

**Step 1: Install LiveReload Browser Extension**

**Chrome/Edge**:
1. Visit: https://chromewebstore.google.com/
2. Search: "LiveReload"
3. Click "Add to Chrome/Edge"

**Firefox**:
1. Visit: https://addons.mozilla.org/
2. Search: "LiveReload"
3. Click "Add to Firefox"

---

**Step 2: Enable LiveReload in Browser**

1. Open your application in browser: http://localhost:8080
2. Click the LiveReload extension icon (circle icon)
3. Icon changes to filled circle (active) ✅
4. Console shows: "LiveReload is connected"

---

**Step 3: Test Automatic Refresh**

**Example A: Edit Template**

Open `src/main/resources/templates/home.html`:

```html
<!-- BEFORE -->
<h2>Welcome to Our Hospital</h2>

<!-- CHANGE TO -->
<h2>Welcome to Our State-of-the-Art Hospital 🏥</h2>
```

**Save file** → **Browser refreshes automatically!** (No manual F5 needed!)

---

**Example B: Edit CSS**

Open `src/main/resources/static/css/styles.css`:

```css
/* Add new style */
.card {
    /* existing styles... */
    
    transition: transform 0.3s ease, box-shadow 0.3s ease;
}

.card:hover {
    transform: translateY(-5px);
    box-shadow: 0 8px 20px rgba(0, 0, 0, 0.15);
}
```

**Save file** → **Browser refreshes** → Cards have hover animation! 🎨

---

**How It Works**:

```
DevTools embeds LiveReload server (port 35729)
    ↓
Browser connects via WebSocket
    ↓
You change template/CSS file
    ↓
DevTools detects change
    ↓
Sends WebSocket message to browser
    ↓
Browser automatically refreshes page
```

**No restart needed for frontend changes!**

---

**What Triggers Browser Refresh?**

✅ **Auto-Refresh**:
- Template files (`*.html` in `templates/`)
- CSS files (`*.css` in `static/css/`)
- JavaScript files (`*.js` in `static/js/`)
- Images (`*.png`, `*.jpg` in `static/images/`)

❌ **Requires Restart** (backend changes):
- Java files (`.java`)
- Configuration files (`application.properties`)

---

**Troubleshooting LiveReload**:

**Problem**: Browser doesn't refresh

**Solution 1**: Check LiveReload extension is active (filled circle icon)

**Solution 2**: Check DevTools is running (look for "Devtools property defaults active!" in startup logs)

**Solution 3**: Check browser console for WebSocket connection:
```
LiveReload connected to ws://localhost:35729/livereload
```

**Solution 4**: Manually refresh once to establish connection, then auto-refresh works

---

#### 3.5.5 Feature 3: Automatic Template Cache Disabling

**The Problem Without DevTools**:

Spring caches Thymeleaf templates for performance in production:

```properties
# Production default (WITHOUT DevTools):
spring.thymeleaf.cache=true
```

**Impact**:
- First request: Template parsed and cached
- Subsequent requests: Use cached template (VERY fast)
- ❌ **Problem**: If you edit template, changes not visible until restart!

---

**DevTools Solution**:

DevTools automatically sets:

```properties
# DevTools override (development):
spring.thymeleaf.cache=false
spring.freemarker.cache=false
spring.mustache.cache=false
```

**Result**: Every request re-parses template → Changes visible immediately!

---

**Testing This Feature**:

**Step 1**: Run application with DevTools

**Step 2**: Open `doctors/list.html`

**Step 3**: Make a visible change:

```html
<!-- BEFORE -->
<h2 th:text="${pageTitle}">Doctors</h2>

<!-- CHANGE TO -->
<h2 style="color: #667eea;" th:text="${pageTitle}">Doctors</h2>
```

**Step 4**: **Just save file** (no restart needed)

**Step 5**: **Refresh browser** (or LiveReload auto-refreshes)

**Result**: Title is now purple! ✅

---

**Without DevTools** (production):
1. Edit template
2. Restart entire application (8 seconds)
3. Refresh browser
4. See change

**With DevTools** (development):
1. Edit template
2. Save file
3. Browser auto-refreshes (instant!)
4. See change

**Time saved**: ~8 seconds per change × 100 changes per day = **13 minutes saved daily!**

---

**Performance Note**:

**Development** (DevTools enabled):
- Template parsing: ~10-30ms per request
- Acceptable for dev (only 1 developer)

**Production** (DevTools disabled, caching enabled):
- Template parsing: 0ms (cached)
- Critical for prod (1000+ requests/sec)

---

#### 3.5.6 Feature 4: Built-in H2 Console

**What is H2?**
- Lightweight in-memory database (like SQLite)
- Commonly used for development/testing
- Data lost on application restart (in-memory mode)

**H2 Console** = Web-based database management interface (like SQL Server Management Studio)

---

**Step 1: Add H2 Dependency**

Edit `pom.xml`:

```xml
<dependencies>
    <!-- Existing dependencies... -->
    
    <!-- H2 Database (in-memory) -->
    <dependency>
        <groupId>com.h2database</groupId>
        <artifactId>h2</artifactId>
        <scope>runtime</scope>
    </dependency>
    
    <!-- Spring Data JPA (for database access) -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-data-jpa</artifactId>
    </dependency>
</dependencies>
```

**Save** → Right-click `pom.xml` → "Maven" → "Reload Project"

---

**Step 2: Configure H2 Console**

Edit `src/main/resources/application.properties`:

```properties
# Existing properties...

# H2 Database Configuration
spring.datasource.url=jdbc:h2:mem:hospitaldb
spring.datasource.driverClassName=org.h2.Driver
spring.datasource.username=sa
spring.datasource.password=

# Enable H2 Console
spring.h2.console.enabled=true
spring.h2.console.path=/h2-console

# JPA Configuration
spring.jpa.database-platform=org.hibernate.dialect.H2Dialect
spring.jpa.hibernate.ddl-auto=create-drop
spring.jpa.show-sql=true
```

---

**Step 3: Start Application**

Run application → Look for log line:

```
INFO  : H2 console available at '/h2-console'. Database available at 'jdbc:h2:mem:hospitaldb'
```

---

**Step 4: Access H2 Console**

1. Open browser: http://localhost:8080/h2-console

2. **Login Screen**:
   ```
   JDBC URL: jdbc:h2:mem:hospitaldb  (must match application.properties!)
   User Name: sa
   Password: (leave empty)
   ```

3. Click **Connect**

---

**Step 5: Explore Database**

**Left Panel**: Shows tables (DOCTOR, PATIENT, APPOINTMENT if you migrate to JPA)

**Right Panel**: SQL editor

**Try Query**:
```sql
SELECT * FROM DOCTOR;
```

Click **Run** → See all doctors in table view

---

**Common H2 Console Use Cases**:

1. **Verify Data Seeding**:
   ```sql
   SELECT COUNT(*) FROM DOCTOR;  -- Should return 6
   SELECT COUNT(*) FROM PATIENT; -- Should return 4
   ```

2. **Debug Repository Queries**:
   ```sql
   SELECT * FROM APPOINTMENT WHERE status = 'PENDING';
   ```

3. **Manually Insert Test Data**:
   ```sql
   INSERT INTO PATIENT (id, name, email, phone, date_of_birth, address) 
   VALUES (99, 'Test Patient', 'test@test.com', '555-1234', '1990-01-01', '123 Test St');
   ```

4. **Check Foreign Keys**:
   ```sql
   SELECT a.id, p.name AS patient_name, d.name AS doctor_name, a.status
   FROM APPOINTMENT a
   JOIN PATIENT p ON a.patient_id = p.id
   JOIN DOCTOR d ON a.doctor_id = d.id;
   ```

---

**Security Note**:

**❌ NEVER enable H2 Console in production!**

```properties
# Production application.properties should have:
spring.h2.console.enabled=false
```

**Why?**: H2 Console allows anyone to execute SQL queries (including `DROP TABLE`, `DELETE FROM`). Only enable in development!

---

#### 3.5.7 DevTools Complete Workflow Example

Let's trace a real development scenario using all DevTools features:

**Scenario**: Add "Cancel Appointment" feature

---

**Step 1: Add Controller Method**

Open `AppointmentController.java`:

```java
@Controller
@RequestMapping("/appointments")
public class AppointmentController {
    
    // Existing methods...
    
    // ✏️ ADD THIS NEW METHOD:
    @PostMapping("/{id}/cancel")
    public String cancelAppointment(
            @PathVariable Long id,
            RedirectAttributes redirectAttributes
    ) {
        System.out.println("🚫 Cancelling appointment: " + id);
        
        try {
            appointmentService.cancelAppointment(id);
            redirectAttributes.addFlashAttribute("successMessage", 
                "Appointment cancelled successfully.");
        } catch (IllegalArgumentException e) {
            redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
        }
        
        return "redirect:/appointments";
    }
}
```

**Save file** → **Watch terminal**:

```
INFO  : Restarting due to 1 class path changed
[Spring restarts in 2.5 seconds]
INFO  : Started AppointmentSystemApplication
```

---

**Step 2: Add Service Method**

Open `AppointmentService.java`:

```java
@Service
public class AppointmentService {
    
    // Existing methods...
    
    // ✏️ ADD THIS NEW METHOD:
    public void cancelAppointment(Long appointmentId) {
        System.out.println("🏥 CANCELLING APPOINTMENT...");
        
        Appointment appointment = appointmentRepository.findById(appointmentId)
            .orElseThrow(() -> new IllegalArgumentException("Appointment not found"));
        
        if (appointment.getStatus() == AppointmentStatus.COMPLETED) {
            throw new IllegalArgumentException("Cannot cancel completed appointment");
        }
        
        if (appointment.getStatus() == AppointmentStatus.CANCELLED) {
            throw new IllegalArgumentException("Appointment already cancelled");
        }
        
        Appointment cancelled = appointment.withStatus(AppointmentStatus.CANCELLED);
        appointmentRepository.save(cancelled);
        
        notificationService.sendCancellationNotification(cancelled);
        
        System.out.println("✅ APPOINTMENT CANCELLED");
    }
}
```

**Save file** → **DevTools restarts again** (2.3 seconds)

---

**Step 3: Update Template**

Open `templates/appointments/list.html`:

Find the cancel button section and update:

```html
<!-- EXISTING CODE: -->
<td>
    <form th:if="${apt.status.name() == 'PENDING' or apt.status.name() == 'CONFIRMED'}" 
          th:action="@{/appointments/{id}/cancel(id=${apt.id})}" 
          method="post" 
          style="display: inline;"
          onsubmit="return confirm('Are you sure you want to cancel this appointment?');">
        <button type="submit" 
                style="background: #f56565; color: white; border: none; 
                       padding: 8px 15px; border-radius: 5px; cursor: pointer;">
            Cancel
        </button>
    </form>
</td>
```

**Save file** → **No restart** (just template change) → **Browser auto-refreshes** (LiveReload)

---

**Step 4: Test in Browser**

1. Navigate to: http://localhost:8080/appointments
2. Click "Cancel" button on a pending appointment
3. Confirm dialog appears
4. Click OK
5. **Page refreshes** → Status changes to "CANCELLED" → Success message shows

---

**Step 5: Verify in H2 Console**

1. Open: http://localhost:8080/h2-console
2. Run query:
   ```sql
   SELECT id, status FROM APPOINTMENT WHERE id = 1;
   ```
3. See status = 'CANCELLED'

---

**Total Time**: ~5 minutes from idea to working feature!

**Without DevTools**: Would take ~15 minutes (manual restarts, browser refreshes, no H2 console)

---

#### 3.5.8 DevTools Configuration Options

Customize DevTools behavior in `application.properties`:

```properties
# Restart Configuration
spring.devtools.restart.enabled=true                    # Enable/disable restart
spring.devtools.restart.exclude=static/**,templates/**  # Don't restart for these changes
spring.devtools.restart.poll-interval=1s                # Check for changes every 1 second
spring.devtools.restart.quiet-period=400ms              # Wait 400ms after change before restart

# LiveReload Configuration
spring.devtools.livereload.enabled=true                 # Enable/disable LiveReload
spring.devtools.livereload.port=35729                   # LiveReload server port

# Remote DevTools (for remote debugging - dev only!)
spring.devtools.remote.secret=mysecret                  # Enable remote connection
# ⚠️ NEVER use in production!

# Disable Property Defaults (keep caches enabled even with DevTools)
spring.devtools.add-properties=false
```

---

#### 3.5.9 DevTools Keyboard Shortcuts in VS Code

**Trigger Manual Restart**:
- `Ctrl+Shift+F5` (Windows/Linux)
- `Cmd+Shift+F5` (Mac)

**Stop Application**:
- `Shift+F5` or click ⏹️ in Debug toolbar

**Restart Application**:
- `Ctrl+Shift+F5` or click 🔄 in Debug toolbar

**Build Project** (triggers DevTools restart):
- `Ctrl+Shift+B` → Select "Maven: Build"

---

#### 3.5.10 Troubleshooting DevTools

**Problem 1: Application Doesn't Restart on Changes**

**Symptoms**: Edit Java file, save, nothing happens

**Solutions**:

✅ **Check DevTools is in pom.xml**:
```bash
mvn dependency:tree | findstr devtools
# Should show: spring-boot-devtools
```

✅ **Check auto-save is enabled**:
```json
// settings.json
"files.autoSave": "afterDelay"
```

✅ **Check Java auto-build is enabled**:
```json
"java.autobuild.enabled": true
```

✅ **Manually trigger build**:
- `Ctrl+Shift+B` → "Maven: Build"

✅ **Check startup logs**:
```
# Should see:
INFO  : Devtools property defaults active!
```

---

**Problem 2: LiveReload Not Working**

**Symptoms**: Browser doesn't refresh when changing templates

**Solutions**:

✅ **Install browser extension** (Chrome/Firefox LiveReload)

✅ **Click extension icon** to activate (filled circle = active)

✅ **Check WebSocket connection** (browser console):
```javascript
// Should see:
LiveReload connected to ws://localhost:35729/livereload
```

✅ **Check port 35729 is not blocked** by firewall

✅ **Try manual refresh once** (F5) to establish connection

---

**Problem 3: Templates Still Cached**

**Symptoms**: Edit template, refresh browser, don't see changes

**Solutions**:

✅ **Check DevTools is active** in logs:
```
Devtools property defaults active!
```

✅ **Check template cache is disabled**:
```properties
# Should be automatically set by DevTools:
spring.thymeleaf.cache=false
```

✅ **Hard refresh** browser (Ctrl+Shift+R or Ctrl+F5)

✅ **Clear browser cache** (Ctrl+Shift+Delete)

---

**Problem 4: Too Many Restarts**

**Symptoms**: Application restarts constantly, even when not editing

**Cause**: File watcher detecting unintended changes (IDE metadata, logs, etc.)

**Solution**: Exclude directories from restart trigger:

```properties
# application.properties
spring.devtools.restart.exclude=static/**,templates/**,logs/**,.vscode/**
```

---

**Problem 5: H2 Console Not Accessible**

**Symptoms**: http://localhost:8080/h2-console shows 404

**Solutions**:

✅ **Check H2 is in pom.xml**:
```xml
<dependency>
    <groupId>com.h2database</groupId>
    <artifactId>h2</artifactId>
</dependency>
```

✅ **Check H2 console is enabled**:
```properties
spring.h2.console.enabled=true
```

✅ **Check startup logs**:
```
INFO  : H2 console available at '/h2-console'
```

✅ **Try default path**: http://localhost:8080/h2-console (not /h2)

---

#### 3.5.11 DevTools Best Practices

**DO** ✅:
- Use `<optional>true</optional>` in pom.xml (auto-excluded from production JAR)
- Enable auto-save in VS Code
- Install LiveReload browser extension
- Use H2 Console for quick database inspection
- Commit `.devtools` settings to Git (team consistency)

**DON'T** ❌:
- Deploy DevTools to production (performance/security issues - see Section 5, Q4)
- Rely on DevTools for production debugging (use proper monitoring tools)
- Disable auto-build (breaks DevTools restart)
- Edit files too fast (wait for restart to complete)
- Use remote DevTools without strong authentication

---

#### 3.5.12 DevTools vs VS Code Extensions

**Spring Boot DevTools**:
- ✅ Restarts application when Java code changes
- ✅ Disables template caching
- ✅ LiveReload for browser refresh
- ✅ H2 Console integration
- ✅ Works with any IDE

**VS Code Extensions** (complementary tools):
- ✅ **Spring Boot Dashboard**: Start/stop apps, manage profiles
- ✅ **Language Support for Java**: Code completion, refactoring
- ✅ **Debugger for Java**: Breakpoints, step through code
- ✅ **Spring Initializr Java Support**: Create projects

**Best Result**: Use DevTools + VS Code extensions together! They complement each other.

---

#### 3.5.13 Summary: DevTools Impact on Productivity

**Typical Development Cycle Without DevTools**:

```
1. Edit Java file               →  30 seconds
2. Stop application             →  2 seconds
3. Restart application          →  8 seconds
4. Edit template file           →  20 seconds
5. Refresh browser              →  1 second
6. Open database tool           →  10 seconds
7. Run SQL query                →  5 seconds

TOTAL PER ITERATION: ~76 seconds
10 iterations per hour: ~13 minutes of waiting
40 hours per week: ~520 minutes (8.7 hours!) wasted
```

**With DevTools**:

```
1. Edit Java file               →  30 seconds
2. Auto-restart                 →  2 seconds (automatic!)
3. Edit template file           →  20 seconds
4. Auto-refresh browser         →  0 seconds (LiveReload!)
5. Open H2 Console (embedded)   →  2 seconds
6. Run SQL query                →  5 seconds

TOTAL PER ITERATION: ~59 seconds
10 iterations per hour: ~10 minutes of waiting
40 hours per week: ~400 minutes (6.7 hours) wasted

SAVINGS: 2 hours per week! 🎉
```

---

**Key Takeaways**:

1. ✅ DevTools saves ~25% of development time through automation
2. ✅ LiveReload eliminates manual browser refreshes
3. ✅ Fast restarts (~2-3s) vs full restarts (~8s)
4. ✅ H2 Console provides instant database visibility
5. ✅ Template cache disabling shows changes immediately
6. ⚠️ Always use `<optional>true</optional>` to exclude from production
7. ⚠️ Configure auto-save in VS Code for best experience

**DevTools is essential for productive Spring Boot development in VS Code!**

---

## Section 4: Internal View - Spring Boot Execution Flow

This section visualizes what happens internally when Spring Boot starts up and processes HTTP requests. Understanding these internals helps debug issues and appreciate Spring's architecture.

---

### 4.1 Complete Application Lifecycle: Startup → Request Processing → Response

The following Mermaid sequence diagram shows the complete journey from JVM startup to rendering HTML in the browser. This traces a real appointment booking request through every layer.

```mermaid
sequenceDiagram
    autonumber
    
    participant User as 👤 Browser
    participant JVM as ☕ JVM
    participant Main as 📝 main() Method
    participant SpringApp as 🌱 SpringApplication
    participant Context as 🗄️ ApplicationContext<br/>(IoC Container)
    participant Scanner as 🔍 ComponentScanner
    participant Tomcat as 🌐 Embedded Tomcat
    participant Dispatcher as 🚦 DispatcherServlet
    participant HandlerMapping as 🗺️ HandlerMapping
    participant Controller as 🎮 AppointmentController
    participant Service as 💼 AppointmentService
    participant Repo as 📦 AppointmentRepository
    participant ViewResolver as 👁️ ViewResolver
    participant Thymeleaf as 📄 ThymeleafEngine
    
    %% ========================================
    %% PHASE 1: JVM STARTUP & APPLICATION CONTEXT CREATION
    %% ========================================
    
    Note over JVM,SpringApp: 🚀 PHASE 1: Application Startup
    
    User->>JVM: java -jar appointment-system.jar
    activate JVM
    JVM->>Main: Load AppointmentSystemApplication class
    activate Main
    Main->>SpringApp: SpringApplication.run(AppointmentSystemApplication.class, args)
    activate SpringApp
    
    Note over SpringApp: Creates Spring Application<br/>Reads @SpringBootApplication
    
    SpringApp->>Context: Create ApplicationContext (Bean Factory)
    activate Context
    
    Note over Context: ApplicationContext is the IoC Container<br/>Manages all beans and their lifecycle
    
    Context->>Scanner: Trigger component scanning
    activate Scanner
    
    Note over Scanner: Scans com.hospital.appointmentsystem.*<br/>Looking for @Component, @Service,<br/>@Repository, @Controller
    
    Scanner->>Scanner: Find @Repository classes<br/>(InMemoryDoctorRepository,<br/>InMemoryPatientRepository,<br/>InMemoryAppointmentRepository)
    
    Scanner->>Scanner: Find @Service classes<br/>(NotificationService, DoctorService,<br/>PatientService, AppointmentService)
    
    Scanner->>Scanner: Find @Controller classes<br/>(HomeController, DoctorController,<br/>AppointmentController)
    
    Scanner-->>Context: Return component metadata
    deactivate Scanner
    
    %% ========================================
    %% PHASE 2: BEAN INSTANTIATION & DEPENDENCY INJECTION
    %% ========================================
    
    Note over Context,Repo: 🏗️ PHASE 2: Bean Creation & DI
    
    Context->>Repo: Create InMemoryDoctorRepository bean
    activate Repo
    Repo->>Repo: Constructor executes
    Repo->>Repo: @PostConstruct init() runs<br/>Loads 6 seed doctors
    Note over Repo: Bean is now singleton<br/>Stored in container
    Repo-->>Context: Bean ready ✅
    deactivate Repo
    
    Context->>Repo: Create InMemoryPatientRepository bean
    activate Repo
    Repo->>Repo: @PostConstruct init()<br/>Loads 4 seed patients
    Repo-->>Context: Bean ready ✅
    deactivate Repo
    
    Context->>Repo: Create InMemoryAppointmentRepository bean
    activate Repo
    Repo->>Repo: Constructor executes
    Repo-->>Context: Bean ready ✅
    deactivate Repo
    
    Context->>Service: Create NotificationService bean
    activate Service
    Note over Service: No dependencies - simple instantiation
    Service-->>Context: Bean ready ✅
    deactivate Service
    
    Context->>Service: Create DoctorService bean
    activate Service
    Note over Service: Constructor requires DoctorRepository
    Context->>Context: Resolve dependency:<br/>Fetch DoctorRepository bean
    Context->>Service: Inject DoctorRepository via constructor
    Service->>Service: Constructor executes<br/>DI complete!
    Service-->>Context: Bean ready ✅
    deactivate Service
    
    Context->>Service: Create PatientService bean
    activate Service
    Context->>Context: Resolve PatientRepository dependency
    Context->>Service: Inject PatientRepository
    Service-->>Context: Bean ready ✅
    deactivate Service
    
    Context->>Service: Create AppointmentService bean
    activate Service
    Note over Service: Constructor requires 4 dependencies!<br/>AppointmentRepository,<br/>DoctorRepository, PatientRepository,<br/>NotificationService
    Context->>Context: Resolve all 4 dependencies<br/>(fetch from container)
    Context->>Service: Inject all 4 dependencies via constructor
    Service->>Service: Complex DI complete!
    Service-->>Context: Bean ready ✅
    deactivate Service
    
    Context->>Controller: Create HomeController bean
    activate Controller
    Note over Controller: No dependencies - simple
    Controller-->>Context: Bean ready ✅
    deactivate Controller
    
    Context->>Controller: Create DoctorController bean
    activate Controller
    Context->>Context: Resolve DoctorService dependency
    Context->>Controller: Inject DoctorService
    Controller-->>Context: Bean ready ✅
    deactivate Controller
    
    Context->>Controller: Create AppointmentController bean
    activate Controller
    Note over Controller: Constructor requires 3 services:<br/>AppointmentService, DoctorService,<br/>PatientService
    Context->>Context: Resolve 3 service dependencies
    Context->>Controller: Inject all 3 services
    Controller-->>Context: Bean ready ✅
    deactivate Controller
    
    Note over Context: 🎉 All beans created and wired!<br/>Dependency graph resolved:<br/>Controller → Service → Repository
    
    %% ========================================
    %% PHASE 3: EMBEDDED TOMCAT STARTUP
    %% ========================================
    
    Note over SpringApp,Tomcat: 🌐 PHASE 3: Web Server Startup
    
    SpringApp->>Tomcat: Start embedded Tomcat server
    activate Tomcat
    Tomcat->>Tomcat: Initialize on port 8080
    Tomcat->>Dispatcher: Register DispatcherServlet
    activate Dispatcher
    Note over Dispatcher: Front Controller pattern<br/>All HTTP requests go through here
    Dispatcher-->>Tomcat: Ready to handle requests
    Tomcat-->>SpringApp: Server started successfully
    
    SpringApp-->>Main: Application started!
    Main-->>JVM: Startup complete ✅
    
    Note over JVM,Thymeleaf: 🎬 Application is now running...<br/>Waiting for HTTP requests
    
    %% ========================================
    %% PHASE 4: HTTP REQUEST PROCESSING
    %% ========================================
    
    Note over User,Thymeleaf: 📥 PHASE 4: Processing HTTP Request<br/>(User books appointment)
    
    User->>Tomcat: POST /appointments/book<br/>patientId=1&doctorId=1&<br/>appointmentDateTime=2025-12-30T10:00&<br/>reason=Checkup
    
    Tomcat->>Dispatcher: Forward HTTP request
    Note over Dispatcher: DispatcherServlet analyzes request:<br/>Method: POST, Path: /appointments/book
    
    Dispatcher->>HandlerMapping: Find handler for POST /appointments/book
    activate HandlerMapping
    Note over HandlerMapping: Scans @RequestMapping annotations<br/>Finds AppointmentController.bookAppointment()
    HandlerMapping-->>Dispatcher: Handler: AppointmentController.bookAppointment()
    deactivate HandlerMapping
    
    Dispatcher->>Controller: Call bookAppointment(<br/>patientId=1, doctorId=1,<br/>appointmentDateTime, reason)
    Note over Controller: @RequestParam extracts form fields<br/>from HTTP request
    
    Controller->>Service: appointmentService.bookAppointment(<br/>1L, 1L, dateTime, "Checkup")
    Note over Service: Business logic layer<br/>Orchestrates multiple repositories
    
    Service->>Repo: patientRepository.findById(1L)
    activate Repo
    Repo-->>Service: Optional[Patient{id=1, name="John Smith"}]
    deactivate Repo
    
    Service->>Repo: doctorRepository.findById(1L)
    activate Repo
    Repo-->>Service: Optional[Doctor{id=1, name="Dr. Sarah Johnson"}]
    deactivate Repo
    
    Service->>Service: Validate: Doctor is available? ✅<br/>Check scheduling conflicts? ✅<br/>Appointment time in future? ✅
    
    Service->>Repo: appointmentRepository.save(appointment)
    activate Repo
    Note over Repo: Saves to ConcurrentHashMap<br/>(in-memory storage)
    Repo->>Repo: Generate ID with AtomicLong
    Repo-->>Service: Appointment{id=1, status=PENDING}
    deactivate Repo
    
    Service->>Service: notificationService.sendAppointmentConfirmation()
    Note over Service: Logs email/SMS notification<br/>(simulated)
    
    Service-->>Controller: Return Appointment object
    
    Note over Controller: POST-REDIRECT-GET pattern!<br/>Prevents duplicate submissions
    
    Controller->>Controller: redirectAttributes.addFlashAttribute(<br/>"successMessage", "Appointment booked!")
    Controller->>Controller: redirectAttributes.addFlashAttribute(<br/>"appointment", appointment)
    
    Controller-->>Dispatcher: Return "redirect:/appointments/confirmation"
    
    Dispatcher->>User: HTTP 302 Redirect<br/>Location: /appointments/confirmation
    deactivate Dispatcher
    deactivate Tomcat
    
    %% ========================================
    %% PHASE 5: REDIRECT PROCESSING (GET REQUEST)
    %% ========================================
    
    Note over User,Thymeleaf: 🔄 PHASE 5: Handle Redirect (GET)
    
    User->>Tomcat: GET /appointments/confirmation
    activate Tomcat
    Tomcat->>Dispatcher: Forward GET request
    activate Dispatcher
    
    Dispatcher->>HandlerMapping: Find handler for GET /appointments/confirmation
    activate HandlerMapping
    HandlerMapping-->>Dispatcher: AppointmentController.showConfirmation()
    deactivate HandlerMapping
    
    Dispatcher->>Controller: Call showConfirmation(Model model)
    activate Controller
    
    Note over Controller: Flash attributes automatically<br/>added to model by Spring<br/>(available for this request only)
    
    Controller-->>Dispatcher: Return "appointments/confirmation"<br/>(logical view name)
    deactivate Controller
    
    %% ========================================
    %% PHASE 6: VIEW RESOLUTION & RENDERING
    %% ========================================
    
    Note over Dispatcher,Thymeleaf: 🎨 PHASE 6: View Rendering
    
    Dispatcher->>ViewResolver: Resolve view "appointments/confirmation"
    activate ViewResolver
    Note over ViewResolver: ThymeleafViewResolver<br/>Prefix: /templates/<br/>Suffix: .html
    ViewResolver->>ViewResolver: Build path:<br/>/templates/appointments/confirmation.html
    ViewResolver-->>Dispatcher: Return ThymeleafView object
    deactivate ViewResolver
    
    Dispatcher->>Thymeleaf: Render view with model data
    activate Thymeleaf
    Note over Thymeleaf: Model contains:<br/>- successMessage<br/>- appointment object
    
    Thymeleaf->>Thymeleaf: Load template file:<br/>appointments/confirmation.html
    
    Thymeleaf->>Thymeleaf: Process th:if="${successMessage}"<br/>→ Condition true, include block
    
    Thymeleaf->>Thymeleaf: Process th:text="${appointment.id}"<br/>→ Replace with "1"
    
    Thymeleaf->>Thymeleaf: Process th:text="${appointment.patient.name}"<br/>→ Call appointment.getPatient().getName()<br/>→ Replace with "John Smith"
    
    Thymeleaf->>Thymeleaf: Process th:text="${appointment.doctor.name}"<br/>→ Replace with "Dr. Sarah Johnson"
    
    Thymeleaf->>Thymeleaf: Process ${#temporals.format(...)}<br/>→ Format date to "Tuesday, December 30, 2025 at 10:00 AM"
    
    Thymeleaf->>Thymeleaf: Process fragments:<br/>th:replace="~{fragments/header :: header}"
    
    Thymeleaf->>Thymeleaf: Generate final HTML<br/>(all ${...} replaced with actual data)
    
    Thymeleaf-->>Dispatcher: Return complete HTML string
    deactivate Thymeleaf
    
    Dispatcher-->>Tomcat: HTTP 200 OK + HTML body
    deactivate Dispatcher
    Tomcat-->>User: Deliver HTML response
    deactivate Tomcat
    
    Note over User: Browser renders confirmation page<br/>✅ Success message displayed<br/>📅 Appointment details shown
    
    deactivate JVM
    deactivate Main
    deactivate SpringApp
    deactivate Context
```

---

### 4.2 Key Internal Concepts Explained

#### 4.2.1 ApplicationContext (IoC Container)

**What is it?**
- The "heart" of Spring Framework
- Centralized registry of all beans (objects managed by Spring)
- Responsible for creating, wiring, and managing bean lifecycle
- Implements Inversion of Control (IoC) and Dependency Injection (DI)

**Bean Storage**:
```
ApplicationContext (in-memory map)
├── "inMemoryDoctorRepository" → InMemoryDoctorRepository instance
├── "doctorService" → DoctorService instance
├── "appointmentController" → AppointmentController instance
└── [50+ other Spring internal beans...]
```

**Singleton Scope**: By default, beans are singletons (one instance per container):
- ✅ Same `DoctorService` instance used by both `DoctorController` and `AppointmentController`
- ✅ Thread-safe (Spring ensures this)
- ✅ Memory efficient (one instance for entire application)

**.NET Equivalent**: 
```csharp
// ASP.NET Core DI Container
services.AddSingleton<IDoctorRepository, InMemoryDoctorRepository>();
services.AddScoped<IDoctorService, DoctorService>();
```

---

#### 4.2.2 Component Scanning

**How does Spring find your beans?**

1. **@SpringBootApplication** triggers scanning:
   ```java
   @SpringBootApplication  // Includes @ComponentScan
   public class AppointmentSystemApplication {
       public static void main(String[] args) {
           SpringApplication.run(AppointmentSystemApplication.class, args);
       }
   }
   ```

2. **Default scan package**: Same package and sub-packages as main class
   - Scans: `com.hospital.appointmentsystem.*`
   - Finds: `@Component`, `@Service`, `@Repository`, `@Controller`

3. **Registration**: Each found class registered as bean definition in ApplicationContext

**Component Scan Results**:
```
📂 com.hospital.appointmentsystem
   📂 model       → [No scanning - no annotations]
   📂 repository  → ✅ 3 @Repository classes found
   📂 service     → ✅ 4 @Service classes found
   📂 controller  → ✅ 3 @Controller classes found
```

---

#### 4.2.3 Dependency Resolution Order

Spring resolves dependencies using **topological sort** (graph algorithm):

**Dependency Graph**:
```
AppointmentController
    ↓ requires
AppointmentService
    ↓ requires
AppointmentRepository  (no dependencies)
DoctorRepository       (no dependencies)
PatientRepository      (no dependencies)
NotificationService    (no dependencies)
```

**Creation Order** (bottom-up):
1. Create leaf nodes first (no dependencies): Repositories, NotificationService
2. Create middle layer (depends on repositories): Services
3. Create top layer (depends on services): Controllers

**Circular Dependency Detection**:
If ServiceA → ServiceB → ServiceA, Spring throws `BeanCurrentlyInCreationException` at startup.

---

#### 4.2.4 DispatcherServlet (Front Controller)

**Role**: Central entry point for all HTTP requests

**Request Flow**:
```
HTTP Request
    ↓
Embedded Tomcat (port 8080)
    ↓
DispatcherServlet
    ↓
┌─────────────────────────────────────┐
│ 1. Parse request (method, path, params) │
│ 2. Find handler (controller method) │
│ 3. Invoke handler                   │
│ 4. Process return value             │
│ 5. Resolve view (if needed)         │
│ 6. Render response                  │
└─────────────────────────────────────┘
    ↓
HTTP Response
```

**HandlerMapping**: Maps URLs to controller methods:
```java
// HandlerMapping internal registry:
[GET /]                 → HomeController.home()
[GET /doctors]          → DoctorController.listDoctors()
[GET /doctors/{id}]     → DoctorController.getDoctorDetails()
[POST /appointments/book] → AppointmentController.bookAppointment()
```

**.NET Equivalent**: ASP.NET Core Middleware Pipeline + Routing

---

#### 4.2.5 ViewResolver & Thymeleaf Integration

**ThymeleafViewResolver Configuration** (automatic in Spring Boot):
```properties
spring.thymeleaf.prefix=classpath:/templates/
spring.thymeleaf.suffix=.html
spring.thymeleaf.mode=HTML
spring.thymeleaf.cache=false  # DevTools disables in dev
```

**View Resolution Process**:

Controller returns `"appointments/confirmation"` (logical view name)
    ↓
ViewResolver adds prefix/suffix
    ↓
Physical path: `classpath:/templates/appointments/confirmation.html`
    ↓
ThymeleafEngine loads and processes template
    ↓
Replaces `${...}` with model data
    ↓
Generates final HTML string
    ↓
Sent to browser

**Model → Template Data Binding**:
```java
// Controller
model.addAttribute("appointment", appointment);

// Template (Thymeleaf)
<p th:text="${appointment.patient.name}">Name</p>

// Thymeleaf calls:
appointment.getPatient().getName()

// Result:
<p>John Smith</p>
```

---

#### 4.2.6 POST-REDIRECT-GET Pattern

**Problem**: If user refreshes after POST, form resubmits (duplicate booking!)

**Solution**: Redirect after POST

**Flow**:
```
1. User submits form
   POST /appointments/book
   
2. Controller processes
   - Saves appointment
   - Adds flash attributes
   
3. Controller returns redirect
   "redirect:/appointments/confirmation"
   
4. Browser receives 302
   Automatically sends GET request
   
5. GET /appointments/confirmation
   - Flash attributes available in model
   - Renders confirmation page
   
6. User refreshes page
   - Only refreshes GET request
   - No duplicate submission! ✅
```

**Flash Attributes**: Survive ONE redirect, then discarded
```java
// Stored in session temporarily
redirectAttributes.addFlashAttribute("message", "Success!");

// After redirect, automatically added to model
// User never sees in URL
// Perfect for one-time messages
```

---

#### 4.2.7 Bean Lifecycle Hooks

Spring provides hooks to execute code during bean lifecycle:

**@PostConstruct**: Runs after dependency injection complete
```java
@Repository
public class InMemoryDoctorRepository {
    private final Map<Long, Doctor> storage = new ConcurrentHashMap<>();
    
    @PostConstruct  // ← Runs after constructor, before bean is ready
    public void init() {
        // Load seed data
        System.out.println("Initializing repository...");
        // Perfect place for setup logic
    }
}
```

**Lifecycle Phases**:
```
1. Constructor called
   ↓
2. Dependencies injected (setters or constructor params)
   ↓
3. @PostConstruct method called  ← Custom initialization here
   ↓
4. Bean is ready for use
   ↓
[Application runs...]
   ↓
5. @PreDestroy method called (before shutdown)
   ↓
6. Bean destroyed
```

---

#### 4.2.8 Thread Safety in Singleton Beans

**Question**: If beans are singletons, how do they handle concurrent requests?

**Answer**: Controllers/Services are **stateless**

**Safe Singleton** (our code):
```java
@Controller
public class DoctorController {
    private final DoctorService doctorService;  // ← Final, set once
    
    // No mutable state!
    // Each request gets its own Model object
    // Thread-safe ✅
}
```

**Unsafe Singleton** (DON'T DO THIS):
```java
@Controller
public class BadController {
    private int requestCount = 0;  // ❌ Shared mutable state!
    
    @GetMapping("/page")
    public String page() {
        requestCount++;  // ❌ Race condition!
        // Two concurrent requests can corrupt this counter
    }
}
```

**Repositories with ConcurrentHashMap**:
```java
@Repository
public class InMemoryDoctorRepository {
    // ConcurrentHashMap is thread-safe for concurrent reads/writes
    private final Map<Long, Doctor> storage = new ConcurrentHashMap<>();
    private final AtomicLong idGenerator = new AtomicLong(1);  // Thread-safe counter
    
    public Doctor save(Doctor doctor) {
        Long id = idGenerator.getAndIncrement();  // Atomic operation ✅
        storage.put(id, doctor);  // Thread-safe ✅
        return doctor.withId(id);
    }
}
```

---

#### 4.2.9 Performance: How Fast is This?

**Startup Time**: ~3-5 seconds
- JVM initialization: ~1 second
- ApplicationContext creation: ~1 second
- Component scanning: ~0.5 seconds
- Bean instantiation: ~0.5 seconds
- Tomcat startup: ~1 second

**Request Processing Time**: ~10-50ms
- DispatcherServlet routing: <1ms
- Controller execution: <5ms
- Service layer logic: 5-10ms
- Repository access (in-memory): <1ms
- Thymeleaf rendering: 10-30ms

**Optimization**:
- Beans are singletons (created once, reused millions of times)
- Thymeleaf templates are compiled and cached
- No database latency (in-memory storage)

**Scaling**:
- Tomcat thread pool: 200 threads by default
- Each thread handles one request at a time
- With proper stateless design, can handle 1000+ requests/sec

---

### 4.3 Comparing Spring to .NET Core

| Aspect | Spring Boot | ASP.NET Core |
|--------|------------|--------------|
| **IoC Container** | ApplicationContext | IServiceProvider |
| **Bean Registration** | @Component, @Service | services.AddScoped<T>() |
| **Front Controller** | DispatcherServlet | Middleware Pipeline + Routing |
| **Dependency Injection** | Constructor injection | Constructor injection |
| **Template Engine** | Thymeleaf | Razor Views |
| **View Resolution** | ViewResolver | ViewEngine |
| **Configuration** | application.properties | appsettings.json |
| **Web Server** | Embedded Tomcat | Kestrel |
| **Hot Reload** | DevTools | dotnet watch |

**Both frameworks share the same core principles**: DI, MVC, separation of concerns, stateless components.

---

### 4.4 Debugging Spring Internals

**Enable Debug Logging**:
```properties
# application.properties
logging.level.org.springframework.web=DEBUG
logging.level.org.springframework.beans=DEBUG
```

**Startup Logs Show**:
- Component scan results
- Bean creation order
- Dependency resolution
- Auto-configuration decisions

**Request Logs Show**:
- DispatcherServlet routing decisions
- Handler method invoked
- View resolution process
- Model attributes

**Example Debug Output**:
```
DEBUG o.s.web.servlet.DispatcherServlet : POST "/appointments/book"
DEBUG o.s.w.s.m.m.a.RequestMappingHandlerMapping : Mapped to AppointmentController.bookAppointment()
DEBUG o.s.web.servlet.view.RedirectView : Redirecting to '/appointments/confirmation'
DEBUG o.s.web.servlet.DispatcherServlet : GET "/appointments/confirmation"
DEBUG o.s.w.s.v.ThymeleafViewResolver : Resolved view 'appointments/confirmation.html'
```

---

**You now understand the complete internal execution flow of Spring Boot from JVM startup to HTML rendering!** 🎉

This knowledge helps with:
- ✅ Debugging startup issues (bean creation failures)
- ✅ Understanding performance characteristics
- ✅ Troubleshooting request routing problems
- ✅ Appreciating Spring's architecture design
- ✅ Making informed design decisions

---

## Section 5: Socratic Drill - Senior Java Engineer Interview Questions

This section contains scenario-based questions that test deep understanding of Spring Framework internals. These are typical questions asked in senior Java/Spring developer interviews.

---

### Question 1: Multiple Bean Candidates

**Scenario**: You have the following code structure:

```java
public interface NotificationService {
    void sendNotification(String message);
}

@Service
public class EmailNotificationService implements NotificationService {
    public void sendNotification(String message) {
        System.out.println("Sending email: " + message);
    }
}

@Service
public class SmsNotificationService implements NotificationService {
    public void sendNotification(String message) {
        System.out.println("Sending SMS: " + message);
    }
}

@Service
public class AppointmentService {
    private final NotificationService notificationService;
    
    public AppointmentService(NotificationService notificationService) {
        this.notificationService = notificationService;
    }
}
```

**Question**: What happens when Spring tries to create `AppointmentService`? How would you resolve this issue? Provide at least 3 different solutions with code examples.

---

**Answer**:

**What Happens**: Spring throws `NoUniqueBeanDefinitionException` at startup:

```
Error creating bean with name 'appointmentService':
No qualifying bean of type 'NotificationService' available:
expected single matching bean but found 2: emailNotificationService, smsNotificationService
```

**Why**: `AppointmentService` constructor requires one `NotificationService`, but Spring finds two beans implementing this interface. Spring cannot decide which one to inject (ambiguous dependency).

**Solution 1: Use @Primary** (Designate one as default)

```java
@Service
@Primary  // ← This bean is preferred when multiple candidates exist
public class EmailNotificationService implements NotificationService {
    public void sendNotification(String message) {
        System.out.println("Sending email: " + message);
    }
}

@Service
public class SmsNotificationService implements NotificationService {
    public void sendNotification(String message) {
        System.out.println("Sending SMS: " + message);
    }
}

// AppointmentService constructor remains unchanged
// Spring will inject EmailNotificationService (the @Primary one)
```

**.NET Equivalent**:
```csharp
// Register primary implementation first
services.AddScoped<INotificationService, EmailNotificationService>();
// This one is "shadowed" by the first registration
services.AddScoped<INotificationService, SmsNotificationService>();
```

---

**Solution 2: Use @Qualifier** (Explicitly specify which bean)

```java
@Service("emailNotification")  // ← Explicit bean name
public class EmailNotificationService implements NotificationService {
    public void sendNotification(String message) {
        System.out.println("Sending email: " + message);
    }
}

@Service("smsNotification")
public class SmsNotificationService implements NotificationService {
    public void sendNotification(String message) {
        System.out.println("Sending SMS: " + message);
    }
}

@Service
public class AppointmentService {
    private final NotificationService notificationService;
    
    // Use @Qualifier to specify which bean by name
    public AppointmentService(@Qualifier("emailNotification") NotificationService notificationService) {
        this.notificationService = notificationService;
        System.out.println("✅ AppointmentService using: " + notificationService.getClass().getSimpleName());
    }
}
```

**How it works**: `@Qualifier("emailNotification")` tells Spring "inject the bean named 'emailNotification'", resolving the ambiguity.

---

**Solution 3: Inject All Implementations** (Use List or Map)

```java
@Service
public class AppointmentService {
    private final List<NotificationService> notificationServices;
    
    // Spring injects ALL beans implementing NotificationService
    public AppointmentService(List<NotificationService> notificationServices) {
        this.notificationServices = notificationServices;
        System.out.println("✅ Injected " + notificationServices.size() + " notification services");
    }
    
    public void notifyPatient(Appointment appointment) {
        // Send notification via all channels
        for (NotificationService service : notificationServices) {
            service.sendNotification("Appointment confirmed: " + appointment.getId());
        }
    }
}
```

**Alternative: Inject as Map** (bean name as key):

```java
@Service
public class AppointmentService {
    private final Map<String, NotificationService> notificationServices;
    
    // Key = bean name, Value = bean instance
    public AppointmentService(Map<String, NotificationService> notificationServices) {
        this.notificationServices = notificationServices;
        // Map contains:
        // "emailNotificationService" -> EmailNotificationService instance
        // "smsNotificationService" -> SmsNotificationService instance
    }
    
    public void sendEmail(String message) {
        notificationServices.get("emailNotificationService").sendNotification(message);
    }
    
    public void sendSms(String message) {
        notificationServices.get("smsNotificationService").sendNotification(message);
    }
}
```

---

**Solution 4: Use @Profile** (Different beans for different environments)

```java
@Service
@Profile("production")  // ← Only active when profile is "production"
public class EmailNotificationService implements NotificationService {
    public void sendNotification(String message) {
        // Real email sending logic
    }
}

@Service
@Profile("development")  // ← Only active in "development" profile
public class MockNotificationService implements NotificationService {
    public void sendNotification(String message) {
        System.out.println("[MOCK] Would send: " + message);
    }
}
```

**Activation**:
```properties
# application-dev.properties
spring.profiles.active=development

# application-prod.properties
spring.profiles.active=production
```

Only one bean is active based on the profile, so no ambiguity!

---

**Best Practice**: Use `@Primary` for default implementation + `@Qualifier` when you need specific ones. Avoid using concrete class types in constructors (defeats polymorphism).

---

### Question 2: ViewResolver Deep Dive

**Question**: A controller method returns the String `"doctors/list"`. Trace the complete journey from this return statement to the final HTML rendered in the user's browser. Explain what happens at each step, including:
- What components are involved?
- How is the physical template file located?
- How is model data merged with the template?
- What if the template file doesn't exist?

---

**Answer**:

**Complete Journey (13 Steps)**:

**Step 1: Controller Execution Completes**

```java
@Controller
public class DoctorController {
    @GetMapping("/doctors")
    public String listDoctors(Model model) {
        List<Doctor> doctors = doctorService.getAllDoctors();
        model.addAttribute("doctors", doctors);
        return "doctors/list";  // ← Controller returns logical view name
    }
}
```

Controller returns: `"doctors/list"` (logical view name, NOT a file path)

---

**Step 2: DispatcherServlet Receives Return Value**

```java
// Pseudo-code of what happens inside DispatcherServlet:
String viewName = controller.listDoctors(model);  // "doctors/list"
// Now need to convert this logical name to actual HTML
```

DispatcherServlet recognizes this is a **view name** (not a redirect or special keyword like "forward:").

---

**Step 3: Check for Special Prefixes**

DispatcherServlet checks if the view name has special prefixes:

| Prefix | Behavior |
|--------|----------|
| `redirect:` | Send HTTP 302 redirect to browser |
| `forward:` | Server-side forward to another URL |
| (none) | Normal view resolution |

Our case: `"doctors/list"` has no prefix → Proceed to view resolution.

---

**Step 4: View Resolution - Find ViewResolver**

DispatcherServlet asks the **ViewResolver** chain to resolve the view.

Spring Boot auto-configures `ThymeleafViewResolver` with these defaults:

```properties
spring.thymeleaf.prefix=classpath:/templates/
spring.thymeleaf.suffix=.html
spring.thymeleaf.mode=HTML
spring.thymeleaf.encoding=UTF-8
spring.thymeleaf.cache=false  # in dev mode (DevTools)
```

---

**Step 5: ThymeleafViewResolver Constructs File Path**

```java
// Inside ThymeleafViewResolver (pseudo-code):
String viewName = "doctors/list";
String prefix = "classpath:/templates/";
String suffix = ".html";

String templatePath = prefix + viewName + suffix;
// Result: "classpath:/templates/doctors/list.html"
```

**Translation**:
- `classpath:/templates/` → `src/main/resources/templates/`
- Final physical path: `src/main/resources/templates/doctors/list.html`

---

**Step 6: Check Template Existence**

ThymeleafViewResolver checks if the template file exists:

```java
if (!templateExists(templatePath)) {
    throw new TemplateNotFoundException("doctors/list.html");
    // Results in 404 error or Whitelabel Error Page
}
```

**What happens if template doesn't exist?**
1. Spring logs: `Template not found: doctors/list.html`
2. Returns HTTP 404 or Whitelabel Error Page
3. Browser shows: "There was an unexpected error (type=Not Found, status=404)"

**Common mistake**: Controller returns `"doctors/list"` but file is at `templates/doctor/list.html` (singular vs plural).

---

**Step 7: Create ThymeleafView Object**

ViewResolver creates a `ThymeleafView` instance:

```java
ThymeleafView view = new ThymeleafView("doctors/list");
view.setTemplateEngine(templateEngine);
return view;  // Return to DispatcherServlet
```

---

**Step 8: DispatcherServlet Invokes View Rendering**

```java
// DispatcherServlet calls:
view.render(model, request, response);
```

Parameters:
- `model`: Contains all attributes (`doctors` list in our case)
- `request`: HttpServletRequest (current HTTP request)
- `response`: HttpServletResponse (where HTML will be written)

---

**Step 9: ThymeleafEngine Loads Template File**

```java
// Inside ThymeleafEngine:
String templateContent = loadTemplate("doctors/list.html");
// Reads file from classpath into memory

// Template content (simplified):
/*
<html xmlns:th="http://www.thymeleaf.org">
<body>
    <div th:each="doctor : ${doctors}">
        <h3 th:text="${doctor.name}">Name</h3>
    </div>
</body>
</html>
*/
```

---

**Step 10: Template Parsing & Processing**

ThymeleafEngine processes Thymeleaf-specific syntax:

**Processing `th:each="doctor : ${doctors}"`**:
```java
// Thymeleaf extracts model attribute:
List<Doctor> doctors = (List<Doctor>) model.getAttribute("doctors");

// Iterates and generates HTML for each doctor:
for (Doctor doctor : doctors) {
    // Process inner template with 'doctor' variable in context
}
```

**Processing `th:text="${doctor.name}"`**:
```java
// Thymeleaf uses reflection to call getter:
String name = doctor.getName();  // Calls Doctor.getName() method

// Replaces tag content:
// <h3 th:text="${doctor.name}">Name</h3>
// becomes:
// <h3>Dr. Sarah Johnson</h3>
```

**Processing `th:href="@{/doctors/{id}(id=${doctor.id})}"`**:
```java
// Constructs context-relative URL:
String contextPath = request.getContextPath();  // Usually ""
Long id = doctor.getId();  // 1
String url = contextPath + "/doctors/" + id;  // "/doctors/1"

// Replaces:
// <a th:href="@{/doctors/{id}(id=${doctor.id})}">View</a>
// becomes:
// <a href="/doctors/1">View</a>
```

---

**Step 11: Fragment Processing**

If template has `th:replace="~{fragments/header :: header}"`:

```java
// Thymeleaf:
1. Locates fragment file: templates/fragments/header.html
2. Finds fragment definition: th:fragment="header"
3. Extracts fragment content
4. Replaces th:replace element with fragment content
```

---

**Step 12: Generate Final HTML**

After all processing, Thymeleaf has a complete HTML string:

```html
<!DOCTYPE html>
<html>
<head>
    <title>Doctors</title>
</head>
<body>
    <header>
        <h1>Hospital System</h1>
        <nav>
            <a href="/">Home</a>
            <a href="/doctors">Doctors</a>
        </nav>
    </header>
    
    <div>
        <h3>Dr. Sarah Johnson</h3>
        <p>Cardiology</p>
    </div>
    <div>
        <h3>Dr. Michael Chen</h3>
        <p>Neurology</p>
    </div>
    <!-- ... more doctors ... -->
    
    <footer>© 2025 Hospital</footer>
</body>
</html>
```

All `th:*` attributes are removed, all `${...}` expressions replaced with actual data.

---

**Step 13: Write to HTTP Response**

```java
// ThymeleafView writes HTML to response:
response.setContentType("text/html; charset=UTF-8");
PrintWriter writer = response.getWriter();
writer.write(finalHtml);
writer.flush();
```

DispatcherServlet sends response to Tomcat → Tomcat sends to browser → Browser renders HTML.

---

**Complete Flow Diagram**:

```
Controller returns "doctors/list"
    ↓
DispatcherServlet receives String
    ↓
Check for special prefixes (redirect:, forward:)
    ↓ (none found)
ViewResolver chain consulted
    ↓
ThymeleafViewResolver active
    ↓
Construct path: classpath:/templates/doctors/list.html
    ↓
Check template exists (yes ✅)
    ↓
Create ThymeleafView object
    ↓
Invoke view.render(model, request, response)
    ↓
ThymeleafEngine loads template file
    ↓
Parse template (identify th:* attributes)
    ↓
Process th:each (iterate collections)
    ↓
Process th:text (replace with model data)
    ↓
Process th:href (generate URLs)
    ↓
Process th:if/unless (conditionals)
    ↓
Process th:replace (fragments)
    ↓
Generate final HTML string (no th:* attributes)
    ↓
Write to HttpServletResponse
    ↓
Tomcat sends HTTP response to browser
    ↓
Browser receives HTML and renders
```

---

**Performance Note**: 
- In production (`spring.thymeleaf.cache=true`), templates are parsed once and cached
- Subsequent requests reuse cached template → Very fast (no file I/O or parsing)
- Model data is still merged dynamically for each request

---

**.NET Equivalent**:

```csharp
// Controller
return View("DoctorList", doctors);
    ↓
// ASP.NET Core locates Razor view:
// Views/Doctor/DoctorList.cshtml
    ↓
// Razor engine processes @Model, @foreach, @if
    ↓
// Generates HTML and writes to response
```

Same concept, different template engine (Razor vs Thymeleaf).

---

### Question 3: Circular Dependencies

**Question**: Explain what happens if you create the following circular dependency:

```java
@Service
public class DoctorService {
    private final AppointmentService appointmentService;
    
    public DoctorService(AppointmentService appointmentService) {
        this.appointmentService = appointmentService;
    }
}

@Service
public class AppointmentService {
    private final DoctorService doctorService;
    
    public AppointmentService(DoctorService doctorService) {
        this.doctorService = doctorService;
    }
}
```

What error occurs? Why does Spring detect this at startup? How would you fix it? What is the `@Lazy` workaround and when should/shouldn't you use it?

---

**Answer**:

**Error Thrown**:

```
***************************
APPLICATION FAILED TO START
***************************

Description:

The dependencies of some of the beans in the application context form a cycle:

┌─────┐
|  doctorService defined in file [DoctorService.class]
↑     ↓
|  appointmentService defined in file [AppointmentService.class]
└─────┘


Action:

Relying upon circular references is discouraged and they are prohibited by default.
Update your application to remove the dependency cycle between beans.
As a last resort, it may be possible to break the cycle automatically by setting 
spring.main.allow-circular-references to true.
```

---

**Why Spring Detects This at Startup**:

1. **Bean Creation Order**:
   ```
   ApplicationContext needs to create DoctorService:
       ↓
   DoctorService constructor requires AppointmentService
       ↓
   ApplicationContext tries to create AppointmentService:
       ↓
   AppointmentService constructor requires DoctorService
       ↓
   DoctorService is ALREADY being created (not ready yet!)
       ↓
   ❌ Circular dependency detected!
   ```

2. **Constructor Injection Makes This Impossible**:
   - You cannot create DoctorService without AppointmentService
   - You cannot create AppointmentService without DoctorService
   - Chicken-and-egg problem!

3. **Spring's Protection**: Fails fast at startup to prevent runtime errors

---

**Solution 1: Refactor Design (BEST APPROACH)**

Circular dependencies indicate **poor design**. Fix the architecture:

**Option A: Extract Common Logic to New Service**

```java
// New service that both depend on
@Service
public class NotificationService {
    public void notifyDoctor(Doctor doctor, Appointment appointment) {
        System.out.println("Notifying " + doctor.getName() + " about appointment " + appointment.getId());
    }
}

@Service
public class DoctorService {
    private final NotificationService notificationService;
    
    public DoctorService(NotificationService notificationService) {
        this.notificationService = notificationService;
    }
}

@Service
public class AppointmentService {
    private final DoctorService doctorService;
    private final NotificationService notificationService;
    
    public AppointmentService(DoctorService doctorService, NotificationService notificationService) {
        this.doctorService = doctorService;
        this.notificationService = notificationService;
    }
}
```

Now the dependency graph is linear: `AppointmentService → DoctorService → NotificationService` ✅

---

**Option B: Use Events (Decoupling)**

```java
// Doctor availability changed event
public class DoctorAvailabilityChangedEvent {
    private final Long doctorId;
    private final boolean available;
    
    // constructor, getters
}

@Service
public class DoctorService {
    private final ApplicationEventPublisher eventPublisher;
    
    public DoctorService(ApplicationEventPublisher eventPublisher) {
        this.eventPublisher = eventPublisher;
    }
    
    public void setDoctorAvailability(Long doctorId, boolean available) {
        // Update doctor
        // Publish event instead of calling AppointmentService directly
        eventPublisher.publishEvent(new DoctorAvailabilityChangedEvent(doctorId, available));
    }
}

@Service
public class AppointmentService {
    private final DoctorService doctorService;
    
    public AppointmentService(DoctorService doctorService) {
        this.doctorService = doctorService;
    }
    
    // Listen for event
    @EventListener
    public void onDoctorAvailabilityChanged(DoctorAvailabilityChangedEvent event) {
        // Cancel appointments for unavailable doctor
        System.out.println("Doctor " + event.getDoctorId() + " availability changed");
    }
}
```

**Benefits**:
- No circular dependency (DoctorService doesn't depend on AppointmentService)
- Loose coupling (publisher doesn't know about subscribers)
- Easy to add more listeners without modifying DoctorService

---

**Solution 2: Use @Lazy (WORKAROUND, NOT RECOMMENDED)**

```java
@Service
public class DoctorService {
    private final AppointmentService appointmentService;
    
    public DoctorService(@Lazy AppointmentService appointmentService) {
        this.appointmentService = appointmentService;
        // @Lazy creates a proxy placeholder
        // Real bean injected later when first accessed
    }
}

@Service
public class AppointmentService {
    private final DoctorService doctorService;
    
    public AppointmentService(DoctorService doctorService) {
        this.doctorService = doctorService;
    }
}
```

**How @Lazy Works**:

1. Spring creates `AppointmentService` first
2. For `DoctorService`, Spring injects a **proxy** of `AppointmentService` (not the real bean)
3. `DoctorService` is created successfully
4. When `DoctorService` actually calls a method on `appointmentService`, the proxy fetches the real bean

**Bean Creation Order with @Lazy**:
```
1. Create AppointmentService
   - Requires DoctorService (not created yet, but @Lazy breaks cycle)
   
2. Create DoctorService
   - Inject proxy of AppointmentService ✅
   
3. When appointmentService.someMethod() is called:
   - Proxy resolves to real AppointmentService bean
```

---

**When to Use @Lazy** (Rare Cases):

✅ **Acceptable**:
- Performance optimization (delay expensive bean creation until needed)
- Optional dependencies (may never be used)

❌ **Not Acceptable**:
- Working around circular dependencies (redesign instead!)
- Hiding architectural problems

---

**Solution 3: Setter Injection (ALSO NOT RECOMMENDED)**

```java
@Service
public class DoctorService {
    private AppointmentService appointmentService;
    
    // No constructor dependency!
    
    @Autowired  // Setter injection happens after construction
    public void setAppointmentService(AppointmentService appointmentService) {
        this.appointmentService = appointmentService;
    }
}
```

**Why this "works"**:
- Spring creates both beans with default constructors (no dependencies)
- After construction, Spring calls setters to inject dependencies
- Cycle is broken because objects exist before wiring

**Why this is BAD**:
- Mutable dependencies (not `final`)
- Can't guarantee dependencies are set before use
- Obscures the circular dependency problem (still bad design!)
- Can lead to `NullPointerException` if method called before setter

---

**Solution 4: Enable Circular References (SPRING BOOT 2.6+ DISCOURAGES THIS)**

```properties
# application.properties
spring.main.allow-circular-references=true
```

Spring will allow circular dependencies using setter injection internally.

**DON'T DO THIS**: It's a band-aid, not a solution. Fix the design instead.

---

**Real-World Example of Good Design**:

**Bad** (Circular):
```
OrderService ←→ InventoryService
```

**Good** (Layered):
```
OrderService → InventoryService → ProductRepository
              ↓
          NotificationService
```

Or with events:
```
OrderService → InventoryService
     ↓ (publishes OrderCreatedEvent)
NotificationService (listens to event)
```

---

**Key Takeaway**: Circular dependencies are a **code smell**. They indicate tight coupling and poor separation of concerns. Refactor your design rather than using workarounds.

---

### Question 4: DevTools in Production

**Question**: A Spring Boot application is deployed to production and experiences severe performance issues and frequent restarts. Investigation reveals that Spring Boot DevTools is included in the production JAR. Explain:
1. How could DevTools end up in production?
2. What specific problems does DevTools cause in production?
3. How do you properly prevent DevTools from being included in production builds?
4. How would you verify DevTools is NOT in your production JAR?

---

**Answer**:

**1. How DevTools Ends Up in Production**:

**Problem**: Developer adds DevTools to `pom.xml`:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-devtools</artifactId>
    <!-- ❌ Missing <scope>runtime</scope> or <optional>true</optional> -->
</dependency>
```

**Without proper configuration**, DevTools is packaged into the production JAR when running:
```bash
mvn clean package
```

---

**2. Problems DevTools Causes in Production**:

**Problem A: Automatic Restarts**

DevTools monitors classpath for changes and auto-restarts the application:

```
Production scenario:
    ↓
Server logs are rotated (new log file created)
    ↓
DevTools detects "file change" in classpath
    ↓
❌ Application restarts unexpectedly!
    ↓
Active HTTP requests fail
    ↓
User sessions lost
    ↓
Downtime
```

**Problem B: Performance Degradation**

```java
// DevTools uses RestartClassLoader (slower than normal classloader)
// Monitoring overhead:
- File system watcher threads running
- Change detection polling
- Memory overhead for dual classloaders
```

Result: ~15-30% performance degradation

---

**Problem C: Security Risk**

DevTools enables remote debugging by default (if configured):

```properties
# If these properties exist in production:
spring.devtools.remote.secret=mysecret  # ❌ Remote access enabled!
```

Attackers could connect to your production app and trigger restarts or access internals.

---

**Problem D: Memory Leaks**

DevTools uses two classloaders (base + restart):
- Base classloader: Spring dependencies (don't change)
- Restart classloader: Your application classes (change frequently)

In production, this dual-classloader system can cause:
- Memory leaks (old classloaders not garbage collected)
- `OutOfMemoryError: Metaspace`

---

**Problem E: Incorrect Behavior**

DevTools disables template caching:

```properties
# DevTools sets:
spring.thymeleaf.cache=false
spring.freemarker.cache=false
```

In production:
- Every request re-parses templates (massive performance hit!)
- CPU usage spikes
- Response times increase from 50ms to 500ms+

---

**3. How to Properly Exclude DevTools from Production**:

**Solution A: Use `<optional>true</optional>` (RECOMMENDED)**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-devtools</artifactId>
    <optional>true</optional>  <!-- ✅ Not included in dependent projects or JARs -->
</dependency>
```

**How it works**:
- When packaging JAR: `mvn clean package` **excludes** optional dependencies
- DevTools is available during development (`mvn spring-boot:run`)
- DevTools is NOT in production JAR

---

**Solution B: Use Maven Profiles**

```xml
<profiles>
    <profile>
        <id>dev</id>
        <activation>
            <activeByDefault>true</activeByDefault>
        </activation>
        <dependencies>
            <dependency>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-devtools</artifactId>
            </dependency>
        </dependencies>
    </profile>
    
    <profile>
        <id>prod</id>
        <!-- No DevTools dependency -->
    </profile>
</profiles>
```

**Usage**:
```bash
# Development (includes DevTools)
mvn spring-boot:run

# Production build (excludes DevTools)
mvn clean package -Pprod
```

---

**Solution C: Gradle Configuration**

```gradle
dependencies {
    developmentOnly("org.springframework.boot:spring-boot-devtools")
    // developmentOnly = NOT included in production JAR
}
```

---

**Solution D: Runtime Detection (Fallback)**

Even if DevTools is in the JAR, it auto-disables when:
- Packaged as JAR (not running from exploded classes)
- `spring.devtools.restart.enabled=false` in application.properties

But **don't rely on this**—better to exclude entirely.

---

**4. How to Verify DevTools is NOT in Production JAR**:

**Method 1: Inspect JAR Contents**

```bash
# Extract JAR contents
jar -tf target/appointment-system-0.0.1-SNAPSHOT.jar | grep devtools

# If DevTools is present, you'll see:
BOOT-INF/lib/spring-boot-devtools-3.3.0.jar  # ❌ BAD!

# If properly excluded, grep returns nothing ✅
```

**Method 2: Check Dependency Tree**

```bash
mvn dependency:tree | grep devtools

# Should output nothing in production builds ✅
```

**Method 3: Check JAR Size**

```bash
# With DevTools: ~40-45 MB
# Without DevTools: ~35-40 MB (smaller)

ls -lh target/*.jar
```

---

**Method 4: Runtime Check**

Start the production JAR and check logs:

```bash
java -jar target/appointment-system-0.0.1-SNAPSHOT.jar

# Look for this line in startup logs:
# ❌ BAD: "DevTools property defaults active! ..."
# ✅ GOOD: No mention of DevTools
```

---

**Method 5: Programmatic Check**

```java
@Component
public class StartupValidator implements ApplicationRunner {
    
    @Override
    public void run(ApplicationArguments args) throws Exception {
        // Check if DevTools is on classpath
        try {
            Class.forName("org.springframework.boot.devtools.restart.RestartScope");
            System.err.println("⚠️ WARNING: DevTools detected in production!");
            // Could throw exception to prevent startup
        } catch (ClassNotFoundException e) {
            System.out.println("✅ DevTools not present (good for production)");
        }
    }
}
```

---

**Best Practice Checklist**:

- ✅ Add `<optional>true</optional>` to DevTools dependency
- ✅ Use Maven profiles (dev vs prod)
- ✅ Add `mvn verify` to CI/CD pipeline (fails if DevTools is packaged)
- ✅ Inspect JAR before deployment
- ✅ Monitor application startup logs for DevTools warnings
- ✅ Add automated tests that check for DevTools in production builds

---

**Real-World Incident Example**:

```
Company X deployed Spring Boot app to AWS
    ↓
DevTools was accidentally included
    ↓
Every log rotation triggered restart
    ↓
Application restarted 40 times per day
    ↓
Users experienced frequent disconnects
    ↓
Investigation found: DevTools in production JAR
    ↓
Fixed by adding <optional>true</optional>
    ↓
Restarts stopped, performance improved 25%
```

---

### Question 5: Field Injection vs Constructor Injection

**Question**: Compare the following three dependency injection approaches. For each, explain the pros/cons, testability implications, and when (if ever) you should use it:

**Approach 1: Field Injection**
```java
@Controller
public class DoctorController {
    @Autowired
    private DoctorService doctorService;
}
```

**Approach 2: Constructor Injection**
```java
@Controller
public class DoctorController {
    private final DoctorService doctorService;
    
    public DoctorController(DoctorService doctorService) {
        this.doctorService = doctorService;
    }
}
```

**Approach 3: Setter Injection**
```java
@Controller
public class DoctorController {
    private DoctorService doctorService;
    
    @Autowired
    public void setDoctorService(DoctorService doctorService) {
        this.doctorService = doctorService;
    }
}
```

---

**Answer**:

### Approach 1: Field Injection (❌ NOT RECOMMENDED)

```java
@Controller
public class DoctorController {
    @Autowired
    private DoctorService doctorService;  // ❌ Spring uses reflection to inject
}
```

**How it works**:
- Spring uses reflection to access private field
- Sets field value after object construction
- Breaks Java encapsulation

---

**Pros**:
- ✅ Less boilerplate code (no constructor)
- ✅ Looks "clean" (fewer lines)

**Cons**:
- ❌ **Not testable without Spring**: Can't inject mock in unit tests
- ❌ **Mutable**: Field is not `final` (can be changed later)
- ❌ **NullPointerException risk**: Field is null if used before Spring injects
- ❌ **Hidden dependencies**: Not clear from constructor what dependencies exist
- ❌ **Violates single responsibility**: Too easy to add many dependencies (god class)
- ❌ **Breaks encapsulation**: Requires reflection to inject private field

---

**Testability Problem**:

```java
// Unit test WITHOUT Spring (plain JUnit)
@Test
void testListDoctors() {
    // How do you inject the mock? Can't!
    DoctorController controller = new DoctorController();
    // controller.doctorService is null!
    
    DoctorService mockService = mock(DoctorService.class);
    // Can't set private field without reflection ❌
    
    controller.listDoctors(model);  // NullPointerException!
}
```

**Workaround** (ugly):
```java
@Test
void testListDoctors() throws Exception {
    DoctorController controller = new DoctorController();
    
    // Use reflection to inject (yuck!)
    Field field = DoctorController.class.getDeclaredField("doctorService");
    field.setAccessible(true);  // Break encapsulation
    field.set(controller, mockService);
    
    // Now it works, but this is terrible!
}
```

---

**When to use**: **NEVER** in new code. Only acceptable in legacy code you can't refactor.

---

### Approach 2: Constructor Injection (✅ RECOMMENDED)

```java
@Controller
public class DoctorController {
    private final DoctorService doctorService;  // ✅ Immutable (final)
    
    // ✅ No @Autowired needed (implicit as of Spring 4.3)
    public DoctorController(DoctorService doctorService) {
        this.doctorService = doctorService;
    }
}
```

**How it works**:
- Spring calls constructor with resolved dependencies
- Field is set via constructor parameter (normal Java)
- No reflection needed

---

**Pros**:
- ✅ **Immutable**: Field is `final` (cannot be changed after construction)
- ✅ **Testable**: Easy to create instance in unit tests
- ✅ **Explicit dependencies**: Constructor signature shows all dependencies
- ✅ **Prevents circular dependencies**: Constructor cycle fails at compile time
- ✅ **Prevents incomplete objects**: Can't create instance without dependencies
- ✅ **No @Autowired needed**: Spring 4.3+ auto-detects single constructor
- ✅ **Follows standard Java practice**: No framework-specific annotations

---

**Testability**:

```java
// Unit test WITHOUT Spring (fast!)
@Test
void testListDoctors() {
    // Create mock
    DoctorService mockService = mock(DoctorService.class);
    when(mockService.getAllDoctors()).thenReturn(List.of(doctor1, doctor2));
    
    // Inject via constructor (plain Java!)
    DoctorController controller = new DoctorController(mockService);
    
    // Test
    String viewName = controller.listDoctors(model);
    
    assertEquals("doctors/list", viewName);
    verify(mockService).getAllDoctors();
}
```

**Clean, fast, no Spring needed!**

---

**Prevents "God Classes"**:

```java
// If you add too many dependencies, it becomes obvious:
public class BadController {
    public BadController(
        ServiceA a, 
        ServiceB b, 
        ServiceC c, 
        ServiceD d, 
        ServiceE e, 
        ServiceF f, 
        ServiceG g
    ) {
        // 7 dependencies! This class does too much! ❌
        // Constructor makes this obvious → Encourages refactoring
    }
}
```

With field injection, you might not notice the problem until you have 20 dependencies!

---

**When to use**: **ALWAYS** for required dependencies.

---

### Approach 3: Setter Injection (⚠️ USE SPARINGLY)

```java
@Controller
public class DoctorController {
    private DoctorService doctorService;  // ⚠️ Not final (mutable)
    
    @Autowired(required = false)  // Optional dependency
    public void setDoctorService(DoctorService doctorService) {
        this.doctorService = doctorService;
    }
}
```

**How it works**:
- Spring calls setter method after construction
- Dependency is optional (can be null)

---

**Pros**:
- ✅ **Optional dependencies**: Can set `required = false`
- ✅ **Reconfigurable**: Can change dependency at runtime (rare need)
- ✅ **Testable**: Can inject via setter in tests

**Cons**:
- ❌ **Mutable**: Field is not `final`
- ❌ **Can be null**: NullPointerException risk if not injected
- ❌ **Obscures required vs optional**: Not clear from constructor

---

**When to use**: 
- ✅ **Optional dependencies** that have defaults:
  ```java
  @Service
  public class EmailService {
      private TemplateEngine templateEngine = new DefaultTemplateEngine();  // Default
      
      @Autowired(required = false)
      public void setTemplateEngine(TemplateEngine templateEngine) {
          this.templateEngine = templateEngine;  // Override if available
      }
  }
  ```

- ❌ **Don't use for required dependencies** (use constructor instead)

---

### Comparison Table

| Aspect | Field Injection | Constructor Injection | Setter Injection |
|--------|----------------|----------------------|------------------|
| **Immutability** | ❌ No (not final) | ✅ Yes (final) | ❌ No (not final) |
| **Testability** | ❌ Hard (needs reflection) | ✅ Easy (plain Java) | ✅ Easy (via setter) |
| **Null Safety** | ❌ Can be null | ✅ Never null | ❌ Can be null |
| **Circular Dependency Detection** | ⚠️ Runtime | ✅ Compile time | ⚠️ Runtime |
| **Required Dependencies** | ❌ Not obvious | ✅ Obvious | ❌ Not obvious |
| **Spring Context Needed for Tests** | ✅ Yes | ❌ No | ❌ No |
| **Code Verbosity** | ✅ Low | ⚠️ Medium | ⚠️ Medium |
| **Optional Dependencies** | ❌ No | ❌ No | ✅ Yes |
| **Best Practice** | ❌ Avoid | ✅ Use | ⚠️ Rare cases only |

---

### Modern Best Practice (Spring Recommendation)

**Use constructor injection for everything**:

```java
@Controller
public class AppointmentController {
    private final AppointmentService appointmentService;
    private final DoctorService doctorService;
    private final PatientService patientService;
    
    // Single constructor, no @Autowired needed
    public AppointmentController(
        AppointmentService appointmentService,
        DoctorService doctorService,
        PatientService patientService
    ) {
        this.appointmentService = appointmentService;
        this.doctorService = doctorService;
        this.patientService = patientService;
    }
}
```

**Benefits**:
- Immutable (thread-safe)
- Testable (no Spring needed)
- Explicit (all dependencies visible)
- Standard Java (no magic)

---

**.NET Comparison**:

```csharp
// ASP.NET Core also recommends constructor injection:
public class DoctorController : Controller
{
    private readonly IDoctorService _doctorService;  // readonly = final
    
    public DoctorController(IDoctorService doctorService)
    {
        _doctorService = doctorService;
    }
}
```

Same principle: **constructor injection is best practice** in both ecosystems.

---

## Summary: Interview Questions Key Takeaways

1. **Multiple Bean Candidates**: Use `@Primary` or `@Qualifier` to resolve ambiguity; inject `List<T>` for all beans
2. **ViewResolver Journey**: Logical name → ViewResolver → Physical path → Thymeleaf processing → HTML output
3. **Circular Dependencies**: Indicate poor design; refactor with events or new services; avoid `@Lazy` workarounds
4. **DevTools in Production**: Causes restarts, performance issues, security risks; always mark `<optional>true</optional>`
5. **Injection Methods**: Constructor injection is best (immutable, testable); field injection is worst (hard to test, mutable)

**Common Thread**: Spring Boot promotes **best practices** (immutability, testability, explicit dependencies) and **fails fast** (startup failures for circular deps, bean conflicts) to prevent runtime issues.

---

## 🎉 Tutorial Complete!

You've completed a comprehensive Spring Boot 3 tutorial covering:

✅ **Section 1**: Blueprint with .NET mappings (22 concepts)  
✅ **Section 2**: Foundational concepts with checkpoint questions  
✅ **Section 3**: Complete implementation (Model → Repository → Service → Controller → View + Testing)  
✅ **Section 4**: Internal execution flow with detailed Mermaid diagram  
✅ **Section 5**: Senior-level interview questions with deep explanations  

**You now have**:
- Production-ready Hospital Appointment System
- Deep understanding of Spring Boot internals
- Ability to debug and troubleshoot Spring applications
- Interview preparation for senior Java/Spring positions
- Clear mental model of how Spring compares to .NET Core

**Next Steps**:
1. Run the application and test all features
2. Review the Mermaid diagram to reinforce understanding
3. Practice answering the interview questions out loud
4. Extend the application with new features (e.g., real database with JPA/Hibernate)
5. Study Spring Security for authentication/authorization
6. Learn Spring Data JPA for database persistence
7. Explore Spring Boot Actuator for monitoring

**Keep building and learning!** 🚀

---

