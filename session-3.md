# Session 3: Working with Nonrelational Data

## Step 1: The Blueprint (Table of Contents)

### Foundational Concepts - Sequential Learning Path

| # | Java/Spring Concept | .NET Equivalent | Notes |
|---|---------------------|-----------------|-------|
| 1 | **NoSQL Database Types** | N/A (Universal concept) | Column-store, Document, Key-Value, Graph |
| 2 | **Spring Data Commons** | `Microsoft.Extensions.DependencyInjection` abstractions | Repository pattern base |
| 3 | **CrudRepository<T,ID>** | `IRepository<T>` pattern (custom) | Generic CRUD interface |
| 4 | **@Table** (Cassandra) | `[Table]` attribute in EF Core | Entity-to-table mapping |
| 5 | **@Document** (MongoDB) | No direct equivalent | MongoDB.Driver uses POCOs |
| 6 | **@PrimaryKey / @Id** | `[Key]` attribute | Primary key designation |
| 7 | **@PrimaryKeyColumn** | Composite keys in EF | Partition/clustering keys (Cassandra-specific) |
| 8 | **@UserDefinedType** (UDT) | Complex Types / Owned Entities | Denormalized embedded data |
| 9 | **spring-boot-starter-data-cassandra** | `CassandraCSharpDriver` NuGet | DataStax driver |
| 10 | **spring-boot-starter-data-mongodb** | `MongoDB.Driver` NuGet | Official MongoDB client |
| 11 | **application.yml configuration** | `appsettings.json` | Connection strings & settings |
| 12 | **Keyspace** (Cassandra) | Database/Schema | Logical grouping of tables |
| 13 | **Collection** (MongoDB) | Collection (same term) | Equivalent to RDBMS table |
| 14 | **BSON** | BSON (same) | Binary JSON storage format |

### Deprecation & Modernization Check

| Legacy Pattern | Modern Spring Boot 3.3+ / Java 21+ Approach |
|----------------|---------------------------------------------|
| ❌ XML-based configuration | ✅ Java Config with `@Configuration` |
| ❌ `spring.data.cassandra.schema-action=create` | ✅ Use `recreate` for dev, `none` for prod |
| ❌ Blocking I/O repositories | ✅ Reactive repositories (covered Chapter 15) |
| ❌ `Long` IDs for Cassandra | ✅ `UUID` with time-based generation |
| ❌ Manual connection pooling | ✅ Auto-configured DataStax drivers |
| ⚠️ Flapdoodle embedded MongoDB | ✅ Still valid for testing (or Testcontainers) |

### Key Architectural Shift: RDBMS → NoSQL

**Relational (SQL Server/PostgreSQL with EF Core)**
- Normalized tables with foreign keys
- ACID transactions
- JOIN operations
- Schema-first design

**NoSQL (Cassandra/MongoDB with Spring Data)**
- Denormalized data structures
- Eventual consistency (Cassandra) / Strong consistency (MongoDB)
- Embedded documents / UDTs (no JOINs)
- Schema-flexible (MongoDB) / Schema-defined (Cassandra)

---

## Step 2: Cassandra Fundamentals - Distributed Architecture

### From First Principles: What is Cassandra?

Cassandra is a **distributed, column-store database** designed for high availability with no single point of failure.

**Real-World Analogy**: Think of a hospital network with multiple branches.
- Each branch (node) stores patient records
- Critical records are duplicated across 3 branches (replication)
- If one branch goes down, others continue serving patients
- No "master" branch—all are equal (masterless architecture)

### Core Concepts

#### 1. **Distributed Nodes & Cluster**
```
     Node 1          Node 2          Node 3
   [Data A,B,C]    [Data B,C,D]    [Data C,D,E]
        ↓               ↓               ↓
   Token Range     Token Range     Token Range
    (0-333)         (334-666)       (667-999)
```

**Definition**: A Cassandra cluster consists of multiple nodes (servers). Each node is responsible for a portion of data based on hash tokens.

**Why it matters**: Unlike SQL Server's single-server model, data is automatically distributed. No manual sharding needed.

#### 2. **Eventual Consistency & CAP Theorem**

**CAP Theorem** (pick 2 of 3):
- **C**onsistency: All nodes see the same data
- **A**vailability: System responds to requests
- **P**artition Tolerance: Works despite network failures

**Cassandra's Choice**: AP (Availability + Partition Tolerance)
- Tunable consistency (can configure for strong consistency if needed)
- Writes succeed even if some nodes are down

**Healthcare Example**:
```
Scenario: Patient checks in at Emergency Room
- Write goes to Node 1 immediately → Available ✅
- Replicates to Node 2, Node 3 asynchronously
- If Node 2 is temporarily down, system still works
- Node 2 catches up when back online (eventual consistency)
```

**Checkpoint Question 1**: 
*A patient updates their address in the system. The application writes to Node 1 successfully, but Node 2 (replica) hasn't received the update yet due to network delay. Another user queries Node 2 immediately after. What happens?*

**Answer**: Node 2 returns the **old address** (stale read). This is eventual consistency—the data will sync within milliseconds/seconds, but there's a brief window of inconsistency. For critical data, you can configure Cassandra to use QUORUM reads (majority of replicas must agree) for stronger consistency.

#### 3. **Replication Factor (RF)**

**Definition**: How many copies of each data row exist across the cluster.

```yaml
# Keyspace creation with RF=3
CREATE KEYSPACE hospital_system
WITH replication = {
  'class': 'SimpleStrategy',
  'replication_factor': 3
};
```

**What this means**:
- Every row stored on 3 different nodes
- Can lose 2 nodes and still have data
- Higher RF = more fault tolerance but more storage

**Checkpoint Question 2**:
*If you have a 5-node cluster with RF=3, how many nodes can fail before data becomes unavailable?*

**Answer**: **2 nodes** can fail. With RF=3, data exists on 3 nodes. If 2 fail, you still have 1 copy. If 3 fail, data is lost. This is why RF should be < total nodes.

#### 4. **Keyspace - The Database Container**

**Definition**: A keyspace is the top-level namespace, similar to a database in SQL Server.

**Structure**:
```
Cassandra Cluster
 └── Keyspace: hospital_system
      ├── Table: patients
      ├── Table: appointments
      └── Table: medical_events
```

**Configuration Options**:
- Replication strategy (SimpleStrategy vs NetworkTopologyStrategy)
- Replication factor per data center
- Durable writes (WAL persistence)

**Production Pattern**:
```cql
-- Multi-datacenter setup (NetworkTopologyStrategy)
CREATE KEYSPACE hospital_system
WITH replication = {
  'class': 'NetworkTopologyStrategy',
  'us-east': 3,
  'us-west': 2
};
```

**Checkpoint Question 3**:
*Why would you use NetworkTopologyStrategy with different RF per datacenter instead of SimpleStrategy?*

**Answer**: 
- **Disaster recovery**: If entire us-east datacenter fails, us-west has 2 copies
- **Latency optimization**: Reads can be served from nearest datacenter
- **SimpleStrategy**: Only for single-datacenter or development use—doesn't understand datacenter boundaries

### Key Takeaways

✅ Cassandra sacrifices immediate consistency for availability  
✅ No master node—all nodes are equal (masterless)  
✅ Data automatically partitioned across nodes via consistent hashing  
✅ Replication factor determines fault tolerance  
✅ Keyspace = logical grouping with replication settings

---

## Step 3: Cassandra Data Modeling - Keys & Denormalization

### The Paradigm Shift from RDBMS

**SQL Server Mindset**: Normalize everything, use JOINs to reassemble data.

**Cassandra Mindset**: Design tables for **query patterns**, not entities. Duplication is encouraged.

### Core Principle: Query-First Design

**Rule**: In Cassandra, you design tables based on **how you'll query** them, not based on entities.

**Healthcare Example**:
```
Query Patterns Needed:
1. Find all appointments for a patient
2. Find all appointments on a specific date
3. Find patient's medical history chronologically

Solution: Create 3 separate tables (denormalized)
- appointments_by_patient
- appointments_by_date  
- medical_events_by_patient
```

### Understanding Primary Keys: Partition + Clustering

**Anatomy of a Cassandra Primary Key**:
```sql
PRIMARY KEY ((partition_key), clustering_key1, clustering_key2)
              └─ Determines node    └─ Determines order within partition
```

#### 1. **Partition Key** - Data Distribution

**Purpose**: Determines which node(s) store the row via hash function.

**Healthcare Example - Medical Events Table**:
```sql
CREATE TABLE medical_events_by_patient (
    patient_id UUID,           -- Partition key
    event_timestamp TIMESTAMP, -- Clustering key
    event_type TEXT,
    description TEXT,
    PRIMARY KEY (patient_id, event_timestamp)
);
```

**What happens**:
```
Patient A (UUID: aaa-111) → Hash → Node 1
Patient B (UUID: bbb-222) → Hash → Node 2
Patient C (UUID: ccc-333) → Hash → Node 1
```

All events for **Patient A** live together on **Node 1**. This enables fast retrieval: "Give me all events for Patient A."

**Checkpoint Question 1**:
*Why can't you efficiently query "Find all appointments on Dec 31, 2025" from the appointments_by_patient table where patient_id is the partition key?*

**Answer**: Because the query requires scanning **all partitions** (all nodes) since you don't know which patients have appointments that day. Cassandra is optimized for queries that provide the partition key. Solution: Create a separate `appointments_by_date` table with `appointment_date` as the partition key.

#### 2. **Clustering Key** - Ordering Within Partition

**Purpose**: Determines the sort order of rows **within** a partition.

```sql
CREATE TABLE medical_events_by_patient (
    patient_id UUID,
    event_timestamp TIMESTAMP,
    event_type TEXT,
    description TEXT,
    PRIMARY KEY (patient_id, event_timestamp)
) WITH CLUSTERING ORDER BY (event_timestamp DESC);
```

**Physical Storage** (simplified):
```
Partition: Patient A (Node 1)
  ├── 2025-12-31 10:00:00 | Lab Result | Blood work normal
  ├── 2025-12-30 14:30:00 | Prescription | Antibiotics
  ├── 2025-12-28 09:15:00 | Visit | Annual checkup
  └── (sorted by timestamp DESC - newest first)
```

**Benefit**: Query `SELECT * FROM medical_events_by_patient WHERE patient_id = ? LIMIT 5` returns the **5 most recent events** instantly—no sorting needed.

**Checkpoint Question 2**:
*You need to query: "Get the 10 most recent medical events for Patient X". Your table has PRIMARY KEY (patient_id, event_timestamp) with DESC clustering. What's the time complexity?*

**Answer**: **O(1)** for partition lookup + **O(log n)** for retrieving 10 rows (practically constant time). The data is already sorted on disk. Compare to SQL Server: might need index scan + sort operation = O(n log n) if not perfectly indexed.

#### 3. **Composite Partition Key** - Advanced Distribution

Sometimes you need to split hot partitions:

```sql
CREATE TABLE appointments_by_date (
    appointment_date DATE,
    clinic_id UUID,        -- Splits load across clinics
    appointment_time TIME,
    patient_id UUID,
    doctor_id UUID,
    status TEXT,
    PRIMARY KEY ((appointment_date, clinic_id), appointment_time)
);
```

**Why composite**: 
- All appointments on Dec 31 could overwhelm a single node
- By adding `clinic_id`, data spreads across multiple nodes
- Query must provide both: `WHERE appointment_date = ? AND clinic_id = ?`

### Denormalization Strategy

**Scenario**: Patient books an appointment with Dr. Smith at Downtown Clinic.

**RDBMS Approach (Normalized)**:
```
patients: patient_id, name, email
doctors: doctor_id, name, specialty
clinics: clinic_id, name, address
appointments: appt_id, patient_id (FK), doctor_id (FK), clinic_id (FK)

Query: SELECT * FROM appointments 
       JOIN patients ON ... JOIN doctors ON ... JOIN clinics ON ...
```

**Cassandra Approach (Denormalized)**:
```sql
CREATE TABLE appointments_by_patient (
    patient_id UUID,
    appointment_time TIMESTAMP,
    patient_name TEXT,           -- Duplicated!
    patient_email TEXT,          -- Duplicated!
    doctor_name TEXT,            -- Duplicated!
    doctor_specialty TEXT,       -- Duplicated!
    clinic_name TEXT,            -- Duplicated!
    clinic_address TEXT,         -- Duplicated!
    PRIMARY KEY (patient_id, appointment_time)
);
```

**Trade-offs**:
- ✅ **Zero JOINs**: One query retrieves everything
- ✅ **Fast reads**: O(1) partition lookup
- ❌ **More storage**: Data duplicated across tables
- ❌ **Update complexity**: Changing doctor's name requires updating many rows

**Checkpoint Question 3**:
*Dr. Smith changes her specialty from "General Medicine" to "Internal Medicine". This affects 500 appointment rows. In a normalized RDBMS, it's 1 UPDATE. In Cassandra, it's 500 UPDATEs. Why is this acceptable?*

**Answer**: Cassandra is **read-optimized**. The design assumes:
- Reads >> Writes (10:1 or 100:1 ratio common)
- Specialty changes are rare
- Cost of 500 writes < benefit of millions of fast reads with no JOINs
- Can be handled asynchronously in background jobs

### Anti-Patterns to Avoid

❌ **No partition key in query**: `SELECT * FROM appointments WHERE status = 'pending'` → Full cluster scan  
❌ **Large partitions**: Partition key with too few unique values (e.g., using country for a global app)  
❌ **No clustering keys**: Missing opportunities for automatic sorting  
❌ **Using secondary indexes**: Slow in distributed systems, avoid when possible

### Key Takeaways

✅ Design tables around query patterns, not entities  
✅ Partition key determines data location (choose wisely for even distribution)  
✅ Clustering key provides free ordering within partitions  
✅ Denormalization is necessary and encouraged  
✅ Write amplification is acceptable for read performance

---

## Step 4: Spring Data Cassandra Setup in VS Code

### Prerequisites

**Required VS Code Extensions**:
1. **Extension Pack for Java** (Microsoft) - `vscjava.vscode-java-pack`
2. **Spring Boot Extension Pack** - `vmware.vscode-boot-dev-pack`
3. **Docker** (Microsoft) - `ms-azuretools.vscode-docker`

**Install via Command Palette** (`Ctrl+Shift+P`):
```
> Extensions: Install Extensions
```

### Project Structure

```
hospital-cassandra/
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   └── com/healthcare/hospital/
│   │   │       ├── HospitalApplication.java
│   │   │       ├── domain/
│   │   │       │   ├── MedicalEvent.java
│   │   │       │   └── PatientUDT.java
│   │   │       └── repository/
│   │   │           └── MedicalEventRepository.java
│   │   └── resources/
│   │       └── application.yml
│   └── test/
│       └── java/
├── pom.xml
└── docker-compose.yml
```

### Step 1: Create Maven Project (pom.xml)

```xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 
         http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    
    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.3.0</version>
    </parent>
    
    <groupId>com.healthcare</groupId>
    <artifactId>hospital-cassandra</artifactId>
    <version>1.0.0</version>
    <name>Hospital Cassandra System</name>
    
    <properties>
        <java.version>21</java.version>
    </properties>
    
    <dependencies>
        <!-- Spring Data Cassandra (NON-reactive) -->
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-data-cassandra</artifactId>
        </dependency>
        
        <!-- Validation -->
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-validation</artifactId>
        </dependency>
        
        <!-- Lombok -->
        <dependency>
            <groupId>org.projectlombok</groupId>
            <artifactId>lombok</artifactId>
            <scope>provided</scope>
        </dependency>
        
        <!-- Testing -->
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-test</artifactId>
            <scope>test</scope>
        </dependency>
    </dependencies>
    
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

**Key Dependency**: `spring-boot-starter-data-cassandra` brings:
- DataStax Java Driver 4.x
- Spring Data Cassandra autoconfiguration
- CQL session management

### Step 2: Start Cassandra with Docker

**Create docker-compose.yml**:
```yaml
version: '3.8'

services:
  cassandra:
    image: cassandra:4.1
    container_name: hospital-cassandra
    ports:
      - "9042:9042"
    environment:
      - CASSANDRA_CLUSTER_NAME=HospitalCluster
      - CASSANDRA_DC=datacenter1
      - CASSANDRA_ENDPOINT_SNITCH=GossipingPropertyFileSnitch
    volumes:
      - cassandra-data:/var/lib/cassandra
    healthcheck:
      test: ["CMD-SHELL", "cqlsh -e 'describe cluster'"]
      interval: 30s
      timeout: 10s
      retries: 5

volumes:
  cassandra-data:
```

**Start Cassandra**:
```powershell
# From VS Code terminal (PowerShell)
docker-compose up -d

# Wait 60 seconds for full startup, then verify
docker exec -it hospital-cassandra cqlsh

# You'll see: cqlsh>
```

### Step 3: Create Keyspace

**In CQL Shell** (`cqlsh>`):
```cql
CREATE KEYSPACE hospital_system
WITH replication = {
  'class': 'SimpleStrategy',
  'replication_factor': 1
}
AND durable_writes = true;

-- Verify
DESCRIBE KEYSPACES;
-- Should see: hospital_system

-- Exit
exit;
```

**Important**: For production, use `replication_factor: 3` and `NetworkTopologyStrategy`.

### Step 4: Configure Spring Application (application.yml)

```yaml
spring:
  application:
    name: hospital-cassandra-system
    
  data:
    cassandra:
      keyspace-name: hospital_system
      contact-points: localhost
      port: 9042
      local-datacenter: datacenter1
      schema-action: recreate  # Dev only! Use 'none' in production
      
  # Enable detailed logging (optional)
logging:
  level:
    com.datastax.oss.driver: INFO
    org.springframework.data.cassandra: DEBUG
```

**Configuration Breakdown**:
- `keyspace-name`: Which keyspace to use
- `contact-points`: Cassandra node hostnames (comma-separated for clusters)
- `local-datacenter`: Load balancing policy (must match Docker config)
- `schema-action`:
  - `recreate`: **Drops/recreates tables on startup** (dev only!)
  - `create`: Creates if missing
  - `create-if-not-exists`: Safe option
  - `none`: Production setting (manual schema management)

### Step 5: Main Application Class

```java
package com.healthcare.hospital;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class HospitalApplication {
    public static void main(String[] args) {
        SpringApplication.run(HospitalApplication.class, args);
    }
}
```

### Verification

**Run in VS Code**:
1. Open `HospitalApplication.java`
2. Press `F5` or click "Run Java" in top-right
3. Check console for:

```
INFO  - Detected Spring Boot application
INFO  - Created Cassandra session to keyspace 'hospital_system'
INFO  - Started HospitalApplication in 2.345 seconds
```

**Checkpoint Question**:
*The application fails with "No node was available to execute the query". What's the likely cause?*

**Answer**: Cassandra isn't fully started. Docker container is running, but Cassandra's internal startup takes 30-60 seconds. Solution: Wait longer or check `docker logs hospital-cassandra` for "Starting listening for CQL clients".

### Key Takeaways

✅ Docker Compose simplifies Cassandra setup  
✅ `schema-action: recreate` useful for dev, dangerous in production  
✅ `local-datacenter` must match Cassandra configuration  
✅ Spring Boot autoconfiguration handles connection pooling

---

## Step 5: Cassandra Mapping Annotations

### Core Annotations Overview

| Annotation | Purpose | Example |
|------------|---------|---------|
| `@Table` | Maps class to Cassandra table | `@Table("medical_events")` |
| `@PrimaryKey` | Simple primary key (partition + cluster) | `@PrimaryKey` on `id` field |
| `@PrimaryKeyColumn` | Advanced: specify partition/clustering | `type=PrimaryKeyType.PARTITIONED` |
| `@Column` | Custom column name | `@Column("event_desc")` |
| `@UserDefinedType` | Maps class to UDT for embedding | `@UserDefinedType("patient")` |
| `@Transient` | Exclude field from persistence | `@Transient` on computed fields |

### Example 1: Simple Entity with @PrimaryKey

**DiagnosisCode.java** (Entity table):
```java
package com.healthcare.hospital.domain;

import org.springframework.data.cassandra.core.mapping.PrimaryKey;
import org.springframework.data.cassandra.core.mapping.Table;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor
@Table("diagnosis_codes")
public class DiagnosisCode {
    
    @PrimaryKey
    private String code;  // e.g., "J20.9" (Acute bronchitis)
    
    private String description;
    private String category;
    private String severity;
}
```

**What happens**:
- `@Table("diagnosis_codes")` → Creates `diagnosis_codes` table in Cassandra
- `@PrimaryKey` on String → Code is both partition key AND clustering key
- Cassandra distributes rows across nodes by hashing `code`

**Generated CQL** (by Spring Data):
```cql
CREATE TABLE diagnosis_codes (
    code TEXT PRIMARY KEY,
    description TEXT,
    category TEXT,
    severity TEXT
);
```

### Example 2: Complex Keys with @PrimaryKeyColumn

**MedicalEvent.java** (Time-series data):
```java
package com.healthcare.hospital.domain;

import com.datastax.oss.driver.api.core.uuid.Uuids;
import org.springframework.data.cassandra.core.cql.Ordering;
import org.springframework.data.cassandra.core.cql.PrimaryKeyType;
import org.springframework.data.cassandra.core.mapping.Column;
import org.springframework.data.cassandra.core.mapping.PrimaryKeyColumn;
import org.springframework.data.cassandra.core.mapping.Table;
import lombok.Data;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Data
@Table("medical_events")
public class MedicalEvent {
    
    @PrimaryKeyColumn(
        name = "patient_id",
        type = PrimaryKeyType.PARTITIONED  // Partition key
    )
    private UUID patientId;
    
    @PrimaryKeyColumn(
        name = "event_timestamp",
        ordinal = 0,  // Order in composite key
        type = PrimaryKeyType.CLUSTERED,  // Clustering key
        ordering = Ordering.DESCENDING    // Newest first
    )
    private Instant eventTimestamp = Instant.now();
    
    @PrimaryKeyColumn(
        name = "event_id",
        ordinal = 1,
        type = PrimaryKeyType.CLUSTERED
    )
    private UUID eventId = Uuids.timeBased();
    
    @Column("event_type")
    private String eventType;  // "LAB_RESULT", "PRESCRIPTION", "VISIT"
    
    private String description;
    
    @Column("diagnosed_codes")
    private List<String> diagnosisCodes = new ArrayList<>();
    
    @Transient  // Not persisted
    private boolean criticalFlag;  // Computed in application
}
```

**Annotation Breakdown**:

1. **Partition Key** (`patientId`):
   - `type = PrimaryKeyType.PARTITIONED`
   - All events for one patient live together
   - Enables fast query: "Get all events for patient X"

2. **Clustering Keys** (`eventTimestamp`, `eventId`):
   - `type = PrimaryKeyType.CLUSTERED`
   - `ordinal` determines order in composite key
   - `ordering = DESCENDING` → Newest events first
   - Secondary clustering key (`eventId`) ensures uniqueness

3. **@Column**: Maps `eventType` field → `event_type` column

4. **@Transient**: `criticalFlag` computed at runtime, not stored

**Generated CQL**:
```cql
CREATE TABLE medical_events (
    patient_id UUID,
    event_timestamp TIMESTAMP,
    event_id UUID,
    event_type TEXT,
    description TEXT,
    diagnosed_codes LIST<TEXT>,
    PRIMARY KEY (patient_id, event_timestamp, event_id)
) WITH CLUSTERING ORDER BY (event_timestamp DESC, event_id ASC);
```

**Checkpoint Question 1**:
*Why do we need `event_id` as a secondary clustering key when we already have `event_timestamp`?*

**Answer**: **Uniqueness guarantee**. Two events could occur at the exact same millisecond (e.g., bulk import). Without `event_id`, one would overwrite the other. The composite clustering key `(event_timestamp, event_id)` ensures every event is unique within a patient's partition.

### Example 3: User-Defined Types (UDTs)

**PatientUDT.java** (Embedded in other entities):
```java
package com.healthcare.hospital.domain;

import org.springframework.data.cassandra.core.mapping.UserDefinedType;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor
@UserDefinedType("patient")
public class PatientUDT {
    private String patientName;
    private String dateOfBirth;
    private String bloodType;
    private String allergies;
}
```

**Appointment.java** (Uses PatientUDT):
```java
package com.healthcare.hospital.domain;

import com.datastax.oss.driver.api.core.uuid.Uuids;
import org.springframework.data.cassandra.core.cql.PrimaryKeyType;
import org.springframework.data.cassandra.core.mapping.PrimaryKeyColumn;
import org.springframework.data.cassandra.core.mapping.Table;
import lombok.Data;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.UUID;

@Data
@Table("appointments_by_date")
public class Appointment {
    
    @PrimaryKeyColumn(type = PrimaryKeyType.PARTITIONED)
    private LocalDate appointmentDate;
    
    @PrimaryKeyColumn(type = PrimaryKeyType.CLUSTERED, ordinal = 0)
    private LocalTime appointmentTime;
    
    @PrimaryKeyColumn(type = PrimaryKeyType.CLUSTERED, ordinal = 1)
    private UUID appointmentId = Uuids.timeBased();
    
    // Denormalized patient data (no JOIN needed!)
    private PatientUDT patient;
    
    private String doctorName;
    private String clinicLocation;
    private String status;  // "SCHEDULED", "COMPLETED", "CANCELLED"
}
```

**Why UDT?**:
- Cassandra doesn't support JOINs
- `PatientUDT` embeds patient data directly in appointment row
- One query retrieves appointment + patient details
- Trade-off: If patient updates name, must update all appointment rows

**Generated CQL**:
```cql
-- UDT definition
CREATE TYPE patient (
    patient_name TEXT,
    date_of_birth TEXT,
    blood_type TEXT,
    allergies TEXT
);

-- Table using UDT
CREATE TABLE appointments_by_date (
    appointment_date DATE,
    appointment_time TIME,
    appointment_id UUID,
    patient FROZEN<patient>,  -- Embedded UDT
    doctor_name TEXT,
    clinic_location TEXT,
    status TEXT,
    PRIMARY KEY (appointment_date, appointment_time, appointment_id)
);
```

**Checkpoint Question 2**:
*What's the difference between embedding a UDT vs. storing a collection of primitive types (e.g., `List<String>` for patient data)?*

**Answer**: **Structure & semantics**. A UDT is a **named, structured type** with defined fields (`patient.patientName`). A `List<String>` is unstructured—you'd need to remember "index 0 = name, index 1 = DOB" (error-prone). UDTs provide type safety and make CQL queries readable: `SELECT patient.patient_name FROM appointments`.

### Best Practices

✅ **Use UUID with time-based generation**: `Uuids.timeBased()` for natural ordering  
✅ **Partition key cardinality**: Choose keys with high uniqueness (patient_id ✅, country ❌)  
✅ **Clustering for sorting**: Leverage DESC ordering for "most recent" queries  
✅ **UDTs for denormalization**: Embed related data to avoid JOINs  
❌ **Avoid @Transient overuse**: Every field adds memory overhead even if not persisted

**Checkpoint Question 3**:
*Your MedicalEvent table uses `patientId` as partition key. Patient A has 1 million events, Patient B has 10 events. What problem might occur?*

**Answer**: **Hot partition**. Patient A's partition becomes massive, overwhelming a single node (partition skew). Solutions:
- Bucketing: Add `(patientId, year_month)` composite partition key
- Limit partition size: Archive old events to separate table
- Monitor partition sizes: Alert when > 100MB

---

## Step 6: Cassandra Repository Implementation

### The Repository Abstraction

Spring Data provides **CrudRepository** interface with automatic implementations:

```java
public interface CrudRepository<T, ID> {
    <S extends T> S save(S entity);
    Optional<T> findById(ID id);
    Iterable<T> findAll();
    long count();
    void deleteById(ID id);
    // ... more methods
}
```

**Key Benefit**: Write interface, Spring generates implementation at runtime via proxies.

### Example 1: Basic Repository

**DiagnosisCodeRepository.java**:
```java
package com.healthcare.hospital.repository;

import com.healthcare.hospital.domain.DiagnosisCode;
import org.springframework.data.repository.CrudRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface DiagnosisCodeRepository 
    extends CrudRepository<DiagnosisCode, String> {
    // That's it! Inherits all CRUD operations
}
```

**Inherited Methods**:
```java
// Save
diagnosisRepo.save(new DiagnosisCode("J20.9", "Acute bronchitis", "Respiratory", "Moderate"));

// Find by ID
Optional<DiagnosisCode> code = diagnosisRepo.findById("J20.9");

// Find all
Iterable<DiagnosisCode> all = diagnosisRepo.findAll();  // ⚠️ Expensive in Cassandra!

// Count
long count = diagnosisRepo.count();  // ⚠️ Full table scan

// Delete
diagnosisRepo.deleteById("J20.9");
```

**⚠️ Warning**: `findAll()` and `count()` scan entire table across all nodes. Avoid in production with large datasets.

### Example 2: Custom Query Methods

**MedicalEventRepository.java**:
```java
package com.healthcare.hospital.repository;

import com.healthcare.hospital.domain.MedicalEvent;
import org.springframework.data.cassandra.repository.CassandraRepository;
import org.springframework.data.cassandra.repository.Query;
import org.springframework.stereotype.Repository;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

@Repository
public interface MedicalEventRepository 
    extends CassandraRepository<MedicalEvent, UUID> {
    
    // Method name query derivation
    List<MedicalEvent> findByPatientId(UUID patientId);
    
    // With clustering key range
    List<MedicalEvent> findByPatientIdAndEventTimestampBetween(
        UUID patientId, 
        Instant start, 
        Instant end
    );
    
    // Custom CQL with @Query
    @Query("SELECT * FROM medical_events WHERE patient_id = ?0 LIMIT 10")
    List<MedicalEvent> findTop10EventsByPatientId(UUID patientId);
    
    // Exists check
    boolean existsByPatientId(UUID patientId);
}
```

**Method Naming Convention**:
- `findBy` + `PropertyName` → `WHERE property = ?`
- `findByAAndB` → `WHERE a = ? AND b = ?`
- `Between` → Range query (clustering key only!)
- `OrderBy` → Not recommended (use clustering order instead)

**How it Works**:
```java
// 1. Spring Data parses method name
findByPatientIdAndEventTimestampBetween
   └─ Property: patientId
   └─ Property: eventTimestamp
   └─ Operator: Between

// 2. Generates CQL
SELECT * FROM medical_events 
WHERE patient_id = ? 
AND event_timestamp >= ? 
AND event_timestamp <= ?
```

**Checkpoint Question 1**:
*Can you write a method `findByEventType(String eventType)` that works efficiently in Cassandra?*

**Answer**: **No, it won't work efficiently**. The `medical_events` table has `patient_id` as partition key. Querying by `event_type` alone requires scanning all partitions (ALLOW FILTERING in CQL). Cassandra throws an error by default. **Solution**: Create a separate table `events_by_type` with `event_type` as partition key if you need this query pattern.

### Example 3: Using @Query for Complex CQL

```java
@Repository
public interface AppointmentRepository 
    extends CassandraRepository<Appointment, UUID> {
    
    // Must provide partition key
    List<Appointment> findByAppointmentDate(LocalDate date);
    
    // Custom CQL with projections
    @Query("SELECT appointment_time, doctor_name FROM appointments_by_date " +
           "WHERE appointment_date = ?0")
    List<AppointmentProjection> findScheduleByDate(LocalDate date);
    
    // Using ALLOW FILTERING (expensive!)
    @Query("SELECT * FROM appointments_by_date " +
           "WHERE status = ?0 ALLOW FILTERING")
    List<Appointment> findByStatus(String status);
}
```

**Projection Interface**:
```java
public interface AppointmentProjection {
    LocalTime getAppointmentTime();
    String getDoctorName();
}
```

### CassandraRepository vs CrudRepository

**CassandraRepository** extends CrudRepository with Cassandra-specific methods:

```java
public interface CassandraRepository<T, ID> extends CrudRepository<T, ID> {
    <S extends T> List<S> insert(Iterable<S> entities);  // Batch insert
    <S extends T> S insert(S entity);  // INSERT (fails if exists)
    // save() uses UPSERT behavior
}
```

**Key Difference**:
- `save()` → UPSERT (insert or update)
- `insert()` → INSERT only (throws exception if row exists)

### Query Limitations in Cassandra

❌ **Cannot query without partition key**:
```java
// ❌ Throws exception: No partition key provided
List<MedicalEvent> findByEventType(String type);
```

❌ **Cannot use OR conditions**:
```java
// ❌ Not supported in Cassandra
List<MedicalEvent> findByPatientIdOrEventType(UUID id, String type);
```

❌ **Range queries only on clustering keys**:
```java
// ✅ Works: eventTimestamp is clustering key
findByPatientIdAndEventTimestampBetween(...)

// ❌ Doesn't work: description is not a clustering key
findByPatientIdAndDescriptionBetween(...)
```

**Checkpoint Question 2**:
*You need to find all appointments with status = "CANCELLED". The appointments_by_date table has appointment_date as partition key. How do you solve this efficiently?*

**Answer**: **Create a materialized view or secondary table**:
```cql
CREATE TABLE appointments_by_status (
    status TEXT,
    appointment_date DATE,
    appointment_time TIME,
    appointment_id UUID,
    -- other fields
    PRIMARY KEY (status, appointment_date, appointment_time, appointment_id)
);
```
Write to both tables on insert/update (denormalization). Query `findByStatus()` uses the new table with `status` as partition key.

### Best Practices

✅ **Always provide partition key** in query methods  
✅ **Use CassandraRepository** for batch operations  
✅ **Leverage clustering keys** for range/sort queries  
✅ **Create separate tables** for different query patterns  
❌ **Avoid ALLOW FILTERING** in production (full cluster scan)  
❌ **Never use findAll()** on large tables

**Checkpoint Question 3**:
*Why does Cassandra require the partition key in every query, while SQL Server allows WHERE on any column?*

**Answer**: **Distributed architecture**. In SQL Server, data is on one server—any column can be indexed. In Cassandra, data is spread across nodes. Without the partition key, Cassandra doesn't know which node(s) to query, forcing it to ask all nodes (expensive). The partition key is your "routing address" to the correct node.

---

## Step 7: MongoDB Fundamentals - Document Database

### From First Principles: What is MongoDB?

MongoDB is a **document-oriented database** that stores data as flexible, JSON-like documents (BSON format).

**Real-World Analogy**: Think of a filing cabinet vs. a database.
- **SQL Server**: Each file (row) has same form structure with fixed fields
- **MongoDB**: Each folder (document) can contain different papers with varying structures

### Core Concepts

#### 1. **Documents & BSON**

**Document** = A single record, stored as BSON (Binary JSON).

**Example Patient Document**:
```json
{
  "_id": ObjectId("507f1f77bcf86cd799439011"),
  "patientName": "Sarah Johnson",
  "dateOfBirth": "1985-03-15",
  "bloodType": "A+",
  "contactInfo": {
    "email": "sarah.j@email.com",
    "phone": "555-0123",
    "address": {
      "street": "123 Main St",
      "city": "Boston",
      "state": "MA"
    }
  },
  "allergies": ["Penicillin", "Latex"],
  "medicalHistory": [
    {
      "date": "2024-06-10",
      "diagnosis": "Hypertension",
      "prescribed": "Lisinopril 10mg"
    }
  ],
  "insuranceActive": true
}
```

**BSON Benefits**:
- Supports rich data types (Date, ObjectId, Binary, Arrays, Nested Documents)
- More space-efficient than JSON
- Faster parsing than JSON

**Checkpoint Question 1**:
*What's the difference between storing allergies as an array `["Penicillin", "Latex"]` in MongoDB vs. a separate `patient_allergies` table with foreign keys in SQL Server?*

**Answer**: **Locality & performance**. MongoDB stores allergies **in the same document**—one read gets everything. SQL Server requires a JOIN across two tables. Trade-off: MongoDB duplicates allergy data if the same allergy appears for multiple patients, while SQL normalizes it. MongoDB optimizes for read performance; SQL optimizes for data integrity.

#### 2. **Collections**

**Definition**: A collection is a group of documents (analogous to an RDBMS table).

**Key Differences from Tables**:

| RDBMS Table | MongoDB Collection |
|-------------|-------------------|
| Fixed schema | Flexible schema |
| All rows same structure | Documents can vary |
| ALTER TABLE to add column | Just insert new field |
| NULL for missing values | Field simply absent |

**Example - Same Collection, Different Structures**:
```json
// Document 1: Basic patient
{"_id": 1, "name": "John", "age": 30}

// Document 2: Extended patient (same collection!)
{"_id": 2, "name": "Jane", "age": 25, "allergies": ["Dust"], "insuranceProvider": "BlueCross"}
```

**When to use schema flexibility**:
- ✅ Evolving requirements (adding fields over time)
- ✅ Multi-tenant apps (different customers need different fields)
- ✅ IoT/logging data (variable event types)
- ❌ Strict compliance (HIPAA, GDPR) prefers enforced schemas

#### 3. **Aggregate Roots & Embedded Documents**

**Domain-Driven Design (DDD)** principle: Model data around **aggregate roots**.

**Healthcare Example**:
```
Aggregate Root: Patient
  ├── Embedded: ContactInfo
  ├── Embedded: InsuranceInfo
  └── Embedded: MedicalHistory[]
```

**PatientAggregate.java** (conceptual):
```java
@Document(collection = "patients")
public class Patient {  // Aggregate root
    @Id
    private String id;
    private String name;
    
    // Embedded subdocument
    private ContactInfo contactInfo;
    
    // Embedded array of subdocuments
    private List<MedicalHistoryEntry> medicalHistory;
}
```

**Why Embedding?**:
- Single database call retrieves entire aggregate
- Atomic updates within one document
- No JOINs needed

**When to Reference Instead**:
```java
@Document(collection = "appointments")
public class Appointment {
    @Id
    private String id;
    
    @DBRef  // Reference to separate collection
    private Patient patient;  // Only stores patient_id
}
```

Use `@DBRef` when:
- Referenced entity is large (> 100KB)
- Referenced entity changes frequently
- Many-to-many relationships

**Checkpoint Question 2**:
*Should you embed a patient's full appointment history (100+ appointments) inside the patient document?*

**Answer**: **No**. Violates MongoDB's 16MB document size limit and causes performance issues (entire document loaded on every read). **Solution**: Store appointments in separate collection with `patient_id` reference. Alternatively, embed only recent 10 appointments and store older ones separately.

#### 4. **ACID Transactions in MongoDB**

**Pre-4.0**: No multi-document transactions  
**MongoDB 4.0+**: Full ACID transactions across documents/collections

```java
@Transactional  // Spring annotation
public void transferPatient(String patientId, String fromClinic, String toClinic) {
    // Updates across multiple collections atomically
    patientRepo.updateClinic(patientId, toClinic);
    clinicRepo.decrementPatientCount(fromClinic);
    clinicRepo.incrementPatientCount(toClinic);
    // All or nothing
}
```

**Recommendation**: Design for single-document atomicity first (use embedding), transactions as fallback.

#### 5. **Indexing**

MongoDB supports rich indexing:

```javascript
// Single field index
db.patients.createIndex({"patientName": 1})

// Compound index
db.appointments.createIndex({"patientId": 1, "appointmentDate": -1})

// Text index (full-text search)
db.patients.createIndex({"medicalHistory.diagnosis": "text"})

// Geospatial index
db.clinics.createIndex({"location": "2dsphere"})
```

**Checkpoint Question 3**:
*Your app queries patients by email frequently. Queries are slow. The patients collection has 10 million documents. What's the solution?*

**Answer**: **Create an index** on the email field:
```javascript
db.patients.createIndex({"contactInfo.email": 1}, {unique: true})
```
Without an index, MongoDB scans all 10M documents (COLLSCAN). With an index, it uses a B-tree for O(log n) lookup. The `unique: true` option also prevents duplicate emails.

### MongoDB vs Cassandra

| Aspect | MongoDB | Cassandra |
|--------|---------|-----------|
| Data Model | Document (JSON) | Wide-column (table) |
| Schema | Flexible | Fixed (defined by mapping) |
| Consistency | Strong by default | Eventual (tunable) |
| Query Flexibility | Rich (aggregation pipeline) | Limited (no JOINs) |
| Best For | Complex objects, hierarchies | Time-series, high writes |

### Key Takeaways

✅ Documents can have varying structures within same collection  
✅ Embed related data for performance (single read)  
✅ 16MB document limit—reference large/frequently changing data  
✅ Index frequently queried fields  
✅ Use aggregate roots to model business entities

---

## Step 8: MongoDB Setup with Spring Data in VS Code

### Project Structure

```
hospital-mongodb/
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   └── com/healthcare/hospital/
│   │   │       ├── HospitalMongoApplication.java
│   │   │       ├── domain/
│   │   │       │   ├── Patient.java
│   │   │       │   ├── ContactInfo.java
│   │   │       │   └── MedicalHistoryEntry.java
│   │   │       └── repository/
│   │   │           └── PatientRepository.java
│   │   └── resources/
│   │       └── application.yml
├── pom.xml
└── docker-compose.yml
```

### Step 1: Maven Dependencies (pom.xml)

```xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 
         http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    
    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.3.0</version>
    </parent>
    
    <groupId>com.healthcare</groupId>
    <artifactId>hospital-mongodb</artifactId>
    <version>1.0.0</version>
    <name>Hospital MongoDB System</name>
    
    <properties>
        <java.version>21</java.version>
    </properties>
    
    <dependencies>
        <!-- Spring Data MongoDB (NON-reactive) -->
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-data-mongodb</artifactId>
        </dependency>
        
        <!-- Validation -->
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-validation</artifactId>
        </dependency>
        
        <!-- Lombok -->
        <dependency>
            <groupId>org.projectlombok</groupId>
            <artifactId>lombok</artifactId>
            <scope>provided</scope>
        </dependency>
        
        <!-- Testing -->
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-test</artifactId>
            <scope>test</scope>
        </dependency>
        
        <!-- Embedded MongoDB for testing (optional) -->
        <dependency>
            <groupId>de.flapdoodle.embed</groupId>
            <artifactId>de.flapdoodle.embed.mongo</artifactId>
            <scope>test</scope>
        </dependency>
    </dependencies>
</project>
```

**Key Dependency**: `spring-boot-starter-data-mongodb` includes:
- MongoDB Java Driver 4.x
- Spring Data MongoDB autoconfiguration
- Connection pooling and session management

### Step 2: Start MongoDB with Docker

**docker-compose.yml**:
```yaml
version: '3.8'

services:
  mongodb:
    image: mongo:7.0
    container_name: hospital-mongodb
    ports:
      - "27017:27017"
    environment:
      MONGO_INITDB_ROOT_USERNAME: admin
      MONGO_INITDB_ROOT_PASSWORD: admin123
      MONGO_INITDB_DATABASE: hospital_db
    volumes:
      - mongodb-data:/data/db
      - ./init-mongo.js:/docker-entrypoint-initdb.d/init-mongo.js:ro
    healthcheck:
      test: ["CMD", "mongosh", "--eval", "db.adminCommand('ping')"]
      interval: 10s
      timeout: 5s
      retries: 5

volumes:
  mongodb-data:
```

**init-mongo.js** (optional - creates collections with validation):
```javascript
db = db.getSiblingDB('hospital_db');

db.createCollection('patients', {
  validator: {
    $jsonSchema: {
      bsonType: 'object',
      required: ['patientName', 'dateOfBirth'],
      properties: {
        patientName: { bsonType: 'string' },
        dateOfBirth: { bsonType: 'string' },
        bloodType: { enum: ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'] }
      }
    }
  }
});

db.patients.createIndex({ 'contactInfo.email': 1 }, { unique: true });
db.patients.createIndex({ patientName: 1 });
```

**Start MongoDB**:
```powershell
# From VS Code terminal
docker-compose up -d

# Verify
docker exec -it hospital-mongodb mongosh -u admin -p admin123

# In mongo shell
use hospital_db
db.patients.find()
exit
```

### Step 3: Configure Spring Application (application.yml)

```yaml
spring:
  application:
    name: hospital-mongodb-system
    
  data:
    mongodb:
      host: localhost
      port: 27017
      database: hospital_db
      username: admin
      password: admin123
      authentication-database: admin
      
      # Alternative: Connection String URI
      # uri: mongodb://admin:admin123@localhost:27017/hospital_db?authSource=admin
      
  # Auto-index creation (dev only)
  mongodb:
    auto-index-creation: true

logging:
  level:
    org.springframework.data.mongodb: DEBUG
    org.mongodb.driver: INFO
```

**Configuration Options Explained**:

| Property | Description | Default |
|----------|-------------|---------|
| `host` | MongoDB server hostname | localhost |
| `port` | MongoDB server port | 27017 |
| `database` | Database name | test |
| `username` | Authentication username | - |
| `password` | Authentication password | - |
| `authentication-database` | Auth database (usually 'admin') | - |
| `uri` | Full connection string (overrides above) | - |
| `auto-index-creation` | Create @Indexed annotations automatically | false |

**Production URI Example**:
```yaml
spring:
  data:
    mongodb:
      uri: mongodb+srv://user:pass@cluster.mongodb.net/hospital_db?retryWrites=true&w=majority
```

### Step 4: Main Application Class

```java
package com.healthcare.hospital;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class HospitalMongoApplication {
    public static void main(String[] args) {
        SpringApplication.run(HospitalMongoApplication.class, args);
    }
}
```

### Step 5: Verify Connection

**Run Application in VS Code**:
1. Open `HospitalMongoApplication.java`
2. Press `F5` or click "Run Java"
3. Check console output:

```
INFO  - Starting HospitalMongoApplication
INFO  - Cluster created with settings {hosts=[localhost:27017]}
INFO  - Opened connection [connectionId{localValue:1}] to localhost:27017
INFO  - Monitor thread successfully connected to server
INFO  - Started HospitalMongoApplication in 2.1 seconds
```

**Checkpoint Question**:
*The application starts but logs show "Command failed with error 18 (AuthenticationFailed)". What's wrong?*

**Answer**: **Incorrect credentials or auth database**. Common causes:
1. Wrong username/password in `application.yml`
2. Missing `authentication-database: admin`
3. MongoDB user created in wrong database

**Fix**:
```powershell
# Create user correctly
docker exec -it hospital-mongodb mongosh -u admin -p admin123
use admin
db.createUser({
  user: "hospital_user",
  pwd: "hospital_pass",
  roles: [{role: "readWrite", db: "hospital_db"}]
})
```

### Alternative: Embedded MongoDB (Testing)

**For testing without Docker**, use Flapdoodle embedded MongoDB:

```yaml
# application-test.yml
spring:
  data:
    mongodb:
      # No config needed - embedded starts automatically
  mongodb:
    embedded:
      version: 5.0.5  # Specify MongoDB version
```

**Test Class**:
```java
@SpringBootTest
@ActiveProfiles("test")
class PatientRepositoryTest {
    @Autowired
    private PatientRepository repo;
    
    @Test
    void testSavePatient() {
        // Embedded MongoDB runs in-memory
        Patient patient = new Patient("John Doe", "1980-05-15");
        Patient saved = repo.save(patient);
        assertNotNull(saved.getId());
    }
}
```

### Key Takeaways

✅ Docker Compose simplifies MongoDB setup  
✅ Use URI connection string for MongoDB Atlas (cloud)  
✅ `authentication-database: admin` required for authenticated connections  
✅ Embedded MongoDB ideal for testing (no external dependencies)  
✅ Enable DEBUG logging to troubleshoot connection issues

---

## Step 9: MongoDB Mapping Annotations

### Core Annotations Overview

| Annotation | Purpose | Example |
|------------|---------|---------|
| `@Document` | Maps class to MongoDB collection | `@Document(collection = "patients")` |
| `@Id` | Designates document ID field | `@Id private String id;` |
| `@Field` | Custom field name in document | `@Field("dob") private String dateOfBirth;` |
| `@DBRef` | Reference to document in another collection | `@DBRef private Clinic clinic;` |
| `@Indexed` | Creates index on field | `@Indexed(unique = true) private String email;` |
| `@Transient` | Excludes field from persistence | `@Transient private int age;` |

### Example 1: Simple Document with Embedded Objects

**ContactInfo.java** (Embedded, not a separate collection):
```java
package com.healthcare.hospital.domain;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class ContactInfo {
    private String email;
    private String phone;
    private Address address;
    
    @Data
    @AllArgsConstructor
    @NoArgsConstructor
    public static class Address {
        private String street;
        private String city;
        private String state;
        private String zipCode;
    }
}
```

**Note**: No `@Document` annotation—this is embedded within other documents.

**MedicalHistoryEntry.java** (Embedded subdocument):
```java
package com.healthcare.hospital.domain;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.time.LocalDate;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class MedicalHistoryEntry {
    private LocalDate date;
    private String diagnosis;
    private String treatment;
    private String prescribedMedication;
    private String notes;
}
```

### Example 2: Root Aggregate with @Document

**Patient.java** (Root aggregate):
```java
package com.healthcare.hospital.domain;

import org.springframework.data.annotation.Id;
import org.springframework.data.annotation.Transient;
import org.springframework.data.mongodb.core.index.Indexed;
import org.springframework.data.mongodb.core.mapping.Document;
import org.springframework.data.mongodb.core.mapping.Field;
import lombok.Data;
import java.time.LocalDate;
import java.time.Period;
import java.util.ArrayList;
import java.util.List;

@Data
@Document(collection = "patients")
public class Patient {
    
    @Id  // MongoDB generates ObjectId if null
    private String id;
    
    @Field("patient_name")  // Stored as "patient_name" in MongoDB
    private String patientName;
    
    @Field("dob")
    private String dateOfBirth;  // Format: "YYYY-MM-DD"
    
    @Indexed(unique = true, sparse = true)  // Unique index, allows nulls
    private String email;
    
    private String bloodType;
    
    // Embedded document (stored inline)
    private ContactInfo contactInfo;
    
    // Embedded array of subdocuments
    @Field("medical_history")
    private List<MedicalHistoryEntry> medicalHistory = new ArrayList<>();
    
    private List<String> allergies = new ArrayList<>();
    
    private boolean insuranceActive;
    
    // Not persisted to MongoDB
    @Transient
    private int calculatedAge;
    
    // Helper method
    public void addMedicalHistory(MedicalHistoryEntry entry) {
        this.medicalHistory.add(entry);
    }
    
    // Calculated field
    public int getAge() {
        if (dateOfBirth == null) return 0;
        return Period.between(
            LocalDate.parse(dateOfBirth), 
            LocalDate.now()
        ).getYears();
    }
}
```

**Stored MongoDB Document** (JSON representation):
```json
{
  "_id": ObjectId("6594d8a7c3e4f5a9b8d7c6e1"),
  "patient_name": "Sarah Johnson",
  "dob": "1985-03-15",
  "email": "sarah.j@email.com",
  "bloodType": "A+",
  "contactInfo": {
    "email": "sarah.j@email.com",
    "phone": "555-0123",
    "address": {
      "street": "123 Main St",
      "city": "Boston",
      "state": "MA",
      "zipCode": "02101"
    }
  },
  "medical_history": [
    {
      "date": "2024-06-10",
      "diagnosis": "Hypertension",
      "treatment": "Lifestyle changes",
      "prescribedMedication": "Lisinopril 10mg",
      "notes": "Monitor BP weekly"
    }
  ],
  "allergies": ["Penicillin", "Latex"],
  "insuranceActive": true
}
```

**Key Points**:
- `@Id` with String type → MongoDB auto-generates ObjectId
- `@Field` customizes field names (Java camelCase → snake_case)
- `@Indexed` creates index automatically (if `auto-index-creation: true`)
- `@Transient` excludes `calculatedAge` from storage
- Embedded objects stored directly (no separate collection)

**Checkpoint Question 1**:
*Why use `@Field("patient_name")` instead of just `patientName`?*

**Answer**: **Convention consistency**. Many organizations use snake_case in databases but camelCase in Java. `@Field` allows this mapping without changing code style. Also useful when:
- Database field names are reserved keywords
- Migrating from legacy systems with specific naming
- Following company naming standards

### Example 3: References with @DBRef

**Clinic.java** (Separate collection):
```java
package com.healthcare.hospital.domain;

import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.mapping.Document;
import lombok.Data;

@Data
@Document(collection = "clinics")
public class Clinic {
    @Id
    private String id;
    private String clinicName;
    private String address;
    private String phone;
    private List<String> specialties;
}
```

**Appointment.java** (References Patient and Clinic):
```java
package com.healthcare.hospital.domain;

import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.mapping.DBRef;
import org.springframework.data.mongodb.core.mapping.Document;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@Document(collection = "appointments")
public class Appointment {
    
    @Id
    private String id;
    
    private LocalDateTime appointmentDateTime;
    
    // Reference to patient collection (lazy loaded by default)
    @DBRef
    private Patient patient;
    
    // Reference to clinic collection
    @DBRef
    private Clinic clinic;
    
    private String doctorName;
    private String status;  // "SCHEDULED", "COMPLETED", "CANCELLED"
    private String notes;
}
```

**Stored Document with @DBRef**:
```json
{
  "_id": ObjectId("6594e1a2c3e4f5a9b8d7c6e2"),
  "appointmentDateTime": ISODate("2025-01-15T10:30:00Z"),
  "patient": {
    "$ref": "patients",
    "$id": ObjectId("6594d8a7c3e4f5a9b8d7c6e1")
  },
  "clinic": {
    "$ref": "clinics",
    "$id": ObjectId("6594e0b1c3e4f5a9b8d7c6e0")
  },
  "doctorName": "Dr. Smith",
  "status": "SCHEDULED",
  "notes": "Annual checkup"
}
```

**How @DBRef Works**:
1. Stores reference (collection name + ObjectId)
2. Lazy loaded: Patient/Clinic fetched when accessed
3. Requires separate query (N+1 problem possible)

**Checkpoint Question 2**:
*When should you use @DBRef vs. embedding the full patient object in Appointment?*

**Answer**: **Use @DBRef when**:
- Referenced entity changes frequently (patient contact info updates)
- Referenced entity is large (avoids duplication)
- Many-to-many relationships (patient has multiple appointments)

**Embed when**:
- Data rarely changes
- Need atomic updates
- Performance critical (single query)

For appointments, @DBRef is better because patient data changes independently.

### Example 4: Indexing Strategies

```java
@Data
@Document(collection = "patients")
@CompoundIndex(name = "name_dob_idx", def = "{'patient_name': 1, 'dob': 1}")
public class Patient {
    
    @Id
    private String id;
    
    // Single field index
    @Indexed(unique = true)
    private String medicalRecordNumber;
    
    // Text index for full-text search
    @TextIndexed
    private String patientName;
    
    // TTL index (expires documents after 1 year)
    @Indexed(expireAfterSeconds = 31536000)
    private LocalDateTime lastVisit;
    
    // Geospatial index
    @GeoSpatialIndexed
    private GeoJsonPoint homeLocation;
}
```

**Index Types**:
- `@Indexed`: Standard B-tree index
- `@TextIndexed`: Full-text search
- `@CompoundIndex`: Multi-field index (class-level)
- `@GeoSpatialIndexed`: Location queries
- `expireAfterSeconds`: Auto-delete old documents (TTL)

### Example 5: Custom ID Generation

```java
@Data
@Document(collection = "patients")
public class Patient {
    
    @Id
    private String id;  // Custom format: "PAT-2025-00001"
    
    @PrePersist  // Called before saving
    public void generateId() {
        if (this.id == null) {
            this.id = "PAT-" + 
                      LocalDate.now().getYear() + "-" + 
                      String.format("%05d", generateSequence());
        }
    }
    
    private long generateSequence() {
        // Implementation: Query sequence collection
        return sequenceService.getNextSequence("patient_id");
    }
}
```

**Checkpoint Question 3**:
*MongoDB auto-generates ObjectId for String IDs. Why might you want custom ID generation like "PAT-2025-00001"?*

**Answer**: **Business requirements**:
- Human-readable IDs for customer service
- Sequential numbering for legal/compliance (invoices)
- Prefix-based categorization (PAT vs DOC vs APPT)
- Legacy system compatibility

**Trade-offs**:
- Requires sequence management (concurrency issues)
- Slower than ObjectId generation
- Potential for ID conflicts in distributed systems

### Best Practices

✅ **Use String for @Id** → Auto-generated ObjectId  
✅ **Embed frequently accessed, static data**  
✅ **Use @DBRef for independent entities**  
✅ **Index frequently queried fields**  
✅ **@Field for database naming conventions**  
❌ **Don't over-index** (slows writes)  
❌ **Avoid deep nesting** (> 3 levels hard to query)

---

## Step 10: MongoDB Repository Implementation

### The MongoRepository Interface

**MongoRepository** extends CrudRepository with MongoDB-specific operations:

```java
public interface MongoRepository<T, ID> extends CrudRepository<T, ID> {
    <S extends T> List<S> saveAll(Iterable<S> entities);
    List<T> findAll();
    List<T> findAll(Sort sort);
    <S extends T> S insert(S entity);  // INSERT only (fails if exists)
    // save() uses UPSERT behavior
}
```

### Example 1: Basic Repository

**PatientRepository.java**:
```java
package com.healthcare.hospital.repository;

import com.healthcare.hospital.domain.Patient;
import org.springframework.data.mongodb.repository.MongoRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface PatientRepository extends MongoRepository<Patient, String> {
    // Inherits all CRUD methods
}
```

**Usage**:
```java
// Save (upsert)
Patient patient = new Patient();
patient.setPatientName("John Doe");
patient.setDateOfBirth("1980-05-15");
patientRepo.save(patient);

// Find by ID
Optional<Patient> found = patientRepo.findById(patient.getId());

// Find all with sorting
List<Patient> all = patientRepo.findAll(Sort.by(Sort.Direction.ASC, "patientName"));

// Count
long count = patientRepo.count();

// Delete
patientRepo.deleteById(patient.getId());
```

### Example 2: Query Method Derivation

**PatientRepository with custom queries**:
```java
package com.healthcare.hospital.repository;

import com.healthcare.hospital.domain.Patient;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.mongodb.repository.MongoRepository;
import java.util.List;
import java.util.Optional;

@Repository
public interface PatientRepository extends MongoRepository<Patient, String> {
    
    // Query: { "patient_name": ?0 }
    Optional<Patient> findByPatientName(String name);
    
    // Query: { "bloodType": ?0 }
    List<Patient> findByBloodType(String bloodType);
    
    // Query: { "insuranceActive": true }
    List<Patient> findByInsuranceActiveTrue();
    
    // Query: { "contactInfo.email": ?0 }
    Optional<Patient> findByContactInfoEmail(String email);
    
    // Query: { "allergies": { $in: [?0] } }
    List<Patient> findByAllergiesContaining(String allergy);
    
    // Pagination support
    Page<Patient> findByBloodType(String bloodType, Pageable pageable);
    
    // Multiple conditions: AND
    List<Patient> findByBloodTypeAndInsuranceActiveTrue(String bloodType);
    
    // Regex search (case-insensitive)
    List<Patient> findByPatientNameIgnoreCase(String name);
    
    // Starts with
    List<Patient> findByPatientNameStartingWith(String prefix);
    
    // Exists check
    boolean existsByContactInfoEmail(String email);
}
```

**Method Naming Keywords**:
- `findBy` / `readBy` / `getBy` → SELECT
- `And` / `Or` → Logical operators
- `IsNull` / `IsNotNull` → NULL checks
- `Containing` / `StartingWith` / `EndingWith` → String matching
- `IgnoreCase` → Case-insensitive
- `Between` → Range queries
- `LessThan` / `GreaterThan` → Comparisons

**Checkpoint Question 1**:
*Can you write `findByMedicalHistoryDiagnosis(String diagnosis)` to search within embedded array?*

**Answer**: **Yes, but with limitations**. MongoDB will match if ANY element in the `medicalHistory` array has that diagnosis. However, it returns the entire patient document, not just matching array elements. For more control, use `@Query` with aggregation:
```java
@Query("{ 'medical_history.diagnosis': ?0 }")
List<Patient> findByDiagnosis(String diagnosis);
```

### Example 3: Custom Queries with @Query

```java
@Repository
public interface PatientRepository extends MongoRepository<Patient, String> {
    
    // JSON query syntax
    @Query("{ 'bloodType': ?0, 'insuranceActive': true }")
    List<Patient> findActivePatientsByBloodType(String bloodType);
    
    // Projection (only return specific fields)
    @Query(value = "{ 'bloodType': ?0 }", fields = "{ 'patient_name': 1, 'dob': 1 }")
    List<Patient> findPatientNamesByBloodType(String bloodType);
    
    // Complex query with $or
    @Query("{ $or: [ { 'bloodType': ?0 }, { 'bloodType': ?1 } ] }")
    List<Patient> findByBloodTypeAOrB(String typeA, String typeB);
    
    // Array operations: check if array contains value
    @Query("{ 'allergies': { $in: ?0 } }")
    List<Patient> findByAnyAllergy(List<String> allergies);
    
    // Date range query
    @Query("{ 'medical_history.date': { $gte: ?0, $lte: ?1 } }")
    List<Patient> findByMedicalHistoryDateBetween(String startDate, String endDate);
    
    // Regex search
    @Query("{ 'patient_name': { $regex: ?0, $options: 'i' } }")
    List<Patient> searchByNameRegex(String pattern);
    
    // Count query
    @Query(value = "{ 'insuranceActive': false }", count = true)
    long countUninsuredPatients();
    
    // Delete query
    @Query(delete = true, value = "{ 'insuranceActive': false }")
    long deleteUninsuredPatients();
}
```

**@Query Parameters**:
- `value`: MongoDB JSON query
- `fields`: Projection (which fields to return)
- `count`: Return count instead of documents
- `delete`: Delete matching documents
- `?0, ?1, ...`: Positional parameters

### Example 4: Aggregation Framework

**For complex queries, use MongoTemplate or aggregation**:

```java
package com.healthcare.hospital.repository;

import com.healthcare.hospital.domain.Patient;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.mongodb.core.MongoTemplate;
import org.springframework.data.mongodb.core.aggregation.*;
import org.springframework.data.mongodb.core.query.Criteria;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public class PatientCustomRepository {
    
    @Autowired
    private MongoTemplate mongoTemplate;
    
    public List<PatientStatistics> getPatientStatisticsByBloodType() {
        // Aggregation pipeline
        Aggregation aggregation = Aggregation.newAggregation(
            // Stage 1: Group by blood type
            Aggregation.group("bloodType")
                .count().as("totalPatients")
                .avg("calculatedAge").as("averageAge"),
            
            // Stage 2: Sort by count descending
            Aggregation.sort(Sort.Direction.DESC, "totalPatients"),
            
            // Stage 3: Project fields
            Aggregation.project("totalPatients", "averageAge")
                .and("_id").as("bloodType")
        );
        
        return mongoTemplate.aggregate(
            aggregation, 
            "patients", 
            PatientStatistics.class
        ).getMappedResults();
    }
    
    public List<Patient> findPatientsWithMultipleAllergies() {
        // Find patients with more than 2 allergies
        Aggregation aggregation = Aggregation.newAggregation(
            Aggregation.match(Criteria.where("allergies").exists(true)),
            Aggregation.project()
                .and("patient_name").as("patientName")
                .and("allergies").as("allergies")
                .and("allergies").size().as("allergyCount"),
            Aggregation.match(Criteria.where("allergyCount").gte(2))
        );
        
        return mongoTemplate.aggregate(
            aggregation,
            "patients",
            Patient.class
        ).getMappedResults();
    }
}
```

**Common Aggregation Stages**:
- `$match` → Filter documents (WHERE clause)
- `$group` → Group by field (GROUP BY)
- `$project` → Select/transform fields (SELECT)
- `$sort` → Order results (ORDER BY)
- `$limit` / `$skip` → Pagination
- `$unwind` → Flatten arrays
- `$lookup` → Join collections (like LEFT JOIN)

**Checkpoint Question 2**:
*You need a report: "Count of patients per blood type, sorted by count". Should you use query method derivation or aggregation?*

**Answer**: **Use aggregation**. Query method derivation can't perform GROUP BY operations. The aggregation pipeline is perfect for this:
```java
@Aggregation("{ $group: { _id: '$bloodType', count: { $sum: 1 } } }")
List<BloodTypeCount> countByBloodType();
```

### Example 5: AppointmentRepository

```java
@Repository
public interface AppointmentRepository extends MongoRepository<Appointment, String> {
    
    // Find by referenced patient (uses DBRef)
    List<Appointment> findByPatient(Patient patient);
    
    // Find by patient ID directly (more efficient)
    @Query("{ 'patient.$id': ?0 }")
    List<Appointment> findByPatientId(String patientId);
    
    // Date range query
    List<Appointment> findByAppointmentDateTimeBetween(
        LocalDateTime start, 
        LocalDateTime end
    );
    
    // Status and date
    @Query("{ 'status': ?0, 'appointmentDateTime': { $gte: ?1 } }")
    List<Appointment> findByStatusAndAfterDate(String status, LocalDateTime date);
    
    // Upcoming appointments for patient
    @Query("{ 'patient.$id': ?0, 'appointmentDateTime': { $gte: ?1 }, 'status': 'SCHEDULED' }")
    List<Appointment> findUpcomingAppointments(String patientId, LocalDateTime now);
}
```

**Checkpoint Question 3**:
*Which is more efficient: `findByPatient(Patient patient)` or the @Query with patient.$id?*

**Answer**: **@Query with patient.$id is more efficient**. Here's why:
- `findByPatient(Patient)` generates query: `{ 'patient': { $ref: 'patients', $id: ObjectId(...) } }`
- Requires Spring to resolve the full DBRef structure
- `patient.$id` directly queries the reference ID: `{ 'patient.$id': ObjectId(...) }`
- Avoids extra DBRef resolution overhead
- **Best practice**: Query by reference IDs directly when you don't need the referenced document

### Best Practices

✅ **Use query derivation** for simple queries  
✅ **Use @Query** for complex conditions (OR, regex, array operations)  
✅ **Use aggregation** for GROUP BY, JOIN, statistical operations  
✅ **Index frequently queried fields** (check with `.explain()`)  
✅ **Use projections** to reduce data transfer  
❌ **Avoid findAll()** on large collections (use pagination)  
❌ **Don't query @DBRef collections unnecessarily** (N+1 problem)

---

## Step 11: End-to-End Healthcare System Implementation

### Architecture Overview

**Use Case**: Hospital system with polyglot persistence
- **MongoDB**: Patient profiles (rich documents, flexible schema)
- **Cassandra**: Medical events timeline (time-series, high write throughput)

### Complete Project Structure

```
hospital-system/
├── src/main/java/com/healthcare/hospital/
│   ├── HospitalApplication.java
│   ├── config/
│   │   ├── CassandraConfig.java
│   │   └── MongoConfig.java
│   ├── domain/
│   │   ├── mongo/
│   │   │   ├── Patient.java
│   │   │   └── ContactInfo.java
│   │   └── cassandra/
│   │       ├── MedicalEvent.java
│   │       └── PatientUDT.java
│   ├── repository/
│   │   ├── mongo/
│   │   │   └── PatientRepository.java
│   │   └── cassandra/
│   │       └── MedicalEventRepository.java
│   ├── service/
│   │   ├── PatientService.java
│   │   └── MedicalEventService.java
│   └── controller/
│       ├── PatientController.java
│       └── MedicalEventController.java
├── src/main/resources/
│   └── application.yml
└── pom.xml
```

### Step 1: Multi-Database Configuration

**application.yml**:
```yaml
spring:
  application:
    name: hospital-polyglot-system
    
  # MongoDB Configuration
  data:
    mongodb:
      host: localhost
      port: 27017
      database: hospital_db
      username: admin
      password: admin123
      authentication-database: admin
      
    # Cassandra Configuration
    cassandra:
      keyspace-name: hospital_system
      contact-points: localhost
      port: 9042
      local-datacenter: datacenter1
      schema-action: recreate

server:
  port: 8080

logging:
  level:
    com.healthcare: DEBUG
```

**pom.xml** (Combined dependencies):
```xml
<dependencies>
    <!-- Spring Boot Web -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-web</artifactId>
    </dependency>
    
    <!-- MongoDB -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-data-mongodb</artifactId>
    </dependency>
    
    <!-- Cassandra -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-data-cassandra</artifactId>
    </dependency>
    
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-validation</artifactId>
    </dependency>
    
    <dependency>
        <groupId>org.projectlombok</groupId>
        <artifactId>lombok</artifactId>
        <scope>provided</scope>
    </dependency>
</dependencies>
```

### Step 2: Domain Models

**Patient.java** (MongoDB):
```java
package com.healthcare.hospital.domain.mongo;

import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.index.Indexed;
import org.springframework.data.mongodb.core.mapping.Document;
import lombok.Data;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Data
@Document(collection = "patients")
public class Patient {
    @Id
    private String id;
    
    @Indexed(unique = true)
    private UUID patientUuid = UUID.randomUUID();  // For cross-database reference
    
    private String patientName;
    private String dateOfBirth;
    private String bloodType;
    private ContactInfo contactInfo;
    private List<String> allergies = new ArrayList<>();
    private boolean insuranceActive;
}

@Data
class ContactInfo {
    private String email;
    private String phone;
    private String address;
}
```

**MedicalEvent.java** (Cassandra):
```java
package com.healthcare.hospital.domain.cassandra;

import com.datastax.oss.driver.api.core.uuid.Uuids;
import org.springframework.data.cassandra.core.cql.Ordering;
import org.springframework.data.cassandra.core.cql.PrimaryKeyType;
import org.springframework.data.cassandra.core.mapping.PrimaryKeyColumn;
import org.springframework.data.cassandra.core.mapping.Table;
import lombok.Data;
import java.time.Instant;
import java.util.UUID;

@Data
@Table("medical_events")
public class MedicalEvent {
    @PrimaryKeyColumn(type = PrimaryKeyType.PARTITIONED)
    private UUID patientUuid;  // References Patient.patientUuid
    
    @PrimaryKeyColumn(type = PrimaryKeyType.CLUSTERED, ordering = Ordering.DESCENDING)
    private Instant eventTimestamp = Instant.now();
    
    @PrimaryKeyColumn(type = PrimaryKeyType.CLUSTERED, ordinal = 1)
    private UUID eventId = Uuids.timeBased();
    
    private PatientUDT patientSnapshot;  // Denormalized patient data
    private String eventType;
    private String description;
    private String performedBy;
}

@Data
@UserDefinedType("patient")
class PatientUDT {
    private String patientName;
    private String bloodType;
}
```

### Step 3: Service Layer

**PatientService.java**:
```java
package com.healthcare.hospital.service;

import com.healthcare.hospital.domain.mongo.Patient;
import com.healthcare.hospital.repository.mongo.PatientRepository;
import org.springframework.stereotype.Service;
import lombok.RequiredArgsConstructor;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class PatientService {
    private final PatientRepository patientRepository;
    
    public Patient createPatient(Patient patient) {
        if (patient.getPatientUuid() == null) {
            patient.setPatientUuid(UUID.randomUUID());
        }
        return patientRepository.save(patient);
    }
    
    public Patient getPatientByUuid(UUID uuid) {
        return patientRepository.findByPatientUuid(uuid)
            .orElseThrow(() -> new RuntimeException("Patient not found"));
    }
    
    public List<Patient> getAllPatients() {
        return patientRepository.findAll();
    }
}
```

**MedicalEventService.java**:
```java
package com.healthcare.hospital.service;

import com.healthcare.hospital.domain.cassandra.MedicalEvent;
import com.healthcare.hospital.domain.cassandra.PatientUDT;
import com.healthcare.hospital.domain.mongo.Patient;
import com.healthcare.hospital.repository.cassandra.MedicalEventRepository;
import org.springframework.stereotype.Service;
import lombok.RequiredArgsConstructor;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class MedicalEventService {
    private final MedicalEventRepository eventRepository;
    private final PatientService patientService;
    
    public MedicalEvent recordEvent(UUID patientUuid, String eventType, String description, String performedBy) {
        // Fetch patient from MongoDB
        Patient patient = patientService.getPatientByUuid(patientUuid);
        
        // Create event with denormalized patient data
        MedicalEvent event = new MedicalEvent();
        event.setPatientUuid(patientUuid);
        event.setEventType(eventType);
        event.setDescription(description);
        event.setPerformedBy(performedBy);
        
        // Denormalize patient data into Cassandra
        PatientUDT snapshot = new PatientUDT();
        snapshot.setPatientName(patient.getPatientName());
        snapshot.setBloodType(patient.getBloodType());
        event.setPatientSnapshot(snapshot);
        
        return eventRepository.save(event);
    }
    
    public List<MedicalEvent> getPatientTimeline(UUID patientUuid) {
        return eventRepository.findByPatientUuid(patientUuid);
    }
    
    public List<MedicalEvent> getRecentEvents(UUID patientUuid, int limit) {
        return eventRepository.findTop10ByPatientUuid(patientUuid);
    }
}
```

### Step 4: REST Controllers

**PatientController.java**:
```java
package com.healthcare.hospital.controller;

import com.healthcare.hospital.domain.mongo.Patient;
import com.healthcare.hospital.service.PatientService;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import lombok.RequiredArgsConstructor;
import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/patients")
@RequiredArgsConstructor
public class PatientController {
    private final PatientService patientService;
    
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Patient createPatient(@RequestBody Patient patient) {
        return patientService.createPatient(patient);
    }
    
    @GetMapping("/{uuid}")
    public Patient getPatient(@PathVariable UUID uuid) {
        return patientService.getPatientByUuid(uuid);
    }
    
    @GetMapping
    public List<Patient> getAllPatients() {
        return patientService.getAllPatients();
    }
}
```

**MedicalEventController.java**:
```java
package com.healthcare.hospital.controller;

import com.healthcare.hospital.domain.cassandra.MedicalEvent;
import com.healthcare.hospital.service.MedicalEventService;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import lombok.RequiredArgsConstructor;
import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/events")
@RequiredArgsConstructor
public class MedicalEventController {
    private final MedicalEventService eventService;
    
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public MedicalEvent recordEvent(@RequestBody EventRequest request) {
        return eventService.recordEvent(
            request.getPatientUuid(),
            request.getEventType(),
            request.getDescription(),
            request.getPerformedBy()
        );
    }
    
    @GetMapping("/patient/{uuid}")
    public List<MedicalEvent> getPatientTimeline(@PathVariable UUID uuid) {
        return eventService.getPatientTimeline(uuid);
    }
    
    @GetMapping("/patient/{uuid}/recent")
    public List<MedicalEvent> getRecentEvents(@PathVariable UUID uuid) {
        return eventService.getRecentEvents(uuid, 10);
    }
}

@Data
class EventRequest {
    private UUID patientUuid;
    private String eventType;
    private String description;
    private String performedBy;
}
```

### Step 5: Running in VS Code

**Start databases**:
```powershell
# Terminal 1: Start both databases
docker-compose up -d

# Verify Cassandra
docker exec -it hospital-cassandra cqlsh
CREATE KEYSPACE hospital_system WITH replication = {'class':'SimpleStrategy', 'replication_factor':1};
exit

# Verify MongoDB
docker exec -it hospital-mongodb mongosh -u admin -p admin123
use hospital_db
db.patients.find()
exit
```

**Run application**: Press `F5` in VS Code or run `mvn spring-boot:run`

**Test with curl**:
```powershell
# Create patient (MongoDB)
$patient = @{
    patientName = "John Doe"
    dateOfBirth = "1980-05-15"
    bloodType = "A+"
    contactInfo = @{ email = "john@email.com"; phone = "555-0123" }
    allergies = @("Penicillin")
} | ConvertTo-Json

$response = Invoke-RestMethod -Uri http://localhost:8080/api/patients -Method Post -Body $patient -ContentType "application/json"
$uuid = $response.patientUuid

# Record medical event (Cassandra)
$event = @{
    patientUuid = $uuid
    eventType = "VISIT"
    description = "Annual checkup"
    performedBy = "Dr. Smith"
} | ConvertTo-Json

Invoke-RestMethod -Uri http://localhost:8080/api/events -Method Post -Body $event -ContentType "application/json"

# Get patient timeline
Invoke-RestMethod -Uri "http://localhost:8080/api/events/patient/$uuid"
```

### Architecture Flow

**Write Flow** (Record medical event):
1. Client POST to `/api/events`
2. Service fetches patient from MongoDB (rich profile)
3. Service denormalizes patient data into PatientUDT
4. Service writes event to Cassandra (time-series optimized)

**Read Flow** (Patient timeline):
1. Client GET `/api/events/patient/{uuid}`
2. Cassandra query with partition key (fast)
3. Returns events with embedded patient snapshot
4. No JOIN needed—all data in one query

### Key Takeaways

✅ **Polyglot persistence**: Right database for right use case  
✅ **UUID cross-reference**: Link documents across databases  
✅ **Denormalization**: Patient snapshot in Cassandra events  
✅ **Separation of concerns**: Service layer handles cross-database logic  
✅ **REST API**: Standard interface for clients

---

## Step 12: Internal Architecture & Interview Preparation

### Under the Hood: How Spring Data Works

#### Application Startup Sequence

```mermaid
sequenceDiagram
    participant JVM
    participant SpringBoot
    participant AppContext as Application Context
    participant AutoConfig as AutoConfiguration
    participant RepoFactory as Repository Factory
    participant ProxyGen as Proxy Generator
    
    JVM->>SpringBoot: main() entry point
    SpringBoot->>AppContext: Create ApplicationContext
    AppContext->>AutoConfig: Scan classpath for starters
    AutoConfig->>AutoConfig: Detect spring-boot-starter-data-cassandra
    AutoConfig->>AutoConfig: Detect spring-boot-starter-data-mongodb
    AutoConfig->>AppContext: Register CassandraTemplate bean
    AutoConfig->>AppContext: Register MongoTemplate bean
    AppContext->>RepoFactory: Scan for @Repository interfaces
    RepoFactory->>ProxyGen: Generate proxy implementations
    ProxyGen-->>AppContext: Return JDK Dynamic Proxies
    AppContext->>AppContext: Wire dependencies via @Autowired
    AppContext-->>SpringBoot: Context ready
    SpringBoot-->>JVM: Application started
```

**What Happens**:
1. **JVM loads** Spring Boot main class
2. **@SpringBootApplication** triggers component scanning
3. **AutoConfiguration** detects database starters on classpath
4. **Template beans** (MongoTemplate, CassandraTemplate) created
5. **Repository interfaces** discovered via @EnableMongoRepositories / @EnableCassandraRepositories
6. **Proxy implementations** generated at runtime (no concrete classes needed!)
7. **Dependency injection** wires everything together

#### Repository Method Invocation Flow

```mermaid
sequenceDiagram
    participant Client as REST Controller
    participant Proxy as Repository Proxy
    participant Interceptor as Method Interceptor
    participant QueryGen as Query Generator
    participant Template as MongoTemplate/CassandraTemplate
    participant Driver as Database Driver
    participant DB as Database (Mongo/Cassandra)
    
    Client->>Proxy: patientRepo.findByBloodType("A+")
    Proxy->>Interceptor: Intercept method call
    Interceptor->>QueryGen: Parse method name
    QueryGen->>QueryGen: Analyze: findBy + BloodType
    QueryGen->>QueryGen: Generate query: {"bloodType": "A+"}
    QueryGen->>Template: execute(query, Patient.class)
    Template->>Driver: Send query via driver
    Driver->>DB: Network call (TCP/IP)
    DB-->>Driver: Return BSON/CQL result set
    Driver-->>Template: Deserialize to Java objects
    Template-->>Interceptor: List<Patient>
    Interceptor-->>Proxy: Return result
    Proxy-->>Client: List<Patient>
```

**Key Components**:
- **Proxy**: JDK dynamic proxy or CGLIB proxy wrapping interface
- **Interceptor**: Catches method calls via Spring AOP
- **Query Generator**: Parses method name → generates database query
- **Template**: Database-specific abstraction (MongoTemplate, CassandraTemplate)
- **Driver**: Native database driver (MongoDB Java Driver, DataStax driver)

#### Memory Layout in JVM

```mermaid
graph TB
    subgraph "JVM Heap"
        subgraph "Application Context"
            RepoProxy[Repository Proxies]
            Services[Service Beans]
            Controllers[Controller Beans]
            Templates[Template Beans]
        end
        
        subgraph "Domain Objects"
            Patients[Patient Instances]
            Events[MedicalEvent Instances]
        end
        
        subgraph "Connection Pools"
            MongoPools[MongoDB Connection Pool]
            CassPools[Cassandra Session Pool]
        end
    end
    
    Controllers-->Services
    Services-->RepoProxy
    RepoProxy-->Templates
    Templates-->MongoPools
    Templates-->CassPools
    
    RepoProxy-.->Patients
    RepoProxy-.->Events
```

**Important Points**:
- Repository proxies are **singletons** (one instance per interface)
- Domain objects are **transient** (created/destroyed per request)
- Connection pools are **managed** by drivers (Spring configures them)
- Templates are **thread-safe** (can be used concurrently)

#### @Query Annotation Processing

```mermaid
sequenceDiagram
    participant App as Application Startup
    participant Scanner as Repository Scanner
    participant Parser as Annotation Parser
    participant Cache as Query Cache
    participant Runtime as Runtime Execution
    
    App->>Scanner: Scan repository interfaces
    Scanner->>Parser: Found @Query annotation
    Parser->>Parser: Parse JSON/CQL query string
    Parser->>Parser: Identify parameter placeholders (?0, ?1)
    Parser->>Cache: Store parsed query metadata
    Cache-->>App: Ready for use
    
    Note over Runtime: Later, at request time...
    Runtime->>Cache: Lookup query for method
    Cache-->>Runtime: Return parsed query + param mapping
    Runtime->>Runtime: Substitute ?0 with actual parameter
    Runtime->>Runtime: Execute query
```

### Scenario-Based Senior Engineer Interview Questions

#### Question 1: Distributed Transaction Problem

**Scenario**: You need to save a Patient to MongoDB and immediately record a REGISTRATION event to Cassandra. If the Cassandra write fails, the patient should not be created. How do you handle this with two different databases?

**Answer**:

**Challenge**: MongoDB and Cassandra don't support distributed (XA) transactions natively.

**Solutions**:

**A) Saga Pattern with Compensation**:
```java
@Service
public class PatientService {
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
    public Patient registerPatient(Patient patient) {
        Patient savedPatient = null;
        try {
            // Step 1: Write to MongoDB
            savedPatient = mongoPatientRepo.save(patient);
            
            // Step 2: Write to Cassandra
            MedicalEvent event = createRegistrationEvent(savedPatient);
            cassandraEventRepo.save(event);
            
            return savedPatient;
        } catch (Exception e) {
            // Compensation: Rollback MongoDB write
            if (savedPatient != null) {
                mongoPatientRepo.deleteById(savedPatient.getId());
            }
            throw new RuntimeException("Registration failed", e);
        }
    }
}
```

**B) Event-Driven with Eventual Consistency**:
- Write to MongoDB, publish event to Kafka/RabbitMQ
- Cassandra consumer processes event asynchronously
- If Cassandra fails, retry mechanism handles it

**C) Write to One, Background Sync to Other**:
- Persist to MongoDB (source of truth)
- Async job syncs data to Cassandra
- Accept eventual consistency (Cassandra might lag by seconds)

**Best Answer**: "I'd use event-driven architecture with Kafka for this polyglot persistence pattern. MongoDB is the source of truth for patient data. Cassandra receives events asynchronously. This avoids distributed transaction complexity while maintaining data consistency through idempotent event processing."

---

#### Question 2: Hot Partition Problem

**Scenario**: Your medical_events table in Cassandra uses patient_id as the partition key. One patient (a chronic disease patient) has 10 million events, while most patients have < 100. Queries for this patient are slow, and one Cassandra node is overloaded. How do you fix this?

**Answer**:

**Root Cause**: All 10M events for one patient live on a single node, creating a "hot partition" (> 100MB per partition is problematic).

**Solutions**:

**A) Time-Based Bucketing** (Best approach):
```sql
CREATE TABLE medical_events_bucketed (
    patient_id UUID,
    year_month TEXT,  -- e.g., "2025-01"
    event_timestamp TIMESTAMP,
    event_id UUID,
    -- other fields
    PRIMARY KEY ((patient_id, year_month), event_timestamp, event_id)
) WITH CLUSTERING ORDER BY (event_timestamp DESC);
```

**Benefits**:
- Splits 10M events across 120 partitions (10 years × 12 months)
- Each partition: ~83K events (manageable)
- Query requires year_month: `WHERE patient_id = ? AND year_month = '2025-01'`

**B) Archival Strategy**:
- Keep only recent 2 years in main table
- Archive older events to separate table or cold storage

**C) Sharding by Event Type**:
```sql
PRIMARY KEY ((patient_id, event_type), event_timestamp)
```

**Trade-offs**: Requires event_type in queries.

**Interview Answer**: "I'd implement time-based bucketing with `(patient_id, year_month)` as a composite partition key. This distributes the hot partition across multiple nodes while maintaining chronological ordering within each bucket. I'd also add a TTL policy to archive events older than 5 years."

---

#### Question 3: N+1 Query Problem with @DBRef

**Scenario**: You have 1000 appointments, each with a @DBRef to a Patient document. When you call `appointmentRepo.findAll()`, the application makes 1001 database queries (1 for appointments + 1000 for patients). How do you optimize this?

**Answer**:

**Problem**: Lazy loading of @DBRef causes N+1 queries.

**Solutions**:

**A) Use Aggregation with $lookup** (JOIN):
```java
@Repository
public class AppointmentCustomRepository {
    @Autowired
    private MongoTemplate mongoTemplate;
    
    public List<AppointmentWithPatient> findAllWithPatients() {
        Aggregation aggregation = Aggregation.newAggregation(
            Aggregation.lookup("patients", "patient.$id", "_id", "patientDetails"),
            Aggregation.unwind("patientDetails", true)
        );
        return mongoTemplate.aggregate(aggregation, "appointments", AppointmentWithPatient.class)
            .getMappedResults();
    }
}
```

**B) Store Patient ID Only** (No @DBRef):
```java
@Document
public class Appointment {
    private String patientId;  // Just the ID
    // Fetch patient separately when needed
}
```

**C) Denormalize Patient Data**:
```java
@Document
public class Appointment {
    private String patientId;
    private String patientName;  // Duplicated
    private String patientEmail; // Duplicated
}
```

**D) Batch Fetch**:
```java
List<Appointment> appointments = appointmentRepo.findAll();
Set<String> patientIds = appointments.stream()
    .map(a -> a.getPatient().getId())
    .collect(Collectors.toSet());
List<Patient> patients = patientRepo.findAllById(patientIds);
// Manually join in application
```

**Best Answer**: "I'd avoid @DBRef for frequently queried relationships. Instead, I'd denormalize patient name and email into the appointment document for display purposes. If the full patient profile is needed, I'd fetch it separately with explicit queries and batch loading, giving us control over when N+1 happens."

---

#### Question 4: Schema Evolution

**Scenario**: You have 10 million patient documents in MongoDB. You need to add a new field `emergencyContact` with nested phone/name. Existing documents don't have this field. How do you handle this migration without downtime?

**Answer**:

**MongoDB's Schema Flexibility Advantage**:

**A) No Migration Needed** (Simplest):
```java
@Document
public class Patient {
    private String id;
    private String name;
    
    // New field - existing docs won't have it (null)
    private EmergencyContact emergencyContact;
    
    public EmergencyContact getEmergencyContact() {
        return emergencyContact != null ? emergencyContact : new EmergencyContact();
    }
}
```

**Handling**:
- Old documents: Field absent → Java sees null
- New documents: Field present → Populated
- No downtime, gradual migration

**B) Lazy Migration**:
```java
public class Patient {
    @PostLoad
    public void postLoad() {
        if (emergencyContact == null && legacyEmergencyPhone != null) {
            // Migrate on read
            emergencyContact = new EmergencyContact(legacyEmergencyPhone, "Unknown");
        }
    }
}
```

**C) Background Migration Job**:
```java
@Scheduled(fixedRate = 60000)
public void migrateEmergencyContacts() {
    // Update in batches
    Query query = Query.query(Criteria.where("emergencyContact").exists(false));
    List<Patient> patients = mongoTemplate.find(query.limit(1000), Patient.class);
    
    patients.forEach(p -> {
        p.setEmergencyContact(new EmergencyContact());
        mongoTemplate.save(p);
    });
}
```

**D) Schema Validation** (Optional):
```javascript
db.runCommand({
  collMod: "patients",
  validator: {
    $jsonSchema: {
      properties: {
        emergencyContact: { 
          bsonType: "object",
          required: ["phone", "name"]
        }
      }
    }
  },
  validationAction: "warn"  // Or "error"
});
```

**Interview Answer**: "I'd leverage MongoDB's schema flexibility by deploying code changes first without data migration. The application handles null gracefully. Then I'd run a background job to migrate documents in batches during off-peak hours. Finally, I'd add schema validation with validationAction: 'warn' to catch issues without breaking existing operations."

---

#### Question 5: Read-Your-Write Consistency

**Scenario**: A patient updates their email in MongoDB. Immediately after, the system records a PROFILE_UPDATE event to Cassandra. A mobile app queries the Cassandra event and displays the OLD email because Cassandra hasn't replicated yet (eventual consistency). How do you solve this?

**Answer**:

**Root Cause**: Cassandra's eventual consistency with RF=3 and consistency level ONE.

**Solutions**:

**A) Increase Consistency Level**:
```yaml
spring:
  data:
    cassandra:
      request:
        consistency: QUORUM  # Majority of replicas must acknowledge
```

**Trade-offs**:
- Stronger consistency
- Higher latency
- Reduced availability (if nodes are down)

**B) Use LOCAL_QUORUM**:
```java
@Repository
public interface MedicalEventRepository extends CassandraRepository<MedicalEvent, UUID> {
    @Query(value = "SELECT * FROM medical_events WHERE patient_uuid = ?0", 
           consistency = "LOCAL_QUORUM")
    List<MedicalEvent> findByPatientUuid(UUID uuid);
}
```

**C) Read-After-Write Pattern**:
```java
public MedicalEvent recordEvent(UUID patientUuid) {
    // Fetch fresh patient data from MongoDB (source of truth)
    Patient patient = patientService.getPatientByUuid(patientUuid);
    
    // Denormalize CURRENT data into event
    MedicalEvent event = new MedicalEvent();
    event.setPatientSnapshot(createSnapshot(patient));  // Fresh data
    
    return cassandraRepo.save(event);
}
```

**D) Client-Side Solution**:
- Return patient data in the API response
- Mobile app uses response data instead of querying again
- Avoids consistency issues entirely

**E) Versioning**:
```java
public class PatientUDT {
    private String email;
    private long version;  // Timestamp or sequence number
}
```

Mobile app checks version, requests full patient if stale.

**Best Answer**: "I'd use a combination of approaches. First, ensure the service layer denormalizes the LATEST patient data from MongoDB into the Cassandra event (read-after-write pattern). Second, use LOCAL_QUORUM for critical reads where consistency matters. Third, document to mobile developers that Cassandra events may have stale snapshots—if they need real-time data, query the MongoDB patient API directly."

---

### Key Architecture Insights

**Spring Data Abstraction**:
✅ Repository interfaces → Dynamic proxies at runtime  
✅ Method names parsed → Database queries generated  
✅ Template pattern → Unified API across databases  
✅ AutoConfiguration → Zero-config for standard cases

**Polyglot Persistence**:
✅ MongoDB: Aggregate roots, flexible schema  
✅ Cassandra: Time-series, write-heavy workloads  
✅ Denormalization: Trade storage for query performance  
✅ Cross-database references: Use business IDs (UUID)

**Production Considerations**:
✅ Connection pooling: Spring manages automatically  
✅ Transactions: Limited in NoSQL, use sagas/events  
✅ Consistency: Tune based on requirements (CAP theorem)  
✅ Schema evolution: Plan for backward compatibility

---

## Session 3 Complete! 🎉

You've learned:
- ✅ Cassandra distributed architecture & data modeling
- ✅ MongoDB document database & aggregate roots
- ✅ Spring Data repository patterns (both databases)
- ✅ End-to-end polyglot persistence system
- ✅ Internal architecture & interview scenarios

**Next Steps**: Apply these patterns to your own projects, experiment with consistency levels, and explore reactive repositories in Chapter 15.

---

*Session 3 completed on December 31, 2025*
