# Session 2: Data Persistence - JDBC & Spring Data JDBC
## 12-Step Execution Plan

---

## Overview
This session covers relational database persistence using JDBC, JdbcTemplate, Spring Data JDBC, and JPA. We'll build a **single continuous Medical Appointment System project** in VS Code, evolving the implementation through different persistence approaches.

**Progressive Learning Path:**
1. Start with raw JDBC (see the pain)
2. Refactor to JdbcTemplate (reduce boilerplate)
3. Migrate to Spring Data JDBC (auto-generated repos)
4. Brief introduction to JPA (ORM approach)

**Environment:**
- VS Code with Java Extension Pack
- PostgreSQL in Docker (local instance)
- Spring Boot 3.3+ with Java 17+
- Maven project structure

**Key Topics:**
- Raw JDBC vs JdbcTemplate vs Spring Data JDBC vs JPA
- Repository pattern implementation
- Schema design for aggregates
- PostgreSQL Docker configuration
- Data loading strategies
- Real-world Medical Appointment System (single codebase)

---

## Step 1: The Blueprint (Table of Contents + .NET Mapping)
**Character Budget: ~800 chars**

**Content:**
- List all foundational concepts from the excerpt
- Map to .NET equivalents:
  - JdbcTemplate → Dapper / ADO.NET
  - CrudRepository → EF Core DbContext / IRepository<T>
  - @Repository → Service registration in DI
  - CommandLineRunner → IHostedService / DbInitializer
- Deprecation checks:
  - Raw JDBC → Outdated (use JdbcTemplate minimum)
  - Field injection with @Autowired → Discouraged
  - XML config → Deprecated
  - H2 for production → Never (use PostgreSQL/MySQL)
- Modern approach:
  - Spring Data JDBC (Boot 3.3+)
  - Constructor injection only
  - Records for immutable entities (Java 17+)
  - PostgreSQL with Docker for local development

---

## Step 2: Foundation - The Problem with Raw JDBC
**Character Budget: ~1100 chars**

**Content:**
- **What is JDBC?** Java Database Connectivity - low-level API for database access
- **The Ceremony Problem:** Connection management, resource cleanup, exception handling
- Walk through Listing 3.1 step-by-step:
  - Opening connections manually
  - PreparedStatement creation
  - ResultSet processing
  - Nested try-catch-finally blocks (resource leak risk)
  - Checked exceptions (SQLException) that can't be handled meaningfully

**Real-World Scenario:** Healthcare Lab Results System
- Fetching patient test results
- 40+ lines of code for simple SELECT query
- Risk: Unclosed connections → connection pool exhaustion

**Checkpoint Question:**
Q: In a hospital system processing 10,000 lab result queries/hour, what happens if developers forget to close connections in finally blocks?
A: Connection pool exhaustion within minutes → application deadlock → no new queries can execute → system outage

---

## Step 3: JdbcTemplate - The Spring Solution
**Character Budget: ~1150 chars**

**Content:**
- **What is JdbcTemplate?** Spring's wrapper over JDBC that handles plumbing
- **What it abstracts:**
  - Connection acquisition/release
  - Statement creation/cleanup
  - ResultSet handling
  - Exception translation (SQLException → DataAccessException)

- Compare Listing 3.1 vs 3.2 side-by-side
- **Key Methods:**
  - `query()` - SELECT operations returning collections
  - `queryForObject()` - SELECT returning single object
  - `update()` - INSERT/UPDATE/DELETE operations

**RowMapper Explained:**
- Interface to map ResultSet rows to objects
- Can use lambdas or method references (Java 8+)

**Medical System Example:** Fetching medication records
- Raw JDBC: 45 lines
- JdbcTemplate: 8 lines

**Checkpoint Question:**
Q: Why does JdbcTemplate use DataAccessException (unchecked) instead of SQLException (checked)?
A: Most DB errors (syntax errors, constraint violations) can't be recovered in catch blocks - should bubble up to service/controller layer for proper handling

---

## Step 4: Domain Modeling for Persistence
**Character Budget: ~1100 chars**

**Content:**
- **Why add ID fields?** Every persisted entity needs unique identifier
- **Why add timestamps?** Audit trail for creation/modification

**Medical Appointment System Domain:**
```java
- Appointment (aggregate root)
  - id, scheduledAt, status
- Patient (aggregate root)
  - id, registeredAt
- MedicalRecord (child of Patient)
  - id, recordDate
- Prescription (child of Appointment)
  - id, prescribedAt
```

**Aggregate Concept (DDD):**
- Aggregate = cluster of domain objects treated as a unit
- Aggregate root = entry point for modifications
- Example: Appointment is root; Prescriptions are children

**Lombok Integration:**
- @Data generates getters/setters/toString/equals/hashCode
- Reduces boilerplate from 50+ lines to 3 lines

**Checkpoint Question:**
Q: In the medical system, should Prescription have its own repository, or be saved through Appointment?
A: Through Appointment only - Prescriptions don't exist independently. This maintains aggregate boundaries and ensures transactional consistency.

---

## Step 5: VS Code Setup & PostgreSQL Docker Configuration
**Character Budget: ~1150 chars**

**Content:**
- **VS Code Extensions Required:**
  - Extension Pack for Java (Microsoft)
  - Spring Boot Extension Pack (VMware)
  - PostgreSQL (Chris Kolkman) - optional for SQL editing

**Project Structure:**
```
medical-appointment-system/
├── src/
│   ├── main/
│   │   ├── java/com/medical/
│   │   │   ├── MedicalAppApplication.java
│   │   │   ├── domain/
│   │   │   ├── repository/
│   │   │   └── controller/
│   │   └── resources/
│   │       ├── application.yml
│   │       ├── schema.sql
│   │       └── data.sql
│   └── test/
├── pom.xml
└── README.md
```

**PostgreSQL Docker Setup:**
```yaml
# docker-compose.yml
version: '3.8'
services:
  postgres:
    image: postgres:16-alpine
    container_name: medical-db
    ports:
      - "5432:5432"
    environment:
      POSTGRES_DB: medicaldb
      POSTGRES_USER: medical_user
      POSTGRES_PASSWORD: medical_pass
    volumes:
      - postgres_data:/var/lib/postgresql/data
volumes:
  postgres_data:
```

**Start Docker:**
```bash
docker-compose up -d
```

**Spring Boot Configuration (application.yml):**
```yaml
spring:
  datasource:
    url: jdbc:postgresql://localhost:5432/medicaldb
    username: medical_user
    password: medical_pass
    driver-class-name: org.postgresql.Driver
  sql:
    init:
      mode: always  # Runs schema.sql and data.sql
```

**Dependencies:**
```xml
<dependency>
  <groupId>org.springframework.boot</groupId>
  <artifactId>spring-boot-starter-jdbc</artifactId>
</dependency>
<dependency>
  <groupId>org.postgresql</groupId>
  <artifactId>postgresql</artifactId>
  <scope>runtime</scope>
</dependency>
```

**Checkpoint Question:**
Q: Why use PostgreSQL Docker instead of H2 for learning?
A: Matches production environment, persistent data across restarts, learn PostgreSQL-specific features, realistic connection configuration, and Docker skills are essential for modern development.

---

## Step 6: Repository Pattern - Interface Design
**Character Budget: ~1150 chars**

**Content:**
- **What is Repository Pattern?** Abstraction layer between domain and data mapping
- **Benefits:**
  - Testability (mock repositories)
  - Separation of concerns
  - Technology independence

**Medical System Repositories:**
```java
public interface PatientRepository {
  Iterable<Patient> findAll();
  Optional<Patient> findById(Long id);
  Patient save(Patient patient);
  void deleteById(Long id);
}
```

**Why Optional<T>?**
- Java 8+ for null safety
- Forces explicit handling of "not found" cases
- Better than returning null

**Implementation with JdbcTemplate:**
- @Repository stereotype annotation
- Constructor injection of JdbcTemplate
- Maps queries to domain objects

**Real-World Scenario:** Finding patient by medical record number
- Repository hides SQL complexity
- Controller doesn't know about JDBC

**Checkpoint Question:**
Q: Why inject JdbcTemplate through constructor instead of @Autowired field injection?
A: Constructor injection makes dependencies explicit, enables immutability (final fields), facilitates unit testing without Spring context, and compiler-enforced required dependencies.

---

## Step 7: CRUD Operations - Reading Data
**Character Budget: ~1150 chars**

**Content:**
- **query() Method Anatomy:**
  - Parameter 1: SQL string with placeholders (?)
  - Parameter 2: RowMapper (lambda or method reference)
  - Parameter 3+: Query parameters

**Medical Example - Find All Patients:**
```java
public Iterable<Patient> findAll() {
  return jdbcTemplate.query(
    "SELECT id, name, dob, blood_type FROM Patient",
    this::mapRowToPatient
  );
}

private Patient mapRowToPatient(ResultSet rs, int row) {
  return new Patient(
    rs.getLong("id"),
    rs.getString("name"),
    rs.getDate("dob"),
    rs.getString("blood_type")
  );
}
```

**RowMapper Deep Dive:**
- Called once per result row
- ResultSet positioned at current row
- rowNum parameter (usually ignored)

**Parameterized Queries (SQL Injection Prevention):**
```java
findById(Long id) {
  // SAFE - parameterized
  jdbcTemplate.query("SELECT * FROM Patient WHERE id=?", mapper, id);
  
  // UNSAFE - string concatenation
  jdbcTemplate.query("SELECT * FROM Patient WHERE id=" + id, mapper);
}
```

**Checkpoint Question:**
Q: A developer writes: `query("SELECT * FROM Patient WHERE name='" + name + "'", ...)`. What's the risk?
A: SQL injection attack. If name = "' OR '1'='1", query returns all patients. Always use parameterized queries.

---

## Step 8: CRUD Operations - Writing Data & Complex Inserts
**Character Budget: ~1150 chars**

**Content:**
- **update() Method for INSERT/UPDATE/DELETE:**
```java
public Patient save(Patient patient) {
  jdbcTemplate.update(
    "INSERT INTO Patient (name, dob, blood_type) VALUES (?, ?, ?)",
    patient.getName(),
    patient.getDob(),
    patient.getBloodType()
  );
  return patient;
}
```

**Problem: Getting Auto-Generated IDs**
- Database assigns ID (IDENTITY/SERIAL column)
- Need ID to return updated object
- **Solution: GeneratedKeyHolder**

**Medical Example - Save Appointment with Prescriptions:**
```java
PreparedStatementCreatorFactory pscf = 
  new PreparedStatementCreatorFactory(
    "INSERT INTO Appointment (...) VALUES (...)",
    Types.TIMESTAMP, Types.VARCHAR
  );
pscf.setReturnGeneratedKeys(true);

GeneratedKeyHolder keyHolder = new GeneratedKeyHolder();
jdbcTemplate.update(psc, keyHolder);
long appointmentId = keyHolder.getKey().longValue();
```

**Saving Aggregates:**
1. Save root (Appointment)
2. Get generated ID
3. Save children (Prescriptions) with parent ID

**@Transactional Annotation:**
- Ensures all-or-nothing execution
- Rollback on exception

**Checkpoint Question:**
Q: Why must saveAppointment() be @Transactional when saving appointment + prescriptions?
A: If appointment saves but prescription insert fails, we'd have inconsistent data. @Transactional ensures atomicity - either both save or neither does.

---

## Step 9: Schema Design - Tables & Relationships
**Character Budget: ~1100 chars**

**Content:**
- **Medical System Schema (PostgreSQL):**
```sql
CREATE TABLE Patient (
  id BIGSERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  dob DATE,
  blood_type VARCHAR(3),
  registered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Appointment (
  id BIGSERIAL PRIMARY KEY,
  patient_id BIGINT NOT NULL,
  scheduled_at TIMESTAMP NOT NULL,
  status VARCHAR(20) DEFAULT 'SCHEDULED',
  FOREIGN KEY (patient_id) REFERENCES Patient(id) ON DELETE CASCADE
);

CREATE TABLE Prescription (
  id BIGSERIAL PRIMARY KEY,
  appointment_id BIGINT NOT NULL,
  medication_name VARCHAR(100) NOT NULL,
  dosage VARCHAR(50),
  FOREIGN KEY (appointment_id) REFERENCES Appointment(id) ON DELETE CASCADE
);
```

**Relationship Types:**
- One-to-Many: Patient → Appointments
- One-to-Many: Appointment → Prescriptions

**schema.sql Location:** src/main/resources/schema.sql
- Auto-executed at startup by Spring Boot
- For PostgreSQL, set `spring.sql.init.mode=always` in application.yml

**PostgreSQL-Specific Features Used:**
- `BIGSERIAL` - Auto-incrementing 64-bit integer (replaces IDENTITY)
- `DEFAULT CURRENT_TIMESTAMP` - Automatic timestamp
- `ON DELETE CASCADE` - Automatic cleanup of child records

**data.sql for Seed Data:**
- Pre-load reference data
- Test data for development
- Use PostgreSQL-compatible INSERT syntax

**Checkpoint Question:**
Q: What's the difference between H2's IDENTITY and PostgreSQL's BIGSERIAL?
A: IDENTITY is H2/SQL Server syntax. PostgreSQL uses BIGSERIAL (or SERIAL for 32-bit). BIGSERIAL creates a sequence and auto-increments. Both achieve same result but syntax differs. Spring Data abstracts this with @GeneratedValue.

---

## Step 10: Spring Data JDBC - Auto-Generated Repositories
**Character Budget: ~1150 chars**

**Content:**
- **The Problem:** Writing repository implementations is repetitive
- **The Solution:** Spring Data generates implementations at runtime

**Dependency Change:**
```xml
<!-- Remove -->
<dependency>
  <groupId>org.springframework.boot</groupId>
  <artifactId>spring-boot-starter-jdbc</artifactId>
</dependency>

<!-- Add -->
<dependency>
  <groupId>org.springframework.boot</groupId>
  <artifactId>spring-boot-starter-data-jdbc</artifactId>
</dependency>

<!-- Keep PostgreSQL driver -->
<dependency>
  <groupId>org.postgresql</groupId>
  <artifactId>postgresql</artifactId>
  <scope>runtime</scope>
</dependency>
```

**CrudRepository Interface:**
```java
public interface PatientRepository 
    extends CrudRepository<Patient, Long> {
  // No methods needed - Spring generates:
  // save(), findById(), findAll(), deleteById(), count(), etc.
}
```

**How It Works:**
- Spring scans for Repository interfaces at startup
- Generates proxy implementation using bytecode generation
- Injects into application context

**Medical Example:**
- Delete JdbcPatientRepository class
- Keep only interface extending CrudRepository
- 12 methods available automatically

**Checkpoint Question:**
Q: How does Spring Data know which database table to use for PatientRepository?
A: By default, uses entity class name. Patient →pring Data JDBC Summary
**Character Budget: ~1100 chars**

**Content:**
- **CommandLineRunner Interface:**
- Executes after application context loads
- Perfect for seed data

```java
@Bean
public CommandLineRunner dataLoader(PatientRepository repo) {
  return args -> {
    repo.save(new Patient("John Doe", LocalDate.of(1985, 3, 15), "O+"));
    repo.save(new Patient("Jane Smith", LocalDate.of(1990, 7, 22), "A+"));
  };
}
```

**vs ApplicationRunner:**
- CommandLineRunner: String[] args
- ApplicationRunner: ApplicationArguments args (parsed)

**Why Use Over data.sql?**
- Works with NoSQL databases
- Uses repository abstraction
- Can include business logic
- Type-safe (compile-time checking)

**Testing in VS Code:**
- Add REST controller for testing
- Use REST Client extension or Postman
- Verify PostgreSQL data with DBeaver/pgAdmin

**Automatic Mapping:**
- Field names → snake_case column names
- patientName → patient_name (automatic)
- createdAt → created_at (automatic)

**Medical System Annotations:**
- Patient: @Id on id
- Appointment: @Id on id, @Table optional
- Prescription: @Id on id (child entity still needs ID)

**Persistable Interface:**
- For entities with non-auto-generated IDs
- Must implement isNew() method

**Checkpoint Question:**
Q: When should you use @Column annotation explicitly?
A: Only when Java field name doesn't match column name, or when using reserved SQL keywords as column names.

---

## Step 12: Data Loading - CommandLineRunner & Summary
**Character Budget: ~1150 chars**

**Content:**
- **CommandLineRunner Interface:**
- Executes after application context loads
- Perfect for seed data

```java
@Bean
public CommandLineRunner dataLoader(PatientRepository repo) {
  return args -> {
    repo.save(new Patient("John Doe", LocalDate.of(1985, 3, 15), "O+"));
    repo.save(new Patient("Jane Smith", LocalDate.of(1990, 7, 22), "A+"));
  };
}
```

**vs ApplicationRunner:**
- CommandLineRunner: String[] args
- ApplicationRunner: ApplicationArguments args (parsed)

**Why Use Over data.sql?**
- Works with NoSQL databases (covered in Ch 4)
- Uses repository abstraction
- Can include business logic
- Type-safe (compile-time checking)

**Complete Flow Summary:**
1. Domain classes with @Id
2. Repository interfaces extending CrudRepository
3. Spring Data generates implementations
4. Inject repositories into controllers
5. Call save()/findById()/findAll()

**JdbcTemplate vs Spring Data JDBC:**
| Feature | JdbcTemplate | Spring Data JDBC |
|---------|--------------|------------------|
| Code | Manual SQL | Auto-generated |
| Repositories | Must implement | Interface only |
| Aggregates | Complex manual code | Automatic cascading |
| Best For | Custom queries | Standard CRUD |

**Checkpoint Question:**
Q: When would you still use JdbcTemplate over Spring Data JDBC?
A: Complex custom queries, stored procedures, database-specific features, performance-critical queries requiring fine-tuned SQL, or working with legacy schemas that don't map well to domain objects.

---

## Execution Instructions

EacStep 13: Brief Introduction to JPA (Spring Data JPA)
**Character Budget: ~1150 chars**

**Content:**
- **What is JPA?** Java Persistence API - ORM (Object-Relational Mapping) standard
- **Key Difference from Spring Data JDBC:**
  - JDBC: Simple mapping, explicit control
  - JPA: Full ORM with lazy loading, caching, change tracking

**JPA Concepts:**
- **Entities:** Classes annotated with @Entity (not just @Table)
- **EntityManager:** JPA's equivalent to JdbcTemplate
- **Relationships:** @OneToMany, @ManyToOne with automatic joins
- **JPQL:** Object-oriented query language (not SQL)

**Quick Migration Example:**
```java
@Entity
@Table(name = "Patient")
public class Patient {
  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;
  
  @OneToMany(mappedBy = "patient", cascade = CascadeType.ALL)
  private List<Appointment> appointments;
}

public interface PatientRepository 
    extends JpaRepository<Patient, Long> {
  List<Patient> findByNameContaining(String name);
  // Method name becomes query automatically!
}
```

**Dependency Change:**
```xml
<!-- Replace spring-boot-starter-data-jdbc -->
<dependency>
  <groupId>org.springframework.boot</groupId>
  <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
<!-- Keep PostgreSQL driver -->
<dependency>
  <groupId>org.postgresql</groupId>
  <artifactId>postgresql</artifactId>
  <scope>runtime</scope>
</dependency>
```

**JPA Configuration for PostgreSQL:**
```yaml
spring:
  jpa:
    database-platform: org.hibernate.dialect.PostgreSQLDialect
    hibernate:
      ddl-auto: update  # Auto-create/update schema
    show-sql: true  # Log SQL statements
```

**JPA vs Spring Data JDBC:**
| Feature | Spring Data JDBC | Spring Data JPA |
|---------|------------------|-----------------|
| Learning Curve | Easy | Moderate |
| Control | High | Medium |
| Performance | Predictable | Can be tricky |
| Relationships | Manual | Automatic |
| Lazy Loading | No | Yes |
| Best For | Simple domains | Complex relationships |

**When to Use JPA:**
- Complex bidirectional relationships
- Need lazy loading for performance
- Rich domain models with behavior
- Team familiar with ORM patterns

**Medical System JPA Example:**
- Convert Patient entity to @Entity
- Add @OneToMany relationship to Appointments
- Demonstrate fetch strategies

**Checkpoint Question:**
Q: Why might Spring Data JDBC be preferred over JPA for microservices?
A: Simpler mental model, no hidden queries (N+1 problem), explicit control over database access, better performance predictability, easier to reason about data access patterns, and aligns with aggregate-oriented design.

---

## Execution Instructions

Each step will be written as a separate section in `session-2.md` with:
- Clear headers
- **Single continuous project** evolving through steps
- Real-world medical system examples
- Checkpoint Q&A inline
- Working code that runs in VS Code
- PostgreSQL Docker integration
- Mermaid diagrams (Steps 8, 9, 13)

**Project Evolution:**
- Steps 1-4: Understand the problem (raw JDBC)
- Steps 5-9: Implement with JdbcTemplate
- Steps 10-12: Migrate to Spring Data JDBC
- Step 13: Brief JPA comparison

**Total estimated output: ~15,000 characters across 13 steps**

---

## Next Steps
1. ✅ Plan reviewed and approved
2. Create VS Code project structure
3. I'll execute steps 1-4 first for review
4. Continue iteratively based on feedback
5. Final deliverable: Complete working Medical Appointment System

Ready to proceed with execution