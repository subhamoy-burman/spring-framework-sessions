# Session 6: Creating REST Services in Spring

## Domain: Hospital Patient Management System
Throughout this session, we'll build a REST API for a hospital system managing patients, appointments, lab results, and prescriptions.

---

## Step 1: The Blueprint - Understanding REST Fundamentals

### The Table of Contents: What We'll Build From Foundation

Here's the sequential journey from HTTP basics to production REST APIs:

1. **HTTP Protocol & Methods** → Understanding request/response cycles
2. **REST Architectural Style** → Resource-oriented design principles
3. **@RestController & Serialization** → Java objects ↔ JSON transformation
4. **Request Mapping Annotations** → Routing requests to handlers
5. **@PathVariable & @RequestParam** → Extracting data from URLs
6. **@RequestBody** → Deserializing JSON to Java objects
7. **ResponseEntity<T>** → Controlling HTTP responses with status codes
8. **HTTP Status Codes** → Semantic communication (200, 201, 404, 204)
9. **PUT vs PATCH** → Full replacement vs partial updates
10. **Exception Handling** → RESTful error responses
11. **CORS (Cross-Origin Resource Sharing)** → Enabling browser-based clients
12. **Spring Data REST** → Auto-generating APIs from repositories
13. **HATEOAS** → Hypermedia links in responses
14. **Paging & Sorting** → Handling large datasets
15. **RestTemplate** → Consuming REST APIs as a client

### .NET / ASP.NET Core Equivalents (Your Reference Map)

| Spring Concept | .NET Equivalent | Notes |
|----------------|-----------------|-------|
| `@RestController` | `[ApiController]` attribute on controller class | Both indicate API (non-view) controllers |
| `@GetMapping` | `[HttpGet]` | HTTP GET handler |
| `@PostMapping` | `[HttpPost]` | HTTP POST handler |
| `@PutMapping` | `[HttpPut]` | HTTP PUT handler |
| `@PatchMapping` | `[HttpPatch]` | HTTP PATCH handler |
| `@DeleteMapping` | `[HttpDelete]` | HTTP DELETE handler |
| `@RequestMapping` | `[Route]` | Base path definition |
| `@PathVariable` | `[FromRoute]` or `{id}` in route template | URL path parameters |
| `@RequestParam` | `[FromQuery]` | Query string parameters |
| `@RequestBody` | `[FromBody]` | Deserialize request body |
| `ResponseEntity<T>` | `ActionResult<T>` or `IActionResult` | Control status codes + body |
| `@ResponseStatus` | `return StatusCode(201)` | Set HTTP status code |
| `@CrossOrigin` | CORS middleware in `Program.cs` | Enable cross-origin requests |
| Jackson (JSON library) | System.Text.Json or Newtonsoft.Json | JSON serialization |
| Spring Data REST | OData or custom scaffolding | Auto-generate REST APIs |
| `RestTemplate` | `HttpClient` or `RestSharp` | HTTP client for consuming APIs |
| `@ControllerAdvice` | Exception filters or middleware | Global exception handling |
| Hibernate Validator | DataAnnotations or FluentValidation | Input validation |

### Deprecation Check & Modern Approaches

✅ **Still Current in Spring Boot 3.3+ / Java 21**:
- `@RestController` - Core annotation, no changes needed
- `@GetMapping`, `@PostMapping`, etc. - Standard and modern
- `ResponseEntity<T>` - Still the way to control responses
- Spring Data REST - Actively maintained and improved

⚠️ **Evolving / Watch Out**:
- `RestTemplate` - While not deprecated, **WebClient** (reactive) is preferred for new code
- XML responses (`produces="text/xml"`) - JSON dominates; XML less common
- HATEOAS - Philosophically debated; many teams skip hyperlinks for simplicity

🚫 **Deprecated / Avoid**:
- XML-based Spring configuration for REST - Use annotations only
- `@Controller` + `@ResponseBody` on every method - Use `@RestController` instead
- Returning raw objects without ResponseEntity for APIs needing status control - Use ResponseEntity

🌟 **Modern Spring Boot 3.3+ / Java 21 Patterns**:
- **Java Records** for DTOs instead of POJO classes with getters/setters
- **Virtual Threads** (Project Loom) for handling many concurrent requests efficiently
- **Jakarta EE 10** namespaces (`jakarta.*` instead of `javax.*`)
- **Spring HTTP Interface** - New declarative HTTP client (alternative to RestTemplate)
- **Problem Details (RFC 7807)** - Standardized error response format
- **Native Image** support with GraalVM for faster startup

### Why REST APIs Instead of Server-Rendered Pages?

**The Evolution**:
- **2005**: Browsers dominated; servers returned full HTML pages (JSP, Thymeleaf)
- **2010**: Mobile apps emerged; need APIs that return data, not HTML
- **2015**: Single-Page Applications (React, Angular) - JavaScript handles UI
- **2025**: Microservices, IoT devices, mobile apps - all need data APIs

**Modern Architecture**:
```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│   React     │     │   Mobile    │     │  Smart      │
│   Angular   │────▶│   Apps      │────▶│  Watch      │
│   Vue.js    │     │  (iOS/And.) │     │  Alexa      │
└─────────────┘     └─────────────┘     └─────────────┘
       │                   │                    │
       └───────────────────┼────────────────────┘
                           │ JSON over HTTP
                           ▼
                  ┌─────────────────┐
                  │  Spring Boot    │
                  │  REST API       │
                  │  (Backend)      │
                  └─────────────────┘
                           │
                           ▼
                  ┌─────────────────┐
                  │   Database      │
                  └─────────────────┘
```

**Key Insight**: The API is the product. Multiple clients consume the same backend.

---

## Step 2: HTTP Protocol & REST Principles - The Foundation

Before writing any code, we must understand the protocol and principles that REST is built upon.

### What is HTTP? (The Communication Language)

**HTTP (HyperText Transfer Protocol)** is the foundation of data communication on the web. Think of it as a conversation between client and server:

**Analogy**: Ordering at a restaurant
- **Client (You)**: Makes a request → "I'd like the Caesar salad, please"
- **Server (Waiter)**: Processes and responds → Brings you the salad or says "Sorry, we're out"

**HTTP Request Anatomy**:
```
GET /api/patients/12345 HTTP/1.1          ← Request Line (Method + Path + Version)
Host: hospital-api.com                     ← Headers (metadata)
Accept: application/json
Authorization: Bearer xyz123...
                                           ← Empty line separates headers from body
                                           ← Body (optional, usually for POST/PUT)
```

**HTTP Response Anatomy**:
```
HTTP/1.1 200 OK                            ← Status Line (Version + Status Code + Reason)
Content-Type: application/json             ← Headers
Content-Length: 243
Date: Tue, 31 Dec 2025 14:30:00 GMT

{                                          ← Body (the actual data)
  "id": 12345,
  "name": "John Doe",
  "age": 45,
  "bloodType": "O+"
}
```

### HTTP Methods: The Verbs of REST

| Method | Purpose | Idempotent? | Safe? | Has Body? |
|--------|---------|-------------|-------|-----------|
| **GET** | Retrieve resource | ✅ Yes | ✅ Yes | ❌ No |
| **POST** | Create new resource | ❌ No | ❌ No | ✅ Yes |
| **PUT** | Replace entire resource | ✅ Yes | ❌ No | ✅ Yes |
| **PATCH** | Update part of resource | ❌ No* | ❌ No | ✅ Yes |
| **DELETE** | Remove resource | ✅ Yes | ❌ No | ❌ Usually no |

**Key Terms Explained**:
- **Idempotent**: Calling it multiple times has the same effect as calling it once
  - GET `/patients/123` ten times → same patient data each time
  - DELETE `/patients/123` twice → patient deleted once (second call finds nothing)
  - POST `/patients` twice → creates TWO different patients ❌
  
- **Safe**: Doesn't modify server state (read-only operations)
  - GET is safe → just reading, not changing anything
  - DELETE is NOT safe → it modifies the database

### REST Principles: The Six Constraints

**REST (Representational State Transfer)** isn't a protocol or standard—it's an architectural style with these constraints:

#### 1. **Client-Server Separation**
Client and server are independent. Server doesn't know if client is mobile app, web browser, or smartwatch.

```
Client (React App)  ←─────→  Server (Spring Boot API)
  - UI logic                   - Business logic
  - User interaction           - Data persistence
```

#### 2. **Stateless Communication**
Each request contains ALL information needed. Server doesn't remember previous requests.

**Bad (Stateful)**: 
```
Request 1: "Log me in as user123"
Request 2: "Get my appointments"  ← Server must remember who "me" is
```

**Good (Stateless)**:
```
Request 1: "Log me in as user123" → Returns auth token
Request 2: "Get appointments for user123" + auth token ← Self-contained
```

#### 3. **Cacheable**
Responses must indicate if they can be cached to improve performance.

```
HTTP/1.1 200 OK
Cache-Control: max-age=3600         ← "You can reuse this for 1 hour"
ETag: "abc123"                      ← "This is version abc123"
```

#### 4. **Uniform Interface** (Most Important for Us!)
Resources are identified by URLs and manipulated using standard HTTP methods.

**Hospital API Examples**:
```
GET    /api/patients           → List all patients
GET    /api/patients/123       → Get specific patient
POST   /api/patients           → Create new patient
PUT    /api/patients/123       → Replace patient 123's entire record
PATCH  /api/patients/123       → Update some fields of patient 123
DELETE /api/patients/123       → Remove patient 123
```

#### 5. **Layered System**
Client doesn't know if it's talking directly to the end server or through proxies/load balancers.

```
Client → CDN → Load Balancer → API Gateway → Your Spring App → Database
```

#### 6. **Code-on-Demand (Optional)**
Server can send executable code (JavaScript) to client. Rarely used in REST APIs.

### Resource-Oriented Design: Thinking in Resources

**Resource**: Any information that can be named (a patient, an appointment, a lab result).

**Design Pattern**:
```
/api/{resource-collection}        → GET (list), POST (create)
/api/{resource-collection}/{id}   → GET (read), PUT (replace), PATCH (update), DELETE (remove)
```

**Hospital System Resource Design**:
```
Patients:
  GET    /api/patients              → List patients
  POST   /api/patients              → Register new patient
  GET    /api/patients/P-12345      → Get patient details
  PUT    /api/patients/P-12345      → Update full patient record
  DELETE /api/patients/P-12345      → Remove patient

Appointments:
  GET    /api/appointments                    → List all appointments
  POST   /api/appointments                    → Schedule appointment
  GET    /api/appointments/A-789              → Get appointment details
  GET    /api/patients/P-12345/appointments   → Get patient's appointments

Lab Results:
  GET    /api/patients/P-12345/lab-results    → Patient's lab results
  POST   /api/patients/P-12345/lab-results    → Add new lab result
```

### HTTP Status Codes: Semantic Communication

Status codes tell the client what happened WITHOUT parsing the response body.

**Success Codes (2xx)**:
- **200 OK**: Request succeeded (GET, PUT, PATCH)
- **201 Created**: Resource created successfully (POST)
- **204 No Content**: Success, but no data to return (DELETE)

**Client Error Codes (4xx)**:
- **400 Bad Request**: Invalid data sent by client
- **401 Unauthorized**: Authentication required or failed
- **403 Forbidden**: Authenticated but not allowed
- **404 Not Found**: Resource doesn't exist
- **409 Conflict**: Request conflicts with current state (e.g., duplicate email)

**Server Error Codes (5xx)**:
- **500 Internal Server Error**: Server crashed
- **503 Service Unavailable**: Server overloaded or down for maintenance

### Real-World Example: Patient Registration Flow

```
Client → POST /api/patients
         Content-Type: application/json
         
         {
           "name": "John Doe",
           "dateOfBirth": "1980-05-15",
           "email": "john@example.com"
         }

Server processes → Validates data → Saves to database

Server → HTTP/1.1 201 Created
         Location: http://hospital-api.com/api/patients/P-99999
         Content-Type: application/json
         
         {
           "id": "P-99999",
           "name": "John Doe",
           "dateOfBirth": "1980-05-15",
           "email": "john@example.com",
           "registeredAt": "2025-12-31T14:30:00Z"
         }
```

**Notice**:
- Status `201 Created` (not 200)
- `Location` header tells where to find the new resource
- Response includes server-generated fields (`id`, `registeredAt`)

### Checkpoint Questions

**Q1**: Your hospital API receives this request:
```
POST /api/patients/P-12345/appointments
{
  "doctorId": "D-555",
  "scheduledTime": "2026-01-15T10:00:00Z"
}
```
The appointment is created successfully. What HTTP status code should you return: 200 or 201?

**A1**: **201 Created**. 
- **Why?**: POST creates a NEW resource (the appointment). Status 201 semantically indicates "resource creation succeeded."
- **What else?**: Include a `Location` header pointing to the new appointment:
  ```
  Location: http://hospital-api.com/api/appointments/A-8888
  ```
- **Common Mistake**: Returning 200 OK. While not wrong, 201 is more descriptive and RESTful.

---

**Q2**: A mobile app calls `GET /api/patients/P-12345` three times in a row. Should the server remember the previous two calls to optimize the third one?

**A2**: **No, the server should NOT remember** (REST is stateless).
- **Why?**: Each GET request must be self-contained. The server processes all three identically.
- **Optimization Alternative**: Use HTTP caching headers (`Cache-Control`, `ETag`) so the CLIENT can skip redundant requests.
- **Real Scenario**: 
  ```
  Request 1: GET /api/patients/P-12345
  Response 1: 200 OK, ETag: "v1", Cache-Control: max-age=300
  
  Request 2 (within 5 min): Client doesn't even call server, uses cached data
  Request 3 (after 5 min): Client calls with If-None-Match: "v1"
  Response 3: 304 Not Modified (data unchanged, use your cache)
  ```

---

**Q3**: You're designing an endpoint to deactivate a patient account (soft delete). The patient record stays in the database with `status='INACTIVE'`. Which HTTP method is most appropriate?

**A3**: **PATCH `/api/patients/P-12345`** (or PUT, but PATCH is better).
- **Why PATCH?**: You're updating ONE field (`status`) of the patient resource, not replacing the entire record.
- **Request Body**:
  ```json
  {
    "status": "INACTIVE"
  }
  ```
- **NOT DELETE**: DELETE implies complete removal. This is a status change.
- **Alternative Design**: Some teams use `POST /api/patients/P-12345/deactivate` (action-based endpoint). Both are valid; resource-oriented (PATCH) is more RESTful.

---

## Step 3: @RestController Deep Dive - From Java Objects to JSON

Now that we understand HTTP and REST, let's see how Spring transforms Java objects into JSON and vice versa.

### The Magic Behind @RestController

In traditional Spring MVC (for web pages):
```java
@Controller  // Returns VIEW names (HTML templates)
public class PatientWebController {
    @GetMapping("/patients")
    public String listPatients(Model model) {
        model.addAttribute("patients", patientService.findAll());
        return "patient-list";  // → Renders patient-list.html
    }
}
```

In REST APIs:
```java
@RestController  // Returns DATA (JSON/XML), not views
public class PatientApiController {
    @GetMapping("/api/patients")
    public List<Patient> listPatients() {
        return patientService.findAll();  // → Serialized to JSON automatically
    }
}
```

### What @RestController Actually Does

`@RestController` is a **convenience annotation** that combines two annotations:

```java
@Target(ElementType.TYPE)
@Retention(RetentionPolicy.RUNTIME)
@Documented
@Controller  // ← Marks this as a Spring MVC controller
@ResponseBody  // ← Tells Spring to serialize return values to HTTP response body
public @interface RestController {
}
```

**Key Point**: `@ResponseBody` on the class level means EVERY method's return value goes directly to the response body as JSON (or XML), not to a view resolver.

### The Serialization Journey: Java → JSON

When your method returns an object, Spring performs these steps:

```
┌─────────────────────────────────────────────────────────────┐
│  1. Controller Method Returns Java Object                   │
│     return new Patient("P-123", "John Doe", 45);            │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────────┐
│  2. Spring MVC Checks: What format does client Accept?      │
│     Request Header: Accept: application/json                │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────────┐
│  3. Spring Looks for HttpMessageConverter                   │
│     Finds: MappingJackson2HttpMessageConverter              │
│     (Handles Java ↔ JSON conversion)                        │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────────┐
│  4. Jackson Library Serializes Object                       │
│     Uses reflection to read fields/getters                  │
│     Patient object → JSON string                            │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────────┐
│  5. JSON Written to HTTP Response Body                      │
│     {"id":"P-123","name":"John Doe","age":45}               │
└─────────────────────────────────────────────────────────────┘
```

### Jackson: The JSON Engine

**Jackson** is the default JSON library in Spring Boot. It's automatically configured when you include `spring-boot-starter-web`.

**How Jackson Works**:
```java
public class Patient {
    private String id;
    private String name;
    private int age;
    private LocalDate dateOfBirth;
    
    // Jackson uses these getters to serialize
    public String getId() { return id; }
    public String getName() { return name; }
    public int getAge() { return age; }
    public LocalDate getDateOfBirth() { return dateOfBirth; }
}
```

**JSON Output**:
```json
{
  "id": "P-12345",
  "name": "John Doe",
  "age": 45,
  "dateOfBirth": "1980-05-15"
}
```

**Customizing Jackson Behavior**:

```java
public class Patient {
    private String id;
    
    @JsonProperty("full_name")  // Rename field in JSON
    private String name;
    
    @JsonIgnore  // Don't include in JSON
    private String socialSecurityNumber;
    
    @JsonFormat(pattern = "dd/MM/yyyy")  // Custom date format
    private LocalDate dateOfBirth;
    
    @JsonInclude(JsonInclude.Include.NON_NULL)  // Omit if null
    private String middleName;
}
```

**Output**:
```json
{
  "id": "P-12345",
  "full_name": "John Doe",
  "dateOfBirth": "15/05/1980"
}
```
(Notice: `socialSecurityNumber` absent, `name` became `full_name`)

### Deserialization: JSON → Java

When a client sends JSON in the request body, Spring reverses the process:

```java
@PostMapping("/api/patients")
public Patient createPatient(@RequestBody Patient patient) {
    // Spring already converted JSON to Patient object!
    return patientService.save(patient);
}
```

**What Happens**:
```
┌─────────────────────────────────────────────────────────────┐
│  Client Sends JSON in Request Body                          │
│  {"name":"John Doe","age":45,"dateOfBirth":"1980-05-15"}    │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────────┐
│  Spring Sees @RequestBody Annotation                        │
│  Knows to deserialize request body to Patient               │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────────┐
│  Jackson Creates Patient Object                             │
│  Uses setters or constructor to populate fields             │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────────┐
│  Patient Object Passed to Your Method                       │
│  createPatient(Patient patient) ← populated object          │
└─────────────────────────────────────────────────────────────┘
```

**Important**: Jackson needs either:
1. **Setters** for each field, OR
2. **A constructor** that matches the JSON structure, OR
3. **Direct field access** (with `@JsonProperty` on fields)

### @RestController vs @Controller + @ResponseBody

Three equivalent ways to write a REST endpoint:

**Option 1: @RestController (Recommended)**
```java
@RestController
@RequestMapping("/api/patients")
public class PatientController {
    @GetMapping
    public List<Patient> list() {
        return patientService.findAll();  // Auto-serialized
    }
}
```

**Option 2: @Controller + @ResponseBody on class**
```java
@Controller
@ResponseBody  // All methods return data, not views
@RequestMapping("/api/patients")
public class PatientController {
    @GetMapping
    public List<Patient> list() {
        return patientService.findAll();
    }
}
```

**Option 3: @Controller + @ResponseBody on each method**
```java
@Controller
@RequestMapping("/api/patients")
public class PatientController {
    @GetMapping
    @ResponseBody  // Just this method returns data
    public List<Patient> list() {
        return patientService.findAll();
    }
    
    @GetMapping("/page")
    public String patientPage() {
        return "patients";  // This still returns a view name
    }
}
```

**Best Practice**: Use `@RestController` for pure API controllers. Clear and concise.

### Content Negotiation: Supporting Multiple Formats

Spring can respond in different formats based on the client's `Accept` header:

```java
@RestController
@RequestMapping("/api/patients")
public class PatientController {
    @GetMapping(produces = {"application/json", "application/xml"})
    public List<Patient> list() {
        return patientService.findAll();
    }
}
```

**Client Request 1**:
```
GET /api/patients
Accept: application/json
```
**Response**: JSON format

**Client Request 2**:
```
GET /api/patients
Accept: application/xml
```
**Response**: XML format (requires XML libraries like Jackson XML extension)

**Most Common**: Just support JSON. XML is rarely used in modern APIs.

### Checkpoint Questions

**Q1**: You have this controller method:
```java
@RestController
public class AppointmentController {
    @GetMapping("/api/appointments/{id}")
    public Appointment getAppointment(@PathVariable String id) {
        return appointmentService.findById(id);
    }
}
```
What happens if `appointmentService.findById(id)` returns `null`?

**A1**: Spring will serialize `null` and return an empty response body with status `200 OK`.
- **Problem**: Client receives success status but no data. Confusing!
- **Better Approach**:
  ```java
  @GetMapping("/api/appointments/{id}")
  public ResponseEntity<Appointment> getAppointment(@PathVariable String id) {
      Appointment apt = appointmentService.findById(id);
      if (apt == null) {
          return ResponseEntity.notFound().build();  // 404 NOT FOUND
      }
      return ResponseEntity.ok(apt);  // 200 OK with data
  }
  ```
- **Even Better**: Use `Optional<Appointment>` (covered in Step 5)

---

**Q2**: Your `Patient` entity has a password field:
```java
public class Patient {
    private String id;
    private String name;
    private String password;  // Oops! Security issue
}
```
When you return `Patient` from an endpoint, the password is exposed in JSON. How do you fix this?

**A2**: Use `@JsonIgnore` on the password field:
```java
public class Patient {
    private String id;
    private String name;
    
    @JsonIgnore  // Never serialize this field
    private String password;
}
```
- **Result**: JSON will be `{"id":"P-123","name":"John"}` (no password)
- **Alternative**: Create a separate DTO (Data Transfer Object) without the password field:
  ```java
  public class PatientResponse {
      private String id;
      private String name;
      // No password field at all
  }
  ```
- **Best Practice**: Use DTOs for APIs to decouple internal domain models from API contracts.

---

**Q3**: You're building a webhook endpoint that receives JSON from an external lab system. The JSON uses `snake_case` field names:
```json
{
  "patient_id": "P-12345",
  "test_name": "Blood Glucose",
  "test_result": "95 mg/dL"
}
```
Your Java class uses `camelCase`:
```java
public class LabResult {
    private String patientId;
    private String testName;
    private String testResult;
}
```
How do you handle the mismatch?

**A3**: Use `@JsonProperty` to map JSON field names to Java properties:
```java
public class LabResult {
    @JsonProperty("patient_id")
    private String patientId;
    
    @JsonProperty("test_name")
    private String testName;
    
    @JsonProperty("test_result")
    private String testResult;
}
```
- **Alternative (Global Configuration)**: Configure Jackson to use snake_case globally:
  ```properties
  # application.properties
  spring.jackson.property-naming-strategy=SNAKE_CASE
  ```
  Then all your classes automatically convert between camelCase (Java) and snake_case (JSON).
- **Trade-off**: Global config affects ALL endpoints. Per-field `@JsonProperty` gives more control.

---

## Step 4: Request Mapping Annotations - Routing HTTP Requests

Spring MVC provides a family of annotations to map HTTP requests to your handler methods. Let's master them all.

### The Annotation Family Tree

```
@RequestMapping (Parent - most flexible)
    ├── @GetMapping     (GET requests)
    ├── @PostMapping    (POST requests)
    ├── @PutMapping     (PUT requests)
    ├── @PatchMapping   (PATCH requests)
    └── @DeleteMapping  (DELETE requests)
```

### @RequestMapping: The Swiss Army Knife

**@RequestMapping** is the most general-purpose annotation. All others are shortcuts built on top of it.

```java
@RestController
@RequestMapping("/api/patients")  // Base path for all methods
public class PatientController {
    
    // Method-level mapping
    @RequestMapping(
        path = "/{id}",               // URL path
        method = RequestMethod.GET,   // HTTP method
        produces = "application/json", // Response format
        params = "includeHistory"     // Required query param
    )
    public Patient getPatient(@PathVariable String id) {
        return patientService.findById(id);
    }
}
```

**This handles**: `GET /api/patients/P-12345?includeHistory=true`

**Why use shortcuts?**: Less verbose. `@GetMapping` is clearer than `@RequestMapping(method = RequestMethod.GET)`.

### @GetMapping: Reading Data

Used for retrieving data (READ operations in CRUD).

```java
@RestController
@RequestMapping("/api/patients")
public class PatientController {
    
    // List all patients
    @GetMapping
    public List<Patient> listAll() {
        return patientService.findAll();
    }
    
    // Get specific patient
    @GetMapping("/{id}")
    public Patient getById(@PathVariable String id) {
        return patientService.findById(id);
    }
    
    // Search patients by name
    @GetMapping("/search")
    public List<Patient> search(@RequestParam String name) {
        return patientService.findByName(name);
    }
}
```

**URL Mappings**:
- `GET /api/patients` → `listAll()`
- `GET /api/patients/P-12345` → `getById("P-12345")`
- `GET /api/patients/search?name=John` → `search("John")`

### @PostMapping: Creating Data

Used for creating new resources (CREATE in CRUD).

```java
@PostMapping
public Patient create(@RequestBody Patient patient) {
    return patientService.save(patient);
}

@PostMapping("/{id}/appointments")
public Appointment scheduleAppointment(
    @PathVariable String id,
    @RequestBody Appointment appointment
) {
    return appointmentService.schedule(id, appointment);
}
```

**URL Mappings**:
- `POST /api/patients` + JSON body → `create(patient)`
- `POST /api/patients/P-12345/appointments` + JSON body → `scheduleAppointment(...)`

### @PutMapping: Replacing Data

Used for full replacement of a resource (UPDATE in CRUD).

```java
@PutMapping("/{id}")
public Patient update(
    @PathVariable String id,
    @RequestBody Patient patient
) {
    patient.setId(id);  // Ensure ID matches URL
    return patientService.update(patient);
}
```

**URL Mapping**: `PUT /api/patients/P-12345` + complete patient JSON

### @PatchMapping: Partial Updates

Used for updating specific fields of a resource.

```java
@PatchMapping("/{id}")
public Patient partialUpdate(
    @PathVariable String id,
    @RequestBody Map<String, Object> updates
) {
    return patientService.patch(id, updates);
}
```

**URL Mapping**: `PATCH /api/patients/P-12345` + `{"email":"new@example.com"}`

### @DeleteMapping: Removing Data

Used for deleting resources (DELETE in CRUD).

```java
@DeleteMapping("/{id}")
public void delete(@PathVariable String id) {
    patientService.deleteById(id);
}
```

**URL Mapping**: `DELETE /api/patients/P-12345`

### Path Variables vs Query Parameters

**Path Variables** (`@PathVariable`): Part of the URL path, identify resources

```java
@GetMapping("/patients/{patientId}/appointments/{appointmentId}")
public Appointment get(
    @PathVariable String patientId,
    @PathVariable String appointmentId
) {
    return appointmentService.find(patientId, appointmentId);
}
```
**URL**: `/patients/P-12345/appointments/A-789`

**Query Parameters** (`@RequestParam`): Optional filters/modifiers after `?`

```java
@GetMapping("/patients")
public List<Patient> list(
    @RequestParam(required = false) String department,
    @RequestParam(defaultValue = "0") int page,
    @RequestParam(defaultValue = "20") int size
) {
    return patientService.findAll(department, page, size);
}
```
**URLs**:
- `/patients` → default page=0, size=20, no department filter
- `/patients?department=Cardiology` → filter by department
- `/patients?page=2&size=10` → pagination

### The "produces" Attribute: Response Format

Restricts which clients can call your endpoint based on their `Accept` header.

```java
@GetMapping(produces = "application/json")
public List<Patient> getJson() {
    return patientService.findAll();
}

@GetMapping(produces = "application/xml")
public List<Patient> getXml() {
    return patientService.findAll();
}
```

**Request**: `Accept: application/json` → calls `getJson()`
**Request**: `Accept: application/xml` → calls `getXml()`
**Request**: `Accept: text/html` → **406 Not Acceptable** error

### The "consumes" Attribute: Request Format

Restricts which requests your endpoint accepts based on `Content-Type` header.

```java
@PostMapping(consumes = "application/json")
public Patient createFromJson(@RequestBody Patient patient) {
    return patientService.save(patient);
}

@PostMapping(consumes = "application/xml")
public Patient createFromXml(@RequestBody Patient patient) {
    return patientService.save(patient);
}
```

**Request**: `Content-Type: application/json` + JSON body → `createFromJson()`
**Request**: `Content-Type: application/xml` + XML body → `createFromXml()`
**Request**: `Content-Type: text/plain` → **415 Unsupported Media Type** error

### Real-World Hospital Example

```java
@RestController
@RequestMapping("/api/patients")
public class PatientController {
    
    @Autowired
    private PatientService patientService;
    
    // List patients with optional filters
    @GetMapping
    public List<Patient> list(
        @RequestParam(required = false) String department,
        @RequestParam(required = false) String status
    ) {
        return patientService.findAll(department, status);
    }
    
    // Get single patient
    @GetMapping("/{id}")
    public ResponseEntity<Patient> get(@PathVariable String id) {
        return patientService.findById(id)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }
    
    // Register new patient
    @PostMapping(consumes = "application/json")
    @ResponseStatus(HttpStatus.CREATED)
    public Patient create(@RequestBody Patient patient) {
        return patientService.register(patient);
    }
    
    // Update patient record (full replacement)
    @PutMapping("/{id}")
    public Patient update(
        @PathVariable String id,
        @RequestBody Patient patient
    ) {
        patient.setId(id);
        return patientService.update(patient);
    }
    
    // Update specific fields (partial update)
    @PatchMapping("/{id}")
    public Patient patch(
        @PathVariable String id,
        @RequestBody Map<String, Object> updates
    ) {
        return patientService.patch(id, updates);
    }
    
    // Remove patient record
    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable String id) {
        patientService.deleteById(id);
    }
    
    // Get patient's appointments (nested resource)
    @GetMapping("/{id}/appointments")
    public List<Appointment> getAppointments(@PathVariable String id) {
        return appointmentService.findByPatientId(id);
    }
}
```

### Checkpoint Questions

**Q1**: You have these two methods in the same controller:
```java
@GetMapping("/patients/{id}")
public Patient getById(@PathVariable String id) { ... }

@GetMapping("/patients/recent")
public List<Patient> getRecent() { ... }
```
What happens when you call `GET /patients/recent`?

**A1**: Spring calls `getById("recent")` instead of `getRecent()`!
- **Why?**: Spring matches patterns in order. `/{id}` is a catch-all that matches "recent".
- **Fix**: Reorder—put specific paths BEFORE parameterized paths:
  ```java
  @GetMapping("/patients/recent")  // Specific path first
  public List<Patient> getRecent() { ... }
  
  @GetMapping("/patients/{id}")    // Generic pattern second
  public Patient getById(@PathVariable String id) { ... }
  ```
- **Lesson**: Specificity matters. Spring uses the first match it finds.

---

**Q2**: Your endpoint is called like this: `POST /api/patients` with this JSON:
```json
{
  "name": "John Doe",
  "age": 45,
  "extraField": "surprise!"
}
```
Your `Patient` class doesn't have an `extraField` property. What happens?

**A2**: **By default, Jackson ignores unknown properties**—no error!
- **Patient object created**: `{name="John Doe", age=45}` (`extraField` ignored)
- **Strict Mode**: To reject unknown fields, configure Jackson:
  ```properties
  # application.properties
  spring.jackson.deserialization.fail-on-unknown-properties=true
  ```
  Now the same request returns **400 Bad Request**: "Unrecognized field 'extraField'"
- **Use Case**: Enable strict mode for production APIs to catch client mistakes early.

---

**Q3**: You need an endpoint that handles BOTH GET and POST to `/api/patients/import`. How do you write it?

**A3**: Use `@RequestMapping` with multiple methods:
```java
@RequestMapping(
    path = "/import",
    method = {RequestMethod.GET, RequestMethod.POST}
)
public ImportResult importPatients() {
    return patientService.importFromExternalSystem();
}
```
- **Alternative**: Create separate methods for clarity:
  ```java
  @GetMapping("/import")
  public ImportStatus checkImportStatus() { ... }
  
  @PostMapping("/import")
  public ImportResult startImport() { ... }
  ```
- **Best Practice**: Different HTTP methods should do different things. If GET and POST do the same thing, you might be breaking REST semantics.

---

## Step 5: Reading Data - GET Operations & ResponseEntity

GET requests are the bread and butter of REST APIs. Let's master retrieving data with proper status codes and error handling.

### Basic GET: Returning Objects Directly

Simplest approach—just return the object:

```java
@GetMapping("/api/patients/{id}")
public Patient getPatient(@PathVariable String id) {
    return patientService.findById(id);
}
```

**Works great when**:
- Patient exists → **200 OK** + patient JSON
- **Problem**: Patient not found → **200 OK** + `null` body (misleading!)

### Enter ResponseEntity<T>: Full Control Over Responses

**ResponseEntity** is a wrapper that gives you control over:
- HTTP status code
- Response headers
- Response body

```java
@GetMapping("/api/patients/{id}")
public ResponseEntity<Patient> getPatient(@PathVariable String id) {
    Patient patient = patientService.findById(id);
    
    if (patient == null) {
        return ResponseEntity.notFound().build();  // 404 NOT FOUND
    }
    
    return ResponseEntity.ok(patient);  // 200 OK + body
}
```

**Now**:
- Patient exists → **200 OK** + patient JSON
- Patient not found → **404 NOT FOUND** + empty body

### ResponseEntity Builder Pattern

Spring provides a fluent API for building responses:

```java
// 200 OK with body
ResponseEntity.ok(patient)
ResponseEntity.status(HttpStatus.OK).body(patient)

// 201 CREATED with Location header
ResponseEntity.created(URI.create("/api/patients/P-12345")).body(patient)

// 404 NOT FOUND with no body
ResponseEntity.notFound().build()

// 204 NO CONTENT (success, but no data)
ResponseEntity.noContent().build()

// Custom status with body
ResponseEntity.status(HttpStatus.ACCEPTED).body(patient)

// With custom headers
ResponseEntity.ok()
    .header("X-Custom-Header", "value")
    .body(patient)
```

### Using Optional<T> for Cleaner Code

Modern Java pattern—repositories return `Optional<T>`:

```java
public interface PatientRepository extends JpaRepository<Patient, String> {
    Optional<Patient> findById(String id);
}
```

**Controller with Optional**:

```java
@GetMapping("/api/patients/{id}")
public ResponseEntity<Patient> getPatient(@PathVariable String id) {
    Optional<Patient> patient = patientService.findById(id);
    
    return patient
        .map(ResponseEntity::ok)           // If present: 200 OK + patient
        .orElse(ResponseEntity.notFound().build());  // If empty: 404 NOT FOUND
}
```

**Even cleaner with method reference**:

```java
@GetMapping("/api/patients/{id}")
public ResponseEntity<Patient> getPatient(@PathVariable String id) {
    return patientService.findById(id)
        .map(ResponseEntity::ok)
        .orElseGet(() -> ResponseEntity.notFound().build());
}
```

### Returning Collections

```java
// Return all patients
@GetMapping("/api/patients")
public List<Patient> listAll() {
    return patientService.findAll();
}

// With ResponseEntity (to add custom headers)
@GetMapping("/api/patients")
public ResponseEntity<List<Patient>> listAll() {
    List<Patient> patients = patientService.findAll();
    return ResponseEntity.ok()
        .header("X-Total-Count", String.valueOf(patients.size()))
        .body(patients);
}
```

### Filtering with Query Parameters

```java
@GetMapping("/api/patients")
public List<Patient> search(
    @RequestParam(required = false) String department,
    @RequestParam(required = false) String status,
    @RequestParam(required = false) Integer minAge,
    @RequestParam(required = false) Integer maxAge
) {
    return patientService.search(department, status, minAge, maxAge);
}
```

**Example URLs**:
- `/api/patients` → all patients
- `/api/patients?department=Cardiology` → filter by department
- `/api/patients?status=ACTIVE&minAge=50` → active patients over 50
- `/api/patients?department=ER&status=CRITICAL` → ER critical patients

### Nested Resources

```java
// Get appointments for a specific patient
@GetMapping("/api/patients/{patientId}/appointments")
public List<Appointment> getPatientAppointments(
    @PathVariable String patientId
) {
    // Verify patient exists
    if (!patientService.existsById(patientId)) {
        throw new PatientNotFoundException(patientId);
    }
    
    return appointmentService.findByPatientId(patientId);
}

// Get specific appointment for a patient
@GetMapping("/api/patients/{patientId}/appointments/{appointmentId}")
public ResponseEntity<Appointment> getAppointment(
    @PathVariable String patientId,
    @PathVariable String appointmentId
) {
    return appointmentService.findByPatientAndId(patientId, appointmentId)
        .map(ResponseEntity::ok)
        .orElse(ResponseEntity.notFound().build());
}
```

### Pagination for Large Datasets

```java
@GetMapping("/api/patients")
public Page<Patient> list(
    @RequestParam(defaultValue = "0") int page,
    @RequestParam(defaultValue = "20") int size,
    @RequestParam(defaultValue = "name") String sortBy
) {
    Pageable pageable = PageRequest.of(page, size, Sort.by(sortBy));
    return patientService.findAll(pageable);
}
```

**Request**: `/api/patients?page=1&size=10&sortBy=dateOfBirth`

**Response**:
```json
{
  "content": [
    {"id": "P-1", "name": "John Doe", ...},
    {"id": "P-2", "name": "Jane Smith", ...}
  ],
  "pageable": {
    "pageNumber": 1,
    "pageSize": 10
  },
  "totalElements": 145,
  "totalPages": 15,
  "last": false,
  "first": false
}
```

### Real-World Hospital API Examples

```java
@RestController
@RequestMapping("/api")
public class HospitalApiController {
    
    @Autowired
    private PatientService patientService;
    
    @Autowired
    private AppointmentService appointmentService;
    
    // Get recent patients (last 20 registered)
    @GetMapping("/patients/recent")
    public List<Patient> getRecentPatients() {
        return patientService.findRecent(20);
    }
    
    // Get today's appointments for a doctor
    @GetMapping("/doctors/{doctorId}/appointments/today")
    public List<Appointment> getTodayAppointments(@PathVariable String doctorId) {
        LocalDate today = LocalDate.now();
        return appointmentService.findByDoctorAndDate(doctorId, today);
    }
    
    // Get patient's lab results with optional date range
    @GetMapping("/patients/{patientId}/lab-results")
    public List<LabResult> getLabResults(
        @PathVariable String patientId,
        @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate from,
        @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate to
    ) {
        if (from != null && to != null) {
            return labResultService.findByPatientAndDateRange(patientId, from, to);
        }
        return labResultService.findByPatient(patientId);
    }
    
    // Search patients by multiple criteria
    @GetMapping("/patients/search")
    public ResponseEntity<List<Patient>> searchPatients(
        @RequestParam(required = false) String name,
        @RequestParam(required = false) String email,
        @RequestParam(required = false) String phoneNumber
    ) {
        // At least one search criterion required
        if (name == null && email == null && phoneNumber == null) {
            return ResponseEntity.badRequest().build();  // 400 BAD REQUEST
        }
        
        List<Patient> results = patientService.search(name, email, phoneNumber);
        return ResponseEntity.ok(results);
    }
}
```

### Checkpoint Questions

**Q1**: Your endpoint returns patient data, but sometimes the patient object has `null` fields. The mobile team complains that JSON with `null` values increases response size. How can you configure Jackson to omit `null` fields?

**A1**: Use `@JsonInclude` annotation:

**Option 1: On the class**
```java
@JsonInclude(JsonInclude.Include.NON_NULL)
public class Patient {
    private String id;
    private String name;
    private String middleName;  // Omitted from JSON if null
    private String email;        // Omitted from JSON if null
}
```

**Option 2: Global configuration** (affects all responses)
```properties
# application.properties
spring.jackson.default-property-inclusion=non_null
```

**Result**: 
```json
{
  "id": "P-123",
  "name": "John Doe"
}
```
(No `middleName` or `email` fields if they're null)

**Trade-off**: Client can't distinguish between "field is null" vs "field is absent." Use wisely.

---

**Q2**: You have this endpoint:
```java
@GetMapping("/api/patients/{id}/prescriptions")
public List<Prescription> getPrescriptions(@PathVariable String id) {
    Patient patient = patientService.findById(id);
    if (patient == null) {
        // What should you return here?
    }
    return prescriptionService.findByPatientId(id);
}
```
The patient doesn't exist. What's the correct HTTP status code and response?

**A2**: Return **404 NOT FOUND** because the parent resource (patient) doesn't exist:

```java
@GetMapping("/api/patients/{id}/prescriptions")
public ResponseEntity<List<Prescription>> getPrescriptions(@PathVariable String id) {
    if (!patientService.existsById(id)) {
        return ResponseEntity.notFound().build();  // 404
    }
    
    List<Prescription> prescriptions = prescriptionService.findByPatientId(id);
    return ResponseEntity.ok(prescriptions);  // 200 + empty list if no prescriptions
}
```

**Key Distinction**:
- Patient doesn't exist → **404 NOT FOUND** (resource path is invalid)
- Patient exists but has no prescriptions → **200 OK** + `[]` (empty array is valid data)

---

**Q3**: Your API endpoint `/api/appointments?date=2026-01-15` throws an exception:
```
Failed to convert value of type 'java.lang.String' to required type 'java.time.LocalDate'
```
How do you fix date parameter binding?

**A3**: Use `@DateTimeFormat` annotation:

```java
@GetMapping("/api/appointments")
public List<Appointment> getByDate(
    @RequestParam 
    @DateTimeFormat(iso = DateTimeFormat.ISO.DATE)  // Expects "2026-01-15"
    LocalDate date
) {
    return appointmentService.findByDate(date);
}
```

**Alternative formats**:
```java
// Custom pattern: "15/01/2026"
@DateTimeFormat(pattern = "dd/MM/yyyy")
LocalDate date

// ISO DateTime: "2026-01-15T10:30:00"
@DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME)
LocalDateTime dateTime
```

**Without annotation**: Spring doesn't know how to parse the string "2026-01-15" into `LocalDate`.

---

## Step 6: Writing Data - POST Operations & Resource Creation

POST requests create new resources. Let's master the patterns for accepting data, validating it, and returning proper responses.

### Basic POST: Creating a Resource

```java
@PostMapping("/api/patients")
public Patient createPatient(@RequestBody Patient patient) {
    return patientService.save(patient);
}
```

**What happens**:
1. Client sends JSON in request body
2. `@RequestBody` tells Spring to deserialize JSON → Patient object
3. Jackson converts JSON to Patient using setters or constructor
4. Your method receives populated Patient object
5. Save to database
6. Return saved patient (with generated ID)
7. Spring serializes Patient → JSON response

**Problem**: Returns HTTP 200 OK, but 201 CREATED is more semantic.

### Using @ResponseStatus for 201 CREATED

```java
@PostMapping("/api/patients")
@ResponseStatus(HttpStatus.CREATED)
public Patient createPatient(@RequestBody Patient patient) {
    return patientService.save(patient);
}
```

**Now**: Response has status **201 CREATED** instead of 200 OK.

### Adding Location Header with ResponseEntity

Best practice: Tell client WHERE the new resource is located.

```java
@PostMapping("/api/patients")
public ResponseEntity<Patient> createPatient(@RequestBody Patient patient) {
    Patient saved = patientService.save(patient);
    
    URI location = URI.create("/api/patients/" + saved.getId());
    
    return ResponseEntity
        .created(location)
        .body(saved);
}
```

**Response**:
```
HTTP/1.1 201 Created
Location: http://hospital-api.com/api/patients/P-12345
Content-Type: application/json

{
  "id": "P-12345",
  "name": "John Doe",
  "registeredAt": "2025-12-31T14:30:00Z"
}
```

### Using UriComponentsBuilder for Dynamic URLs

Better than hardcoding URLs—construct them dynamically:

```java
@PostMapping("/api/patients")
public ResponseEntity<Patient> createPatient(
    @RequestBody Patient patient,
    UriComponentsBuilder ucb
) {
    Patient saved = patientService.save(patient);
    
    URI location = ucb
        .path("/api/patients/{id}")
        .buildAndExpand(saved.getId())
        .toUri();
    
    return ResponseEntity.created(location).body(saved);
}
```

**Benefit**: Respects the actual hostname, port, and context path from the request.

### Input Validation with Bean Validation

Never trust client input! Validate before processing.

```java
public class Patient {
    private String id;
    
    @NotBlank(message = "Name is required")
    @Size(min = 2, max = 100, message = "Name must be between 2-100 characters")
    private String name;
    
    @NotNull(message = "Date of birth is required")
    @Past(message = "Date of birth must be in the past")
    private LocalDate dateOfBirth;
    
    @Email(message = "Invalid email format")
    @NotBlank(message = "Email is required")
    private String email;
    
    @Pattern(regexp = "^\\+?[1-9]\\d{1,14}$", message = "Invalid phone number")
    private String phoneNumber;
}
```

**Enable validation in controller**:

```java
@PostMapping("/api/patients")
public ResponseEntity<Patient> createPatient(
    @Valid @RequestBody Patient patient,  // @Valid triggers validation
    UriComponentsBuilder ucb
) {
    Patient saved = patientService.save(patient);
    URI location = ucb.path("/api/patients/{id}")
        .buildAndExpand(saved.getId()).toUri();
    return ResponseEntity.created(location).body(saved);
}
```

**If validation fails**: Spring automatically returns **400 Bad Request** with error details.

**Example error response**:
```json
{
  "timestamp": "2025-12-31T14:30:00Z",
  "status": 400,
  "error": "Bad Request",
  "errors": [
    {
      "field": "email",
      "message": "Invalid email format"
    },
    {
      "field": "dateOfBirth",
      "message": "Date of birth is required"
    }
  ]
}
```

### Nested Resource Creation

Creating an appointment for a patient:

```java
@PostMapping("/api/patients/{patientId}/appointments")
public ResponseEntity<Appointment> scheduleAppointment(
    @PathVariable String patientId,
    @Valid @RequestBody Appointment appointment,
    UriComponentsBuilder ucb
) {
    // Verify patient exists
    Patient patient = patientService.findById(patientId)
        .orElseThrow(() -> new PatientNotFoundException(patientId));
    
    // Link appointment to patient
    appointment.setPatient(patient);
    
    Appointment saved = appointmentService.save(appointment);
    
    URI location = ucb
        .path("/api/appointments/{id}")
        .buildAndExpand(saved.getId())
        .toUri();
    
    return ResponseEntity.created(location).body(saved);
}
```

### Handling Business Logic Errors

```java
@PostMapping("/api/appointments")
public ResponseEntity<?> scheduleAppointment(
    @Valid @RequestBody Appointment appointment
) {
    // Check if doctor is available
    if (!appointmentService.isDoctorAvailable(
        appointment.getDoctorId(), 
        appointment.getScheduledTime()
    )) {
        return ResponseEntity
            .status(HttpStatus.CONFLICT)
            .body(Map.of(
                "error", "Doctor not available",
                "message", "Doctor already has an appointment at this time"
            ));
    }
    
    // Check if patient has conflicting appointment
    if (appointmentService.hasConflict(
        appointment.getPatientId(),
        appointment.getScheduledTime()
    )) {
        return ResponseEntity
            .status(HttpStatus.CONFLICT)
            .body(Map.of(
                "error", "Patient conflict",
                "message", "Patient already has an appointment at this time"
            ));
    }
    
    Appointment saved = appointmentService.save(appointment);
    URI location = URI.create("/api/appointments/" + saved.getId());
    
    return ResponseEntity.created(location).body(saved);
}
```

### Real-World Hospital Examples

```java
@RestController
@RequestMapping("/api")
public class HospitalApiController {
    
    // Register new patient
    @PostMapping("/patients")
    public ResponseEntity<Patient> registerPatient(
        @Valid @RequestBody PatientRegistrationRequest request,
        UriComponentsBuilder ucb
    ) {
        Patient patient = patientService.register(request);
        URI location = ucb.path("/api/patients/{id}")
            .buildAndExpand(patient.getId()).toUri();
        return ResponseEntity.created(location).body(patient);
    }
    
    // Record lab result for patient
    @PostMapping("/patients/{patientId}/lab-results")
    public ResponseEntity<LabResult> addLabResult(
        @PathVariable String patientId,
        @Valid @RequestBody LabResult labResult
    ) {
        Patient patient = patientService.findById(patientId)
            .orElseThrow(() -> new PatientNotFoundException(patientId));
        
        labResult.setPatient(patient);
        labResult.setRecordedAt(LocalDateTime.now());
        
        LabResult saved = labResultService.save(labResult);
        
        return ResponseEntity
            .created(URI.create("/api/lab-results/" + saved.getId()))
            .body(saved);
    }
    
    // Issue prescription
    @PostMapping("/prescriptions")
    public ResponseEntity<Prescription> issuePrescription(
        @Valid @RequestBody PrescriptionRequest request
    ) {
        // Validate doctor has authority to prescribe
        if (!doctorService.canPrescribe(request.getDoctorId(), request.getMedication())) {
            return ResponseEntity
                .status(HttpStatus.FORBIDDEN)
                .build();
        }
        
        Prescription prescription = prescriptionService.create(request);
        
        return ResponseEntity
            .created(URI.create("/api/prescriptions/" + prescription.getId()))
            .body(prescription);
    }
}
```

### Checkpoint Questions

**Q1**: Your endpoint creates a patient and the database auto-generates an ID:
```java
@PostMapping("/api/patients")
public ResponseEntity<Patient> create(@RequestBody Patient patient) {
    Patient saved = patientService.save(patient);
    return ResponseEntity.created(/* what URI? */).body(saved);
}
```
The client needs to know the new patient's URL. Where should this information be?

**A1**: In the **Location response header**:
```java
@PostMapping("/api/patients")
public ResponseEntity<Patient> create(
    @RequestBody Patient patient,
    UriComponentsBuilder ucb
) {
    Patient saved = patientService.save(patient);
    
    URI location = ucb
        .path("/api/patients/{id}")
        .buildAndExpand(saved.getId())
        .toUri();
    
    return ResponseEntity.created(location).body(saved);
}
```

**Response**:
```
HTTP/1.1 201 Created
Location: http://hospital-api.com/api/patients/P-12345
```

**Why Location header?**: 
- RESTful standard: 201 Created responses should include Location
- Client can immediately fetch the resource at this URL
- Enables client-side caching and bookmarking

---

**Q2**: A client sends this POST request:
```json
{
  "name": "J",
  "dateOfBirth": "2030-01-01",
  "email": "invalid-email"
}
```
Your Patient class has validation annotations:
```java
@NotBlank @Size(min = 2, max = 100)
private String name;

@NotNull @Past
private LocalDate dateOfBirth;

@Email @NotBlank
private String email;
```
What HTTP status code should the API return? What should the response body contain?

**A2**: Return **400 Bad Request** with validation error details:

**Response**:
```json
{
  "timestamp": "2025-12-31T14:30:00Z",
  "status": 400,
  "error": "Bad Request",
  "message": "Validation failed",
  "errors": [
    {
      "field": "name",
      "rejectedValue": "J",
      "message": "Name must be between 2-100 characters"
    },
    {
      "field": "dateOfBirth",
      "rejectedValue": "2030-01-01",
      "message": "Date of birth must be in the past"
    },
    {
      "field": "email",
      "rejectedValue": "invalid-email",
      "message": "Invalid email format"
    }
  ]
}
```

**How Spring does this**: `@Valid` on `@RequestBody` triggers validation. If it fails, Spring throws `MethodArgumentNotValidException`, which is handled by default error handler.

**Custom error handler** (optional):
```java
@RestControllerAdvice
public class ValidationExceptionHandler {
    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<?> handleValidation(MethodArgumentNotValidException ex) {
        Map<String, String> errors = ex.getBindingResult()
            .getFieldErrors()
            .stream()
            .collect(Collectors.toMap(
                FieldError::getField,
                FieldError::getDefaultMessage
            ));
        return ResponseEntity.badRequest().body(errors);
    }
}
```

---

**Q3**: You're implementing patient check-in. The request body contains:
```json
{
  "appointmentId": "A-789",
  "arrivalTime": "2026-01-15T10:05:00"
}
```
But the appointment is scheduled for 10:00. The patient is 5 minutes late. Your hospital policy is to reject check-ins more than 15 minutes late. What status code for late check-in?

**A3**: Return **409 Conflict** (or 422 Unprocessable Entity):

```java
@PostMapping("/appointments/{appointmentId}/check-in")
public ResponseEntity<?> checkIn(
    @PathVariable String appointmentId,
    @RequestBody CheckInRequest request
) {
    Appointment appointment = appointmentService.findById(appointmentId)
        .orElseThrow(() -> new AppointmentNotFoundException(appointmentId));
    
    LocalDateTime scheduled = appointment.getScheduledTime();
    LocalDateTime arrival = request.getArrivalTime();
    
    long minutesLate = ChronoUnit.MINUTES.between(scheduled, arrival);
    
    if (minutesLate > 15) {
        return ResponseEntity
            .status(HttpStatus.CONFLICT)
            .body(Map.of(
                "error", "Check-in too late",
                "message", "Patient arrived " + minutesLate + " minutes late. Maximum allowed: 15 minutes",
                "minutesLate", minutesLate,
                "requiresRescheduling", true
            ));
    }
    
    CheckIn checkIn = appointmentService.checkIn(appointmentId, arrival);
    return ResponseEntity.status(HttpStatus.CREATED).body(checkIn);
}
```

**Status code choices**:
- **409 Conflict**: State conflict (appointment time vs arrival time)
- **422 Unprocessable Entity**: Request is valid but can't be processed due to business rules
- **400 Bad Request**: If you consider the late arrival "invalid input"

**Best**: 409 Conflict—emphasizes the conflict between scheduled time and arrival time.

---

## Step 7: Updating Data - PUT vs PATCH Semantics

Understanding the difference between PUT and PATCH is crucial for RESTful APIs. They're not interchangeable.

### PUT: Full Resource Replacement

**Semantic**: "Replace the resource at this URL with this new data."

```java
@PutMapping("/api/patients/{id}")
public ResponseEntity<Patient> replacePatient(
    @PathVariable String id,
    @Valid @RequestBody Patient patient
) {
    if (!patientService.existsById(id)) {
        return ResponseEntity.notFound().build();
    }
    
    patient.setId(id);  // Ensure ID matches URL
    Patient updated = patientService.replace(patient);
    
    return ResponseEntity.ok(updated);
}
```

**Key characteristic**: Client must send COMPLETE resource data.

**Example PUT request**:
```json
{
  "name": "John Doe",
  "dateOfBirth": "1980-05-15",
  "email": "john@example.com",
  "phoneNumber": "+1234567890",
  "address": "123 Main St",
  "bloodType": "O+",
  "allergies": ["Penicillin"]
}
```

**If you omit a field**: That field should be set to `null` or default value (full replacement semantics).

### PATCH: Partial Update

**Semantic**: "Update only the specified fields of the resource."

```java
@PatchMapping("/api/patients/{id}")
public ResponseEntity<Patient> updatePatient(
    @PathVariable String id,
    @RequestBody Map<String, Object> updates
) {
    Patient patient = patientService.findById(id)
        .orElseThrow(() -> new PatientNotFoundException(id));
    
    // Apply only the provided updates
    updates.forEach((key, value) -> {
        switch (key) {
            case "email" -> patient.setEmail((String) value);
            case "phoneNumber" -> patient.setPhoneNumber((String) value);
            case "address" -> patient.setAddress((String) value);
            // ... other fields
        }
    });
    
    Patient updated = patientService.save(patient);
    return ResponseEntity.ok(updated);
}
```

**Example PATCH request** (only update email):
```json
{
  "email": "newemail@example.com"
}
```

**Result**: Only email changes; all other fields remain unchanged.

### Better PATCH Implementation with Reflection

Manual field-by-field checking is tedious. Use a library or reflection:

```java
@PatchMapping("/api/patients/{id}")
public ResponseEntity<Patient> patchPatient(
    @PathVariable String id,
    @RequestBody Patient patch
) {
    Patient existing = patientService.findById(id)
        .orElseThrow(() -> new PatientNotFoundException(id));
    
    // Copy non-null fields from patch to existing
    if (patch.getName() != null) {
        existing.setName(patch.getName());
    }
    if (patch.getEmail() != null) {
        existing.setEmail(patch.getEmail());
    }
    if (patch.getPhoneNumber() != null) {
        existing.setPhoneNumber(patch.getPhoneNumber());
    }
    // ... more fields
    
    Patient updated = patientService.save(existing);
    return ResponseEntity.ok(updated);
}
```

### Using JSON Patch Standard (RFC 6902)

Advanced: JSON Patch is a standard format for describing changes:

```json
[
  { "op": "replace", "path": "/email", "value": "new@example.com" },
  { "op": "replace", "path": "/phoneNumber", "value": "+9876543210" },
  { "op": "add", "path": "/allergies/-", "value": "Shellfish" }
]
```

**Operations**: `add`, `remove`, `replace`, `move`, `copy`, `test`

**Implementation** (requires `com.github.java-json-tools:json-patch` library):

```java
@PatchMapping(path = "/api/patients/{id}", consumes = "application/json-patch+json")
public ResponseEntity<Patient> patchWithJsonPatch(
    @PathVariable String id,
    @RequestBody JsonPatch patch
) throws JsonPatchException {
    Patient existing = patientService.findById(id)
        .orElseThrow(() -> new PatientNotFoundException(id));
    
    // Convert existing patient to JsonNode
    JsonNode patientNode = objectMapper.valueToTree(existing);
    
    // Apply patch
    JsonNode patchedNode = patch.apply(patientNode);
    
    // Convert back to Patient
    Patient patched = objectMapper.treeToValue(patchedNode, Patient.class);
    
    Patient updated = patientService.save(patched);
    return ResponseEntity.ok(updated);
}
```

### PUT vs PATCH: When to Use Which?

| Scenario | Use PUT | Use PATCH |
|----------|---------|-----------|
| Client has complete resource data | ✅ Yes | ❌ No |
| Updating 1-2 fields | ❌ Overkill | ✅ Yes |
| Mobile app with bandwidth concerns | ❌ Wastes data | ✅ Efficient |
| Need to set field to `null` | ✅ Clear | ⚠️ Ambiguous |
| Simpler implementation | ✅ Straightforward | ❌ More complex |

### Idempotency: A Key Difference

**PUT is idempotent**: Calling it multiple times produces the same result.
```
PUT /patients/P-123 with same data → same result every time
```

**PATCH may not be**: Depends on the patch operations.
```
PATCH /patients/P-123 {"visits": visits + 1} → different result each time
```

### Real-World Hospital Examples

```java
@RestController
@RequestMapping("/api")
public class HospitalUpdateController {
    
    // Update patient's complete record (PUT)
    @PutMapping("/patients/{id}")
    public ResponseEntity<Patient> replacePatient(
        @PathVariable String id,
        @Valid @RequestBody Patient patient
    ) {
        if (!patientService.existsById(id)) {
            return ResponseEntity.notFound().build();
        }
        
        patient.setId(id);
        Patient updated = patientService.replace(patient);
        return ResponseEntity.ok(updated);
    }
    
    // Update only contact info (PATCH)
    @PatchMapping("/patients/{id}/contact")
    public ResponseEntity<Patient> updateContact(
        @PathVariable String id,
        @RequestBody ContactInfo contactInfo
    ) {
        Patient patient = patientService.findById(id)
            .orElseThrow(() -> new PatientNotFoundException(id));
        
        patient.setEmail(contactInfo.getEmail());
        patient.setPhoneNumber(contactInfo.getPhoneNumber());
        patient.setAddress(contactInfo.getAddress());
        
        Patient updated = patientService.save(patient);
        return ResponseEntity.ok(updated);
    }
    
    // Reschedule appointment (PATCH)
    @PatchMapping("/appointments/{id}/reschedule")
    public ResponseEntity<Appointment> reschedule(
        @PathVariable String id,
        @RequestBody RescheduleRequest request
    ) {
        Appointment appointment = appointmentService.findById(id)
            .orElseThrow(() -> new AppointmentNotFoundException(id));
        
        // Check if new time is available
        if (!appointmentService.isTimeAvailable(
            appointment.getDoctorId(),
            request.getNewTime()
        )) {
            return ResponseEntity
                .status(HttpStatus.CONFLICT)
                .build();
        }
        
        appointment.setScheduledTime(request.getNewTime());
        appointment.setReason(request.getReason());
        
        Appointment updated = appointmentService.save(appointment);
        return ResponseEntity.ok(updated);
    }
}
```

### Checkpoint Questions

**Q1**: A client calls your PUT endpoint three times with the same data. What should happen on the third call compared to the first?

**A1**: **Exactly the same result** (PUT is idempotent).

```java
@PutMapping("/api/patients/{id}")
public ResponseEntity<Patient> replacePatient(
    @PathVariable String id,
    @RequestBody Patient patient
) {
    patient.setId(id);
    Patient updated = patientService.replace(patient);
    return ResponseEntity.ok(updated);  // Same result every time
}
```

**Explanation**:
- Call 1: Patient data replaced → **200 OK** + updated patient
- Call 2: Same data replaces patient (no change) → **200 OK** + same patient
- Call 3: Same data replaces patient (no change) → **200 OK** + same patient

**Database state after call 3**: Identical to state after call 1.

**Why idempotency matters**: Network reliability. If a request times out, client can safely retry without worrying about side effects.

---

**Q2**: Your PATCH endpoint receives:
```json
{
  "email": null
}
```
Should you:
A) Set the email to `null` in the database
B) Ignore this field (keep existing email)

**A2**: **It depends on your API contract**, but typically **A) Set to `null`** for explicit nulls.

**Implementation**:
```java
@PatchMapping("/api/patients/{id}")
public ResponseEntity<Patient> patch(
    @PathVariable String id,
    @RequestBody Map<String, Object> updates
) {
    Patient patient = patientService.findById(id).orElseThrow();
    
    // Check if "email" key exists in the map
    if (updates.containsKey("email")) {
        // Key exists, so client wants to update it
        patient.setEmail((String) updates.get("email"));  // May be null
    }
    // If key doesn't exist, don't touch the email field
    
    return ResponseEntity.ok(patientService.save(patient));
}
```

**Distinction**:
- `{"email": null}` → "Set email to null" (key present, value null)
- `{}` → "Don't change email" (key absent)

**Alternative API design**: Reject `null` values and use a separate endpoint like `DELETE /patients/{id}/email` to clear the field.

---

**Q3**: You need an endpoint to increment a patient's visit count. Which HTTP method is most appropriate: PUT or PATCH?

**A3**: **PATCH** (but this specific operation is not idempotent).

```java
@PatchMapping("/patients/{id}/increment-visits")
public ResponseEntity<Patient> incrementVisits(@PathVariable String id) {
    Patient patient = patientService.findById(id).orElseThrow();
    patient.setVisitCount(patient.getVisitCount() + 1);
    Patient updated = patientService.save(patient);
    return ResponseEntity.ok(updated);
}
```

**Why PATCH**: You're partially updating (one field: visitCount).

**Why NOT PUT**: You don't have the complete patient resource to replace.

**Idempotency concern**: Calling this multiple times increments multiple times (not idempotent). 

**Alternative design** (idempotent):
```java
@PutMapping("/patients/{id}/visits/{visitNumber}")
public ResponseEntity<Void> recordVisit(
    @PathVariable String id,
    @PathVariable int visitNumber
) {
    patientService.recordVisit(id, visitNumber);
    return ResponseEntity.noContent().build();
}
```
Now calling `PUT /patients/P-123/visits/5` multiple times is idempotent—it records visit #5 (same result each time).

---

## Step 8: Deleting Data & Error Handling

DELETE operations remove resources. We'll also cover comprehensive error handling for REST APIs.

### Basic DELETE Operation

```java
@DeleteMapping("/api/patients/{id}")
public ResponseEntity<Void> deletePatient(@PathVariable String id) {
    patientService.deleteById(id);
    return ResponseEntity.noContent().build();  // 204 NO CONTENT
}
```

**Status 204 NO CONTENT**: Success, but no response body (nothing to return—resource is gone).

### Handling "Resource Not Found" on DELETE

**Question**: What if the resource doesn't exist? Should you return 404?

**Two philosophies**:

**Philosophy 1: Return 404 if not found**
```java
@DeleteMapping("/api/patients/{id}")
public ResponseEntity<Void> deletePatient(@PathVariable String id) {
    if (!patientService.existsById(id)) {
        return ResponseEntity.notFound().build();  // 404
    }
    patientService.deleteById(id);
    return ResponseEntity.noContent().build();  // 204
}
```

**Philosophy 2: Return 204 regardless (idempotent DELETE)**
```java
@DeleteMapping("/api/patients/{id}")
public ResponseEntity<Void> deletePatient(@PathVariable String id) {
    try {
        patientService.deleteById(id);
    } catch (EmptyResultDataAccessException e) {
        // Resource didn't exist, but the outcome is the same: it's gone
    }
    return ResponseEntity.noContent().build();  // 204
}
```

**Reasoning for Philosophy 2**: After DELETE, the resource doesn't exist. Whether it existed before is irrelevant to the client—goal achieved.

**Common practice**: Philosophy 2 (makes DELETE idempotent).

### Soft Delete vs Hard Delete

**Hard Delete**: Physically remove from database
```java
@DeleteMapping("/api/patients/{id}")
public ResponseEntity<Void> hardDelete(@PathVariable String id) {
    patientRepository.deleteById(id);  // Gone forever
    return ResponseEntity.noContent().build();
}
```

**Soft Delete**: Mark as deleted, keep in database
```java
@DeleteMapping("/api/patients/{id}")
public ResponseEntity<Void> softDelete(@PathVariable String id) {
    Patient patient = patientService.findById(id).orElseThrow();
    patient.setStatus(PatientStatus.DELETED);
    patient.setDeletedAt(LocalDateTime.now());
    patientService.save(patient);
    return ResponseEntity.noContent().build();
}
```

**Or use PATCH for soft delete**:
```java
@PatchMapping("/api/patients/{id}")
public ResponseEntity<Patient> deactivate(
    @PathVariable String id,
    @RequestBody Map<String, Object> updates
) {
    if ("INACTIVE".equals(updates.get("status"))) {
        Patient patient = patientService.findById(id).orElseThrow();
        patient.setStatus(PatientStatus.INACTIVE);
        return ResponseEntity.ok(patientService.save(patient));
    }
    // ... handle other updates
}
```

### Cascading Deletes & Referential Integrity

**Scenario**: Deleting a patient who has appointments, lab results, and prescriptions.

```java
@DeleteMapping("/api/patients/{id}")
public ResponseEntity<?> deletePatient(@PathVariable String id) {
    Patient patient = patientService.findById(id).orElseThrow();
    
    // Check for dependent data
    if (appointmentService.hasUpcomingAppointments(id)) {
        return ResponseEntity
            .status(HttpStatus.CONFLICT)
            .body(Map.of(
                "error", "Cannot delete patient",
                "message", "Patient has upcoming appointments",
                "suggestion", "Cancel appointments first or deactivate patient instead"
            ));
    }
    
    // Safe to delete (or cascade delete related entities)
    patientService.deleteById(id);
    return ResponseEntity.noContent().build();
}
```

### Global Exception Handling with @RestControllerAdvice

Instead of try-catch in every controller method, handle exceptions globally:

```java
@RestControllerAdvice
public class GlobalExceptionHandler {
    
    // Handle custom exceptions
    @ExceptionHandler(PatientNotFoundException.class)
    public ResponseEntity<?> handlePatientNotFound(PatientNotFoundException ex) {
        return ResponseEntity
            .status(HttpStatus.NOT_FOUND)
            .body(Map.of(
                "error", "Patient not found",
                "message", ex.getMessage(),
                "timestamp", LocalDateTime.now()
            ));
    }
    
    // Handle validation errors
    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<?> handleValidation(MethodArgumentNotValidException ex) {
        Map<String, String> errors = ex.getBindingResult()
            .getFieldErrors()
            .stream()
            .collect(Collectors.toMap(
                FieldError::getField,
                FieldError::getDefaultMessage
            ));
        
        return ResponseEntity
            .status(HttpStatus.BAD_REQUEST)
            .body(Map.of(
                "error", "Validation failed",
                "fields", errors,
                "timestamp", LocalDateTime.now()
            ));
    }
    
    // Handle illegal state (business logic errors)
    @ExceptionHandler(IllegalStateException.class)
    public ResponseEntity<?> handleIllegalState(IllegalStateException ex) {
        return ResponseEntity
            .status(HttpStatus.CONFLICT)
            .body(Map.of(
                "error", "Operation not allowed",
                "message", ex.getMessage(),
                "timestamp", LocalDateTime.now()
            ));
    }
    
    // Catch-all for unexpected errors
    @ExceptionHandler(Exception.class)
    public ResponseEntity<?> handleGeneral(Exception ex) {
        // Log the exception
        log.error("Unexpected error", ex);
        
        return ResponseEntity
            .status(HttpStatus.INTERNAL_SERVER_ERROR)
            .body(Map.of(
                "error", "Internal server error",
                "message", "An unexpected error occurred",
                "timestamp", LocalDateTime.now()
            ));
    }
}
```

### Custom Exception Classes

```java
@ResponseStatus(HttpStatus.NOT_FOUND)
public class PatientNotFoundException extends RuntimeException {
    public PatientNotFoundException(String id) {
        super("Patient not found with ID: " + id);
    }
}

@ResponseStatus(HttpStatus.CONFLICT)
public class AppointmentConflictException extends RuntimeException {
    public AppointmentConflictException(String message) {
        super(message);
    }
}

@ResponseStatus(HttpStatus.FORBIDDEN)
public class InsufficientPermissionsException extends RuntimeException {
    public InsufficientPermissionsException(String message) {
        super(message);
    }
}
```

**Usage in controller**:
```java
@GetMapping("/api/patients/{id}")
public Patient getPatient(@PathVariable String id) {
    return patientService.findById(id)
        .orElseThrow(() -> new PatientNotFoundException(id));
    // Exception handler converts to 404 response automatically
}
```

### RFC 7807: Problem Details for HTTP APIs

**Standard format** for error responses:

```java
public class ProblemDetail {
    private String type;      // URI to problem type documentation
    private String title;     // Short, human-readable summary
    private int status;       // HTTP status code
    private String detail;    // Detailed explanation
    private String instance;  // URI to this specific occurrence
}
```

**Example response**:
```json
{
  "type": "https://api.hospital.com/errors/patient-not-found",
  "title": "Patient Not Found",
  "status": 404,
  "detail": "Patient with ID P-12345 does not exist in the system",
  "instance": "/api/patients/P-12345"
}
```

**Spring Boot 3 native support**:
```java
@ExceptionHandler(PatientNotFoundException.class)
public ProblemDetail handlePatientNotFound(PatientNotFoundException ex) {
    ProblemDetail problem = ProblemDetail.forStatus(HttpStatus.NOT_FOUND);
    problem.setTitle("Patient Not Found");
    problem.setDetail(ex.getMessage());
    return problem;
}
```

### Real-World Hospital Examples

```java
@RestController
@RequestMapping("/api")
public class HospitalDeleteController {
    
    // Delete patient (with safety checks)
    @DeleteMapping("/patients/{id}")
    public ResponseEntity<?> deletePatient(@PathVariable String id) {
        Patient patient = patientService.findById(id)
            .orElseThrow(() -> new PatientNotFoundException(id));
        
        // Business rule: Can't delete if active treatments
        if (treatmentService.hasActiveTreatments(id)) {
            return ResponseEntity
                .status(HttpStatus.CONFLICT)
                .body(Map.of(
                    "error", "Cannot delete patient",
                    "message", "Patient has active treatments",
                    "activeTreatments", treatmentService.countActive(id)
                ));
        }
        
        patientService.deleteById(id);
        return ResponseEntity.noContent().build();
    }
    
    // Cancel appointment
    @DeleteMapping("/appointments/{id}")
    public ResponseEntity<?> cancelAppointment(@PathVariable String id) {
        Appointment appointment = appointmentService.findById(id)
            .orElseThrow(() -> new AppointmentNotFoundException(id));
        
        // Business rule: Can't cancel if within 24 hours
        if (ChronoUnit.HOURS.between(LocalDateTime.now(), appointment.getScheduledTime()) < 24) {
            return ResponseEntity
                .status(HttpStatus.CONFLICT)
                .body(Map.of(
                    "error", "Cannot cancel",
                    "message", "Appointments cannot be cancelled within 24 hours of scheduled time",
                    "cancellationPolicy", "Please contact reception for last-minute cancellations"
                ));
        }
        
        appointmentService.cancel(id);
        return ResponseEntity.noContent().build();
    }
    
    // Revoke prescription (soft delete)
    @DeleteMapping("/prescriptions/{id}")
    public ResponseEntity<Void> revokePrescription(@PathVariable String id) {
        Prescription prescription = prescriptionService.findById(id)
            .orElseThrow(() -> new PrescriptionNotFoundException(id));
        
        prescription.setStatus(PrescriptionStatus.REVOKED);
        prescription.setRevokedAt(LocalDateTime.now());
        prescriptionService.save(prescription);
        
        return ResponseEntity.noContent().build();
    }
}
```

### Checkpoint Questions

**Q1**: A client calls `DELETE /api/patients/P-99999` but that patient doesn't exist. Your code throws `EmptyResultDataAccessException`. What HTTP status should you return: 404 or 204?

**A1**: **Both are valid**, depending on your API design philosophy:

**Return 404 (explicit)**:
```java
@DeleteMapping("/api/patients/{id}")
public ResponseEntity<Void> delete(@PathVariable String id) {
    if (!patientService.existsById(id)) {
        return ResponseEntity.notFound().build();  // 404
    }
    patientService.deleteById(id);
    return ResponseEntity.noContent().build();  // 204
}
```
**Pro**: Client knows resource didn't exist
**Con**: DELETE is not idempotent (repeated calls give different responses)

**Return 204 (idempotent)**:
```java
@DeleteMapping("/api/patients/{id}")
public ResponseEntity<Void> delete(@PathVariable String id) {
    try {
        patientService.deleteById(id);
    } catch (EmptyResultDataAccessException e) {
        // Ignore—goal achieved: resource doesn't exist
    }
    return ResponseEntity.noContent().build();  // 204 always
}
```
**Pro**: Idempotent—safe to retry, same result every time
**Con**: Client can't distinguish "deleted" vs "never existed"

**Recommendation**: Return 204 (idempotent DELETE) unless your API needs strict auditing of what existed.

---

**Q2**: Your endpoint deletes a doctor record, but the doctor has 50 upcoming appointments. What should happen?

**A2**: **Return 409 Conflict** and explain the issue:

```java
@DeleteMapping("/api/doctors/{id}")
public ResponseEntity<?> deleteDoctor(@PathVariable String id) {
    Doctor doctor = doctorService.findById(id).orElseThrow();
    
    List<Appointment> upcoming = appointmentService.findUpcomingByDoctor(id);
    
    if (!upcoming.isEmpty()) {
        return ResponseEntity
            .status(HttpStatus.CONFLICT)
            .body(Map.of(
                "error", "Cannot delete doctor",
                "message", "Doctor has " + upcoming.size() + " upcoming appointments",
                "upcomingAppointments", upcoming.size(),
                "suggestions", List.of(
                    "Reassign appointments to another doctor",
                    "Deactivate the doctor instead of deleting",
                    "Cancel all appointments first"
                )
            ));
    }
    
    doctorService.deleteById(id);
    return ResponseEntity.noContent().build();
}
```

**Status code 409 Conflict**: Operation conflicts with current state (doctor has appointments).

**Alternative**: Offer a query param for force delete:
```java
@DeleteMapping("/api/doctors/{id}")
public ResponseEntity<?> deleteDoctor(
    @PathVariable String id,
    @RequestParam(defaultValue = "false") boolean force
) {
    Doctor doctor = doctorService.findById(id).orElseThrow();
    
    if (!force && appointmentService.hasUpcoming(id)) {
        return ResponseEntity.status(HttpStatus.CONFLICT).body(...);
    }
    
    if (force) {
        appointmentService.cancelAllForDoctor(id);  // Cascade cancel
    }
    
    doctorService.deleteById(id);
    return ResponseEntity.noContent().build();
}
```

---

**Q3**: Your exception handler returns this for a 500 error:
```json
{
  "error": "NullPointerException",
  "message": "Cannot invoke String.length() because local variable 'patientEmail' is null",
  "stackTrace": "at com.hospital.service.PatientService.sendEmail(PatientService.java:145)..."
}
```
Is this a good practice?

**A3**: **No! Security risk**—exposing internal implementation details.

**Problems**:
- Reveals internal class/method names (helps attackers understand your system)
- Shows file paths and line numbers (sensitive information)
- Exposes variable names and logic flow

**Better approach**:
```java
@ExceptionHandler(Exception.class)
public ResponseEntity<?> handleGeneral(Exception ex) {
    // Log full details server-side
    log.error("Unexpected error", ex);
    
    // Return generic error to client
    return ResponseEntity
        .status(HttpStatus.INTERNAL_SERVER_ERROR)
        .body(Map.of(
            "error", "Internal server error",
            "message", "An unexpected error occurred. Please contact support.",
            "timestamp", LocalDateTime.now(),
            "errorId", UUID.randomUUID().toString()  // For support to track in logs
        ));
}
```

**Response**:
```json
{
  "error": "Internal server error",
  "message": "An unexpected error occurred. Please contact support.",
  "timestamp": "2025-12-31T14:30:00Z",
  "errorId": "a1b2c3d4-e5f6-7890-abcd-ef1234567890"
}
```

**Benefits**:
- No sensitive information leaked
- User gets friendly message
- Support can use `errorId` to find details in server logs
- Production-ready security

---

## Step 9: CORS - Enabling Cross-Origin Requests

Modern apps often have frontend (React/Angular) on one domain calling APIs on another domain. Browsers block this by default—CORS allows it.

### The Same-Origin Policy Problem

**Scenario**:
- Your React app runs on: `http://localhost:3000`
- Your Spring API runs on: `http://localhost:8080`
- React tries to call: `GET http://localhost:8080/api/patients`

**Browser blocks it!** Error: "Cross-Origin Request Blocked"

**Why?** Security—prevents malicious sites from stealing data.

### What is CORS?

**CORS (Cross-Origin Resource Sharing)**: A mechanism using HTTP headers to tell browsers it's safe to allow cross-origin requests.

**How it works**:
1. Browser sends **preflight request** (OPTIONS method)
2. Server responds with allowed origins, methods, headers
3. Browser proceeds with actual request if allowed

### Enabling CORS with @CrossOrigin

**On a single controller**:
```java
@RestController
@RequestMapping("/api/patients")
@CrossOrigin(origins = "http://localhost:3000")
public class PatientController {
    // All endpoints in this controller allow requests from localhost:3000
}
```

**On a single method**:
```java
@GetMapping("/api/patients")
@CrossOrigin(origins = "http://localhost:3000")
public List<Patient> list() {
    return patientService.findAll();
}
```

**Multiple origins**:
```java
@CrossOrigin(origins = {
    "http://localhost:3000",
    "https://hospital-app.com",
    "https://staging.hospital-app.com"
})
```

**Allow all origins (development only!)**:
```java
@CrossOrigin(origins = "*")  // ⚠️ Not for production!
```

### Global CORS Configuration

Instead of annotating every controller, configure globally:

```java
@Configuration
public class WebConfig implements WebMvcConfigurer {
    
    @Override
    public void addCorsMappings(CorsRegistry registry) {
        registry.addMapping("/api/**")  // Apply to all /api/* endpoints
            .allowedOrigins("http://localhost:3000", "https://hospital-app.com")
            .allowedMethods("GET", "POST", "PUT", "PATCH", "DELETE")
            .allowedHeaders("*")
            .allowCredentials(true)
            .maxAge(3600);  // Cache preflight response for 1 hour
    }
}
```

### CORS Configuration Options

```java
registry.addMapping("/api/**")
    // Which domains can make requests
    .allowedOrigins("http://localhost:3000")
    
    // Or use patterns (Spring Boot 2.4+)
    .allowedOriginPatterns("https://*.hospital-app.com")
    
    // Which HTTP methods are allowed
    .allowedMethods("GET", "POST", "PUT", "DELETE")
    
    // Which headers can be sent
    .allowedHeaders("Content-Type", "Authorization")
    
    // Which response headers client can access
    .exposedHeaders("Location", "X-Total-Count")
    
    // Allow cookies/auth headers
    .allowCredentials(true)
    
    // Cache preflight for 1 hour (reduces OPTIONS requests)
    .maxAge(3600);
```

### CORS Preflight Requests

For certain requests, browsers send a **preflight** OPTIONS request first:

**Triggers preflight**:
- Methods other than GET, POST, HEAD
- Custom headers (e.g., Authorization)
- Content-Type other than `application/x-www-form-urlencoded`, `multipart/form-data`, or `text/plain`

**Example preflight**:
```
OPTIONS /api/patients HTTP/1.1
Origin: http://localhost:3000
Access-Control-Request-Method: DELETE
Access-Control-Request-Headers: Authorization
```

**Server response**:
```
HTTP/1.1 200 OK
Access-Control-Allow-Origin: http://localhost:3000
Access-Control-Allow-Methods: GET, POST, PUT, DELETE
Access-Control-Allow-Headers: Authorization
Access-Control-Max-Age: 3600
```

**Then browser sends actual request**:
```
DELETE /api/patients/P-12345 HTTP/1.1
Origin: http://localhost:3000
Authorization: Bearer xyz123...
```

### Security Considerations

**❌ DON'T** allow all origins in production:
```java
.allowedOrigins("*")  // BAD for production!
```

**✅ DO** whitelist specific domains:
```java
.allowedOrigins(
    "https://hospital-app.com",
    "https://mobile.hospital-app.com"
)
```

**❌ DON'T** combine `allowedOrigins("*")` with `allowCredentials(true)`:
```java
// This configuration is INVALID and won't work
.allowedOrigins("*")
.allowCredentials(true)  // Can't use wildcards with credentials
```

**✅ DO** use `allowedOriginPatterns` if you need wildcards with credentials:
```java
.allowedOriginPatterns("https://*.hospital-app.com")
.allowCredentials(true)  // Now it works
```

### Real-World Configuration

```java
@Configuration
public class CorsConfig implements WebMvcConfigurer {
    
    @Value("${app.cors.allowed-origins}")
    private String[] allowedOrigins;
    
    @Override
    public void addCorsMappings(CorsRegistry registry) {
        registry.addMapping("/api/**")
            .allowedOrigins(allowedOrigins)  // From application.properties
            .allowedMethods("GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS")
            .allowedHeaders("*")
            .exposedHeaders("Location", "X-Total-Count", "X-Page-Number")
            .allowCredentials(true)
            .maxAge(3600);
    }
}
```

**application.properties**:
```properties
# Development
app.cors.allowed-origins=http://localhost:3000,http://localhost:4200

# Production
# app.cors.allowed-origins=https://hospital-app.com,https://mobile.hospital-app.com
```

### Checkpoint Questions

**Q1**: Your React app on `https://app.hospital.com` calls your API on `https://api.hospital.com`. The browser blocks it. Why? They're the same domain, right?

**A1**: **No, they're different origins!** Same-origin requires ALL three to match:
- **Protocol**: `https`
- **Domain**: `app.hospital.com` vs `api.hospital.com` ← Different!
- **Port**: (default 443 for HTTPS)

**Solution**: Enable CORS:
```java
@CrossOrigin(origins = "https://app.hospital.com")
```

**Interesting cases**:
- `http://hospital.com` vs `https://hospital.com` → Different (protocol)
- `hospital.com` vs `www.hospital.com` → Different (subdomain)
- `localhost:3000` vs `localhost:8080` → Different (port)

---

**Q2**: You configure:
```java
@CrossOrigin(
    origins = "*",
    allowCredentials = true
)
```
Your API still doesn't work. Why?

**A2**: **Invalid configuration!** Can't use wildcard `*` with `allowCredentials = true`.

**Why?** Security—allowing all origins to send credentials (cookies, auth headers) is too permissive.

**Fix #1**: Specify exact origins:
```java
@CrossOrigin(
    origins = {"http://localhost:3000", "https://hospital-app.com"},
    allowCredentials = true
)
```

**Fix #2**: Use patterns:
```java
@CrossOrigin(
    originPatterns = "https://*.hospital-app.com",
    allowCredentials = true
)
```

---

**Q3**: Your OPTIONS preflight requests are slow, taking 200ms each. Your React app makes 20 API calls on page load. How can you optimize?

**A3**: Increase `maxAge` to cache preflight responses:

```java
@Configuration
public class CorsConfig implements WebMvcConfigurer {
    @Override
    public void addCorsMappings(CorsRegistry registry) {
        registry.addMapping("/api/**")
            .allowedOrigins("http://localhost:3000")
            .allowedMethods("GET", "POST", "PUT", "DELETE")
            .maxAge(86400);  // Cache for 24 hours (86400 seconds)
    }
}
```

**Effect**:
- **Before**: 20 OPTIONS requests (20 × 200ms = 4 seconds wasted)
- **After**: 1 OPTIONS request on first call, then cached for 24 hours

**Browser behavior**: After first preflight, browser reuses the cached CORS permission for 24 hours, skipping redundant OPTIONS requests.

**Trade-off**: If you change CORS config, clients might use stale cached permissions for up to 24 hours. Shorter `maxAge` for frequently changing configs.

---

## Step 10: Spring Data REST - Auto-Generated APIs

Spring Data REST automatically exposes REST endpoints for your Spring Data repositories. Zero controller code required!

### Adding Spring Data REST

**Maven dependency**:
```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-rest</artifactId>
</dependency>
```

**That's it!** Just by adding this dependency, Spring Boot autoconfigures REST endpoints for all your repositories.

### What Gets Generated?

Given these repositories:
```java
public interface PatientRepository extends JpaRepository<Patient, String> {
}

public interface AppointmentRepository extends JpaRepository<Appointment, Long> {
}
```

**Spring Data REST automatically creates**:
```
GET    /patients              → List all patients
GET    /patients/{id}         → Get patient by ID
POST   /patients              → Create new patient
PUT    /patients/{id}         → Replace patient
PATCH  /patients/{id}         → Update patient fields
DELETE /patients/{id}         → Delete patient

GET    /appointments          → List all appointments
GET    /appointments/{id}     → Get appointment by ID
POST   /appointments          → Create appointment
PUT    /appointments/{id}     → Replace appointment
PATCH  /appointments/{id}     → Update appointment
DELETE /appointments/{id}     → Delete appointment
```

### Hypermedia (HATEOAS) Links

Responses include hyperlinks:

**Request**: `GET /patients/P-12345`

**Response**:
```json
{
  "id": "P-12345",
  "name": "John Doe",
  "email": "john@example.com",
  "_links": {
    "self": {
      "href": "http://localhost:8080/patients/P-12345"
    },
    "patient": {
      "href": "http://localhost:8080/patients/P-12345"
    },
    "appointments": {
      "href": "http://localhost:8080/patients/P-12345/appointments"
    }
  }
}
```

**Benefit**: Client can navigate API by following links (self-documenting API).

### Customizing the Base Path

Avoid collisions with your custom controllers:

```properties
# application.properties
spring.data.rest.base-path=/data-api
```

**Now endpoints are**:
- `/data-api/patients`
- `/data-api/appointments`

Your custom controllers on `/api/*` remain untouched.

### Customizing Resource Names

By default, Spring Data REST pluralizes entity names (sometimes incorrectly).

**Problem**: `Diagnosis` → `/diagnosises` (wrong!)

**Solution**: Use `@RepositoryRestResource`:

```java
@RepositoryRestResource(path = "diagnoses", collectionResourceRel = "diagnoses")
public interface DiagnosisRepository extends JpaRepository<Diagnosis, Long> {
}
```

**Now**: `/data-api/diagnoses` (correct!)

### Customizing at Entity Level

```java
@Entity
@RestResource(path = "patients", rel = "patients")
public class Patient {
    // ...
}
```

### Exposing Query Methods

Custom query methods in repositories become endpoints:

```java
public interface PatientRepository extends JpaRepository<Patient, String> {
    
    List<Patient> findByDepartment(String department);
    
    List<Patient> findByAgeGreaterThan(int age);
}
```

**Spring Data REST exposes**:
```
GET /patients/search/findByDepartment?department=Cardiology
GET /patients/search/findByAgeGreaterThan?age=65
```

### Hiding Endpoints

**Hide a specific query method**:
```java
@RestResource(exported = false)
List<Patient> findBySecurityLevel(int level);
```

**Hide entire repository** (no endpoints generated):
```java
@RepositoryRestResource(exported = false)
public interface InternalAuditRepository extends JpaRepository<AuditLog, Long> {
}
```

### Projection: Customizing Response Shape

**Problem**: Entity has too many fields, or you want to flatten nested objects.

**Define a projection**:
```java
@Projection(name = "summary", types = Patient.class)
public interface PatientSummary {
    String getId();
    String getName();
    String getEmail();
    // Omit other fields
}
```

**Use it**:
```
GET /patients?projection=summary
GET /patients/P-12345?projection=summary
```

**Response** (only selected fields):
```json
{
  "id": "P-12345",
  "name": "John Doe",
  "email": "john@example.com",
  "_links": { ... }
}
```

### Event Handlers: Business Logic on REST Operations

**Scenario**: Send email when patient is created.

```java
@RepositoryEventHandler(Patient.class)
@Component
public class PatientEventHandler {
    
    @Autowired
    private EmailService emailService;
    
    @HandleBeforeCreate
    public void handleBeforeCreate(Patient patient) {
        // Validation or preprocessing
        patient.setRegisteredAt(LocalDateTime.now());
    }
    
    @HandleAfterCreate
    public void handleAfterCreate(Patient patient) {
        // Send welcome email
        emailService.sendWelcome(patient.getEmail());
    }
    
    @HandleBeforeDelete
    public void handleBeforeDelete(Patient patient) {
        // Prevent deletion if active
        if (patient.getStatus() == PatientStatus.ACTIVE) {
            throw new IllegalStateException("Cannot delete active patient");
        }
    }
}
```

**Available hooks**:
- `@HandleBeforeCreate`, `@HandleAfterCreate`
- `@HandleBeforeSave`, `@HandleAfterSave`
- `@HandleBeforeDelete`, `@HandleAfterDelete`
- `@HandleBeforeLinkSave`, `@HandleAfterLinkSave`

### Validation with Spring Data REST

Works automatically with Bean Validation:

```java
@Entity
public class Patient {
    @NotBlank
    private String name;
    
    @Email
    private String email;
    
    @Past
    private LocalDate dateOfBirth;
}
```

**Invalid POST request** → **400 Bad Request** with validation errors (automatic).

### Real-World Configuration

```java
@Configuration
public class SpringDataRestConfig implements RepositoryRestConfigurer {
    
    @Override
    public void configureRepositoryRestConfiguration(
        RepositoryRestConfiguration config,
        CorsRegistry cors
    ) {
        // Set base path
        config.setBasePath("/data-api");
        
        // Expose IDs in responses (hidden by default)
        config.exposeIdsFor(Patient.class, Appointment.class, Doctor.class);
        
        // Default page size
        config.setDefaultPageSize(20);
        config.setMaxPageSize(100);
        
        // Return response body after POST/PUT
        config.setReturnBodyOnCreate(true);
        config.setReturnBodyOnUpdate(true);
        
        // CORS for Spring Data REST endpoints
        cors.addMapping("/data-api/**")
            .allowedOrigins("http://localhost:3000");
    }
}
```

### When to Use Spring Data REST?

**✅ Use it when**:
- Rapid prototyping (instant CRUD API)
- Simple CRUD operations with no complex business logic
- Internal admin tools
- Microservices with straightforward data access

**❌ Don't use it when**:
- Complex business logic on create/update
- Custom validation beyond Bean Validation
- Need precise control over API structure
- Security requires method-level access control
- API design differs significantly from data model

**Hybrid approach** (common): Use Spring Data REST for some entities, custom controllers for others.

### Checkpoint Questions

**Q1**: You add Spring Data REST and suddenly get a `/patients` endpoint, but you already have `PatientController` with `@GetMapping("/patients")`. What happens?

**A1**: **Both endpoints exist**, potentially causing conflicts:

**Your custom controller**: `/patients`
**Spring Data REST**: `/patients` (if no base path set)

**Solution 1**: Set base path for Spring Data REST:
```properties
spring.data.rest.base-path=/data-api
```
Now:
- Custom controller: `/patients`
- Spring Data REST: `/data-api/patients`

**Solution 2**: Hide specific repository:
```java
@RepositoryRestResource(exported = false)
public interface PatientRepository extends JpaRepository<Patient, String> {
}
```

**Recommendation**: Always set a base path for Spring Data REST to avoid collisions.

---

**Q2**: Your `Patient` entity has a `password` field. Spring Data REST exposes it in GET responses. How do you hide it?

**A2**: Use `@JsonIgnore`:

```java
@Entity
public class Patient {
    private String id;
    private String name;
    
    @JsonIgnore
    private String password;  // Won't appear in JSON
}
```

**Better**: Use projections to explicitly control what's exposed:
```java
@Projection(name = "safe", types = Patient.class)
public interface SafePatientProjection {
    String getId();
    String getName();
    String getEmail();
    // No password field!
}
```

**Set as default projection**:
```java
@RepositoryRestResource(excerptProjection = SafePatientProjection.class)
public interface PatientRepository extends JpaRepository<Patient, String> {
}
```

---

**Q3**: You want to prevent deletion of patients via Spring Data REST. How?

**A3**: Three approaches:

**Approach 1**: Event handler with validation:
```java
@RepositoryEventHandler(Patient.class)
@Component
public class PatientEventHandler {
    @HandleBeforeDelete
    public void preventDelete(Patient patient) {
        throw new IllegalStateException("Patient deletion not allowed via API");
    }
}
```

**Approach 2**: Hide the DELETE endpoint:
```java
@RestResource(exported = false)
void deleteById(String id);  // Add to repository interface
```

**Approach 3**: Custom security rules:
```java
@PreAuthorize("hasRole('ADMIN')")
@RepositoryRestResource
public interface PatientRepository extends JpaRepository<Patient, String> {
}
```

**Recommendation**: Approach 1 (event handler)—provides clear error message to client.

---

## Step 11: Paging, Sorting & Advanced Spring Data REST

Large datasets need pagination. Spring Data REST provides this out-of-the-box.

### Default Pagination

**Request**: `GET /data-api/patients`

**Response** includes pagination metadata:
```json
{
  "_embedded": {
    "patients": [ /* patient objects */ ]
  },
  "page": {
    "size": 20,
    "totalElements": 347,
    "totalPages": 18,
    "number": 0
  },
  "_links": {
    "first": { "href": "http://localhost:8080/data-api/patients?page=0" },
    "self": { "href": "http://localhost:8080/data-api/patients" },
    "next": { "href": "http://localhost:8080/data-api/patients?page=1" },
    "last": { "href": "http://localhost:8080/data-api/patients?page=17" }
  }
}
```

### Query Parameters for Pagination

```
GET /patients?page=0&size=10
```

**Parameters**:
- `page`: Page number (0-indexed)
- `size`: Items per page
- `sort`: Sort field and direction

**Examples**:
```
/patients?page=2&size=25              → Page 3, 25 items
/patients?size=5                       → First page, 5 items
/patients?page=0&size=10&sort=name    → Sort by name ascending
/patients?sort=age,desc                → Sort by age descending
```

### Multiple Sort Fields

```
GET /patients?sort=department,asc&sort=name,asc
```

**Result**: Sort by department, then by name within each department.

### Sorting in Custom Query Methods

```java
public interface AppointmentRepository extends JpaRepository<Appointment, Long> {
    
    // Supports sorting
    List<Appointment> findByDoctorId(String doctorId, Sort sort);
    
    // Supports pagination
    Page<Appointment> findByStatus(AppointmentStatus status, Pageable pageable);
}
```

**Usage**:
```
GET /appointments/search/findByDoctorId?doctorId=D-123&sort=scheduledTime,desc
GET /appointments/search/findByStatus?status=SCHEDULED&page=0&size=20
```

### Configuring Pagination Defaults

```java
@Configuration
public class RestConfig implements RepositoryRestConfigurer {
    @Override
    public void configureRepositoryRestConfiguration(
        RepositoryRestConfiguration config,
        CorsRegistry cors
    ) {
        config.setDefaultPageSize(25);        // Default: 20
        config.setMaxPageSize(100);            // Prevent huge requests
        config.setPageParamName("pageNum");    // Change param name
        config.setSizeParamName("pageSize");   // Change param name
    }
}
```

### Disabling Pagination for Specific Repository

```java
@RepositoryRestResource
public interface SmallDataRepository extends JpaRepository<SmallEntity, Long> {
    
    // Return all without pagination
    @RestResource(path = "all", rel = "all")
    @Override
    List<SmallEntity> findAll();
}
```

### Implementing Pagination in Custom Controllers

```java
@GetMapping("/api/patients")
public Page<Patient> list(
    @RequestParam(defaultValue = "0") int page,
    @RequestParam(defaultValue = "20") int size,
    @RequestParam(defaultValue = "name") String sortBy,
    @RequestParam(defaultValue = "asc") String sortDir
) {
    Sort.Direction direction = sortDir.equalsIgnoreCase("asc") 
        ? Sort.Direction.ASC 
        : Sort.Direction.DESC;
    
    Pageable pageable = PageRequest.of(page, size, Sort.by(direction, sortBy));
    
    return patientRepository.findAll(pageable);
}
```

**Request**: `GET /api/patients?page=1&size=10&sortBy=dateOfBirth&sortDir=desc`

### Custom Headers for Pagination Metadata

Instead of including pagination in response body, use headers:

```java
@GetMapping("/api/patients")
public ResponseEntity<List<Patient>> list(Pageable pageable) {
    Page<Patient> page = patientRepository.findAll(pageable);
    
    HttpHeaders headers = new HttpHeaders();
    headers.add("X-Total-Count", String.valueOf(page.getTotalElements()));
    headers.add("X-Total-Pages", String.valueOf(page.getTotalPages()));
    headers.add("X-Current-Page", String.valueOf(page.getNumber()));
    headers.add("X-Page-Size", String.valueOf(page.getSize()));
    
    return ResponseEntity.ok()
        .headers(headers)
        .body(page.getContent());
}
```

**Response**:
```
HTTP/1.1 200 OK
X-Total-Count: 347
X-Total-Pages: 18
X-Current-Page: 0
X-Page-Size: 20

[
  { "id": "P-1", "name": "John Doe" },
  ...
]
```

### Checkpoint Questions

**Q1**: A client requests: `GET /patients?size=10000`. Your database has 500,000 patients. What could go wrong?

**A1**: **OutOfMemoryError!** Loading 10,000 entities into memory can crash the application.

**Solution**: Set maximum page size:
```java
config.setMaxPageSize(100);  // Enforce max
```

**Now**: Request for `size=10000` is capped at 100.

**Alternative**: Custom validation:
```java
@GetMapping("/api/patients")
public Page<Patient> list(
    @RequestParam(defaultValue = "20") int size,
    @RequestParam(defaultValue = "0") int page
) {
    if (size > 100) {
        throw new IllegalArgumentException("Max page size is 100");
    }
    return patientRepository.findAll(PageRequest.of(page, size));
}
```

---

**Q2**: Your API returns:
```json
{
  "page": {
    "number": 5,
    "totalPages": 4
  }
}
```
The client requested page 5, but there are only 4 pages. What should you return?

**A2**: Spring Data returns **empty content with correct page metadata**:

```json
{
  "_embedded": {
    "patients": []
  },
  "page": {
    "size": 20,
    "totalElements": 80,
    "totalPages": 4,
    "number": 5
  }
}
```

**HTTP status**: **200 OK** (not 404—empty page is valid data).

**Client responsibility**: Check `totalPages` before requesting beyond last page.

**Server can also**: Redirect to last page or return 400 Bad Request (API design choice).

---

**Q3**: You need to sort patients by: department (asc), then by registration date (desc). How do you construct the URL?

**A3**: Use multiple `sort` parameters:

```
GET /patients?sort=department,asc&sort=registeredAt,desc
```

**In code**:
```java
@GetMapping("/api/patients")
public Page<Patient> list(Pageable pageable) {
    // Spring automatically parses multiple sort params
    return patientRepository.findAll(pageable);
}
```

**Manual Sort construction**:
```java
Sort sort = Sort.by(
    Sort.Order.asc("department"),
    Sort.Order.desc("registeredAt")
);
Pageable pageable = PageRequest.of(page, size, sort);
```

---

## Step 12: REST Clients with RestTemplate

So far we've built APIs. Now let's consume them! RestTemplate is Spring's synchronous HTTP client.

### Creating a RestTemplate Instance

**Option 1: As a bean** (recommended):
```java
@Configuration
public class RestConfig {
    @Bean
    public RestTemplate restTemplate() {
        return new RestTemplate();
    }
}
```

**Then inject it**:
```java
@Service
public class ExternalLabService {
    @Autowired
    private RestTemplate restTemplate;
}
```

**Option 2: Create per-use** (less common):
```java
RestTemplate rest = new RestTemplate();
```

### GET Requests: Fetching Data

**getForObject()** - Returns the response body directly:

```java
public Patient getPatient(String id) {
    String url = "http://api.hospital.com/patients/{id}";
    
    Patient patient = restTemplate.getForObject(
        url,
        Patient.class,    // Response type
        id                // URL variable value
    );
    
    return patient;
}
```

**getForEntity()** - Returns ResponseEntity (includes headers, status):

```java
public Patient getPatientWithMetadata(String id) {
    String url = "http://api.hospital.com/patients/{id}";
    
    ResponseEntity<Patient> response = restTemplate.getForEntity(
        url,
        Patient.class,
        id
    );
    
    HttpStatus status = response.getStatusCode();
    HttpHeaders headers = response.getHeaders();
    Patient patient = response.getBody();
    
    return patient;
}
```

**With Map for URL variables**:
```java
Map<String, String> vars = new HashMap<>();
vars.put("id", "P-12345");

Patient patient = restTemplate.getForObject(
    "http://api.hospital.com/patients/{id}",
    Patient.class,
    vars
);
```

**With URI object**:
```java
URI uri = URI.create("http://api.hospital.com/patients/P-12345");
Patient patient = restTemplate.getForObject(uri, Patient.class);
```

### POST Requests: Creating Resources

**postForObject()** - Returns created resource:

```java
public Patient createPatient(Patient patient) {
    String url = "http://api.hospital.com/patients";
    
    Patient created = restTemplate.postForObject(
        url,
        patient,          // Request body
        Patient.class     // Response type
    );
    
    return created;
}
```

**postForLocation()** - Returns Location header (URI of new resource):

```java
public URI createPatientGetLocation(Patient patient) {
    String url = "http://api.hospital.com/patients";
    
    URI location = restTemplate.postForLocation(url, patient);
    // Returns: http://api.hospital.com/patients/P-12345
    
    return location;
}
```

**postForEntity()** - Returns full ResponseEntity:

```java
public Patient createPatientFullResponse(Patient patient) {
    String url = "http://api.hospital.com/patients";
    
    ResponseEntity<Patient> response = restTemplate.postForEntity(
        url,
        patient,
        Patient.class
    );
    
    if (response.getStatusCode() == HttpStatus.CREATED) {
        URI location = response.getHeaders().getLocation();
        System.out.println("Created at: " + location);
    }
    
    return response.getBody();
}
```

### PUT Requests: Updating Resources

**put()** - Returns void:

```java
public void updatePatient(String id, Patient patient) {
    String url = "http://api.hospital.com/patients/{id}";
    
    restTemplate.put(url, patient, id);
    // No return value—assumes success if no exception
}
```

### DELETE Requests: Removing Resources

**delete()** - Returns void:

```java
public void deletePatient(String id) {
    String url = "http://api.hospital.com/patients/{id}";
    
    restTemplate.delete(url, id);
    // No return value—assumes success if no exception
}
```

### PATCH Requests: Partial Updates

RestTemplate doesn't have dedicated PATCH methods. Use **exchange()**:

```java
public Patient patchPatient(String id, Map<String, Object> updates) {
    String url = "http://api.hospital.com/patients/{id}";
    
    HttpHeaders headers = new HttpHeaders();
    headers.setContentType(MediaType.APPLICATION_JSON);
    
    HttpEntity<Map<String, Object>> requestEntity = new HttpEntity<>(updates, headers);
    
    ResponseEntity<Patient> response = restTemplate.exchange(
        url,
        HttpMethod.PATCH,
        requestEntity,
        Patient.class,
        id
    );
    
    return response.getBody();
}
```

### The exchange() Method: Full Control

**exchange()** is the most flexible—supports any HTTP method:

```java
public <T> ResponseEntity<T> makeRequest(
    String url,
    HttpMethod method,
    Object body,
    Class<T> responseType,
    Object... urlVariables
) {
    HttpHeaders headers = new HttpHeaders();
    headers.setContentType(MediaType.APPLICATION_JSON);
    headers.set("Authorization", "Bearer token123");
    
    HttpEntity<?> requestEntity = new HttpEntity<>(body, headers);
    
    return restTemplate.exchange(
        url,
        method,
        requestEntity,
        responseType,
        urlVariables
    );
}
```

### Handling Errors

**RestTemplate throws exceptions** for 4xx/5xx responses:

```java
public Patient getPatient(String id) {
    try {
        return restTemplate.getForObject(
            "http://api.hospital.com/patients/{id}",
            Patient.class,
            id
        );
    } catch (HttpClientErrorException.NotFound e) {
        // 404 Not Found
        throw new PatientNotFoundException(id);
    } catch (HttpServerErrorException e) {
        // 5xx Server Error
        throw new ExternalServiceException("Lab API unavailable");
    } catch (ResourceAccessException e) {
        // Network error (timeout, connection refused)
        throw new ExternalServiceException("Cannot reach lab API");
    }
}
```

**Common exceptions**:
- `HttpClientErrorException`: 4xx errors (400, 404, etc.)
- `HttpServerErrorException`: 5xx errors
- `ResourceAccessException`: Network/IO issues

### Adding Headers (Authentication)

```java
public Patient getPatientWithAuth(String id, String token) {
    String url = "http://api.hospital.com/patients/{id}";
    
    HttpHeaders headers = new HttpHeaders();
    headers.setBearerAuth(token);  // Authorization: Bearer xyz...
    
    HttpEntity<Void> requestEntity = new HttpEntity<>(headers);
    
    ResponseEntity<Patient> response = restTemplate.exchange(
        url,
        HttpMethod.GET,
        requestEntity,
        Patient.class,
        id
    );
    
    return response.getBody();
}
```

### Configuring Timeouts

**Default**: No timeout (wait forever—bad!)

**Configure timeouts**:
```java
@Bean
public RestTemplate restTemplate() {
    SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
    factory.setConnectTimeout(3000);  // 3 seconds to connect
    factory.setReadTimeout(5000);     // 5 seconds to read response
    
    return new RestTemplate(factory);
}
```

### Real-World Example: External Lab System

```java
@Service
public class ExternalLabClient {
    
    @Autowired
    private RestTemplate restTemplate;
    
    @Value("${lab.api.url}")
    private String labApiUrl;
    
    @Value("${lab.api.key}")
    private String apiKey;
    
    public LabResult getLabResult(String resultId) {
        String url = labApiUrl + "/results/{id}";
        
        HttpHeaders headers = new HttpHeaders();
        headers.set("X-API-Key", apiKey);
        
        HttpEntity<Void> request = new HttpEntity<>(headers);
        
        try {
            ResponseEntity<LabResult> response = restTemplate.exchange(
                url,
                HttpMethod.GET,
                request,
                LabResult.class,
                resultId
            );
            
            return response.getBody();
        } catch (HttpClientErrorException.NotFound e) {
            throw new LabResultNotFoundException(resultId);
        } catch (ResourceAccessException e) {
            throw new ExternalServiceException("Lab system unavailable");
        }
    }
    
    public LabResult submitLabRequest(LabRequest request) {
        String url = labApiUrl + "/requests";
        
        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.APPLICATION_JSON);
        headers.set("X-API-Key", apiKey);
        
        HttpEntity<LabRequest> requestEntity = new HttpEntity<>(request, headers);
        
        try {
            ResponseEntity<LabResult> response = restTemplate.postForEntity(
                url,
                requestEntity,
                LabResult.class
            );
            
            return response.getBody();
        } catch (HttpServerErrorException e) {
            throw new ExternalServiceException("Lab system error: " + e.getMessage());
        }
    }
    
    public List<LabResult> getPatientResults(String patientId) {
        String url = labApiUrl + "/patients/{patientId}/results";
        
        HttpHeaders headers = new HttpHeaders();
        headers.set("X-API-Key", apiKey);
        
        HttpEntity<Void> request = new HttpEntity<>(headers);
        
        ResponseEntity<LabResult[]> response = restTemplate.exchange(
            url,
            HttpMethod.GET,
            request,
            LabResult[].class,
            patientId
        );
        
        return Arrays.asList(response.getBody());
    }
}
```

### RestTemplate vs WebClient

**RestTemplate**: Synchronous (blocking), traditional approach

**WebClient**: Asynchronous (non-blocking), reactive approach (Spring Boot 3 preferred)

**When to use RestTemplate**:
- Simple blocking calls
- Legacy code compatibility
- Learning/prototyping

**When to use WebClient**:
- High concurrency requirements
- Reactive Spring applications
- Modern best practices

### Checkpoint Questions

**Q1**: Your code calls an external API that sometimes takes 30 seconds to respond. Your RestTemplate has no timeout configured. What's the risk?

**A1**: **Thread exhaustion!** Each call blocks a thread for 30 seconds.

**Scenario**: 100 concurrent API calls → 100 threads blocked for 30 seconds → Thread pool exhausted → Application stops accepting new requests.

**Solution**: Configure timeouts:
```java
@Bean
public RestTemplate restTemplate() {
    SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
    factory.setConnectTimeout(5000);   // 5 sec to connect
    factory.setReadTimeout(10000);     // 10 sec to read response
    return new RestTemplate(factory);
}
```

**Now**: If external API takes >10 seconds, throw `ResourceAccessException` instead of waiting forever.

**Better**: Use circuit breaker pattern (Resilience4j) to fail fast if external service is slow/down.

---

**Q2**: You're calling:
```java
restTemplate.getForObject(
    "http://lab-api.com/results/{id}",
    LabResult.class,
    "LAB-123"
);
```
The API returns 404. What happens?

**A2**: **HttpClientErrorException.NotFound** thrown (unchecked exception).

**If unhandled**: Exception propagates up, Spring returns 500 Internal Server Error to your API's client.

**Better handling**:
```java
try {
    return restTemplate.getForObject(url, LabResult.class, id);
} catch (HttpClientErrorException.NotFound e) {
    throw new LabResultNotFoundException("Lab result not found: " + id);
}
```

**Then in @RestControllerAdvice**:
```java
@ExceptionHandler(LabResultNotFoundException.class)
public ResponseEntity<?> handleLabResultNotFound(LabResultNotFoundException ex) {
    return ResponseEntity.status(HttpStatus.NOT_FOUND)
        .body(Map.of("error", ex.getMessage()));
}
```

**Now your API returns**: 404 (not 500) when lab result doesn't exist.

---

**Q3**: You need to call an external API that requires OAuth 2.0 Bearer token in every request. How do you avoid repeating header code in every method?

**A3**: Use **RestTemplate interceptors**:

```java
@Configuration
public class RestTemplateConfig {
    
    @Value("${external.api.token}")
    private String apiToken;
    
    @Bean
    public RestTemplate restTemplate() {
        RestTemplate restTemplate = new RestTemplate();
        
        // Add interceptor to inject Authorization header
        restTemplate.getInterceptors().add((request, body, execution) -> {
            request.getHeaders().setBearerAuth(apiToken);
            return execution.execute(request, body);
        });
        
        return restTemplate;
    }
}
```

**Now all requests automatically include**:
```
Authorization: Bearer your-token-here
```

**No need to add header in each method!**

**Advanced**: Implement `ClientHttpRequestInterceptor` for complex logic:
```java
public class AuthInterceptor implements ClientHttpRequestInterceptor {
    @Override
    public ClientHttpResponse intercept(
        HttpRequest request,
        byte[] body,
        ClientHttpRequestExecution execution
    ) throws IOException {
        // Get fresh token from auth service
        String token = tokenService.getToken();
        request.getHeaders().setBearerAuth(token);
        
        // Log request
        log.info("Calling: {} {}", request.getMethod(), request.getURI());
        
        return execution.execute(request, body);
    }
}
```

---

## Practical Implementation: Complete Hospital System

Now let's bring everything together with a production-ready example.

### VS Code Setup for Spring REST API

**Required Extensions**:
1. **Extension Pack for Java** (Microsoft)
2. **Spring Boot Extension Pack** (VMware)
3. **REST Client** (Huachao Mao) - For testing endpoints

**Project Structure**:
```
hospital-api/
├── src/
│   └── main/
│       ├── java/
│       │   └── com/hospital/
│       │       ├── HospitalApplication.java
│       │       ├── model/
│       │       │   ├── Patient.java
│       │       │   ├── Appointment.java
│       │       │   ├── Doctor.java
│       │       │   └── LabResult.java
│       │       ├── repository/
│       │       │   ├── PatientRepository.java
│       │       │   ├── AppointmentRepository.java
│       │       │   ├── DoctorRepository.java
│       │       │   └── LabResultRepository.java
│       │       ├── service/
│       │       │   ├── PatientService.java
│       │       │   ├── AppointmentService.java
│       │       │   └── ExternalLabClient.java
│       │       ├── controller/
│       │       │   ├── PatientController.java
│       │       │   ├── AppointmentController.java
│       │       │   └── DoctorController.java
│       │       ├── exception/
│       │       │   ├── PatientNotFoundException.java
│       │       │   ├── AppointmentConflictException.java
│       │       │   └── GlobalExceptionHandler.java
│       │       └── config/
│       │           ├── CorsConfig.java
│       │           ├── RestTemplateConfig.java
│       │           └── SpringDataRestConfig.java
│       └── resources/
│           ├── application.properties
│           └── api-tests.http
└── pom.xml
```

### Complete Entity Example

```java
package com.hospital.model;

import jakarta.persistence.*;
import jakarta.validation.constraints.*;
import com.fasterxml.jackson.annotation.JsonFormat;
import com.fasterxml.jackson.annotation.JsonIgnore;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

@Entity
@Table(name = "patients")
public class Patient {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @NotBlank(message = "Name is required")
    @Size(min = 2, max = 100)
    @Column(nullable = false)
    private String name;
    
    @Email(message = "Invalid email format")
    @NotBlank(message = "Email is required")
    @Column(unique = true, nullable = false)
    private String email;
    
    @Pattern(regexp = "^\\+?[1-9]\\d{1,14}$", message = "Invalid phone number")
    private String phoneNumber;
    
    @NotNull(message = "Date of birth is required")
    @Past(message = "Date of birth must be in the past")
    @JsonFormat(pattern = "yyyy-MM-dd")
    private LocalDate dateOfBirth;
    
    private String address;
    
    @Enumerated(EnumType.STRING)
    private BloodType bloodType;
    
    @ElementCollection
    @CollectionTable(name = "patient_allergies", joinColumns = @JoinColumn(name = "patient_id"))
    @Column(name = "allergy")
    private List<String> allergies;
    
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private PatientStatus status = PatientStatus.ACTIVE;
    
    @JsonIgnore  // Never expose in API
    private String medicalRecordNumber;
    
    @Column(updatable = false)
    private LocalDateTime registeredAt = LocalDateTime.now();
    
    // Getters and setters...
}

enum BloodType {
    A_POSITIVE, A_NEGATIVE,
    B_POSITIVE, B_NEGATIVE,
    O_POSITIVE, O_NEGATIVE,
    AB_POSITIVE, AB_NEGATIVE
}

enum PatientStatus {
    ACTIVE, INACTIVE, DECEASED
}
```

### Complete Controller Example

```java
package com.hospital.controller;

import com.hospital.model.*;
import com.hospital.service.PatientService;
import com.hospital.exception.*;
import jakarta.validation.Valid;
import org.springframework.data.domain.*;
import org.springframework.http.*;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.util.UriComponentsBuilder;

import java.net.URI;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/patients")
@CrossOrigin(origins = "http://localhost:3000")
public class PatientController {
    
    private final PatientService patientService;
    
    public PatientController(PatientService patientService) {
        this.patientService = patientService;
    }
    
    @GetMapping
    public ResponseEntity<Page<Patient>> listPatients(
        @RequestParam(required = false) String department,
        @RequestParam(required = false) PatientStatus status,
        @RequestParam(defaultValue = "0") int page,
        @RequestParam(defaultValue = "20") int size,
        @RequestParam(defaultValue = "name") String sortBy
    ) {
        Pageable pageable = PageRequest.of(page, size, Sort.by(sortBy));
        Page<Patient> patients = patientService.findAll(department, status, pageable);
        
        return ResponseEntity.ok()
            .header("X-Total-Count", String.valueOf(patients.getTotalElements()))
            .body(patients);
    }
    
    @GetMapping("/{id}")
    public ResponseEntity<Patient> getPatient(@PathVariable Long id) {
        return patientService.findById(id)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }
    
    @PostMapping
    public ResponseEntity<Patient> createPatient(
        @Valid @RequestBody Patient patient,
        UriComponentsBuilder ucb
    ) {
        Patient saved = patientService.register(patient);
        
        URI location = ucb
            .path("/api/patients/{id}")
            .buildAndExpand(saved.getId())
            .toUri();
        
        return ResponseEntity
            .created(location)
            .body(saved);
    }
    
    @PutMapping("/{id}")
    public ResponseEntity<Patient> updatePatient(
        @PathVariable Long id,
        @Valid @RequestBody Patient patient
    ) {
        if (!patientService.existsById(id)) {
            return ResponseEntity.notFound().build();
        }
        
        patient.setId(id);
        Patient updated = patientService.update(patient);
        
        return ResponseEntity.ok(updated);
    }
    
    @PatchMapping("/{id}")
    public ResponseEntity<Patient> patchPatient(
        @PathVariable Long id,
        @RequestBody Map<String, Object> updates
    ) {
        Patient patient = patientService.findById(id)
            .orElseThrow(() -> new PatientNotFoundException(id));
        
        Patient patched = patientService.patch(patient, updates);
        
        return ResponseEntity.ok(patched);
    }
    
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deletePatient(@PathVariable Long id) {
        Patient patient = patientService.findById(id)
            .orElseThrow(() -> new PatientNotFoundException(id));
        
        if (patientService.hasActiveTreatments(id)) {
            throw new IllegalStateException("Cannot delete patient with active treatments");
        }
        
        patientService.deleteById(id);
        
        return ResponseEntity.noContent().build();
    }
    
    @GetMapping("/{id}/appointments")
    public List<Appointment> getPatientAppointments(@PathVariable Long id) {
        if (!patientService.existsById(id)) {
            throw new PatientNotFoundException(id);
        }
        
        return patientService.getAppointments(id);
    }
}
```

### Testing with REST Client (.http file)

Create `api-tests.http` in VS Code:

```http
### Get all patients
GET http://localhost:8080/api/patients
Accept: application/json

### Get specific patient
GET http://localhost:8080/api/patients/1
Accept: application/json

### Create new patient
POST http://localhost:8080/api/patients
Content-Type: application/json

{
  "name": "John Doe",
  "email": "john.doe@example.com",
  "phoneNumber": "+1234567890",
  "dateOfBirth": "1980-05-15",
  "address": "123 Main St, Boston, MA",
  "bloodType": "O_POSITIVE",
  "allergies": ["Penicillin", "Shellfish"]
}

### Update patient
PUT http://localhost:8080/api/patients/1
Content-Type: application/json

{
  "name": "John Doe Updated",
  "email": "john.updated@example.com",
  "phoneNumber": "+1234567890",
  "dateOfBirth": "1980-05-15",
  "address": "456 Oak Ave, Boston, MA",
  "bloodType": "O_POSITIVE",
  "allergies": ["Penicillin"]
}

### Partial update
PATCH http://localhost:8080/api/patients/1
Content-Type: application/json

{
  "email": "john.newemail@example.com",
  "phoneNumber": "+9876543210"
}

### Delete patient
DELETE http://localhost:8080/api/patients/1

### Search patients
GET http://localhost:8080/api/patients?status=ACTIVE&page=0&size=10&sortBy=name

### Get patient appointments
GET http://localhost:8080/api/patients/1/appointments
```

**Usage in VS Code**: Click "Send Request" above each `###` section to execute.

### Running the Application

**In VS Code**:
1. Open Command Palette (`Ctrl+Shift+P`)
2. Type "Spring Boot Dashboard"
3. Right-click your app → "Start"

**Or use terminal**:
```powershell
mvn spring-boot:run
```

**Test the API**:
```powershell
curl http://localhost:8080/api/patients
```

---

## Internal View: How REST APIs Work Under the Hood

Let's visualize the complete lifecycle of a REST request through Spring Boot's architecture.

### Diagram 1: Complete HTTP Request Flow (GET Request)

```mermaid
sequenceDiagram
    participant Client as Client (Browser/App)
    participant TC as Tomcat (Servlet Container)
    participant DS as DispatcherServlet
    participant HM as HandlerMapping
    participant HC as HandlerAdapter
    participant Controller as @RestController
    participant Service
    participant Repository
    participant DB as Database
    participant MC as MessageConverter (Jackson)

    Client->>TC: GET /api/patients/123
    TC->>DS: Forward HTTP Request
    DS->>HM: Find handler for /api/patients/123
    HM->>DS: Returns PatientController.getPatient(123)
    DS->>HC: Invoke handler method
    HC->>Controller: getPatient("123")
    Controller->>Service: findById("123")
    Service->>Repository: findById("123")
    Repository->>DB: SELECT * FROM patients WHERE id=123
    DB->>Repository: Patient entity
    Repository->>Service: Optional<Patient>
    Service->>Controller: Optional<Patient>
    Controller->>HC: ResponseEntity<Patient>
    HC->>MC: Serialize Patient to JSON
    MC->>HC: JSON string
    HC->>DS: Response body + status
    DS->>TC: HTTP Response
    TC->>Client: 200 OK + JSON body
```

**Key Components Explained**:

1. **Tomcat (Embedded Servlet Container)**: Receives raw HTTP request on port 8080
2. **DispatcherServlet**: Spring MVC's front controller, routes all `/api/*` requests
3. **HandlerMapping**: Matches URL pattern to controller method using `@RequestMapping` metadata
4. **HandlerAdapter**: Invokes the controller method, resolves parameters (`@PathVariable`, `@RequestBody`)
5. **@RestController**: Your business logic, delegates to service layer
6. **Service Layer**: Transaction management, business rules
7. **Repository**: JPA/Hibernate interaction with database
8. **MessageConverter** (Jackson): Converts Java objects ↔ JSON

### Diagram 2: POST Request with Validation

```mermaid
sequenceDiagram
    participant Client
    participant DS as DispatcherServlet
    participant HC as HandlerAdapter
    participant Validator as BeanValidator
    participant Controller as @RestController
    participant Service
    participant Repository
    participant DB as Database
    participant MC as Jackson

    Client->>DS: POST /api/patients + JSON body
    DS->>MC: Deserialize JSON to Patient object
    MC->>DS: Patient object
    DS->>HC: Route to controller
    HC->>Validator: Validate @Valid Patient
    alt Validation Fails
        Validator->>HC: MethodArgumentNotValidException
        HC->>DS: 400 Bad Request + errors
        DS->>Client: 400 Bad Request
    else Validation Passes
        Validator->>HC: Valid
        HC->>Controller: createPatient(patient)
        Controller->>Service: register(patient)
        Service->>Service: Set registeredAt = now()
        Service->>Repository: save(patient)
        Repository->>DB: INSERT INTO patients...
        DB->>Repository: Generated ID
        Repository->>Service: Saved patient with ID
        Service->>Controller: Patient with ID
        Controller->>HC: ResponseEntity.created(location).body(patient)
        HC->>MC: Serialize Patient to JSON
        MC->>HC: JSON
        HC->>DS: 201 Created + Location header + JSON
        DS->>Client: 201 Created + Location: /api/patients/123
    end
```

**What Happens During Validation**:
- `@Valid` on `@RequestBody` triggers Bean Validation (Hibernate Validator)
- Checks: `@NotBlank`, `@Email`, `@Past`, custom validators
- If fails: Throws `MethodArgumentNotValidException`
- Global handler (`@RestControllerAdvice`) catches it → 400 response

### Diagram 3: Application Context Initialization

```mermaid
sequenceDiagram
    participant JVM
    participant SB as SpringApplication
    participant AC as ApplicationContext
    participant AS as AutoConfiguration
    participant CS as ComponentScan
    participant DS as DispatcherServlet
    participant JC as Jackson

    JVM->>SB: main(String[] args)
    SB->>AC: Initialize ApplicationContext
    AC->>AS: Load AutoConfigurations
    AS->>AC: Configure Tomcat
    AS->>AC: Configure DispatcherServlet
    AS->>AC: Configure Jackson
    AS->>AC: Configure DataSource
    AC->>CS: Scan @Component, @RestController, @Service
    CS->>AC: Register beans (Controllers, Services, Repos)
    AC->>AC: Resolve dependencies (@Autowired)
    AC->>DS: Initialize DispatcherServlet
    DS->>DS: Build HandlerMapping (URL→Method map)
    AC->>JC: Configure MessageConverters
    JC->>JC: Register JSON converters
    AC->>SB: Context ready
    SB->>JVM: Start Tomcat on port 8080
    Note over JVM: Application ready to receive requests
```

**Startup Sequence**:
1. JVM loads main class
2. SpringApplication.run() starts Spring Boot
3. ApplicationContext created (IoC container)
4. AutoConfiguration scans classpath, configures Tomcat, Jackson, JPA
5. Component scan finds `@RestController`, `@Service`, `@Repository`
6. Dependency injection wires beans together
7. DispatcherServlet builds URL→method mapping table
8. Tomcat starts listening on port 8080

### Diagram 4: Exception Handling Flow

```mermaid
sequenceDiagram
    participant Client
    participant DS as DispatcherServlet
    participant Controller
    participant Service
    participant EH as @RestControllerAdvice

    Client->>DS: GET /api/patients/999
    DS->>Controller: getPatient("999")
    Controller->>Service: findById("999")
    Service->>Controller: Optional.empty()
    Controller->>Controller: orElseThrow(PatientNotFoundException)
    Controller->>DS: Throw PatientNotFoundException
    DS->>EH: Handle exception
    EH->>EH: @ExceptionHandler matches exception type
    EH->>DS: ResponseEntity 404 + error body
    DS->>Client: 404 Not Found + {"error": "Patient not found"}
```

**Global Exception Handling**:
- `@RestControllerAdvice` intercepts exceptions from all controllers
- `@ExceptionHandler` methods map exception types → HTTP responses
- Prevents repetitive try-catch in every controller method
- Centralizes error response format

### Diagram 5: CORS Preflight Mechanism

```mermaid
sequenceDiagram
    participant Browser
    participant Tomcat
    participant CF as CorsFilter
    participant DS as DispatcherServlet
    participant Controller

    Note over Browser: User action triggers DELETE request
    Browser->>Tomcat: OPTIONS /api/patients/123<br/>Origin: http://localhost:3000<br/>Access-Control-Request-Method: DELETE
    Tomcat->>CF: Preflight request
    CF->>CF: Check CORS configuration
    alt Origin Allowed
        CF->>Browser: 200 OK<br/>Access-Control-Allow-Origin: http://localhost:3000<br/>Access-Control-Allow-Methods: DELETE<br/>Access-Control-Max-Age: 3600
        Note over Browser: Preflight passed, cache for 1 hour
        Browser->>Tomcat: DELETE /api/patients/123<br/>Origin: http://localhost:3000
        Tomcat->>CF: Actual request
        CF->>DS: Forward to controller
        DS->>Controller: deletePatient("123")
        Controller->>DS: 204 No Content
        DS->>CF: Response
        CF->>Browser: 204 No Content<br/>Access-Control-Allow-Origin: http://localhost:3000
    else Origin Not Allowed
        CF->>Browser: 403 Forbidden
        Note over Browser: Request blocked
    end
```

**CORS Workflow**:
1. **Preflight** (OPTIONS): Browser asks "Is DELETE from localhost:3000 allowed?"
2. **CorsFilter**: Checks `@CrossOrigin` or global CORS config
3. **If allowed**: Returns CORS headers + max-age (browser caches permission)
4. **Actual request**: Browser sends DELETE with Origin header
5. **Response**: Includes CORS headers confirming permission

### Diagram 6: RestTemplate Client Request

```mermaid
sequenceDiagram
    participant App as Your Application
    participant RT as RestTemplate
    participant HC as HttpClient
    participant External as External API
    participant MC as Jackson

    App->>RT: getForObject(url, Patient.class, id)
    RT->>RT: Build HTTP request
    RT->>MC: Serialize request body (if any)
    MC->>RT: JSON string
    RT->>HC: Execute GET request
    HC->>External: HTTP GET /api/patients/123
    External->>HC: 200 OK + JSON body
    HC->>RT: HttpResponse
    RT->>MC: Deserialize JSON to Patient
    MC->>RT: Patient object
    RT->>App: Return Patient
    
    Note over App,External: Error Scenario
    App->>RT: getForObject(url, Patient.class, 999)
    RT->>HC: Execute GET
    HC->>External: GET /api/patients/999
    External->>HC: 404 Not Found
    HC->>RT: HttpResponse (404)
    RT->>RT: Throw HttpClientErrorException.NotFound
    RT->>App: Exception propagated
```

**RestTemplate Internals**:
1. Constructs HTTP request (URL, headers, body)
2. Uses `HttpClient` (Apache or JDK) for actual HTTP call
3. Jackson deserializes response body to specified class
4. Non-2xx status codes → Throw exceptions
5. Network errors → ResourceAccessException

---

## Senior Java Engineer Interview Questions

Let's test your understanding with scenario-based questions an interviewer might ask.

### Question 1: API Design & Status Codes

**Scenario**: You're designing an endpoint for a hospital to transfer a patient between departments. The business rules are:
- Patient must exist
- Target department must have available beds
- Transfer requires doctor approval
- Patient cannot be in critical condition

**Question**: Design the endpoint (HTTP method, path, request/response format) and specify what HTTP status codes you'd return for each failure scenario.

**Expected Answer**:
```java
POST /api/patients/{patientId}/transfers
Content-Type: application/json

{
  "targetDepartment": "Cardiology",
  "approvingDoctorId": "D-456",
  "reason": "Post-surgery monitoring"
}
```

**Status Codes**:
- **404 Not Found**: Patient doesn't exist
- **409 Conflict**: No beds available OR patient is critical
- **403 Forbidden**: Doctor doesn't have approval authority
- **400 Bad Request**: Missing required fields
- **201 Created**: Transfer successful

**Code**:
```java
@PostMapping("/api/patients/{patientId}/transfers")
public ResponseEntity<?> transferPatient(
    @PathVariable Long patientId,
    @Valid @RequestBody TransferRequest request
) {
    Patient patient = patientService.findById(patientId)
        .orElseThrow(() -> new PatientNotFoundException(patientId));
    
    if (patient.getCondition() == Condition.CRITICAL) {
        return ResponseEntity.status(HttpStatus.CONFLICT)
            .body(Map.of("error", "Cannot transfer critical patient"));
    }
    
    if (!departmentService.hasAvailableBeds(request.getTargetDepartment())) {
        return ResponseEntity.status(HttpStatus.CONFLICT)
            .body(Map.of("error", "No beds available in target department"));
    }
    
    if (!doctorService.canApproveTransfer(request.getApprovingDoctorId())) {
        return ResponseEntity.status(HttpStatus.FORBIDDEN)
            .body(Map.of("error", "Doctor not authorized to approve transfers"));
    }
    
    Transfer transfer = transferService.execute(patient, request);
    return ResponseEntity.created(URI.create("/api/transfers/" + transfer.getId()))
        .body(transfer);
}
```

---

### Question 2: Idempotency & Side Effects

**Scenario**: Your hospital system exposes an endpoint to schedule appointments. A mobile app calls this endpoint twice due to network issues.

**Question**: How would you prevent duplicate appointments? Should this be a PUT or POST? How does idempotency factor in?

**Expected Answer**:

**Use POST** (creating a new resource), but implement **idempotency keys** to prevent duplicates:

```java
@PostMapping("/api/appointments")
public ResponseEntity<Appointment> scheduleAppointment(
    @Valid @RequestBody AppointmentRequest request,
    @RequestHeader("Idempotency-Key") String idempotencyKey
) {
    // Check if we've already processed this idempotency key
    Optional<Appointment> existing = appointmentService
        .findByIdempotencyKey(idempotencyKey);
    
    if (existing.isPresent()) {
        // Return existing appointment (safe retry)
        return ResponseEntity.ok(existing.get());
    }
    
    // First time seeing this key—create appointment
    Appointment appointment = appointmentService.schedule(request, idempotencyKey);
    
    return ResponseEntity.created(URI.create("/api/appointments/" + appointment.getId()))
        .body(appointment);
}
```

**Key Points**:
- Client generates unique `Idempotency-Key` (UUID) per operation
- Server stores key with created resource
- Duplicate requests with same key → Return existing resource (200 OK)
- New key → Create new appointment (201 Created)
- Makes POST effectively idempotent

**Alternative**: Use PUT with a client-generated ID:
```java
PUT /api/appointments/{clientGeneratedId}
```
Truly idempotent (same result every call), but requires client to generate IDs.

---

### Question 3: Performance & N+1 Problem

**Scenario**: Your endpoint returns patients with their appointments:
```java
@GetMapping("/api/patients")
public List<Patient> listPatients() {
    return patientRepository.findAll();
}
```
Each `Patient` entity has `@OneToMany List<Appointment> appointments`. When JSON serialization happens, Jackson triggers lazy loading, causing N+1 queries (1 query for patients + N queries for appointments).

**Question**: How do you solve this?

**Expected Answer**:

**Solution 1: Eager Fetch Join Query**
```java
public interface PatientRepository extends JpaRepository<Patient, Long> {
    @Query("SELECT DISTINCT p FROM Patient p LEFT JOIN FETCH p.appointments")
    List<Patient> findAllWithAppointments();
}
```
**Pro**: Single query fetches everything
**Con**: Loads all appointments (might be large dataset)

**Solution 2: DTO Projection** (Best Practice)
```java
// DTO without appointments
public class PatientSummaryDTO {
    private Long id;
    private String name;
    private String email;
    // No appointments field
}

@GetMapping("/api/patients")
public List<PatientSummaryDTO> listPatients() {
    return patientRepository.findAll()
        .stream()
        .map(this::toSummaryDTO)
        .toList();
}

// Separate endpoint for full details
@GetMapping("/api/patients/{id}")
public PatientDetailDTO getPatient(@PathVariable Long id) {
    return patientRepository.findByIdWithAppointments(id)
        .map(this::toDetailDTO)
        .orElseThrow();
}
```
**Pro**: No N+1 problem, efficient for list views
**Con**: Requires separate DTOs

**Solution 3: @JsonIgnore + Explicit Endpoint**
```java
@Entity
public class Patient {
    @OneToMany
    @JsonIgnore  // Don't serialize in GET /patients
    private List<Appointment> appointments;
}

// Dedicated endpoint for appointments
@GetMapping("/api/patients/{id}/appointments")
public List<Appointment> getPatientAppointments(@PathVariable Long id) {
    return appointmentRepository.findByPatientId(id);
}
```
**Pro**: Clear separation, no lazy loading issues
**Con**: Requires extra request if appointments needed

---

### Question 4: Security & Data Exposure

**Scenario**: Your `/api/patients` endpoint accidentally exposes SSN and medical history to unauthorized users. How do you fix this without changing the database schema?

**Expected Answer**:

**Solution 1: Field-Level Security with @JsonView**
```java
public class Views {
    public static class Public {}
    public static class Internal extends Public {}
    public static class Admin extends Internal {}
}

@Entity
public class Patient {
    @JsonView(Views.Public.class)
    private String name;
    
    @JsonView(Views.Internal.class)
    private String email;
    
    @JsonView(Views.Admin.class)
    private String ssn;  // Only admins see this
    
    @JsonView(Views.Admin.class)
    private String medicalHistory;
}

@GetMapping("/api/patients")
@JsonView(Views.Public.class)  // Expose only Public fields
public List<Patient> listPatients() {
    return patientRepository.findAll();
}

@GetMapping("/api/admin/patients")
@JsonView(Views.Admin.class)  // Admins see everything
@PreAuthorize("hasRole('ADMIN')")
public List<Patient> listPatientsAdmin() {
    return patientRepository.findAll();
}
```

**Solution 2: DTOs with Method Security**
```java
public class PatientPublicDTO {
    private String name;
    // No SSN, no medical history
}

public class PatientAdminDTO {
    private String name;
    private String ssn;
    private String medicalHistory;
}

@GetMapping("/api/patients")
public List<PatientPublicDTO> listPatients() {
    return patientRepository.findAll()
        .stream()
        .map(this::toPublicDTO)
        .toList();
}

@GetMapping("/api/admin/patients")
@PreAuthorize("hasRole('ADMIN')")
public List<PatientAdminDTO> listPatientsAdmin() {
    return patientRepository.findAll()
        .stream()
        .map(this::toAdminDTO)
        .toList();
}
```

**Best Practice**: Use DTOs—clearer, compile-time safety, decouples API from domain model.

---

### Question 5: Rate Limiting & Resilience

**Scenario**: Your hospital API is being hammered by a misbehaving client making 1000 requests/second, slowing down the system for legitimate users.

**Question**: How do you implement rate limiting?

**Expected Answer**:

**Solution 1: Bucket4j (Token Bucket Algorithm)**
```xml
<dependency>
    <groupId>com.github.vladimir-bukhtoyarov</groupId>
    <artifactId>bucket4j-core</artifactId>
</dependency>
```

```java
@Component
public class RateLimitInterceptor implements HandlerInterceptor {
    
    private final Map<String, Bucket> cache = new ConcurrentHashMap<>();
    
    @Override
    public boolean preHandle(
        HttpServletRequest request,
        HttpServletResponse response,
        Object handler
    ) throws Exception {
        String clientId = getClientId(request);  // IP or API key
        
        Bucket bucket = cache.computeIfAbsent(clientId, k -> {
            Bandwidth limit = Bandwidth.classic(100, Refill.intervally(100, Duration.ofMinutes(1)));
            return Bucket.builder().addLimit(limit).build();
        });
        
        if (bucket.tryConsume(1)) {
            return true;  // Allow request
        } else {
            response.setStatus(429);  // Too Many Requests
            response.getWriter().write("Rate limit exceeded. Try again later.");
            return false;  // Block request
        }
    }
    
    private String getClientId(HttpServletRequest request) {
        String apiKey = request.getHeader("X-API-Key");
        return apiKey != null ? apiKey : request.getRemoteAddr();
    }
}
```

**Solution 2: Spring Cloud Gateway** (if using microservices)
```yaml
spring:
  cloud:
    gateway:
      routes:
        - id: hospital-api
          uri: http://localhost:8080
          filters:
            - name: RequestRateLimiter
              args:
                redis-rate-limiter.replenishRate: 100
                redis-rate-limiter.burstCapacity: 200
```

**Response Headers** (inform client):
```
HTTP/1.1 200 OK
X-RateLimit-Limit: 100
X-RateLimit-Remaining: 73
X-RateLimit-Reset: 1640995200

HTTP/1.1 429 Too Many Requests
Retry-After: 60
X-RateLimit-Limit: 100
X-RateLimit-Remaining: 0
```

---

## Summary & Key Takeaways

**What We've Covered**:
1. ✅ HTTP/REST fundamentals and principles
2. ✅ @RestController and JSON serialization
3. ✅ Complete CRUD operations (GET, POST, PUT, PATCH, DELETE)
4. ✅ Proper HTTP status codes and error handling
5. ✅ CORS for cross-origin requests
6. ✅ Spring Data REST for auto-generated APIs
7. ✅ Pagination and sorting
8. ✅ RestTemplate for consuming external APIs
9. ✅ Production-ready patterns and best practices

**REST API Best Practices Checklist**:
- ✅ Use proper HTTP methods (GET for read, POST for create, etc.)
- ✅ Return appropriate status codes (201 for created, 404 for not found)
- ✅ Include Location header on 201 Created responses
- ✅ Validate input with Bean Validation (`@Valid`, `@NotBlank`, etc.)
- ✅ Handle exceptions globally with `@RestControllerAdvice`
- ✅ Enable CORS for browser-based clients
- ✅ Implement pagination for large datasets
- ✅ Use DTOs to control API shape (don't expose entities directly)
- ✅ Document your API (Swagger/OpenAPI—covered in future sessions)
- ✅ Secure endpoints (authentication/authorization—covered in future sessions)

**Modern Considerations (Spring Boot 3.3+ / Java 21)**:
- Consider **WebClient** over RestTemplate for new projects
- Use **Java Records** for DTOs (immutable, concise)
- Implement **virtual threads** for high-concurrency scenarios
- Follow **RFC 7807** (Problem Details) for error responses
- Use **Spring HTTP Interface** as declarative HTTP client alternative

**Next Steps**:
- Session 7: Securing REST APIs (Spring Security, JWT, OAuth2)
- Session 8: API Documentation with OpenAPI/Swagger
- Session 9: Reactive REST APIs with WebFlux
- Session 10: Testing REST APIs (MockMvc, TestRestTemplate, WireMock)

---

**Congratulations!** You now have a solid foundation in building production-grade REST APIs with Spring Boot. Practice by building your own hospital management system or any domain you're passionate about. The principles remain the same across all domains.

---

