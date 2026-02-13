# Session 7: Securing REST APIs with OAuth 2

## Step 1: Foundation - REST Security Landscape

### The Trust Problem in Distributed Systems

In a distributed application ecosystem, **trust is the foundation of security**. When a client application needs to access a backend API, we face a fundamental question: *How do we prove the client is authorized without exposing sensitive credentials?*

### Traditional Approach: HTTP Basic Authentication

HTTP Basic sends username and password (Base64-encoded) in every request header:

```http
Authorization: Basic YWRtaW46cGFzc3dvcmQ=
```

**Problems:**
1. **Credential Sharing**: Client and API must share user credentials
2. **Credential Exposure**: Base64 is encoding, NOT encryption. Easily decoded by interceptors
3. **Revocation Complexity**: Password change requires updating ALL clients
4. **Scope Limitation**: All-or-nothing access - no granular permissions

**Real-world analogy**: Giving your house key to everyone who needs to enter - mailman, cleaner, dog walker. If the key is copied, you must change all locks.

### Token-Based Authentication: The Valet Key Pattern

Modern approach: Issue **limited-scope tokens** instead of sharing master credentials.

**Valet Key Analogy**: 
- Your car's valet key opens doors and starts engine
- But CANNOT open glove compartment or trunk
- **Limited trust, limited scope**

This is OAuth 2's philosophy: Grant tokens with **specific permissions** for **limited duration**.

### .NET / ASP.NET Core Equivalents

| **Spring Concept** | **.NET Equivalent** | **Purpose** |
|-------------------|-------------------|-----------|
| Spring Authorization Server | IdentityServer4 / Duende IdentityServer | Issues OAuth 2 tokens |
| Spring Security OAuth 2 Resource Server | ASP.NET Core JWT Bearer Authentication | Validates tokens in APIs |
| Spring Security OAuth 2 Client | Microsoft.Identity.Web | Client-side token acquisition |
| @PreAuthorize with scopes | [Authorize(Policy = "scope")] | Scope-based authorization |
| JWT token validation | JwtBearerOptions + TokenValidationParameters | Token signature verification |

### Why OAuth 2 for REST APIs?

**Key Benefits:**
1. **Delegated Authorization**: Users grant limited access without sharing passwords
2. **Scope-Based Permissions**: Fine-grained access control (read vs write)
3. **Token Expiration**: Time-limited access reduces security window
4. **Revocation**: Cancel tokens without password changes
5. **Third-Party Integration**: Allow external apps safely

### Modern Approach (Spring Boot 3.3+ / Jakarta EE 10)

✅ **Use**: OAuth 2 with JWT tokens  
✅ **Use**: Authorization Code Grant + PKCE  
✅ **Use**: Spring Authorization Server (experimental) or external providers  
❌ **Avoid**: HTTP Basic for sensitive operations  
❌ **Avoid**: Password Grant (deprecated for security reasons)  
❌ **Avoid**: Implicit Grant (replaced by Auth Code + PKCE)

---

**Checkpoint Question**: 
*Your healthcare application needs to let a mobile app access patient records. Why is OAuth 2 better than storing the patient's password in the mobile app?*

**Answer**: 
If you store passwords in the mobile app:
- Password exposure if app is decompiled/hacked
- Can't limit what the app accesses (all-or-nothing)
- Password change breaks the app
- Can't revoke just the mobile app's access

With OAuth 2:
- Mobile app gets a token with specific scopes (e.g., "read:patient_records")
- Token expires automatically (e.g., 5 minutes)
- Can revoke just this app's token without affecting web portal
- Patient's password never leaves the authorization server

---

## Step 2: OAuth 2 Core Concepts - The Authorization Dance

### The Four Actors in OAuth 2

Think of OAuth 2 as a **permission delegation system** with four distinct roles:

#### 1. Resource Owner (The User)
**Who**: The human who owns the data  
**Example**: Dr. Sarah Chen - a physician with access to patient records  
**Role**: Decides which applications can access their resources

#### 2. Client Application
**Who**: The application requesting access  
**Example**: "MedDashboard Pro" - a third-party analytics tool  
**Role**: Requests permission to access resources on behalf of the user  
**Critical**: Never stores user passwords

#### 3. Authorization Server
**Who**: The authentication & authorization service  
**Example**: Hospital Identity Server (HospitalAuth)  
**Role**: 
- Authenticates the Resource Owner
- Shows consent screen
- Issues access tokens
- Validates scopes

#### 4. Resource Server (The API)
**Who**: The protected API serving resources  
**Example**: Patient Records API (medical-records-api.hospital.com)  
**Role**: 
- Validates access tokens
- Enforces scope-based permissions
- Returns protected resources

### Authorization Code Grant Flow: Step-by-Step

This is the **most secure** and **recommended** OAuth 2 flow for web and mobile applications.

```
┌──────────┐                                      ┌─────────────────┐
│          │                                      │                 │
│   User   │                                      │ Authorization   │
│ (Dr.Chen)│                                      │     Server      │
│          │                                      │  (HospitalAuth) │
└────┬─────┘                                      └────────┬────────┘
     │                                                     │
     │  1. Clicks "Connect to MedDashboard"               │
     │                                                     │
┌────▼──────────┐                                         │
│               │  2. Redirect: "Need authorization"      │
│    Client     │────────────────────────────────────────▶│
│ (MedDashboard)│                                         │
│               │  3. Show login + consent screen         │
└───────────────┘◀────────────────────────────────────────┤
                                                          │
     User authenticates & grants consent                  │
     "Allow MedDashboard to read patient records?"        │
                                                          │
┌───────────────┐                                         │
│               │  5. Redirect with authorization code    │
│    Client     │◀────────────────────────────────────────┤
│               │     ?code=abc123xyz                     │
│               │                                         │
│               │  6. Exchange code for token             │
│               │────────────────────────────────────────▶│
│               │     POST /oauth2/token                  │
│               │     {code, client_id, client_secret}    │
│               │                                         │
│               │  7. Return access token                 │
│               │◀────────────────────────────────────────┤
│               │     {access_token, refresh_token}       │
└───────┬───────┘                                         │
        │                                                 │
        │  8. Call API with token                        │
        │  Authorization: Bearer eyJhbGc...              │
        ▼                                                 │
┌─────────────────┐                                       │
│                 │  9. Validate token with Auth Server   │
│ Resource Server │◀──────────────────────────────────────┘
│ (Records API)   │  (using public key from JWK)
│                 │
│                 │  10. Return patient records
└─────────────────┘
```

### Access Token vs Refresh Token

#### Access Token
- **Purpose**: Bearer credential for API access
- **Lifetime**: SHORT (5-15 minutes typical)
- **Contains**: User identity, scopes, expiration
- **Format**: JWT (JSON Web Token)
- **Security**: Short-lived limits damage if stolen

#### Refresh Token
- **Purpose**: Obtain new access tokens without re-authentication
- **Lifetime**: LONG (days to months)
- **Contains**: Reference to authorization session
- **Format**: Opaque string (unreadable)
- **Security**: Stored securely, never sent to Resource Server

**Flow**: Access token expires → Client uses refresh token → Get new access token → Continue API calls

### Other Grant Types (Overview)

#### Implicit Grant ❌ DEPRECATED
- Returned token directly in redirect (no code exchange)
- **Problem**: Token exposed in browser history
- **Modern alternative**: Authorization Code + PKCE

#### Password Grant (Resource Owner Credentials) ⚠️ DISCOURAGED
- Client collects username/password directly
- Exchanges credentials for token
- **Problem**: Client handles passwords (defeats OAuth 2 purpose)
- **Use case**: Legacy migration only

#### Client Credentials Grant ✅ VALID
- Machine-to-machine communication
- No user involved
- Client uses its own credentials
- **Use case**: Backend services calling other services

---

**Checkpoint Question**:  
*In our healthcare scenario, MedDashboard requests an authorization code. Why doesn't the Authorization Server just return the access token directly in the redirect URL (like Implicit Grant)?*

**Answer**:  
Security through separation of concerns:

1. **Browser exposure**: Redirect URLs go through the browser's address bar and history. An access token in the URL would be:
   - Visible in browser history
   - Logged in server access logs
   - Potentially leaked via Referer headers

2. **Client authentication**: The code exchange (step 6) happens in a back-channel server-to-server request where:
   - Client proves identity with client_secret
   - Authorization server verifies it's really MedDashboard
   - Token never touches the browser

3. **One-time use**: Authorization code can only be used once. Even if intercepted, it's useless without client_secret.

**Real-world analogy**: You wouldn't shout your bank account number in a crowded room (redirect). Instead, you show ID to the teller (back-channel) who then gives you access to your account.

---

## Step 3: JWT (JSON Web Token) Internals

### What is a JWT?

A **JWT** is a **self-contained**, **cryptographically signed** token that carries claims about a user's identity and permissions. Unlike opaque tokens (random strings requiring database lookup), JWTs can be **validated without calling the Authorization Server** on every request.

### JWT Structure: Three Parts Separated by Dots

```
eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJkci5jaGVuIiwic2NvcGUiOlsicmVhZDpwYXRpZW50cyIsIndyaXRlOnByZXNjcmlwdGlvbnMiXSwiaWF0IjoxNzM1NjMyMDAwLCJleHAiOjE3MzU2MzIzMDB9.signature_data_here

[      HEADER      ].[              PAYLOAD                    ].[  SIGNATURE  ]
```

### Part 1: Header (Algorithm & Token Type)

Base64-encoded JSON describing how the token is signed:

```json
{
  "alg": "RS256",
  "typ": "JWT",
  "kid": "hospital-2025-key-01"
}
```

- **alg**: Algorithm used (RS256 = RSA Signature with SHA-256)
- **typ**: Token type (always "JWT")
- **kid**: Key ID - identifies which key signed this token

### Part 2: Payload (Claims)

Base64-encoded JSON containing **claims** about the user:

```json
{
  "sub": "dr.chen",
  "scope": ["read:patients", "write:prescriptions"],
  "iat": 1735632000,
  "exp": 1735632300,
  "iss": "https://authserver.hospital.com",
  "aud": "medical-records-api"
}
```

**Standard Claims**:
- **sub** (Subject): User identifier (username/email)
- **iss** (Issuer): Who created the token (Authorization Server)
- **aud** (Audience): Who should accept this token (Resource Server)
- **exp** (Expiration): Unix timestamp when token expires
- **iat** (Issued At): Unix timestamp when token was created
- **scope**: OAuth 2 permissions granted

**Custom Claims**: You can add application-specific data like `roles`, `department`, `hospital_id`.

### Part 3: Signature (Cryptographic Proof)

The signature prevents tampering. Created by:

```
signature = RSA_Sign(
  Base64(header) + "." + Base64(payload),
  private_key
)
```

**Critical Security Property**: 
- Signed with **private key** (only Authorization Server has this)
- Verified with **public key** (Resource Servers fetch this)
- Any modification to header/payload breaks the signature

### JWK (JSON Web Key): The Public Key Format

Resource Servers need the **public key** to verify signatures. The Authorization Server exposes a **JWK Set** endpoint:

**GET** `https://authserver.hospital.com/oauth2/jwks`

```json
{
  "keys": [
    {
      "kty": "RSA",
      "use": "sig",
      "kid": "hospital-2025-key-01",
      "n": "xGOr-H7A...",
      "e": "AQAB"
    }
  ]
}
```

- **kty**: Key type (RSA)
- **use**: Usage (sig = signature)
- **kid**: Key identifier (matches JWT header)
- **n, e**: RSA public key components (modulus, exponent)

### Token Validation Flow

```
1. Resource Server receives request with token:
   Authorization: Bearer eyJhbGciOi...

2. Extract header → find "kid"

3. Fetch public key from JWK Set using "kid"

4. Verify signature:
   RSA_Verify(header + payload, signature, public_key)

5. Check claims:
   - exp > current_time (not expired)
   - iss == trusted_issuer
   - aud == this_api
   - scope contains required_scope

6. If all checks pass → grant access
   If any check fails → HTTP 401 Unauthorized
```

### Token Expiration & Refresh Strategy

**Why short-lived access tokens?**
- Limits damage window if token is stolen
- Forces periodic re-validation
- Typical: 5-15 minutes

**Refresh Token Workflow**:

```
Access token expires (5 min)
    ↓
Client: "I have a refresh token"
    ↓
Authorization Server: "Refresh token valid?"
    ↓
Issue NEW access token (another 5 min)
    ↓
Client continues API calls
```

**When to require re-authentication:**
- Refresh token expires (e.g., 7 days)
- User explicitly logs out
- Security policy change (password reset, MFA)

---

**Checkpoint Question**:  
*A hacker intercepts a JWT access token. They modify the "scope" claim from ["read:patients"] to ["read:patients", "write:patients", "admin:all"]. Why can't they use this modified token?*

**Answer**:  
The signature makes tampering detectable:

1. **Original token**: 
   - Payload contains `scope: ["read:patients"]`
   - Signature = RSA_Sign(header + payload, private_key)

2. **Hacker modifies payload**:
   - New payload: `scope: ["read:patients", "write:patients", "admin:all"]`
   - But signature is still based on ORIGINAL payload

3. **Resource Server validation**:
   ```
   RSA_Verify(header + MODIFIED_payload, signature, public_key)
   → FALSE (signature doesn't match payload)
   → Reject with HTTP 401
   ```

**Why can't hacker create a new signature?**  
Signatures require the **private key**, which only the Authorization Server has. Without it, the hacker cannot create valid signatures.

**Real-world analogy**: Like trying to modify a signed legal contract. Changing the text invalidates the notary's signature seal.

---

## Step 4: Spring Security OAuth 2 Architecture

### The Three Spring Security OAuth 2 Components

Spring Security provides **three separate libraries** for OAuth 2, each serving a distinct role. Understanding their separation is critical.

#### 1. Spring Authorization Server (Experimental)
**Artifact**: `spring-security-oauth2-authorization-server`  
**Role**: Issues and manages OAuth 2 tokens  
**Responsibilities**:
- User authentication (login page)
- Consent management (approval screen)
- Token generation (access + refresh)
- JWK endpoint exposure
- Client registration storage

**Key Point**: This is a **standalone application**, separate from your API. Runs on its own port (e.g., 9000).

#### 2. Spring Security OAuth 2 Resource Server
**Artifact**: `spring-boot-starter-oauth2-resource-server`  
**Role**: Protects REST API endpoints  
**Responsibilities**:
- Validate JWT tokens on incoming requests
- Fetch public keys from Authorization Server's JWK endpoint
- Verify token signatures
- Check scopes match required permissions
- Reject expired/invalid tokens

**Key Point**: Integrated into your **existing REST API**. No separate application needed.

#### 3. Spring Security OAuth 2 Client
**Artifact**: `spring-boot-starter-oauth2-client`  
**Role**: Consumes protected APIs on behalf of users  
**Responsibilities**:
- Initiate authorization code flow
- Handle redirects from Authorization Server
- Exchange authorization codes for tokens
- Store tokens in session
- Attach tokens to outgoing API requests
- Handle token refresh

**Key Point**: Integrated into your **client application** (web UI, mobile backend, etc.).

### Component Interaction: The Complete Picture

```
┌─────────────────────────────────────────────────────────────┐
│                    SPRING ECOSYSTEM                         │
│                                                             │
│  ┌──────────────────────┐         ┌────────────────────┐   │
│  │ Authorization Server │         │  Resource Server   │   │
│  │                      │         │     (REST API)     │   │
│  │ Port: 9000           │◀────────│                    │   │
│  │                      │  Fetch  │ Port: 8080         │   │
│  │ Responsibilities:    │  JWK    │                    │   │
│  │ - Issue tokens       │  (step 9│ Responsibilities:  │   │
│  │ - User login         │  below) │ - Validate tokens  │   │
│  │ - Consent screen     │         │ - Check scopes     │   │
│  │ - JWK endpoint       │         │ - Serve data       │   │
│  └─────┬────────▲───────┘         └────────▲───────────┘   │
│        │        │                           │               │
│        │ 2,3,4,5│                           │ 7,8           │
│        │        │ 6                         │               │
│        │        │                           │               │
│  ┌─────▼────────┴────────┐                 │               │
│  │   OAuth 2 Client      │─────────────────┘               │
│  │   (MedDashboard App)  │  API calls with token           │
│  │                       │                                 │
│  │ Port: 9090            │                                 │
│  │                       │                                 │
│  │ Responsibilities:     │                                 │
│  │ - Redirect to auth    │                                 │
│  │ - Handle callback     │                                 │
│  │ - Store tokens        │                                 │
│  │ - Call APIs           │                                 │
│  └───────────────────────┘                                 │
│         ▲                                                   │
│         │ 1. User clicks "Login"                           │
│         │ 9. User sees data                                │
└─────────┼─────────────────────────────────────────────────┘
          │
     ┌────┴────┐
     │  User   │
     │(Browser)│
     └─────────┘
```

**Numbered Flow**:
1. User clicks "Login with Hospital ID"
2. Client redirects to Authorization Server
3. User authenticates at Authorization Server
4. Authorization Server shows consent screen
5. User approves, redirect back to Client with code
6. Client exchanges code for token (back-channel)
7. Client calls Resource Server API with token
8. Resource Server validates token (fetches JWK if needed)
9. API returns data to Client, displayed to User

### Why Three Separate Components?

**Separation of Concerns** - each component has a single responsibility:

| **Concern** | **Component** | **Why Separate?** |
|------------|--------------|------------------|
| Identity & Authentication | Authorization Server | Centralized user management. Multiple APIs trust one auth server. |
| API Protection | Resource Server | Each API validates tokens independently. No shared session state. |
| Token Acquisition | Client | Multiple clients (web, mobile, desktop) can use same auth server and APIs. |

### Spring Security Filter Chain Integration

Each component integrates with Spring Security's **filter chain**:

```java
// Authorization Server - custom filters for OAuth 2 endpoints
OAuth2AuthorizationEndpointFilter
OAuth2TokenEndpointFilter
OAuth2TokenRevocationEndpointFilter
JwkSetEndpointFilter

// Resource Server - JWT validation filter
BearerTokenAuthenticationFilter
  ↓ Extracts token from Authorization header
  ↓ Validates signature via JwtDecoder
  ↓ Creates Authentication object
  ↓ Stores in SecurityContext

// Client - OAuth 2 login filters
OAuth2AuthorizationRequestRedirectFilter
OAuth2LoginAuthenticationFilter
OAuth2AuthorizedClientRepository
```

### Project Structure: Three Separate Spring Boot Apps

```
hospital-security/
├── auth-server/              # Spring Authorization Server
│   ├── pom.xml
│   ├── src/main/
│   │   └── java/
│   │       └── com.hospital.auth/
│   │           ├── AuthServerApplication.java
│   │           ├── SecurityConfig.java
│   │           └── AuthorizationServerConfig.java
│   └── application.yml       # Port 9000
│
├── medical-records-api/      # Resource Server
│   ├── pom.xml
│   ├── src/main/
│   │   └── java/
│   │       └── com.hospital.api/
│   │           ├── MedicalApiApplication.java
│   │           ├── SecurityConfig.java  # Resource server config
│   │           └── PatientController.java
│   └── application.yml       # Port 8080
│
└── med-dashboard/            # OAuth 2 Client
    ├── pom.xml
    ├── src/main/
    │   └── java/
    │       └── com.hospital.dashboard/
    │           ├── DashboardApplication.java
    │           ├── SecurityConfig.java  # Client config
    │           └── PatientService.java
    └── application.yml       # Port 9090
```

---

**Checkpoint Question**:  
*Why does the Resource Server need to fetch the JWK from the Authorization Server? Can't the Authorization Server just tell the Resource Server the private key so it can validate tokens faster?*

**Answer**:  
**Security through asymmetric cryptography**:

1. **Private key sharing violates security model**:
   - If Resource Server has private key, it could FORGE tokens
   - Compromising one Resource Server compromises entire system
   - Multiple APIs would all need the private key (increased attack surface)

2. **JWK uses public key only**:
   - Public key can ONLY verify signatures, not create them
   - Even if Resource Server is hacked, attacker cannot forge tokens
   - Authorization Server keeps private key secret

3. **Performance is acceptable**:
   - JWK endpoint is cached (not fetched on every request)
   - Signature verification is fast (milliseconds)
   - Security > micro-optimization

**Real-world analogy**: Bank tellers verify signatures on checks using PUBLIC signature samples, they don't have access to create your signature. Only you (Authorization Server) can create your signature (private key).

---

## Step 5: Authorization Server Setup - Project Structure

### Creating the Authorization Server Project

**What we're building**: HospitalAuth Server - issues tokens for medical staff to access patient records API.

### Step 5.1: Initialize Spring Boot Project

**Using Spring Initializr** (https://start.spring.io):

```
Project: Maven
Language: Java
Spring Boot: 3.2.x (or latest 3.x)
Group: com.hospital
Artifact: auth-server
Packaging: Jar
Java: 21

Dependencies:
✓ Spring Web
✓ Spring Security
✓ Spring Data JPA
✓ H2 Database
✓ Lombok (optional)
```

### Step 5.2: Add Spring Authorization Server Dependency

**CRITICAL**: Spring Authorization Server is NOT available in Initializr. Manually add to `pom.xml`:

```xml
<dependencies>
    <!-- Spring Boot starters from Initializr -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-web</artifactId>
    </dependency>
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-security</artifactId>
    </dependency>
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-data-jpa</artifactId>
    </dependency>
    <dependency>
        <groupId>com.h2database</groupId>
        <artifactId>h2</artifactId>
        <scope>runtime</scope>
    </dependency>
    
    <!-- ADD THIS: Spring Authorization Server -->
    <dependency>
        <groupId>org.springframework.security</groupId>
        <artifactId>spring-security-oauth2-authorization-server</artifactId>
        <version>1.1.0</version>
    </dependency>
</dependencies>
```

**Version note**: Use 1.1.0+ for Spring Boot 3.x compatibility (earlier versions like 0.1.2 are for Spring Boot 2.x).

### Step 5.3: Configure Server Port

**application.yml**:

```yaml
server:
  port: 9000  # Avoid conflict with main API (8080)

spring:
  application:
    name: hospital-auth-server
  
  # H2 in-memory database for demo
  datasource:
    url: jdbc:h2:mem:authdb
    driver-class-name: org.h2.Driver
    username: sa
    password: 
  
  jpa:
    hibernate:
      ddl-auto: create-drop
    show-sql: true
```

### Step 5.4: User Entity and Repository

**User.java** - JPA entity for medical staff:

```java
package com.hospital.auth.user;

import jakarta.persistence.*;
import lombok.*;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;

import java.util.Collection;
import java.util.List;

@Entity
@Table(name = "users")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class User implements UserDetails {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(unique = true, nullable = false)
    private String username;
    
    @Column(nullable = false)
    private String password;
    
    private String role;  // e.g., "ROLE_DOCTOR", "ROLE_NURSE"
    
    @Override
    public Collection<? extends GrantedAuthority> getAuthorities() {
        return List.of(new SimpleGrantedAuthority(role));
    }
    
    @Override
    public boolean isAccountNonExpired() { return true; }
    
    @Override
    public boolean isAccountNonLocked() { return true; }
    
    @Override
    public boolean isCredentialsNonExpired() { return true; }
    
    @Override
    public boolean isEnabled() { return true; }
}
```

**UserRepository.java**:

```java
package com.hospital.auth.user;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface UserRepository extends JpaRepository<User, Long> {
    Optional<User> findByUsername(String username);
}
```

### Step 5.5: Populate Test Users

**AuthServerApplication.java** - add test data loader:

```java
package com.hospital.auth;

import com.hospital.auth.user.User;
import com.hospital.auth.user.UserRepository;
import org.springframework.boot.ApplicationRunner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;
import org.springframework.security.crypto.password.PasswordEncoder;

@SpringBootApplication
public class AuthServerApplication {

    public static void main(String[] args) {
        SpringApplication.run(AuthServerApplication.class, args);
    }

    @Bean
    public ApplicationRunner dataLoader(
            UserRepository userRepo, 
            PasswordEncoder encoder) {
        return args -> {
            // Create test medical staff
            userRepo.save(new User(
                null,
                "dr.chen",
                encoder.encode("password123"),
                "ROLE_DOCTOR"
            ));
            
            userRepo.save(new User(
                null,
                "nurse.patel",
                encoder.encode("password123"),
                "ROLE_NURSE"
            ));
            
            System.out.println("✓ Test users loaded: dr.chen, nurse.patel");
        };
    }
}
```

### Step 5.6: Project Structure Overview

```
auth-server/
├── src/main/
│   ├── java/com/hospital/auth/
│   │   ├── AuthServerApplication.java
│   │   ├── config/
│   │   │   ├── SecurityConfig.java       (Next step)
│   │   │   └── AuthorizationServerConfig.java  (Step 6)
│   │   └── user/
│   │       ├── User.java
│   │       └── UserRepository.java
│   └── resources/
│       └── application.yml
└── pom.xml
```

### VS Code Setup

**Required Extensions**:
1. **Extension Pack for Java** (Microsoft)
2. **Spring Boot Extension Pack** (VMware)
3. **Lombok Annotations Support** (if using Lombok)

**Running the application**:
```powershell
# In VS Code terminal
cd auth-server
./mvnw spring-boot:run

# Or use VS Code's Spring Boot Dashboard:
# 1. Open Command Palette (Ctrl+Shift+P)
# 2. Type "Spring Boot Dashboard"
# 3. Click play icon next to auth-server
```

---

**Checkpoint Question**:  
*We're storing users in an H2 in-memory database with JPA. In a production hospital system, where would user data actually come from, and why not use the same database as the patient records API?*

**Answer**:

**Production user sources**:
1. **LDAP/Active Directory**: Most hospitals have centralized directory services for staff
2. **External Identity Provider**: Okta, Auth0, Azure AD (SSO integration)
3. **Dedicated Auth Database**: Separate PostgreSQL/MySQL for user management
4. **SAML Federation**: Integration with hospital's existing SSO

**Why separate from patient records DB?**

1. **Security isolation**: 
   - Patient data breach doesn't expose authentication credentials
   - Different encryption/backup strategies

2. **Scaling independence**:
   - Auth queries (login) have different patterns than patient queries
   - Can scale auth database separately

3. **Compliance (HIPAA)**:
   - Audit logs for authentication separate from medical records
   - Different retention policies

4. **Microservices principle**:
   - Auth server is a bounded context
   - Patient API shouldn't depend on auth database schema

**Real-world analogy**: Hospital badge system (authentication) is managed separately from patient medical records system, even though both are in the same hospital.

---

## Step 6: Authorization Server - Security Configuration

### Step 6.1: Basic Security Configuration

**SecurityConfig.java** - enables form login and user authentication:

```java
package com.hospital.auth.config;

import com.hospital.auth.user.UserRepository;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;

@Configuration
@EnableWebSecurity
public class SecurityConfig {

    @Bean
    public SecurityFilterChain defaultSecurityFilterChain(HttpSecurity http) 
            throws Exception {
        return http
            .authorizeHttpRequests(auth -> 
                auth.anyRequest().authenticated()
            )
            .formLogin(Customizer.withDefaults())
            .build();
    }

    @Bean
    public UserDetailsService userDetailsService(UserRepository userRepo) {
        return username -> userRepo.findByUsername(username)
            .orElseThrow(() -> 
                new UsernameNotFoundException("User not found: " + username)
            );
    }

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }
}
```

**What this does**:
- All requests require authentication
- Provides default login page at `/login`
- Uses BCrypt for password hashing (never store plaintext passwords)
- Integrates with our `UserRepository` for user lookup

### Step 6.2: Client Registration Configuration

**RegisteredClient** represents applications that can request tokens. We'll register "MedDashboard" client.

**AuthorizationServerConfig.java**:

```java
package com.hospital.auth.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.core.AuthorizationGrantType;
import org.springframework.security.oauth2.core.ClientAuthenticationMethod;
import org.springframework.security.oauth2.core.oidc.OidcScopes;
import org.springframework.security.oauth2.server.authorization.client.InMemoryRegisteredClientRepository;
import org.springframework.security.oauth2.server.authorization.client.RegisteredClient;
import org.springframework.security.oauth2.server.authorization.client.RegisteredClientRepository;
import org.springframework.security.oauth2.server.authorization.config.annotation.web.configuration.OAuth2AuthorizationServerConfiguration;
import org.springframework.security.oauth2.server.authorization.settings.ClientSettings;
import org.springframework.security.web.SecurityFilterChain;

import java.util.UUID;

@Configuration
public class AuthorizationServerConfig {

    @Bean
    @Order(Ordered.HIGHEST_PRECEDENCE)
    public SecurityFilterChain authServerSecurityFilterChain(HttpSecurity http) 
            throws Exception {
        OAuth2AuthorizationServerConfiguration.applyDefaultSecurity(http);
        return http
            .formLogin(Customizer.withDefaults())
            .build();
    }

    @Bean
    public RegisteredClientRepository registeredClientRepository(
            PasswordEncoder passwordEncoder) {
        
        RegisteredClient medDashboardClient = RegisteredClient
            .withId(UUID.randomUUID().toString())
            .clientId("med-dashboard-client")
            .clientSecret(passwordEncoder.encode("dashboard-secret"))
            .clientAuthenticationMethod(ClientAuthenticationMethod.CLIENT_SECRET_BASIC)
            .authorizationGrantType(AuthorizationGrantType.AUTHORIZATION_CODE)
            .authorizationGrantType(AuthorizationGrantType.REFRESH_TOKEN)
            .redirectUri("http://127.0.0.1:9090/login/oauth2/code/med-dashboard-client")
            .scope("read:patients")
            .scope("write:patients")
            .scope("read:prescriptions")
            .scope("write:prescriptions")
            .scope(OidcScopes.OPENID)
            .scope(OidcScopes.PROFILE)
            .clientSettings(ClientSettings.builder()
                .requireAuthorizationConsent(true)
                .build())
            .build();
        
        return new InMemoryRegisteredClientRepository(medDashboardClient);
    }
}
```

### Breaking Down RegisteredClient Configuration

**Client Identification**:
```java
.withId(UUID.randomUUID().toString())  // Internal unique ID
.clientId("med-dashboard-client")       // Public identifier (like username)
.clientSecret("dashboard-secret")       // Confidential secret (like password)
```

**Authentication Method**:
```java
.clientAuthenticationMethod(ClientAuthenticationMethod.CLIENT_SECRET_BASIC)
```
- Sends credentials in Authorization header: `Basic base64(clientId:clientSecret)`
- Alternative: `CLIENT_SECRET_POST` (sends in request body)

**Grant Types**:
```java
.authorizationGrantType(AuthorizationGrantType.AUTHORIZATION_CODE)
.authorizationGrantType(AuthorizationGrantType.REFRESH_TOKEN)
```
- **AUTHORIZATION_CODE**: Full OAuth 2 flow with user consent
- **REFRESH_TOKEN**: Allow client to get new access tokens without re-authentication

**Redirect URI** (Security Critical):
```java
.redirectUri("http://127.0.0.1:9090/login/oauth2/code/med-dashboard-client")
```
- **Whitelisted** callback URL after authorization
- Prevents authorization code injection attacks
- Must match EXACTLY what client sends

**Scopes** (Permissions):
```java
.scope("read:patients")          // View patient records
.scope("write:patients")         // Modify patient records
.scope("read:prescriptions")     // View prescriptions
.scope("write:prescriptions")    // Create prescriptions
.scope(OidcScopes.OPENID)        // OpenID Connect (user info)
.scope(OidcScopes.PROFILE)       // User profile data
```

**Client Settings**:
```java
.clientSettings(ClientSettings.builder()
    .requireAuthorizationConsent(true)  // Show consent screen
    .build())
```
- **requireAuthorizationConsent(true)**: User must explicitly approve scopes
- **requireAuthorizationConsent(false)**: Auto-approve after login (risky)

### Step 6.3: Understanding SecurityFilterChain Priority

```java
@Order(Ordered.HIGHEST_PRECEDENCE)
public SecurityFilterChain authServerSecurityFilterChain(HttpSecurity http)
```

**Why @Order?**  
Spring Security can have multiple `SecurityFilterChain` beans. The `@Order` annotation ensures the OAuth 2 filter chain processes requests to OAuth 2 endpoints (`/oauth2/authorize`, `/oauth2/token`) BEFORE the default security chain.

**Filter chain matching**:
1. **authServerSecurityFilterChain** (highest precedence) → handles `/oauth2/**`
2. **defaultSecurityFilterChain** → handles everything else

### In-Memory vs Database Client Storage

**Current approach**: `InMemoryRegisteredClientRepository`
- **Good for**: Development, testing, single-client scenarios
- **Bad for**: Production with multiple clients

**Production approach**: Implement `RegisteredClientRepository`:

```java
@Repository
public class JpaRegisteredClientRepository implements RegisteredClientRepository {
    
    @Autowired
    private ClientRepository clientRepo;  // JPA repository
    
    @Override
    public RegisteredClient findById(String id) {
        return clientRepo.findById(id)
            .map(this::toRegisteredClient)
            .orElse(null);
    }
    
    @Override
    public RegisteredClient findByClientId(String clientId) {
        return clientRepo.findByClientId(clientId)
            .map(this::toRegisteredClient)
            .orElse(null);
    }
    
    // Convert JPA entity to RegisteredClient...
}
```

---

**Checkpoint Question**:  
*Why do we encode the client secret with BCrypt, just like user passwords? The client is an application, not a person. Can't we store it in plaintext since it's machine-to-machine communication?*

**Answer**:

**Client secrets need protection too**:

1. **Database breach scenario**:
   - If auth server database is compromised, plaintext secrets exposed
   - Attacker can impersonate legitimate clients
   - With hashed secrets, attacker gets useless hashes

2. **Insider threats**:
   - DBAs shouldn't see client secrets
   - Developers debugging shouldn't accidentally log secrets
   - Hashing provides defense in depth

3. **Secret rotation**:
   - Clients should rotate secrets periodically
   - Hashing allows comparison without storing plaintext

4. **Machine-to-machine doesn't mean insecure**:
   - Client apps can be decompiled
   - Configuration files can be exposed
   - Environment variables can leak

**How verification works**:
```java
// Client sends: Authorization: Basic base64(clientId:plaintextSecret)
// Auth server:
String providedSecret = extractFromHeader();
boolean matches = passwordEncoder.matches(providedSecret, storedHashedSecret);
```

**Real-world analogy**: API keys for cloud services (AWS Access Keys) aren't stored in plaintext by providers, even though they're used by machines, not humans.

---

## Step 7: Authorization Server - JWK and Token Generation

### Understanding Asymmetric Key Cryptography

JWT tokens use **RSA public/private key pairs**:
- **Private key**: Signs tokens (only Authorization Server has this)
- **Public key**: Verifies signatures (shared via JWK endpoint with Resource Servers)

**Security model**: Even if public key is stolen, attacker cannot forge tokens.

### Step 7.1: JWK Source Configuration

Add to **AuthorizationServerConfig.java**:

```java
import com.nimbusds.jose.jwk.JWKSet;
import com.nimbusds.jose.jwk.RSAKey;
import com.nimbusds.jose.jwk.source.JWKSource;
import com.nimbusds.jose.proc.SecurityContext;
import org.springframework.security.oauth2.jwt.JwtDecoder;

import java.security.KeyPair;
import java.security.KeyPairGenerator;
import java.security.NoSuchAlgorithmException;
import java.security.interfaces.RSAPrivateKey;
import java.security.interfaces.RSAPublicKey;
import java.util.UUID;

@Configuration
public class AuthorizationServerConfig {
    
    // ... previous beans ...
    
    @Bean
    public JWKSource<SecurityContext> jwkSource() 
            throws NoSuchAlgorithmException {
        RSAKey rsaKey = generateRsaKey();
        JWKSet jwkSet = new JWKSet(rsaKey);
        return (jwkSelector, securityContext) -> jwkSelector.select(jwkSet);
    }
    
    private RSAKey generateRsaKey() throws NoSuchAlgorithmException {
        KeyPair keyPair = generateRsaKeyPair();
        RSAPublicKey publicKey = (RSAPublicKey) keyPair.getPublic();
        RSAPrivateKey privateKey = (RSAPrivateKey) keyPair.getPrivate();
        
        return new RSAKey.Builder(publicKey)
            .privateKey(privateKey)
            .keyID(UUID.randomUUID().toString())
            .build();
    }
    
    private KeyPair generateRsaKeyPair() throws NoSuchAlgorithmException {
        KeyPairGenerator keyPairGenerator = KeyPairGenerator.getInstance("RSA");
        keyPairGenerator.initialize(2048);
        return keyPairGenerator.generateKeyPair();
    }
    
    @Bean
    public JwtDecoder jwtDecoder(JWKSource<SecurityContext> jwkSource) {
        return OAuth2AuthorizationServerConfiguration.jwtDecoder(jwkSource);
    }
}
```

### Breaking Down the JWK Configuration

#### 1. RSA Key Pair Generation

```java
KeyPairGenerator keyPairGenerator = KeyPairGenerator.getInstance("RSA");
keyPairGenerator.initialize(2048);
```

- **Algorithm**: RSA (Rivest-Shamir-Adleman)
- **Key size**: 2048 bits (minimum secure standard; 4096 for high-security)
- **Purpose**: Public key cryptography for digital signatures

**Why 2048 bits?**
- Balance between security and performance
- Resistant to brute-force attacks (would take millions of years)
- 1024 bits = deprecated (too weak)
- 4096 bits = overkill for most applications (slower)

#### 2. RSAKey Construction

```java
new RSAKey.Builder(publicKey)
    .privateKey(privateKey)
    .keyID(UUID.randomUUID().toString())
    .build();
```

- **publicKey**: Included in JWK Set exposed at `/oauth2/jwks`
- **privateKey**: Kept secret, used for signing
- **keyID**: Unique identifier included in JWT header's `kid` field

**JWT Header Example**:
```json
{
  "alg": "RS256",
  "typ": "JWT",
  "kid": "a7f3c1d4-8e2b-4f9a-b3d6-1c5e8a9f2d7b"
}
```

#### 3. JWKSource Bean

```java
return (jwkSelector, securityContext) -> jwkSelector.select(jwkSet);
```

This lambda implements the `JWKSource` interface, which:
- Holds the RSA key
- Provides keys for JWT encoding operations
- Used internally by Spring Authorization Server

#### 4. JwtDecoder Bean

```java
OAuth2AuthorizationServerConfiguration.jwtDecoder(jwkSource)
```

**Why does Authorization Server need a decoder?**
- Validates refresh tokens (which are also JWTs)
- Introspection endpoints can decode tokens
- Token revocation validation

### Step 7.2: Authorization Server Settings

Add provider configuration bean:

```java
import org.springframework.security.oauth2.server.authorization.settings.AuthorizationServerSettings;

@Bean
public AuthorizationServerSettings authorizationServerSettings() {
    return AuthorizationServerSettings.builder()
        .issuer("http://localhost:9000")
        .build();
}
```

**Issuer URL**: Base URL of Authorization Server
- Included in JWT's `iss` claim
- Resource Servers validate tokens came from this issuer
- Used to construct endpoint URLs (`.well-known/openid-configuration`)

### Step 7.3: JWK Endpoint Exposure

Spring Authorization Server automatically exposes:

**Endpoint**: `GET http://localhost:9000/oauth2/jwks`

**Response** (JWK Set):
```json
{
  "keys": [
    {
      "kty": "RSA",
      "e": "AQAB",
      "use": "sig",
      "kid": "a7f3c1d4-8e2b-4f9a-b3d6-1c5e8a9f2d7b",
      "n": "xGOr-H7AqP9e...very_long_string...K9J2mQ"
    }
  ]
}
```

**Fields**:
- **kty**: Key type (RSA)
- **e**: RSA public exponent (usually 65537 = AQAB in base64)
- **use**: Usage (sig = signature)
- **kid**: Key ID (matches JWT header)
- **n**: RSA modulus (public key component)

### How Token Signing Works Under the Hood

```
┌─────────────────────────────────────────────────────┐
│  Token Generation Process                           │
├─────────────────────────────────────────────────────┤
│                                                     │
│  1. Create Header:                                  │
│     {                                               │
│       "alg": "RS256",                               │
│       "typ": "JWT",                                 │
│       "kid": "a7f3c1d4..."                          │
│     }                                               │
│                                                     │
│  2. Create Payload:                                 │
│     {                                               │
│       "sub": "dr.chen",                             │
│       "scope": ["read:patients"],                   │
│       "iat": 1735632000,                            │
│       "exp": 1735632300                             │
│     }                                               │
│                                                     │
│  3. Encode parts:                                   │
│     encodedHeader = base64UrlEncode(header)         │
│     encodedPayload = base64UrlEncode(payload)       │
│                                                     │
│  4. Create signature:                               │
│     message = encodedHeader + "." + encodedPayload  │
│     signature = RSA_Sign(message, privateKey)       │
│     encodedSignature = base64UrlEncode(signature)   │
│                                                     │
│  5. Combine:                                        │
│     JWT = encodedHeader + "." +                     │
│           encodedPayload + "." +                    │
│           encodedSignature                          │
│                                                     │
└─────────────────────────────────────────────────────┘
```

### Key Rotation Strategy (Production Consideration)

**Problem**: If private key is compromised, all tokens are vulnerable.

**Solution**: Periodic key rotation

```java
@Bean
public JWKSource<SecurityContext> jwkSource() {
    // Generate NEW key pair every 30 days
    // Keep OLD keys for token validation during transition
    RSAKey currentKey = generateRsaKey();
    RSAKey previousKey = loadPreviousKey(); // From secure storage
    
    JWKSet jwkSet = new JWKSet(List.of(currentKey, previousKey));
    return (jwkSelector, context) -> jwkSelector.select(jwkSet);
}
```

**Best practices**:
- Rotate keys every 90 days (or per compliance requirements)
- Keep old keys available for validation until all tokens expire
- Store keys in secure vault (AWS Secrets Manager, Azure Key Vault)

---

**Checkpoint Question**:  
*Our Authorization Server generates a new RSA key pair every time it starts (since it's generated in a @Bean method). What happens to tokens issued before a restart when the server comes back up with a NEW key pair?*

**Answer**:

**The problem - Token invalidation after restart**:

1. **Before restart**:
   - Token signed with privateKey_A
   - JWK endpoint exposes publicKey_A

2. **After restart**:
   - New key pair generated: privateKey_B, publicKey_B
   - JWK endpoint now exposes publicKey_B
   - Old tokens signed with privateKey_A

3. **Resource Server validates old token**:
   ```
   Fetch JWK → gets publicKey_B
   Try to verify token (signed with privateKey_A) using publicKey_B
   → VERIFICATION FAILS
   → HTTP 401 Unauthorized
   ```

**Production solutions**:

1. **Persist keys**:
   ```java
   // Load keys from database or file system
   private RSAKey loadPersistedKey() {
       // Read from secure storage
   }
   ```

2. **Use key versioning**:
   - Store multiple keys with timestamps
   - Include `kid` to identify which key signed each token

3. **Use external key management**:
   - AWS KMS, Azure Key Vault
   - Keys survive application restarts

4. **Accept short-lived invalidation**:
   - If tokens expire in 5 minutes, restart impact is minimal
   - Users just re-authenticate

**Real-world analogy**: Like changing the lock on your house. Old keys (tokens) won't work anymore. Need to issue new keys to everyone.

---

## Step 8: Resource Server Implementation

### What We're Building

The **Medical Records API** - a REST API that:
- Serves patient data (GET /api/patients)
- Creates patient records (POST /api/patients)
- Validates OAuth 2 JWT tokens
- Enforces scope-based authorization

### Step 8.1: Create Resource Server Project

**Spring Initializr**:
```
Project: Maven
Language: Java
Spring Boot: 3.2.x
Group: com.hospital
Artifact: medical-records-api
Packaging: Jar
Java: 21

Dependencies:
✓ Spring Web
✓ Spring Security
✓ OAuth2 Resource Server
✓ Spring Data JPA
✓ H2 Database
✓ Lombok
```

### Step 8.2: Add OAuth 2 Resource Server Dependency

Already included via Initializr, but explicitly:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-oauth2-resource-server</artifactId>
</dependency>
```

### Step 8.3: Configure Resource Server Properties

**application.yml**:

```yaml
server:
  port: 8080

spring:
  application:
    name: medical-records-api
  
  security:
    oauth2:
      resourceserver:
        jwt:
          issuer-uri: http://localhost:9000
          # Alternative: jwk-set-uri: http://localhost:9000/oauth2/jwks
  
  datasource:
    url: jdbc:h2:mem:patientsdb
    driver-class-name: org.h2.Driver
  
  jpa:
    hibernate:
      ddl-auto: create-drop
    show-sql: true
```

**Key configuration**:
- **issuer-uri**: Authorization Server base URL. Spring Boot automatically discovers JWK endpoint
- **jwk-set-uri**: Alternative explicit JWK endpoint URL

### Step 8.4: Domain Model - Patient Entity

```java
package com.hospital.api.model;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "patients")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Patient {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(nullable = false)
    private String firstName;
    
    @Column(nullable = false)
    private String lastName;
    
    @Column(unique = true)
    private String medicalRecordNumber;
    
    private String diagnosis;
    
    private String assignedDoctor;
}
```

**PatientRepository**:

```java
package com.hospital.api.repository;

import com.hospital.api.model.Patient;
import org.springframework.data.jpa.repository.JpaRepository;

public interface PatientRepository extends JpaRepository<Patient, Long> {
}
```

### Step 8.5: Resource Server Security Configuration

**SecurityConfig.java**:

```java
package com.hospital.api.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.web.SecurityFilterChain;

@Configuration
@EnableWebSecurity
public class SecurityConfig {

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        return http
            .authorizeHttpRequests(auth -> auth
                // Public endpoints (no authentication)
                .requestMatchers("/actuator/health").permitAll()
                
                // Scope-based authorization
                .requestMatchers(HttpMethod.GET, "/api/patients/**")
                    .hasAuthority("SCOPE_read:patients")
                
                .requestMatchers(HttpMethod.POST, "/api/patients")
                    .hasAuthority("SCOPE_write:patients")
                
                .requestMatchers(HttpMethod.PUT, "/api/patients/**")
                    .hasAuthority("SCOPE_write:patients")
                
                .requestMatchers(HttpMethod.DELETE, "/api/patients/**")
                    .hasAuthority("SCOPE_write:patients")
                
                // Prescription endpoints
                .requestMatchers(HttpMethod.GET, "/api/prescriptions/**")
                    .hasAuthority("SCOPE_read:prescriptions")
                
                .requestMatchers(HttpMethod.POST, "/api/prescriptions")
                    .hasAuthority("SCOPE_write:prescriptions")
                
                .anyRequest().authenticated()
            )
            .oauth2ResourceServer(oauth2 -> oauth2.jwt())
            .build();
    }
}
```

### Breaking Down Resource Server Security

#### 1. Scope-Based Authorization

```java
.hasAuthority("SCOPE_read:patients")
```

**Important**: Spring Security prefixes OAuth 2 scopes with `"SCOPE_"`:
- Token contains: `"scope": ["read:patients"]`
- Spring converts to authority: `"SCOPE_read:patients"`

#### 2. HTTP Method Granularity

```java
HttpMethod.GET → read operations
HttpMethod.POST → create operations
HttpMethod.PUT → update operations
HttpMethod.DELETE → delete operations
```

This follows **principle of least privilege**: fine-grained access control.

#### 3. OAuth 2 Resource Server Filter

```java
.oauth2ResourceServer(oauth2 -> oauth2.jwt())
```

This single line activates:
- `BearerTokenAuthenticationFilter` - extracts token from header
- `JwtDecoder` - validates and decodes JWT
- `JwtAuthenticationConverter` - converts JWT to `Authentication`

### Step 8.6: REST Controller

**PatientController.java**:

```java
package com.hospital.api.controller;

import com.hospital.api.model.Patient;
import com.hospital.api.repository.PatientRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/patients")
@RequiredArgsConstructor
public class PatientController {
    
    private final PatientRepository patientRepository;
    
    @GetMapping
    public List<Patient> getAllPatients(
            @AuthenticationPrincipal Jwt jwt) {
        // JWT contains user info: jwt.getSubject(), jwt.getClaims()
        String doctor = jwt.getSubject();
        System.out.println("Doctor " + doctor + " accessed patient list");
        return patientRepository.findAll();
    }
    
    @GetMapping("/{id}")
    public Patient getPatient(@PathVariable Long id) {
        return patientRepository.findById(id)
            .orElseThrow(() -> new RuntimeException("Patient not found"));
    }
    
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Patient createPatient(
            @RequestBody Patient patient,
            @AuthenticationPrincipal Jwt jwt) {
        patient.setAssignedDoctor(jwt.getSubject());
        return patientRepository.save(patient);
    }
}
```

**Key feature**: `@AuthenticationPrincipal Jwt jwt`
- Injects decoded JWT token
- Access user: `jwt.getSubject()`
- Access scopes: `jwt.getClaimAsStringList("scope")`
- Access custom claims: `jwt.getClaim("hospital_id")`

### How Token Validation Works (Under the Hood)

```
1. Request arrives:
   GET /api/patients
   Authorization: Bearer eyJhbGciOiJSUzI1NiIs...

2. BearerTokenAuthenticationFilter:
   - Extracts token from "Authorization" header
   - Passes to JwtDecoder

3. JwtDecoder:
   a) Parse token → extract header.kid
   b) Fetch public key from JWK endpoint (cached)
      GET http://localhost:9000/oauth2/jwks
   c) Verify signature: RSA_Verify(token, publicKey)
   d) Check expiration: now < token.exp
   e) Validate issuer: token.iss == "http://localhost:9000"

4. JwtAuthenticationConverter:
   - Extract "scope" claim → convert to authorities
   - Create Authentication object
   - Store in SecurityContext

5. Authorization check:
   - Does user have "SCOPE_read:patients"?
   - YES → proceed to controller
   - NO → HTTP 403 Forbidden

6. Controller execution:
   - @AuthenticationPrincipal injects JWT
   - Business logic executes
   - Response returned
```

---

**Checkpoint Question**:  
*Why doesn't the Resource Server need to call the Authorization Server to validate EVERY token? Isn't that a security risk - trusting the token without checking with the source?*

**Answer**:

**JWT self-validation is secure because**:

1. **Cryptographic signature verification**:
   - Token signature can ONLY be created with private key
   - Resource Server verifies with public key
   - If signature is valid, token is authentic

2. **Embedded claims**:
   - Token contains expiration (`exp`)
   - Token contains issuer (`iss`)
   - Resource Server checks these locally

3. **No central lookup needed**:
   - Token IS the credential AND the validation proof
   - Like a signed diploma - employer doesn't call university every time

**When Resource Server DOES call Auth Server**:
- **Token introspection** (opaque tokens, not JWTs)
- **Token revocation check** (if implemented)
- **JWK endpoint** (only when key ID not in cache)

**Trade-offs**:
- ✅ **Pro**: Massively scalable (no auth server bottleneck)
- ✅ **Pro**: Works even if auth server is temporarily down
- ❌ **Con**: Cannot immediately revoke tokens (must wait for expiration)

**Real-world analogy**: Driver's license. Police officer checks the license itself (photo, expiration, signature) without calling the DMV every time. The license's anti-counterfeiting features (like JWT signature) make it trustworthy.

---

## Step 9: OAuth 2 Client Configuration

### What We're Building

**MedDashboard** - a web application where doctors:
- Log in via Authorization Server
- View and create patient records via Medical Records API
- Never handle passwords directly

### Step 9.1: Create OAuth 2 Client Project

**Spring Initializr**:
```
Project: Maven
Language: Java  
Spring Boot: 3.2.x
Group: com.hospital
Artifact: med-dashboard
Packaging: Jar
Java: 21

Dependencies:
✓ Spring Web
✓ OAuth2 Client
✓ Thymeleaf (for UI)
✓ Spring Security
```

### Step 9.2: Configure Application Properties

**application.yml**:

```yaml
server:
  port: 9090

spring:
  application:
    name: med-dashboard
  
  security:
    oauth2:
      client:
        registration:
          med-dashboard-client:
            provider: hospital-auth
            client-id: med-dashboard-client
            client-secret: dashboard-secret
            authorization-grant-type: authorization_code
            redirect-uri: "{baseUrl}/login/oauth2/code/{registrationId}"
            scope:
              - read:patients
              - write:patients
              - read:prescriptions
              - write:prescriptions
              - openid
              - profile
        
        provider:
          hospital-auth:
            issuer-uri: http://localhost:9000

# API endpoint
medical-records-api:
  base-url: http://localhost:8080
```

### Breaking Down Client Configuration

#### 1. Client Registration

```yaml
registration:
  med-dashboard-client:  # Registration ID (can be any name)
```

This name is used in:
- Redirect URI: `/login/oauth2/code/med-dashboard-client`
- Login link: `/oauth2/authorization/med-dashboard-client`

#### 2. Provider Reference

```yaml
provider: hospital-auth
```

Links to provider configuration (defined below). Separates client details from server endpoints.

#### 3. Client Credentials

```yaml
client-id: med-dashboard-client
client-secret: dashboard-secret
```

**Must match** the client registered in Authorization Server's `RegisteredClientRepository`.

#### 4. Grant Type

```yaml
authorization-grant-type: authorization_code
```

**Authorization code flow** - most secure for server-side web apps.

#### 5. Redirect URI Template

```yaml
redirect-uri: "{baseUrl}/login/oauth2/code/{registrationId}"
```

- **{baseUrl}**: Automatically resolved to `http://localhost:9090`
- **{registrationId}**: Replaced with `med-dashboard-client`
- **Final URI**: `http://localhost:9090/login/oauth2/code/med-dashboard-client`

**Must match** Authorization Server's allowed redirect URIs.

#### 6. Scopes

```yaml
scope:
  - read:patients
  - write:patients
  - openid
  - profile
```

**What client requests** when initiating OAuth 2 flow. User will see these on consent screen.

#### 7. Provider Configuration

```yaml
provider:
  hospital-auth:
    issuer-uri: http://localhost:9000
```

**issuer-uri** triggers auto-discovery:
- Authorization endpoint: `{issuer}/.well-known/oauth-authorization-server`
- Token endpoint: `{issuer}/oauth2/token`
- JWK Set: `{issuer}/oauth2/jwks`

**Alternative** (explicit configuration):

```yaml
provider:
  hospital-auth:
    authorization-uri: http://localhost:9000/oauth2/authorize
    token-uri: http://localhost:9000/oauth2/token
    user-info-uri: http://localhost:9000/userinfo
    jwk-set-uri: http://localhost:9000/oauth2/jwks
    user-name-attribute: sub
```

### Step 9.3: Security Configuration

**SecurityConfig.java**:

```java
package com.hospital.dashboard.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.web.SecurityFilterChain;

@Configuration
@EnableWebSecurity
public class SecurityConfig {

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        return http
            .authorizeHttpRequests(auth -> auth
                .requestMatchers("/", "/error", "/webjars/**").permitAll()
                .anyRequest().authenticated()
            )
            .oauth2Login(oauth2 -> oauth2
                .loginPage("/oauth2/authorization/med-dashboard-client")
            )
            .oauth2Client()
            .build();
    }
}
```

### Breaking Down Security Configuration

#### 1. Public Endpoints

```java
.requestMatchers("/", "/error", "/webjars/**").permitAll()
```

Landing page and static resources don't require authentication.

#### 2. OAuth 2 Login

```java
.oauth2Login(oauth2 -> oauth2
    .loginPage("/oauth2/authorization/med-dashboard-client")
)
```

**What this does**:
- Enables OAuth 2-based authentication
- Sets custom login initiation endpoint
- Spring Security creates `/oauth2/authorization/{registrationId}` endpoint automatically
- Redirects unauthenticated users to Authorization Server

#### 3. OAuth 2 Client

```java
.oauth2Client()
```

Enables **authorized client features**:
- `OAuth2AuthorizedClientRepository` - stores tokens
- `OAuth2AuthorizedClientService` - retrieves tokens
- Token refresh handling

### How OAuth 2 Login Flow Works

```
1. User visits: http://localhost:9090/patients

2. Spring Security detects: User not authenticated

3. Redirect to login page:
   → http://localhost:9090/oauth2/authorization/med-dashboard-client

4. OAuth2AuthorizationRequestRedirectFilter:
   - Builds authorization request
   - Redirects to Authorization Server:
   
   http://localhost:9000/oauth2/authorize?
     response_type=code&
     client_id=med-dashboard-client&
     redirect_uri=http://localhost:9090/login/oauth2/code/med-dashboard-client&
     scope=read:patients+write:patients+openid

5. Authorization Server:
   - Shows login page
   - User authenticates (dr.chen / password123)
   - Shows consent screen
   - User approves

6. Authorization Server redirects:
   http://localhost:9090/login/oauth2/code/med-dashboard-client?code=abc123xyz

7. OAuth2LoginAuthenticationFilter:
   - Extracts authorization code
   - Exchanges code for tokens (back-channel):
   
   POST http://localhost:9000/oauth2/token
   Content-Type: application/x-www-form-urlencoded
   Authorization: Basic base64(med-dashboard-client:dashboard-secret)
   
   grant_type=authorization_code&
   code=abc123xyz&
   redirect_uri=http://localhost:9090/login/oauth2/code/med-dashboard-client

8. Authorization Server returns:
   {
     "access_token": "eyJhbGc...",
     "refresh_token": "ghjk...",
     "scope": "read:patients write:patients",
     "token_type": "Bearer",
     "expires_in": 300
   }

9. Spring Security:
   - Stores tokens in OAuth2AuthorizedClientRepository
   - Creates Authentication (OAuth2AuthenticationToken)
   - Stores in SecurityContext
   - Redirects to original URL: /patients

10. User sees patient list page (authenticated)
```

### Token Storage

Tokens are stored in:

```
HttpSession → OAuth2AuthorizedClientRepository
    ↓
OAuth2AuthorizedClient {
    clientRegistration: med-dashboard-client
    principalName: dr.chen
    accessToken: eyJhbGc...
    refreshToken: ghjk...
}
```

**Session-based**: Tokens tied to user's HTTP session. Lost on logout or session expiration.

---

**Checkpoint Question**:  
*The redirect URI `http://localhost:9090/login/oauth2/code/med-dashboard-client` doesn't correspond to any controller we wrote. How does Spring Security handle this callback?*

**Answer**:

**Spring Security auto-configures OAuth 2 endpoints**:

1. **OAuth2LoginAuthenticationFilter** registered at `/login/oauth2/code/*`:
   ```java
   // Automatically configured by .oauth2Login()
   OAuth2LoginAuthenticationFilter filter = 
       new OAuth2LoginAuthenticationFilter(...);
   filter.setFilterProcessesUrl("/login/oauth2/code/*");
   ```

2. **Pattern matching**:
   - URL: `/login/oauth2/code/med-dashboard-client`
   - Filter matches: `/login/oauth2/code/*`
   - Extracts `registrationId`: `med-dashboard-client`

3. **Filter responsibilities**:
   - Extract authorization code from query param
   - Look up client configuration by `registrationId`
   - Call token endpoint with code
   - Store tokens
   - Create authentication
   - Redirect to original URL

**No controller needed** - it's all Spring Security filter magic!

**Similar pattern**:
- `/login` → handled by `UsernamePasswordAuthenticationFilter`
- `/logout` → handled by `LogoutFilter`
- `/login/oauth2/code/*` → handled by `OAuth2LoginAuthenticationFilter`

**Real-world analogy**: Like airport security checkpoints. You don't choose the checkpoint; the airport (Spring Security) has pre-designated lanes (filters) that handle specific processes (authentication flows).

---

## Step 10: OAuth 2 Client - Token Acquisition & API Calls

### Accessing the API with Stored Tokens

After OAuth 2 login completes, tokens are stored. Now we need to **use** them to call the Medical Records API.

### Step 10.1: RestTemplate with Token Interceptor

**PatientService.java** - service layer for API calls:

```java
package com.hospital.dashboard.service;

import com.hospital.dashboard.model.Patient;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.security.core.Authentication;
import org.springframework.security.oauth2.client.OAuth2AuthorizedClient;
import org.springframework.security.oauth2.client.OAuth2AuthorizedClientService;
import org.springframework.security.oauth2.client.authentication.OAuth2AuthenticationToken;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

import java.util.Arrays;
import java.util.List;

@Service
@RequiredArgsConstructor
public class PatientService {
    
    private final OAuth2AuthorizedClientService clientService;
    private final RestTemplate restTemplate = new RestTemplate();
    
    @Value("${medical-records-api.base-url}")
    private String apiBaseUrl;
    
    public List<Patient> getAllPatients(Authentication authentication) {
        String accessToken = getAccessToken(authentication);
        
        HttpHeaders headers = new HttpHeaders();
        headers.setBearerAuth(accessToken);
        
        HttpEntity<Void> request = new HttpEntity<>(headers);
        
        Patient[] patients = restTemplate.exchange(
            apiBaseUrl + "/api/patients",
            HttpMethod.GET,
            request,
            Patient[].class
        ).getBody();
        
        return Arrays.asList(patients);
    }
    
    public Patient createPatient(Patient patient, Authentication authentication) {
        String accessToken = getAccessToken(authentication);
        
        HttpHeaders headers = new HttpHeaders();
        headers.setBearerAuth(accessToken);
        
        HttpEntity<Patient> request = new HttpEntity<>(patient, headers);
        
        return restTemplate.postForObject(
            apiBaseUrl + "/api/patients",
            request,
            Patient.class
        );
    }
    
    private String getAccessToken(Authentication authentication) {
        OAuth2AuthenticationToken oauthToken = 
            (OAuth2AuthenticationToken) authentication;
        
        OAuth2AuthorizedClient client = clientService.loadAuthorizedClient(
            oauthToken.getAuthorizedClientRegistrationId(),
            oauthToken.getName()
        );
        
        return client.getAccessToken().getTokenValue();
    }
}
```

### Breaking Down Token Acquisition

#### 1. Extract OAuth2AuthenticationToken

```java
OAuth2AuthenticationToken oauthToken = (OAuth2AuthenticationToken) authentication;
```

After OAuth 2 login, `SecurityContext` contains `OAuth2AuthenticationToken` (not standard `UsernamePasswordAuthenticationToken`).

#### 2. Load Authorized Client

```java
OAuth2AuthorizedClient client = clientService.loadAuthorizedClient(
    oauthToken.getAuthorizedClientRegistrationId(),  // "med-dashboard-client"
    oauthToken.getName()                              // "dr.chen"
);
```

**OAuth2AuthorizedClient** encapsulates:
- Client registration details
- Access token
- Refresh token
- Principal name (user)

#### 3. Extract Access Token

```java
client.getAccessToken().getTokenValue()
```

Returns JWT string: `eyJhbGciOiJSUzI1NiIs...`

#### 4. Attach Bearer Token

```java
headers.setBearerAuth(accessToken);
```

Equivalent to:
```java
headers.add("Authorization", "Bearer " + accessToken);
```

### Step 10.2: Controller with Injected Authentication

**PatientController.java**:

```java
package com.hospital.dashboard.controller;

import com.hospital.dashboard.model.Patient;
import com.hospital.dashboard.service.PatientService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

@Controller
@RequestMapping("/patients")
@RequiredArgsConstructor
public class PatientController {
    
    private final PatientService patientService;
    
    @GetMapping
    public String listPatients(Authentication authentication, Model model) {
        model.addAttribute("patients", 
            patientService.getAllPatients(authentication));
        model.addAttribute("username", authentication.getName());
        return "patients";
    }
    
    @GetMapping("/new")
    public String showCreateForm(Model model) {
        model.addAttribute("patient", new Patient());
        return "patient-form";
    }
    
    @PostMapping
    public String createPatient(
            @ModelAttribute Patient patient,
            Authentication authentication) {
        patientService.createPatient(patient, authentication);
        return "redirect:/patients";
    }
}
```

**Key point**: `Authentication` parameter automatically injected by Spring Security from `SecurityContext`.

### Step 10.3: Alternative - Request-Scoped RestTemplate Bean

For cleaner separation, use a **request-scoped bean** that auto-injects token:

```java
package com.hospital.dashboard.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Scope;
import org.springframework.context.annotation.ScopedProxyMode;
import org.springframework.http.client.ClientHttpRequestInterceptor;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.oauth2.client.OAuth2AuthorizedClient;
import org.springframework.security.oauth2.client.OAuth2AuthorizedClientService;
import org.springframework.security.oauth2.client.authentication.OAuth2AuthenticationToken;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.context.WebApplicationContext;

@Configuration
public class RestTemplateConfig {

    @Bean
    @Scope(value = WebApplicationContext.SCOPE_REQUEST, 
           proxyMode = ScopedProxyMode.TARGET_CLASS)
    public RestTemplate restTemplate(OAuth2AuthorizedClientService clientService) {
        RestTemplate restTemplate = new RestTemplate();
        
        // Add interceptor to attach token to every request
        restTemplate.getInterceptors().add((request, body, execution) -> {
            Authentication auth = SecurityContextHolder
                .getContext().getAuthentication();
            
            if (auth instanceof OAuth2AuthenticationToken oauthToken) {
                OAuth2AuthorizedClient client = clientService.loadAuthorizedClient(
                    oauthToken.getAuthorizedClientRegistrationId(),
                    oauthToken.getName()
                );
                
                String token = client.getAccessToken().getTokenValue();
                request.getHeaders().setBearerAuth(token);
            }
            
            return execution.execute(request, body);
        });
        
        return restTemplate;
    }
}
```

**Simplified service**:

```java
@Service
@RequiredArgsConstructor
public class PatientService {
    
    private final RestTemplate restTemplate;  // Injected with token interceptor
    
    @Value("${medical-records-api.base-url}")
    private String apiBaseUrl;
    
    public List<Patient> getAllPatients() {
        // Token automatically attached by interceptor!
        Patient[] patients = restTemplate.getForObject(
            apiBaseUrl + "/api/patients",
            Patient[].class
        );
        return Arrays.asList(patients);
    }
}
```

### Step 10.4: Handling Token Expiration & Refresh

Spring Security OAuth 2 Client **automatically handles token refresh**:

```java
// Internal Spring Security logic (simplified)
OAuth2AccessToken accessToken = client.getAccessToken();

if (accessToken.getExpiresAt().isBefore(Instant.now())) {
    // Token expired - refresh it
    OAuth2RefreshToken refreshToken = client.getRefreshToken();
    
    // Call token endpoint with refresh_token grant
    OAuth2AccessTokenResponse response = tokenEndpoint.exchange(
        OAuth2RefreshTokenGrantRequest(refreshToken)
    );
    
    // Update stored client with new tokens
    client = new OAuth2AuthorizedClient(
        client.getClientRegistration(),
        client.getPrincipalName(),
        response.getAccessToken(),
        response.getRefreshToken()
    );
    
    clientService.saveAuthorizedClient(client);
}

return client.getAccessToken().getTokenValue();
```

**You don't need to implement this!** Spring handles it transparently.

### Token Lifecycle in Client Application

```
┌─────────────────────────────────────────────────┐
│  Token Management Lifecycle                     │
├─────────────────────────────────────────────────┤
│                                                 │
│  1. OAuth 2 Login completes                     │
│     → Store: OAuth2AuthorizedClient             │
│       - accessToken (expires in 5 min)          │
│       - refreshToken (expires in 7 days)        │
│                                                 │
│  2. API call after 2 minutes                    │
│     → Check: accessToken still valid            │
│     → Use: existing accessToken                 │
│                                                 │
│  3. API call after 6 minutes                    │
│     → Check: accessToken EXPIRED                │
│     → Action: Use refreshToken                  │
│     → POST /oauth2/token:                       │
│         grant_type=refresh_token                │
│         refresh_token=xyz...                    │
│     → Receive: NEW accessToken (5 min)          │
│     → Update: OAuth2AuthorizedClient            │
│     → Use: new accessToken for API call         │
│                                                 │
│  4. API call after 7+ days                      │
│     → Check: refreshToken EXPIRED               │
│     → Action: Force re-authentication           │
│     → Redirect: /oauth2/authorization/...       │
│     → User: Sees login page again               │
│                                                 │
└─────────────────────────────────────────────────┘
```

---

**Checkpoint Question**:  
*Our PatientService receives `Authentication` from the controller. What happens if a background thread or scheduled task tries to call `PatientService.getAllPatients()`? Will it work?*

**Answer**:

**No - it will fail**. Here's why:

1. **SecurityContext is thread-local**:
   ```java
   SecurityContext context = SecurityContextHolder.getContext();
   // This is stored in ThreadLocal storage
   ```

2. **Background threads don't inherit SecurityContext**:
   - HTTP request thread: Has SecurityContext (set by Spring Security filters)
   - Scheduled task thread: Empty SecurityContext
   - Async method thread: Empty SecurityContext

3. **Attempting token acquisition**:
   ```java
   Authentication auth = SecurityContextHolder
       .getContext().getAuthentication();
   // Returns null in background thread!
   
   OAuth2AuthenticationToken token = (OAuth2AuthenticationToken) auth;
   // NullPointerException!
   ```

**Solutions**:

**Option 1: Use Client Credentials Grant** (machine-to-machine):
```yaml
registration:
  service-account:
    authorization-grant-type: client_credentials
    scope: read:patients
```

**Option 2: Propagate SecurityContext manually**:
```java
@Scheduled(fixedRate = 60000)
public void scheduledTask() {
    // Manually set SecurityContext for this thread
    SecurityContext context = createServiceAccountContext();
    SecurityContextHolder.setContext(context);
    
    try {
        patientService.getAllPatients();
    } finally {
        SecurityContextHolder.clearContext();
    }
}
```

**Real-world analogy**: Like trying to use someone's library card in another branch. Your library card (SecurityContext) doesn't automatically transfer to different contexts (threads). Need separate credentials or explicit transfer.

---

## Step 11: Complete OAuth 2 Flow - End-to-End Walkthrough

### Running All Three Applications

**Terminal setup in VS Code**:

```powershell
# Terminal 1: Authorization Server
cd auth-server
./mvnw spring-boot:run
# Listening on http://localhost:9000

# Terminal 2: Resource Server (API)
cd medical-records-api
./mvnw spring-boot:run
# Listening on http://localhost:8080

# Terminal 3: Client Application
cd med-dashboard
./mvnw spring-boot:run
# Listening on http://localhost:9090
```

### Step 11.1: Initiating the Flow

**User action**: Navigate to `http://localhost:9090/patients`

**What happens**:

1. **Client app detects**: User not authenticated
2. **Spring Security redirects** to:
   ```
   http://localhost:9090/oauth2/authorization/med-dashboard-client
   ```

3. **OAuth2AuthorizationRequestRedirectFilter** builds authorization request and redirects to:
   ```
   http://localhost:9000/oauth2/authorize?
     response_type=code&
     client_id=med-dashboard-client&
     redirect_uri=http://localhost:9090/login/oauth2/code/med-dashboard-client&
     scope=read:patients%20write:patients%20openid%20profile&
     state=random_csrf_token&
     nonce=random_nonce
   ```

**Query parameters explained**:
- **response_type=code**: Requesting authorization code grant
- **client_id**: Identifies our client
- **redirect_uri**: Where to send code (must match registration)
- **scope**: Permissions we're requesting
- **state**: CSRF protection token
- **nonce**: Replay attack protection (OpenID Connect)

### Step 11.2: User Authentication at Authorization Server

**User sees**: Login page at Authorization Server (`http://localhost:9000`)

**Login form**:
```
Username: dr.chen
Password: password123
```

**What happens**:

1. **Form submission** to `/login` (Spring Security default)
2. **UserDetailsService** loads user from database
3. **PasswordEncoder** validates BCrypt hash
4. **Authentication** created and stored in SecurityContext
5. **Redirect** to consent screen

### Step 11.3: User Consent Screen

**User sees**: Consent page showing requested scopes

```
MedDashboard would like to:
☑ read:patients - View patient records
☑ write:patients - Modify patient records
☑ read:prescriptions - View prescriptions
☑ write:prescriptions - Create prescriptions
☑ openid - Authenticate you
☑ profile - Access your profile information

[Deny] [Approve]
```

**User clicks**: **Approve**

**What happens**:

1. **Authorization Server** generates authorization code: `abc123xyz789`
2. **Stores authorization** in memory (linked to user + client + scopes)
3. **Redirects** back to client:
   ```
   http://localhost:9090/login/oauth2/code/med-dashboard-client?
     code=abc123xyz789&
     state=random_csrf_token
   ```

### Step 11.4: Authorization Code Exchange

**OAuth2LoginAuthenticationFilter** intercepts the callback:

**Back-channel request** (client server → auth server):

```http
POST http://localhost:9000/oauth2/token HTTP/1.1
Host: localhost:9000
Content-Type: application/x-www-form-urlencoded
Authorization: Basic bWVkLWRhc2hib2FyZC1jbGllbnQ6ZGFzaGJvYXJkLXNlY3JldA==

grant_type=authorization_code&
code=abc123xyz789&
redirect_uri=http://localhost:9090/login/oauth2/code/med-dashboard-client
```

**Authorization header decoded**:
```
Basic base64(med-dashboard-client:dashboard-secret)
```

**Authorization Server validates**:
1. ✓ Client credentials correct?
2. ✓ Authorization code valid?
3. ✓ Authorization code not expired (typically 5-10 min lifetime)?
4. ✓ Authorization code not already used?
5. ✓ Redirect URI matches?

**Response** (if all valid):

```json
{
  "access_token": "eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCIsImtpZCI6ImE3ZjNjMWQ0In0.eyJzdWIiOiJkci5jaGVuIiwic2NvcGUiOlsicmVhZDpwYXRpZW50cyIsIndyaXRlOnBhdGllbnRzIiwicmVhZDpwcmVzY3JpcHRpb25zIiwid3JpdGU6cHJlc2NyaXB0aW9ucyIsIm9wZW5pZCIsInByb2ZpbGUiXSwiaXNzIjoiaHR0cDovL2xvY2FsaG9zdDo5MDAwIiwiYXVkIjoibWVkLWRhc2hib2FyZC1jbGllbnQiLCJpYXQiOjE3MzU2MzIwMDAsImV4cCI6MTczNTYzMjMwMH0.signature_here",
  "refresh_token": "ghjkl456mnop789qrst012uvwx345yz",
  "scope": "read:patients write:patients read:prescriptions write:prescriptions openid profile",
  "token_type": "Bearer",
  "expires_in": 300
}
```

### Step 11.5: Token Storage & Authentication

**Client application**:

1. **Parses token response**
2. **Creates OAuth2AuthorizedClient**:
   ```java
   OAuth2AuthorizedClient(
       clientRegistration: "med-dashboard-client",
       principalName: "dr.chen",  // from JWT sub claim
       accessToken: OAuth2AccessToken(...),
       refreshToken: OAuth2RefreshToken(...)
   )
   ```

3. **Stores in session** via `OAuth2AuthorizedClientRepository`
4. **Creates authentication**:
   ```java
   OAuth2AuthenticationToken(
       principal: OAuth2User("dr.chen"),
       authorities: [ROLE_USER, SCOPE_read:patients, ...],
       authorizedClientRegistrationId: "med-dashboard-client"
   )
   ```

5. **Stores in SecurityContext**
6. **Redirects** to originally requested URL: `/patients`

### Step 11.6: API Call with Token

**Browser request**: `GET http://localhost:9090/patients`

**Controller**:
```java
@GetMapping
public String listPatients(Authentication authentication, Model model) {
    // PatientService uses authentication to get token
    List<Patient> patients = patientService.getAllPatients(authentication);
    model.addAttribute("patients", patients);
    return "patients";
}
```

**Service extracts token** and calls API:

```http
GET http://localhost:8080/api/patients HTTP/1.1
Host: localhost:8080
Authorization: Bearer eyJhbGciOiJSUzI1NiIs...
```

### Step 11.7: Token Validation at Resource Server

**BearerTokenAuthenticationFilter** extracts token

**JwtDecoder** validates:

```
1. Parse JWT header
   → kid: "a7f3c1d4"

2. Fetch JWK from cache or endpoint
   GET http://localhost:9000/oauth2/jwks
   → Find key with kid "a7f3c1d4"

3. Verify signature
   RSA_Verify(header.payload, signature, publicKey)
   → PASS

4. Check expiration
   current_time < exp (1735632300)
   → PASS

5. Validate issuer
   iss == "http://localhost:9000"
   → PASS

6. Extract scopes
   scope: ["read:patients", "write:patients", ...]
   → Convert to authorities: [SCOPE_read:patients, ...]

7. Create Authentication
   JwtAuthenticationToken(
       principal: Jwt(...),
       authorities: [SCOPE_read:patients, ...],
       authenticated: true
   )

8. Store in SecurityContext
```

**Authorization check**:

```java
@GetMapping
@PreAuthorize("hasAuthority('SCOPE_read:patients')")
public List<Patient> getAllPatients() {
    // User has SCOPE_read:patients → ALLOW
    return patientRepository.findAll();
}
```

**Response** returned to client → client renders HTML → user sees patient list.

### Complete Sequence Diagram

```mermaid
sequenceDiagram
    participant U as User Browser
    participant C as Client<br/>(MedDashboard<br/>:9090)
    participant A as Auth Server<br/>(:9000)
    participant R as Resource Server<br/>(API :8080)

    U->>C: 1. GET /patients
    C->>U: 2. Redirect: /oauth2/authorization/...
    U->>A: 3. GET /oauth2/authorize?client_id=...
    A->>U: 4. Show login page
    U->>A: 5. POST /login (dr.chen/password123)
    A->>A: 6. Authenticate user
    A->>U: 7. Show consent screen
    U->>A: 8. POST /oauth2/authorize (approve)
    A->>A: 9. Generate auth code
    A->>U: 10. Redirect: /login/oauth2/code/...?code=abc123
    U->>C: 11. GET /login/oauth2/code/...?code=abc123
    C->>A: 12. POST /oauth2/token<br/>(exchange code)
    A->>A: 13. Validate code
    A->>C: 14. Return access + refresh tokens
    C->>C: 15. Store tokens in session
    C->>U: 16. Redirect: /patients
    U->>C: 17. GET /patients
    C->>C: 18. Extract token from session
    C->>R: 19. GET /api/patients<br/>Authorization: Bearer <token>
    R->>A: 20. GET /oauth2/jwks (if not cached)
    A->>R: 21. Return public key
    R->>R: 22. Validate JWT signature
    R->>R: 23. Check scopes & authorization
    R->>C: 24. Return patient data
    C->>C: 25. Render HTML with data
    C->>U: 26. Display patient list page
```

---

**Checkpoint Question**:  
*In step 12, the client exchanges the authorization code for tokens using a back-channel POST request. Why is this request made from the CLIENT SERVER to the Authorization Server, and not from the USER'S BROWSER to the Authorization Server?*

**Answer**:

**Security through back-channel communication**:

1. **Client secret protection**:
   ```http
   Authorization: Basic base64(client_id:client_secret)
   ```
   - Client secret must be included in token exchange
   - If browser made request, secret would be exposed in JavaScript
   - Attacker could steal secret from browser DevTools/network logs

2. **Token protection**:
   - Tokens returned directly to client server
   - Never pass through browser (can't be intercepted from browser history/logs)
   - Reduced attack surface

3. **Server-to-server trust**:
   - Both servers can use HTTPS with certificate validation
   - Mutual TLS possible for enhanced security
   - No risk of malicious JavaScript manipulating requests

4. **Authorization code is single-use**:
   - Even if code is intercepted from browser redirect, it's useless without client_secret
   - Code expires quickly (5-10 minutes)
   - Can only be exchanged once

**Front-channel vs Back-channel**:
- **Front-channel** (through browser): Authorization request, code delivery
- **Back-channel** (server-to-server): Token exchange, refresh

**Real-world analogy**: Like picking up a prescription. Pharmacy gives you a pickup slip (authorization code) publicly, but you must show ID (client secret) at the counter (back-channel) to get actual medication (token). The slip alone isn't enough.

---

## Step 12: Modern OAuth 2 Patterns & Production Readiness

### Spring Boot 3.3+ & Java 21+ Considerations

#### 1. PKCE (Proof Key for Code Exchange)

**Problem**: Single-Page Apps (SPAs) and mobile apps can't securely store client_secret.

**Solution**: PKCE adds cryptographic challenge without requiring secret.

**Spring Authorization Server (1.1.0+) auto-enables PKCE**:

```java
RegisteredClient.withId(UUID.randomUUID().toString())
    .clientId("mobile-app")
    // No client secret for public clients
    .clientAuthenticationMethod(ClientAuthenticationMethod.NONE)
    .authorizationGrantType(AuthorizationGrantType.AUTHORIZATION_CODE)
    .redirectUri("myapp://oauth2/callback")
    .scope("read:patients")
    .clientSettings(ClientSettings.builder()
        .requireProofKey(true)  // Require PKCE
        .build())
    .build();
```

**PKCE flow**:
```
Client generates:
  code_verifier = random_string(43-128 chars)
  code_challenge = SHA256(code_verifier)

Authorization request:
  /oauth2/authorize?
    code_challenge=abc123...&
    code_challenge_method=S256

Token exchange:
  POST /oauth2/token
    code=xyz...&
    code_verifier=original_random_string

Server validates:
  SHA256(code_verifier) == stored_code_challenge
```

**Deprecation note**: Implicit grant is replaced by Authorization Code + PKCE for JavaScript/mobile apps.

#### 2. External Authorization Servers

**Production reality**: Most companies use external providers:

**Okta configuration**:
```yaml
spring:
  security:
    oauth2:
      client:
        registration:
          okta:
            client-id: ${OKTA_CLIENT_ID}
            client-secret: ${OKTA_CLIENT_SECRET}
            scope: openid, profile, email
        provider:
          okta:
            issuer-uri: https://${OKTA_DOMAIN}/oauth2/default
```

**Auth0, Azure AD, Google** - similar configuration pattern.

**Advantage**: Production-ready features out-of-box:
- Multi-factor authentication (MFA)
- Social login (Google, Facebook)
- User management UI
- Audit logs & compliance
- DDoS protection
- 99.99% SLA

#### 3. Token Introspection (Opaque Tokens)

**Alternative to JWT**: Opaque tokens (random strings requiring server validation).

**Resource Server configuration**:
```yaml
spring:
  security:
    oauth2:
      resourceserver:
        opaque-token:
          introspection-uri: http://localhost:9000/oauth2/introspect
          client-id: resource-server
          client-secret: resource-secret
```

**Introspection request** (on every API call):
```http
POST /oauth2/introspect
Authorization: Basic base64(resource-server:resource-secret)
Content-Type: application/x-www-form-urlencoded

token=opaque_token_string
```

**Response**:
```json
{
  "active": true,
  "scope": "read:patients write:patients",
  "sub": "dr.chen",
  "exp": 1735632300
}
```

**Trade-off**:
- ✅ **Pro**: Immediate revocation (server controls validation)
- ✅ **Pro**: Smaller tokens (not self-contained)
- ❌ **Con**: Authorization Server becomes bottleneck
- ❌ **Con**: Higher latency on every API call

#### 4. Token Revocation

**Explicit token revocation endpoint**:

```java
// Client calls when user logs out
restTemplate.postForEntity(
    "http://localhost:9000/oauth2/revoke",
    Map.of("token", accessToken, "token_type_hint", "access_token"),
    Void.class
);
```

**Authorization Server**:
```java
@Bean
public OAuth2TokenRevocationEndpointFilter tokenRevocationEndpointFilter() {
    // Provided by Spring Authorization Server
    // Stores revoked tokens in database/cache
}
```

**Resource Server validation** (with revocation check):
```java
@Bean
public JwtDecoder jwtDecoder(JWKSource<SecurityContext> jwkSource,
                              TokenRevocationRepository revocationRepo) {
    NimbusJwtDecoder decoder = NimbusJwtDecoder.withJwkSetUri(jwkSetUri).build();
    
    decoder.setJwtValidator(token -> {
        // Standard validation
        OAuth2TokenValidatorResult result = defaultValidator.validate(token);
        
        // Check revocation list
        if (revocationRepo.isRevoked(token.getId())) {
            return OAuth2TokenValidatorResult.failure(
                new OAuth2Error("token_revoked", "Token has been revoked", null)
            );
        }
        
        return result;
    });
    
    return decoder;
}
```

#### 5. Multi-Tenancy Pattern

**Scenario**: Hospital system serves multiple hospitals (tenants).

**JWT includes tenant claim**:
```json
{
  "sub": "dr.chen",
  "tenant_id": "hospital_123",
  "scope": ["read:patients"]
}
```

**Resource Server enforces tenant isolation**:
```java
@GetMapping("/api/patients")
public List<Patient> getPatients(@AuthenticationPrincipal Jwt jwt) {
    String tenantId = jwt.getClaimAsString("tenant_id");
    
    // Query only this tenant's data
    return patientRepository.findByTenantId(tenantId);
}
```

**Database-level isolation**:
```java
@Entity
@Table(name = "patients")
@Where(clause = "tenant_id = :tenantId")  // Hibernate filter
public class Patient {
    @Column(name = "tenant_id", nullable = false)
    private String tenantId;
    
    // ...
}
```

#### 6. HTTPS Requirement in Production

**Development** (what we used):
```yaml
issuer-uri: http://localhost:9000
```

**Production** (MUST use HTTPS):
```yaml
issuer-uri: https://auth.hospital.com
```

**Why critical**:
- Tokens transmitted over network
- Authorization code in URL (HTTPS prevents MITM)
- Client secrets in headers
- User credentials during login

**Certificate setup** (Let's Encrypt for free certs):
```yaml
server:
  port: 9000
  ssl:
    enabled: true
    key-store: classpath:keystore.p12
    key-store-password: ${KEYSTORE_PASSWORD}
    key-store-type: PKCS12
```

#### 7. Token Storage Security

**Never store tokens in**:
- ❌ Local Storage (accessible to XSS attacks)
- ❌ Session Storage (slightly better, but still XSS-vulnerable)
- ❌ Cookies without HttpOnly flag

**Secure storage**:
```java
// Backend session storage (current approach) ✓
// Cookies with HttpOnly + Secure + SameSite ✓

@Bean
public CookieSerializer cookieSerializer() {
    DefaultCookieSerializer serializer = new DefaultCookieSerializer();
    serializer.setHttpOnly(true);   // JavaScript can't access
    serializer.setSecure(true);     // Only sent over HTTPS
    serializer.setSameSite("Lax");  // CSRF protection
    return serializer;
}
```

#### 8. Scope Naming Conventions

**Best practices** (following OAuth 2 best practices RFC 8707):

```
Format: {action}:{resource}

Examples:
✓ read:patients
✓ write:patients
✓ delete:patients
✓ read:prescriptions
✓ write:prescriptions
✓ admin:all

Avoid:
❌ patients (ambiguous - read or write?)
❌ readPatients (inconsistent format)
❌ PATIENT_READ (not standard format)
```

#### 9. Monitoring & Observability

**Metrics to track**:

```java
@RestController
public class PatientController {
    
    @Autowired
    private MeterRegistry meterRegistry;
    
    @GetMapping("/api/patients")
    public List<Patient> getPatients(@AuthenticationPrincipal Jwt jwt) {
        // Track scope usage
        meterRegistry.counter("api.requests",
            "endpoint", "patients",
            "scope", jwt.getClaimAsString("scope")
        ).increment();
        
        // Track by user
        meterRegistry.counter("api.requests.by_user",
            "user", jwt.getSubject()
        ).increment();
        
        return patientRepository.findAll();
    }
}
```

**Authorization Server metrics**:
- Token issuance rate
- Failed authentication attempts
- Consent grant/deny ratio
- Token refresh rate

#### 10. Spring Boot 3.3+ Improvements

**Virtual Threads (Java 21)**:
```yaml
spring:
  threads:
    virtual:
      enabled: true
```

Better handling of blocking I/O (JWK fetches, database calls) without thread pool exhaustion.

**Native Image Support** (GraalVM):
```xml
<plugin>
    <groupId>org.graalvm.buildtools</groupId>
    <artifactId>native-maven-plugin</artifactId>
</plugin>
```

Faster startup, lower memory footprint for authorization servers.

---

## Senior Java Engineer Interview Questions

### Question 1: Token Validation Strategy

**Scenario**: Your e-commerce platform has 50 microservices, each acting as a Resource Server. Every API call validates JWT signatures by fetching the public key from the Authorization Server's JWK endpoint. Under high load (Black Friday), the Authorization Server becomes a bottleneck.

**Questions**:
1. Why is the Authorization Server overloaded?
2. How would you reduce load on the JWK endpoint?
3. What are the trade-offs of your solution?

**Answer**:

1. **Why overloaded**: Each Resource Server fetches JWK on EVERY request (no caching) or cache is misconfigured.

2. **Solutions**:
   - **JWK caching**:
     ```java
     @Bean
     public JwtDecoder jwtDecoder() {
         // Cache JWK for 1 hour
         JwkSetUriJwtDecoderBuilder builder = NimbusJwtDecoder.withJwkSetUri(jwkSetUri);
         builder.cache(CacheManager.getInstance().getCache("jwk-cache"));
         return builder.build();
     }
     ```
   - **CDN/Load balancer caching**: Cache JWK endpoint at edge
   - **Pre-distribute public keys**: Include in Docker image or ConfigMap
   - **Shared cache (Redis)**: All Resource Servers use same cache

3. **Trade-offs**:
   - ✅ Reduced auth server load
   - ❌ Key rotation takes longer to propagate (cache TTL)
   - ❌ Stale keys if not invalidated properly

### Question 2: Scope Granularity Design

**Scenario**: Hospital system has these resources: Patients, Prescriptions, Lab Results, Appointments. Different user types (Doctors, Nurses, Lab Techs, Admins) need different permissions.

**Questions**:
1. Design a scope hierarchy
2. How would you handle "Doctors can read all records but only write to their own patients"?
3. Should you use OAuth 2 scopes or role-based access control (RBAC)?

**Answer**:

1. **Scope design**:
   ```
   read:patients
   write:patients:own
   write:patients:all
   read:prescriptions
   write:prescriptions
   read:lab_results
   write:lab_results
   admin:all
   ```

2. **Ownership validation**:
   ```java
   @PostMapping("/api/patients/{id}/prescription")
   @PreAuthorize("hasAuthority('SCOPE_write:prescriptions')")
   public Prescription createPrescription(
           @PathVariable Long id,
           @RequestBody Prescription prescription,
           @AuthenticationPrincipal Jwt jwt) {
       
       Patient patient = patientRepository.findById(id).orElseThrow();
       
       // Check ownership
       if (!patient.getAssignedDoctor().equals(jwt.getSubject()) &&
           !jwt.getClaimAsStringList("scope").contains("write:patients:all")) {
           throw new AccessDeniedException("Cannot prescribe for other doctors' patients");
       }
       
       return prescriptionService.create(prescription);
   }
   ```

3. **Scopes vs RBAC**:
   - **Scopes**: Coarse-grained, permission delegation (what CLIENT can do)
   - **Roles**: Fine-grained, user attributes (what USER can do)
   - **Best**: Combine both - scopes for API access, roles for business logic

### Question 3: Token Expiration Strategy

**Scenario**: Security team mandates: "Tokens must be short-lived (5 min) to limit breach impact." UX team complains: "Users are logged out every 5 minutes. Terrible experience."

**Questions**:
1. How do you balance security and user experience?
2. What's the role of refresh tokens here?
3. How would you implement "sliding sessions" (activity extends session)?

**Answer**:

1. **Balance**:
   - **Access token**: 5-15 min (security requirement)
   - **Refresh token**: 7-30 days (UX requirement)
   - **Automatic refresh**: Transparent to user

2. **Refresh token role**:
   ```java
   // Spring OAuth 2 Client handles this automatically
   // Manual implementation:
   if (accessToken.isExpired()) {
       OAuth2AccessTokenResponse response = restTemplate.postForObject(
           tokenEndpoint,
           Map.of(
               "grant_type", "refresh_token",
               "refresh_token", refreshToken,
               "client_id", clientId,
               "client_secret", clientSecret
           ),
           OAuth2AccessTokenResponse.class
       );
       // Update stored tokens
   }
   ```

3. **Sliding sessions**:
   ```java
   @Component
   public class TokenRefreshInterceptor implements HandlerInterceptor {
       
       @Override
       public boolean preHandle(HttpServletRequest request, 
                                HttpServletResponse response, 
                                Object handler) {
           OAuth2AuthenticationToken auth = getAuthentication();
           OAuth2AuthorizedClient client = getAuthorizedClient(auth);
           
           Instant expiry = client.getAccessToken().getExpiresAt();
           Duration timeToExpiry = Duration.between(Instant.now(), expiry);
           
           // Refresh if less than 1 minute left
           if (timeToExpiry.toMinutes() < 1) {
               refreshToken(client);
           }
           
           return true;
       }
   }
   ```

---

## Summary: Key Takeaways

1. **OAuth 2 solves delegation**: Users grant limited access without sharing passwords
2. **Three components**: Authorization Server (issues tokens), Resource Server (validates tokens), Client (uses tokens)
3. **JWT advantages**: Self-contained, cryptographically verifiable, scalable
4. **Authorization Code Grant**: Most secure for web/mobile apps
5. **Scopes**: Granular permissions (read:patients, write:patients)
6. **Spring Security**: Handles complexity (filters, token refresh, validation)
7. **Production**: Use HTTPS, external providers (Okta/Auth0), token revocation, monitoring
8. **Modern patterns**: PKCE for public clients, Virtual Threads (Java 21), Native Image support

**Next steps**: Implement token revocation, explore OpenID Connect (user info), integrate with API Gateway (Spring Cloud Gateway), implement rate limiting per client/scope.

