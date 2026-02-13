# Session 4: Securing Spring (Chapter 5)

## Step 1: The Blueprint - Foundational Concepts Map

### Core Concepts & .NET Equivalents

| Spring Security Concept | .NET/ASP.NET Core Equivalent | Category |
|------------------------|------------------------------|----------|
| **Spring Security** | ASP.NET Core Identity + Authorization | Framework |
| **@Configuration + SecurityFilterChain** | `Startup.cs` ConfigureServices/Configure or `Program.cs` | Setup |
| **UserDetailsService** | `UserManager<IdentityUser>` | User Management |
| **UserDetails** | `IdentityUser` or `ClaimsPrincipal` | User Model |
| **PasswordEncoder** | `IPasswordHasher<TUser>` | Password Security |
| **HttpSecurity** | `IApplicationBuilder` UseAuthentication/Authorization | HTTP Security |
| **@PreAuthorize** | `[Authorize(Roles = "...")]` attribute | Method Security |
| **Authentication** | `ClaimsPrincipal` / `HttpContext.User` | User Context |
| **OAuth2/OIDC Client** | `Microsoft.AspNetCore.Authentication.OAuth` | Third-party Auth |
| **CSRF Protection** | `AntiForgeryToken` | Attack Prevention |
| **@EnableGlobalMethodSecurity** | Policy-based authorization | Method Guards |
| **SecurityContextHolder** | `HttpContext.User` static access | Context Access |

### Sequential Learning Path

1. **Security Fundamentals** - Authentication vs Authorization
2. **Spring Security Architecture** - Filter chain, security context
3. **Autoconfiguration** - Boot's default security setup
4. **Password Encoding** - BCrypt, hashing algorithms
5. **UserDetailsService** - User loading contract
6. **User Storage** - In-memory → Database
7. **User Registration** - Custom user creation
8. **Web Security** - URL-based authorization
9. **Login Customization** - Forms, OAuth2/OIDC
10. **CSRF Protection** - Token-based attack prevention
11. **Method Security** - Annotation-driven authorization
12. **User Context** - Accessing authenticated user info

### Modernization Notes

**✅ Spring Boot 3.3+ / Java 21 Modern Approach:**
- `SecurityFilterChain` @Bean (component-based)
- Lambda DSL for HttpSecurity configuration
- `@AuthenticationPrincipal` for clean user injection
- OAuth2/OIDC client auto-configuration
- Records for DTOs (RegistrationForm)
- Virtual threads for high-concurrency auth services

**❌ Deprecated/Legacy Patterns:**
- `WebSecurityConfigurerAdapter` (removed in Spring Security 6)
- XML-based security configuration
- `StandardPasswordEncoder` (deprecated, use BCrypt/Argon2)
- `NoOpPasswordEncoder` (testing only, never production)
- Older `configure(HttpSecurity)` override pattern

**🔄 Spring Boot 2.x → 3.x Changes:**
- Javax → Jakarta namespace (`javax.persistence` → `jakarta.persistence`)
- Method security now requires explicit `@EnableMethodSecurity` (replaces `@EnableGlobalMethodSecurity`)
- Lambda-based configuration is the standard

---

## Step 2: Foundation - What is Application Security?

### First Principles: Why Security Matters

**Real-World Scenario:** MediSecure Electronic Health Records System

Imagine a hospital's EHR system without security:
- Anyone could view patient medical histories
- Unauthorized users could modify prescriptions
- Attackers could steal sensitive health data
- No audit trail of who accessed what

**The Core Problem:** Applications handle valuable data that must be protected from unauthorized access, modification, and theft.

### Authentication vs Authorization

**Authentication (AuthN):** *"Who are you?"*
- Verifies identity (username/password, biometrics, token)
- Establishes trust: "You are Dr. Sarah Johnson"
- Happens once per session (typically at login)

**Authorization (AuthZ):** *"What can you do?"*
- Verifies permissions (roles, privileges, access levels)
- Enforces rules: "Dr. Johnson can prescribe medications"
- Happens on every protected action

**Analogy:** Hospital badge (authentication) lets you in the building, but your role (authorization) determines which rooms you can enter.

### Security Threat Landscape

**1. Unauthorized Access**
- Users accessing data they shouldn't see
- Example: Patient viewing another patient's records

**2. Credential Theft**
- Stolen passwords, session hijacking
- Example: Attacker uses leaked password database

**3. Cross-Site Request Forgery (CSRF)**
- Malicious site tricks user's browser into unwanted actions
- Example: Hidden form submits unauthorized prescription

**4. Privilege Escalation**
- Low-privilege user gains admin access
- Example: Patient modifies their own access role to "Doctor"

### Defense in Depth: Security Layers

```
┌─────────────────────────────────────┐
│   Network Layer (Firewall/TLS)     │ ← Transport security
├─────────────────────────────────────┤
│   Application Layer (Spring Sec)   │ ← Request filtering
├─────────────────────────────────────┤
│   Business Logic (Method Auth)     │ ← Operation guards
├─────────────────────────────────────┤
│   Data Layer (Encryption)           │ ← At-rest protection
└─────────────────────────────────────┘
```

Spring Security operates at the **Application Layer**, intercepting HTTP requests before they reach your controllers.

### Spring Security Architecture Overview

**Filter Chain Concept:**
Spring Security uses servlet filters to intercept requests:

```
HTTP Request
    ↓
[Security Filter Chain]
    ├─ Authentication Filter (login)
    ├─ Authorization Filter (permissions)
    ├─ CSRF Filter (token validation)
    └─ ... more filters
    ↓
Controller (if authorized)
    ↓
HTTP Response
```

**Security Context:**
- ThreadLocal storage holding current user's authentication
- Available throughout request processing
- Cleared after response sent

### Checkpoint Questions

**Q1: A developer says "I'll just check passwords by comparing strings in my controller." What's wrong with this approach?**

**Answer:** Multiple critical issues:
1. **No centralization** - Security logic scattered across codebase
2. **Password exposure** - Plain text passwords in memory/logs
3. **No standardization** - Inconsistent security rules
4. **Timing attacks** - String comparison time reveals information
5. **Bypass risk** - Easy to forget checks on new endpoints

Spring Security centralizes authentication in filters, ensuring all requests pass through security checks before reaching controllers.

**Q2: Your team skips authentication on the `/api/stats` endpoint because "it's just public statistics." A week later, a developer adds patient count data. What went wrong?**

**Answer:** **Secure by default** principle violated:
- Endpoint evolved to include sensitive data
- No security review triggered by code change
- Implicit assumption (public data) became explicit vulnerability

**Better approach:** 
- Default: All endpoints require authentication
- Explicitly mark public endpoints with `.permitAll()`
- Forces conscious security decision for each endpoint

**Q3: In the MediSecure system, a doctor can view records for patients they're treating. Is this authentication or authorization?**

**Answer:** **Authorization** (with contextual data):
- Authentication already confirmed: "You are Dr. Johnson"
- Authorization decides: "Can Dr. Johnson view Patient X's record?"
- Requires business logic: Check if Patient X is assigned to Dr. Johnson
- This is **data-level authorization** (most complex type)

---

## Step 3: Spring Security Autoconfiguration Deep Dive

### The Magic Dependency

Adding one dependency transforms your unsecured app into a secured one:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-security</artifactId>
</dependency>
```

**What happens at startup?**

### Autoconfiguration Detection Flow

```
Application Startup
    ↓
ClasspathScanner
    ↓
Detects: spring-security-web.jar on classpath
    ↓
Triggers: SecurityAutoConfiguration
    ↓
Creates: DefaultSecurityFilterChain
    ↓
Registers: 15+ Security Filters
    ↓
Application Ready (All endpoints secured!)
```

### Under the Hood: SecurityAutoConfiguration

**Location:** `org.springframework.boot.autoconfigure.security.servlet.SecurityAutoConfiguration`

**Key Actions:**
1. **Scans for** `@EnableWebSecurity` (auto-applied if missing)
2. **Creates default SecurityFilterChain** if none exists
3. **Registers** `UserDetailsService` bean (in-memory with random password)
4. **Configures** authentication manager
5. **Enables** CSRF protection by default
6. **Sets up** default login page

### Default Security Behavior

**Out of the box, you get:**

| Feature | Default Behavior |
|---------|------------------|
| **All HTTP endpoints** | Require authentication |
| **Login page** | Auto-generated at `/login` |
| **Username** | `user` |
| **Password** | Random UUID (logged to console) |
| **Roles/Authorities** | None required (just authentication) |
| **CSRF** | Enabled for all POST/PUT/DELETE |
| **Session** | Created and managed automatically |

### The Random Password Generation

**Source:** `org.springframework.boot.autoconfigure.security.SecurityProperties`

```java
// Simplified internal logic
public class UserDetailsServiceAutoConfiguration {
    
    @Bean
    public InMemoryUserDetailsManager inMemoryUserDetailsManager() {
        String password = UUID.randomUUID().toString();
        logger.info("Using generated security password: " + password);
        
        UserDetails user = User.withUsername("user")
            .password("{noop}" + password)  // {noop} = no encoding
            .roles("USER")
            .build();
            
        return new InMemoryUserDetailsManager(user);
    }
}
```

**Why random?** Forces you to configure real users before production. You *cannot* deploy with default config.

### Filter Chain Registration

When Spring Security initializes, it registers these filters (in order):

1. **SecurityContextPersistenceFilter** - Loads/saves security context
2. **LogoutFilter** - Handles logout requests
3. **UsernamePasswordAuthenticationFilter** - Processes login
4. **RequestCacheAwareFilter** - Handles saved requests
5. **SecurityContextHolderAwareRequestFilter** - Wraps request with security methods
6. **AnonymousAuthenticationFilter** - Creates anonymous user if none
7. **SessionManagementFilter** - Manages sessions
8. **ExceptionTranslationFilter** - Converts security exceptions to HTTP responses
9. **FilterSecurityInterceptor** - Makes final authorization decision

**Each request flows through all filters before reaching your controller.**

### Conditional Bean Creation

**Spring Boot's @ConditionalOnMissingBean pattern:**

```java
@Configuration
@ConditionalOnClass(SecurityFilterChain.class)
public class SecurityAutoConfiguration {
    
    @Bean
    @ConditionalOnMissingBean(SecurityFilterChain.class)
    public SecurityFilterChain defaultSecurityFilterChain(HttpSecurity http) {
        // Default: secure everything
        return http
            .authorizeHttpRequests(auth -> auth.anyRequest().authenticated())
            .formLogin(Customizer.withDefaults())
            .build();
    }
}
```

**Key insight:** Define your own `SecurityFilterChain` @Bean to override defaults completely.

### Checkpoint Questions

**Q1: You add the security dependency and restart. How does Spring Boot know to activate security without any @EnableWebSecurity annotation?**

**Answer:** **Spring Boot's conditional autoconfiguration:**
1. `spring.factories` file in security starter lists `SecurityAutoConfiguration`
2. `@ConditionalOnClass(WebSecurityConfigurerAdapter.class)` checks classpath
3. Security classes detected → Configuration activated automatically
4. `@EnableWebSecurity` is meta-annotated on autoconfiguration class
5. You can explicitly add `@EnableWebSecurity` but it's redundant in Boot

**Q2: The random password appears in logs as: "Using generated security password: 087cfc6a-027d...". Where in the startup sequence does this happen?**

**Answer:** **During ApplicationContext refresh:**
- **Phase:** Bean instantiation (after component scan, before ready)
- **Trigger:** `UserDetailsServiceAutoConfiguration` creates `InMemoryUserDetailsManager` bean
- **Timing:** Before any requests can be processed
- **Logger:** `LoggingUserDetailsService` wrapper outputs to console
- **Purpose:** Ensure developer sees password before making first request

**Warning:** In production, this autoconfiguration is disabled when you provide custom `UserDetailsService`.

**Q3: Your MediSecure app has public pages (hospital info) and secured pages (patient records). Autoconfiguration secures *everything*. What's the minimum change needed?**

**Answer:** **Define a SecurityFilterChain bean with custom rules:**

```java
@Bean
public SecurityFilterChain filterChain(HttpSecurity http) {
    return http
        .authorizeHttpRequests(auth -> auth
            .requestMatchers("/", "/about", "/contact").permitAll()
            .anyRequest().authenticated()
        )
        .formLogin(Customizer.withDefaults())
        .build();
}
```

**Impact:** Your bean replaces autoconfigured bean entirely. You now control authorization rules.

---

## Step 4: Password Encoding - Cryptographic Protection

### The Plain Text Danger

**Never store passwords as plain text:**

```java
// ❌ CATASTROPHIC SECURITY FLAW
user.setPassword(password);  // Storing "MyPassword123"
userRepo.save(user);
```

**Why it's dangerous:**
- Database breach = instant credential theft
- Insider threats (DBAs, developers)
- Backup files, logs, debug outputs expose passwords
- Users reuse passwords across sites

**Real scenario:** MediSecure breach exposes 50,000 doctor passwords. Attackers now have access to their bank accounts, email, and other sites.

### Hashing vs Encryption: One-Way vs Two-Way

**Encryption (Two-Way):**
```
Plain Text --[Encrypt with key]--> Cipher Text
Cipher Text --[Decrypt with key]--> Plain Text
```
- Reversible: Can get original password back
- Requires key management
- **NOT suitable for password storage**

**Hashing (One-Way):**
```
Plain Text --[Hash function]--> Hash Digest
"password123" --[BCrypt]--> "$2a$10$N9qo8uLOickgx..."
```
- Irreversible: Cannot get original password
- Deterministic: Same input → Same output (with same salt)
- **Correct approach for passwords**

### How Password Verification Works

**Registration (storing):**
```
User enters: "SecurePass789"
    ↓
PasswordEncoder.encode("SecurePass789")
    ↓
Generate random salt: "xyz123"
    ↓
Hash with BCrypt: "$2a$10$xyz123...hashedValue"
    ↓
Store in database
```

**Login (checking):**
```
User enters: "SecurePass789"
    ↓
Retrieve stored hash from DB: "$2a$10$xyz123...hashedValue"
    ↓
Extract salt from hash: "xyz123"
    ↓
Hash input with same salt
    ↓
Compare hashes: match = authenticated ✓
```

**Key insight:** Password never decoded. Comparison happens on hash values.

### BCrypt: Why It's the Gold Standard

**Algorithm Features:**
1. **Adaptive** - Configurable work factor (cost)
2. **Salted** - Unique salt per password
3. **Slow** - Intentionally expensive (prevents brute force)

**Work Factor (Cost):**
```java
BCryptPasswordEncoder encoder = new BCryptPasswordEncoder(10);
// 10 = 2^10 iterations = 1024 rounds
// Higher = slower = more secure (but impacts login time)
```

**Cost comparison:**
- Cost 10: ~150ms per hash
- Cost 12: ~600ms per hash
- Cost 15: ~5 seconds per hash

**Security trade-off:** Slow for attacker (good) but also slow for legitimate logins (UX consideration).

### Salt: Preventing Rainbow Table Attacks

**Without salt (vulnerable):**
```
"password" → Always hashes to: "5f4dcc3b5aa765d61d8327deb882cf99"
```
Attacker precomputes hash table: "5f4dcc..." = "password"

**With salt (secure):**
```
"password" + salt "abc123" → "$2a$10$abc123...xyz789"
"password" + salt "def456" → "$2a$10$def456...uvw012"
```
Same password → Different hashes. Precomputation impossible.

### PasswordEncoder Interface

```java
public interface PasswordEncoder {
    // Encode raw password (used at registration)
    String encode(CharSequence rawPassword);
    
    // Check if raw password matches encoded (used at login)
    boolean matches(CharSequence rawPassword, String encodedPassword);
    
    // Optional: Check if encoded password should be re-encoded
    default boolean upgradeEncoding(String encodedPassword) {
        return false;
    }
}
```

### Spring Security's Password Encoders

| Encoder | Algorithm | Security | Use Case |
|---------|-----------|----------|----------|
| **BCryptPasswordEncoder** | BCrypt | ⭐⭐⭐⭐⭐ | **Recommended** for production |
| **Argon2PasswordEncoder** | Argon2 | ⭐⭐⭐⭐⭐ | Newer, more secure (2015 winner) |
| **SCryptPasswordEncoder** | SCrypt | ⭐⭐⭐⭐ | Memory-hard, good alternative |
| **Pbkdf2PasswordEncoder** | PBKDF2 | ⭐⭐⭐ | NIST approved, moderate |
| ~~StandardPasswordEncoder~~ | SHA-256 | ⭐ | **DEPRECATED** - insecure |
| **NoOpPasswordEncoder** | None | ☠️ | **Testing ONLY** - never production |

### Configuration Example

```java
@Configuration
public class SecurityConfig {
    
    @Bean
    public PasswordEncoder passwordEncoder() {
        // BCrypt with default work factor (10)
        return new BCryptPasswordEncoder();
        
        // Or specify custom work factor:
        // return new BCryptPasswordEncoder(12);
        
        // Or use Argon2 (more modern):
        // return new Argon2PasswordEncoder();
    }
}
```

**Why @Bean?** Encoder needed in multiple places:
- Registration: encode new passwords
- Login: verify passwords via `UserDetailsService`
- Password change: encode updated passwords

### Checkpoint Questions

**Q1: A developer says "BCrypt is overkill. Why can't we use MD5? It's fast and irreversible." What's the security flaw?**

**Answer:** **MD5 is computationally broken:**
1. **Speed is a vulnerability** - Attackers can try billions of hashes/second with GPUs
2. **No salt built-in** - Rainbow tables exist for common passwords
3. **Collision attacks** - Two different inputs can produce same hash
4. **Deterministic** - Same password always = same hash (without manual salting)

**BCrypt's intentional slowness** is the defense: 1 password takes 150ms = attacker can only try ~6 passwords/second, not billions.

**Q2: In the MediSecure database, you see: `$2a$10$N9qo8uLO...`. What does each part mean?**

**Answer:** **BCrypt hash format breakdown:**
```
$2a$10$N9qo8uLOickgx2ZMRZoMye IIhZbqKJbsyWbpMUrTQXb0MNL4Sg22O
│  │ │ │                     │
│  │ │ └─ Salt (22 chars)    └─ Hash (31 chars)
│  │ └─ Work factor (10 = 2^10 iterations)
│  └─ BCrypt minor version
└─ Algorithm identifier ($2a = BCrypt)
```

**Security insight:** Salt is stored *with* the hash. Not secret, just ensures uniqueness.

**Q3: During a security audit, you're asked to increase BCrypt work factor from 10 to 14. What's the impact on existing user passwords?**

**Answer:** **No immediate impact, gradual migration:**
1. **Existing hashes unchanged** - Still validate correctly (hash contains its own work factor)
2. **New registrations** - Use work factor 14
3. **Next login** - Users with old hashes re-encode at new cost (using `upgradeEncoding()`)
4. **Performance** - New logins take ~2.4 seconds vs 150ms (16x slower)

**Migration strategy:**
```java
@Bean
public PasswordEncoder passwordEncoder() {
    BCryptPasswordEncoder encoder = new BCryptPasswordEncoder(14);
    // Gradual upgrade as users log in
    return encoder;
}
```

---

## Step 5: UserDetailsService Contract

### The Authentication Bridge

**UserDetailsService** is Spring Security's contract for loading user-specific data during authentication.

**Interface definition:**
```java
public interface UserDetailsService {
    UserDetails loadUserByUsername(String username) 
        throws UsernameNotFoundException;
}
```

**Functional interface** = Can be implemented as lambda (Java 8+)

### Why This Abstraction?

**Problem:** Spring Security doesn't know where you store users
- Database (SQL, NoSQL)?
- LDAP directory?
- External API?
- Cloud identity provider?

**Solution:** You implement `loadUserByUsername()` for your specific user store. Spring Security calls it during login.

### The Authentication Flow

```
1. User submits login form
   Username: "dr.johnson"
   Password: "SecurePass123"
        ↓
2. UsernamePasswordAuthenticationFilter intercepts
        ↓
3. Calls AuthenticationManager.authenticate()
        ↓
4. DaoAuthenticationProvider calls:
   userDetailsService.loadUserByUsername("dr.johnson")
        ↓
5. Your implementation queries database/LDAP/etc
        ↓
6. Returns UserDetails object with:
   - Username
   - Encoded password
   - Authorities (roles/permissions)
   - Account status flags
        ↓
7. Provider compares passwords:
   passwordEncoder.matches("SecurePass123", userDetails.getPassword())
        ↓
8. If match: Authentication object created
   If no match: AuthenticationException thrown
        ↓
9. SecurityContext stores Authentication
        ↓
10. User redirected to originally requested page
```

### UserDetails Contract

```java
public interface UserDetails {
    // Core authentication data
    String getUsername();
    String getPassword();
    Collection<? extends GrantedAuthority> getAuthorities();
    
    // Account status checks
    boolean isAccountNonExpired();
    boolean isAccountNonLocked();
    boolean isCredentialsNonExpired();
    boolean isEnabled();
}
```

**Why separate from User entity?**
- **Separation of concerns:** Domain model vs security concerns
- **Flexibility:** Entity can have more fields than security needs
- **Security isolation:** Password never exposed to business logic

### GrantedAuthority: Permissions Model

```java
public interface GrantedAuthority {
    String getAuthority();  // e.g., "ROLE_DOCTOR", "WRITE_PRESCRIPTIONS"
}
```

**Role vs Authority:**
- **Role:** Coarse-grained (ROLE_ADMIN, ROLE_USER)
- **Authority:** Fine-grained (READ_PATIENT, WRITE_PRESCRIPTION)

**Convention:** Spring Security's `hasRole()` expects "ROLE_" prefix
```java
// User has authority: "ROLE_DOCTOR"
.hasRole("DOCTOR")  // Checks for "ROLE_DOCTOR" automatically
```

### UsernameNotFoundException

**Must throw when user not found:**
```java
@Override
public UserDetails loadUserByUsername(String username) {
    User user = userRepo.findByUsername(username);
    if (user == null) {
        throw new UsernameNotFoundException(
            "User '" + username + "' not found"
        );
    }
    return user;
}
```

**Security consideration:** Don't reveal whether username exists
- ❌ Bad: "Password incorrect for dr.johnson"
- ✅ Good: "Invalid username or password"

Exception message logged server-side, but user sees generic error.

### Built-in Implementations

Spring Security provides several out-of-the-box implementations:

1. **InMemoryUserDetailsManager** - Users stored in memory
2. **JdbcUserDetailsManager** - Users in database (JDBC)
3. **LdapUserDetailsService** - Users in LDAP directory

**Custom implementation needed when:**
- Using JPA/Hibernate (not plain JDBC)
- Custom user schema
- Multiple data sources
- External authentication APIs

### Real-World Scenario: MediSecure User Lookup

**Context:** Hospital staff authentication

```java
@Service
public class MediSecureUserDetailsService implements UserDetailsService {
    
    @Autowired
    private StaffRepository staffRepo;
    
    @Override
    public UserDetails loadUserByUsername(String username) {
        // Query custom User entity
        StaffMember staff = staffRepo.findByEmployeeId(username)
            .orElseThrow(() -> 
                new UsernameNotFoundException("Staff member not found")
            );
        
        // Map to UserDetails (staff entity implements UserDetails)
        return staff;
    }
}
```

**What happens:**
1. Dr. Johnson enters employee ID "EMP-1234"
2. Spring Security calls `loadUserByUsername("EMP-1234")`
3. Repository queries staff table
4. Returns `StaffMember` object (which implements `UserDetails`)
5. Password verification happens automatically

### Checkpoint Questions

**Q1: Why does UserDetailsService return UserDetails instead of just true/false for login success?**

**Answer:** **Rich authentication context needed:**
1. **Password verification** - Framework needs encoded password to compare
2. **Authorities** - What permissions does user have? (checked on every request)
3. **Account status** - Is account locked? Expired? Disabled?
4. **Session management** - User object stored in SecurityContext for entire session
5. **Audit trail** - Who performed this action? (needs full user info)

Returning UserDetails provides all data needed for authentication AND authorization throughout the session.

**Q2: In MediSecure, the database query fails with a timeout. Your loadUserByUsername() throws SQLException. What does the user see?**

**Answer:** **Generic error page, not exception details:**
1. **Exception propagates** - SQLException bubbles up through Spring Security
2. **ExceptionTranslationFilter catches it** - Converts to AuthenticationException
3. **User redirected to login** - With generic error message: "Login failed"
4. **Exception logged server-side** - Admins see full stack trace in logs
5. **Security benefit** - No database schema info leaked to user

**Best practice:** Wrap in custom `AuthenticationServiceException` with user-friendly message.

**Q3: A doctor logs in successfully. On the next request, does Spring Security call loadUserByUsername() again?**

**Answer:** **No, user loaded from session:**
1. **First login:** `loadUserByUsername()` called, UserDetails returned
2. **SecurityContext populated** - Stores Authentication object with UserDetails
3. **Session created** - SecurityContext serialized to HTTP session
4. **Subsequent requests:**
   - SecurityContextPersistenceFilter loads from session
   - No database query
   - UserDetails available immediately
5. **Logout/session expire** - SecurityContext cleared

**Performance insight:** User loaded once per session, not once per request. Critical for scalability.

---

## Step 6: In-Memory User Store

### Simplest UserDetailsService Implementation

**InMemoryUserDetailsManager** stores users in a Java collection (no database).

**Use cases:**
- ✅ Demo applications
- ✅ Prototyping
- ✅ Integration tests
- ✅ Small apps with handful of static users
- ❌ Production apps with user registration
- ❌ Apps requiring user management UI

### Creating In-Memory Users

**Spring Boot 3.x approach (bean method):**

```java
@Configuration
public class SecurityConfig {
    
    @Bean
    public UserDetailsService userDetailsService(PasswordEncoder encoder) {
        List<UserDetails> usersList = new ArrayList<>();
        
        // User 1: Doctor
        usersList.add(User
            .withUsername("dr.johnson")
            .password(encoder.encode("doctor123"))
            .authorities("ROLE_DOCTOR", "READ_PATIENTS", "WRITE_PRESCRIPTIONS")
            .build());
        
        // User 2: Nurse
        usersList.add(User
            .withUsername("nurse.smith")
            .password(encoder.encode("nurse456"))
            .authorities("ROLE_NURSE", "READ_PATIENTS")
            .build());
        
        // User 3: Admin
        usersList.add(User
            .withUsername("admin")
            .password(encoder.encode("admin789"))
            .roles("ADMIN")  // Automatically adds "ROLE_ADMIN"
            .build());
        
        return new InMemoryUserDetailsManager(usersList);
    }
}
```

### User Builder Pattern

**Spring Security's User class provides a fluent builder:**

```java
UserDetails user = User.withUsername("dr.johnson")
    .password(encodedPassword)          // Required
    .authorities(authorities)           // OR
    .roles("DOCTOR", "ADMIN")           // Convenience method
    .accountExpired(false)              // Optional
    .accountLocked(false)               // Optional
    .credentialsExpired(false)          // Optional
    .disabled(false)                    // Optional
    .build();
```

### Roles vs Authorities in Builder

**Using `.roles()`:**
```java
.roles("DOCTOR")  
// Internally becomes: "ROLE_DOCTOR"
```

**Using `.authorities()`:**
```java
.authorities("ROLE_DOCTOR", "WRITE_PRESCRIPTIONS")
// Exact strings stored
```

**Can't mix both** - Last one wins.

### Storage Mechanism

**Under the hood:**
```java
public class InMemoryUserDetailsManager implements UserDetailsManager {
    
    // Simple HashMap storage
    private final Map<String, MutableUserDetails> users = new HashMap<>();
    
    @Override
    public UserDetails loadUserByUsername(String username) {
        UserDetails user = users.get(username.toLowerCase());
        if (user == null) {
            throw new UsernameNotFoundException(username);
        }
        return user;
    }
}
```

**Implications:**
- Stored in JVM heap memory
- Lost on application restart
- Not shared across multiple instances (no clustering)
- O(1) lookup performance

### Real-World Scenario: Streaming Service Demo

**Context:** Video streaming prototype with three user types

```java
@Bean
public UserDetailsService demoUsers(PasswordEncoder encoder) {
    List<UserDetails> users = new ArrayList<>();
    
    // Free tier user
    users.add(User.withUsername("viewer.free")
        .password(encoder.encode("watch123"))
        .authorities("ROLE_FREE", "VIEW_SD_CONTENT")
        .build());
    
    // Premium subscriber
    users.add(User.withUsername("viewer.premium")
        .password(encoder.encode("watch456"))
        .authorities("ROLE_PREMIUM", "VIEW_HD_CONTENT", "VIEW_4K_CONTENT")
        .build());
    
    // Content moderator
    users.add(User.withUsername("moderator")
        .password(encoder.encode("mod789"))
        .authorities("ROLE_MODERATOR", "FLAG_CONTENT", "REVIEW_REPORTS")
        .build());
    
    return new InMemoryUserDetailsManager(users);
}
```

**Authorization rules:**
```java
.authorizeHttpRequests(auth -> auth
    .requestMatchers("/content/4k/**").hasAuthority("VIEW_4K_CONTENT")
    .requestMatchers("/content/hd/**").hasAuthority("VIEW_HD_CONTENT")
    .requestMatchers("/content/**").hasRole("FREE")  // All authenticated users
    .requestMatchers("/admin/**").hasRole("MODERATOR")
)
```

### Limitations

**Why not for production?**

1. **No persistence** - Users disappear on restart
2. **No CRUD operations** - Can't add/edit/delete users at runtime (without restart)
3. **Hardcoded credentials** - Passwords in source code (security risk)
4. **No scalability** - Heap memory limited
5. **No user registration** - Can't let users sign up
6. **No profile management** - Users can't change password/details

### Checkpoint Questions

**Q1: You deploy MediSecure with in-memory users for a demo. During the demo, you add a new doctor account. Why can't they log in until you restart?**

**Answer:** **InMemoryUserDetailsManager is immutable after initialization:**
1. **Bean creation time** - Users list populated during ApplicationContext startup
2. **Final Map** - Internal HashMap sealed after constructor
3. **No runtime modification** - No methods to add users dynamically
4. **Restart required** - Code change → rebuild → redeploy → new bean instance

**Workaround (not recommended):** Use `InMemoryUserDetailsManager`'s `createUser()` method, but requires keeping bean reference and violates stateless design.

**Q2: You use `.roles("ADMIN")` in the builder but `.hasAuthority("ROLE_ADMIN")` in security config. It doesn't work. Why?**

**Answer:** **Method mismatch causes silent failure:**
- `.roles("ADMIN")` → Stores as "ROLE_ADMIN" ✓
- `.hasAuthority("ROLE_ADMIN")` → Checks exact string "ROLE_ADMIN" ✓
- **Should work!** But if using `.hasRole("ADMIN")`, it checks "ROLE_ADMIN" automatically

**Common mistake:**
```java
.roles("ADMIN")  // Stores "ROLE_ADMIN"
.hasRole("ROLE_ADMIN")  // Checks "ROLE_ROLE_ADMIN" ✗
```

**Fix:** Use consistent approach:
- `.roles("ADMIN")` + `.hasRole("ADMIN")` OR
- `.authorities("ROLE_ADMIN")` + `.hasAuthority("ROLE_ADMIN")`

**Q3: Can you externalize in-memory users to application.yml to avoid hardcoding?**

**Answer:** **Yes, but still limited:**

```yaml
spring:
  security:
    user:
      name: admin
      password: secret
      roles: ADMIN
```

**Limitations:**
- Only **one user** supported in default Boot config
- Multiple users require custom bean (back to hardcoding)
- Password still in config file (encrypt with Jasypt or externalize to vault)

**Better approach:** Use database-backed UserDetailsService (next step).

---

## Step 7: Custom User Entity and Repository

### Domain-Driven User Model

**User entity for MediSecure:**

```java
package com.medisecure.model;

import jakarta.persistence.*;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.RequiredArgsConstructor;

import java.util.Collection;
import java.util.Arrays;

@Entity
@Table(name = "staff_members")
@Data
@NoArgsConstructor(force = true)
@RequiredArgsConstructor
public class StaffMember implements UserDetails {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    // Security fields
    private final String username;      // Employee ID
    private final String password;      // BCrypt encoded
    private final String role;          // ROLE_DOCTOR, ROLE_NURSE, etc.
    
    // Domain fields
    private final String fullName;
    private final String email;
    private final String department;
    private final String licenseNumber; // For medical staff
    
    // Account status
    private boolean enabled = true;
    private boolean accountNonLocked = true;
    
    // UserDetails implementation
    @Override
    public Collection<? extends GrantedAuthority> getAuthorities() {
        return Arrays.asList(new SimpleGrantedAuthority(role));
    }
    
    @Override
    public String getPassword() {
        return password;
    }
    
    @Override
    public String getUsername() {
        return username;
    }
    
    @Override
    public boolean isAccountNonExpired() {
        return true;  // Implement expiration logic if needed
    }
    
    @Override
    public boolean isAccountNonLocked() {
        return accountNonLocked;
    }
    
    @Override
    public boolean isCredentialsNonExpired() {
        return true;  // Implement password expiration if needed
    }
    
    @Override
    public boolean isEnabled() {
        return enabled;
    }
}
```

### Key Design Decisions

**1. Entity implements UserDetails directly**
- ✅ Simpler (no mapping layer needed)
- ✅ Entity can be returned from UserDetailsService
- ❌ Couples domain model to Spring Security
- ❌ Exposes security methods in business layer

**Alternative:** Adapter pattern (separate SecurityUser wrapper)

**2. Single role per user (simplified)**
```java
private final String role;  // "ROLE_DOCTOR"
```
For multiple roles, use:
```java
@ElementCollection(fetch = FetchType.EAGER)
private Set<String> roles;
```

**3. Account status fields**
- `enabled` - User account active?
- `accountNonLocked` - Admin locked account?
- Can add: `accountExpiryDate`, `passwordExpiryDate`

### Spring Data Repository

```java
package com.medisecure.repository;

import com.medisecure.model.StaffMember;
import org.springframework.data.jpa.repository.JpaRepository;

public interface StaffRepository extends JpaRepository<StaffMember, Long> {
    
    // Custom finder method for authentication
    StaffMember findByUsername(String username);
    
    // Additional business queries
    List<StaffMember> findByDepartment(String department);
    boolean existsByEmail(String email);
}
```

**Spring Data magic:** Method name → SQL query (no implementation needed)

```sql
-- Generated SQL for findByUsername
SELECT * FROM staff_members WHERE username = ?
```

### Custom UserDetailsService Implementation

```java
package com.medisecure.security;

import com.medisecure.repository.StaffRepository;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

@Service
public class StaffUserDetailsService implements UserDetailsService {
    
    private final StaffRepository staffRepo;
    
    public StaffUserDetailsService(StaffRepository staffRepo) {
        this.staffRepo = staffRepo;
    }
    
    @Override
    public UserDetails loadUserByUsername(String username) 
            throws UsernameNotFoundException {
        
        StaffMember staff = staffRepo.findByUsername(username);
        
        if (staff == null) {
            throw new UsernameNotFoundException(
                "Staff member '" + username + "' not found"
            );
        }
        
        return staff;  // StaffMember IS-A UserDetails
    }
}
```

**Lambda alternative (functional approach):**

```java
@Bean
public UserDetailsService userDetailsService(StaffRepository staffRepo) {
    return username -> {
        StaffMember staff = staffRepo.findByUsername(username);
        if (staff != null) return staff;
        throw new UsernameNotFoundException("User not found: " + username);
    };
}
```

### Database Schema

**Generated by JPA:**

```sql
CREATE TABLE staff_members (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,  -- BCrypt hashes ~60 chars
    role VARCHAR(50) NOT NULL,
    full_name VARCHAR(100),
    email VARCHAR(100) UNIQUE,
    department VARCHAR(50),
    license_number VARCHAR(50),
    enabled BOOLEAN DEFAULT TRUE,
    account_non_locked BOOLEAN DEFAULT TRUE
);

CREATE INDEX idx_username ON staff_members(username);
```

**Schema notes:**
- `password` field: VARCHAR(255) to accommodate BCrypt
- `username` index for fast lookups during login
- UNIQUE constraints prevent duplicates

### Eager vs Lazy Loading Authorities

**Problem:** Multiple roles stored in separate table

```java
@Entity
public class User implements UserDetails {
    
    @ManyToMany(fetch = FetchType.EAGER)  // ← Important!
    @JoinTable(name = "user_roles",
        joinColumns = @JoinColumn(name = "user_id"),
        inverseJoinColumns = @JoinColumn(name = "role_id")
    )
    private Set<Role> roles;
    
    @Override
    public Collection<? extends GrantedAuthority> getAuthorities() {
        return roles.stream()
            .map(role -> new SimpleGrantedAuthority(role.getName()))
            .collect(Collectors.toList());
    }
}
```

**Critical:** Use `EAGER` fetching for roles!
- Authentication happens outside transaction
- `LAZY` loading would fail with LazyInitializationException
- Spring Security needs authorities immediately

### Checkpoint Questions

**Q1: Why does the StaffMember entity implement UserDetails instead of creating a separate SecurityUser class?**

**Answer:** **Trade-off between simplicity and separation of concerns:**

**Pros of direct implementation:**
- No mapping code needed
- Single object throughout application
- Repository returns ready-to-use UserDetails

**Cons:**
- Domain model coupled to Spring Security
- All code has access to security methods
- Harder to swap security frameworks

**When to use adapter pattern:**
```java
public class SecurityUser implements UserDetails {
    private final StaffMember staffMember;
    // Delegate methods to staffMember
}
```
Use when: Strong domain model separation needed, complex authority mapping, or multi-tenancy.

**Q2: The findByUsername() query returns null for "DR.JOHNSON" but the username is stored as "dr.johnson". What's the issue?**

**Answer:** **Case-sensitivity in database queries:**

**Problem:**
- MySQL (default): Case-insensitive (would work)
- PostgreSQL: Case-sensitive (fails)
- Oracle: Case-sensitive (fails)

**Solutions:**

1. **Normalize on save:**
```java
@PrePersist
public void normalizeUsername() {
    this.username = username.toLowerCase();
}
```

2. **Custom query:**
```java
@Query("SELECT s FROM StaffMember s WHERE LOWER(s.username) = LOWER(:username)")
StaffMember findByUsernameIgnoreCase(@Param("username") String username);
```

3. **Database collation:**
```sql
CREATE TABLE staff_members (
    username VARCHAR(50) COLLATE utf8_general_ci
);
```

**Q3: After implementing custom UserDetailsService, the auto-generated password still appears in logs. Why?**

**Answer:** **Multiple UserDetailsService beans conflict:**

**Autoconfiguration still active** when:
- Custom bean not detected (wrong package scan)
- Bean definition error (missing @Service or @Bean)
- Conditional not met

**Debug:**
```java
@SpringBootApplication
public class MediSecureApp implements CommandLineRunner {
    @Autowired
    private List<UserDetailsService> services;
    
    @Override
    public void run(String... args) {
        System.out.println("UserDetailsService beans: " + services.size());
        services.forEach(s -> System.out.println(" - " + s.getClass()));
    }
}
```

**Expected output:** Only 1 service (yours)
**If 2 found:** Autoconfiguration not overridden

---

## Step 8: User Registration Flow

### MVC Pattern for Registration

**Three components needed:**
1. **RegistrationForm** - Data Transfer Object (DTO)
2. **RegistrationController** - Handles GET (form) and POST (submission)
3. **registration.html** - Thymeleaf view

### RegistrationForm DTO

**Why separate from User entity?**
- Form has fields entity doesn't need (password confirmation)
- Validation rules different (e.g., email format)
- Entity has fields form shouldn't expose (ID, timestamps)

```java
package com.medisecure.dto;

import jakarta.validation.constraints.*;
import lombok.Data;

@Data
public class RegistrationForm {
    
    @NotBlank(message = "Username is required")
    @Size(min = 3, max = 50)
    private String username;
    
    @NotBlank(message = "Password is required")
    @Size(min = 8, message = "Password must be at least 8 characters")
    private String password;
    
    @NotBlank(message = "Password confirmation is required")
    private String confirmPassword;
    
    @NotBlank(message = "Full name is required")
    private String fullName;
    
    @Email(message = "Invalid email format")
    @NotBlank
    private String email;
    
    @NotBlank
    private String department;
    
    @NotBlank(message = "Role is required")
    private String role;  // Selected from dropdown
    
    private String licenseNumber;  // Optional for admin staff
    
    // Conversion method
    public StaffMember toStaffMember(PasswordEncoder encoder) {
        return new StaffMember(
            username,
            encoder.encode(password),  // ← Encode before saving!
            role,
            fullName,
            email,
            department,
            licenseNumber
        );
    }
}
```

### RegistrationController

```java
package com.medisecure.controller;

import com.medisecure.dto.RegistrationForm;
import com.medisecure.repository.StaffRepository;
import jakarta.validation.Valid;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.Errors;
import org.springframework.web.bind.annotation.*;

@Controller
@RequestMapping("/register")
public class RegistrationController {
    
    private final StaffRepository staffRepo;
    private final PasswordEncoder encoder;
    
    public RegistrationController(
            StaffRepository staffRepo, 
            PasswordEncoder encoder) {
        this.staffRepo = staffRepo;
        this.encoder = encoder;
    }
    
    @GetMapping
    public String showRegistrationForm(Model model) {
        model.addAttribute("registrationForm", new RegistrationForm());
        return "registration";
    }
    
    @PostMapping
    public String processRegistration(
            @Valid @ModelAttribute RegistrationForm form,
            Errors errors) {
        
        // Check for validation errors
        if (errors.hasErrors()) {
            return "registration";  // Re-display form with errors
        }
        
        // Check password confirmation
        if (!form.getPassword().equals(form.getConfirmPassword())) {
            errors.rejectValue("confirmPassword", "password.mismatch", 
                "Passwords do not match");
            return "registration";
        }
        
        // Check for duplicate username
        if (staffRepo.findByUsername(form.getUsername()) != null) {
            errors.rejectValue("username", "username.exists", 
                "Username already taken");
            return "registration";
        }
        
        // Save new user
        staffRepo.save(form.toStaffMember(encoder));
        
        return "redirect:/login?registered";  // Redirect to login with success message
    }
}
```

### Thymeleaf Registration View

```html
<!DOCTYPE html>
<html xmlns:th="http://www.thymeleaf.org">
<head>
    <title>MediSecure - Staff Registration</title>
</head>
<body>
    <h1>Staff Registration</h1>
    
    <form method="POST" th:action="@{/register}" th:object="${registrationForm}">
        
        <div>
            <label for="username">Employee ID:</label>
            <input type="text" id="username" th:field="*{username}" />
            <span th:if="${#fields.hasErrors('username')}" 
                  th:errors="*{username}">Username Error</span>
        </div>
        
        <div>
            <label for="password">Password:</label>
            <input type="password" id="password" th:field="*{password}" />
            <span th:if="${#fields.hasErrors('password')}" 
                  th:errors="*{password}">Password Error</span>
        </div>
        
        <div>
            <label for="confirmPassword">Confirm Password:</label>
            <input type="password" id="confirmPassword" th:field="*{confirmPassword}" />
            <span th:if="${#fields.hasErrors('confirmPassword')}" 
                  th:errors="*{confirmPassword}">Confirmation Error</span>
        </div>
        
        <div>
            <label for="fullName">Full Name:</label>
            <input type="text" id="fullName" th:field="*{fullName}" />
        </div>
        
        <div>
            <label for="email">Email:</label>
            <input type="email" id="email" th:field="*{email}" />
        </div>
        
        <div>
            <label for="department">Department:</label>
            <select id="department" th:field="*{department}">
                <option value="">Select Department</option>
                <option value="Emergency">Emergency</option>
                <option value="Cardiology">Cardiology</option>
                <option value="Pediatrics">Pediatrics</option>
            </select>
        </div>
        
        <div>
            <label for="role">Role:</label>
            <select id="role" th:field="*{role}">
                <option value="ROLE_DOCTOR">Doctor</option>
                <option value="ROLE_NURSE">Nurse</option>
                <option value="ROLE_ADMIN">Administrator</option>
            </select>
        </div>
        
        <button type="submit">Register</button>
    </form>
    
    <p>Already have an account? <a th:href="@{/login}">Login here</a></p>
</body>
</html>
```

### Password Encoding Critical Path

**Registration flow:**
```
1. User submits form: password = "SecurePass123"
        ↓
2. @Valid validation passes
        ↓
3. Controller calls: form.toStaffMember(encoder)
        ↓
4. Inside toStaffMember():
   encoder.encode("SecurePass123")
   → "$2a$10$xyz123...hashedValue"
        ↓
5. StaffMember created with encoded password
        ↓
6. staffRepo.save() → Database INSERT
        ↓
7. Database stores: "$2a$10$xyz123...hashedValue"
```

**Critical:** Encoding must happen before save. Never store plain text!

### View Controller Configuration

**Make /register accessible without authentication:**

```java
@Configuration
public class WebConfig implements WebMvcConfigurer {
    
    @Override
    public void addViewControllers(ViewControllerRegistry registry) {
        registry.addViewController("/").setViewName("home");
        registry.addViewController("/login");
    }
}
```

### Checkpoint Questions

**Q1: Why create a separate RegistrationForm class instead of binding directly to StaffMember entity?**

**Answer:** **DTOs provide validation, security, and flexibility:**

**Problems with direct entity binding:**
1. **Security risk** - User could submit malicious `id` field to overwrite existing users
2. **Validation mismatch** - Entity has database constraints, form has UI constraints
3. **Extra fields** - Form needs `confirmPassword`, entity doesn't
4. **Missing fields** - Entity has timestamps, relations not in form
5. **Password encoding** - Entity shouldn't know about PasswordEncoder

**DTO benefits:**
- Only expose fields needed for form
- Validation specific to registration context
- Transformation logic isolated in `toStaffMember()`
- Entity remains clean domain model

**Q2: A user registers with username "dr.johnson". Registration succeeds but they can't log in. Debug this.**

**Answer:** **Password encoding mismatch:**

**Possible causes:**

1. **No encoder injected:**
```java
// Wrong - password stored as plain text
staffRepo.save(new StaffMember(username, password, ...));
```

2. **Encoder bean missing:**
```java
// SecurityConfig missing:
@Bean
public PasswordEncoder passwordEncoder() {
    return new BCryptPasswordEncoder();
}
```

3. **Using different encoder:**
```java
// Registered with BCrypt
encoder.encode(password);  // → $2a$10$...

// Login configured with NoOp
@Bean
public PasswordEncoder passwordEncoder() {
    return NoOpPasswordEncoder.getInstance();  // ← Wrong encoder!
}
```

**Verification query:**
```sql
SELECT password FROM staff_members WHERE username = 'dr.johnson';
-- Should start with "$2a$10$" (BCrypt format)
-- If plain text visible = encoding failed
```

**Q3: 100 users try to register simultaneously with username "admin". How many succeed?**

**Answer:** **Depends on database isolation and timing:**

**Without UNIQUE constraint:**
- All 100 succeed (data integrity violation!)

**With UNIQUE constraint (proper setup):**
```sql
username VARCHAR(50) UNIQUE NOT NULL
```

**Race condition:**
1. Request 1 checks: `findByUsername("admin")` → null ✓
2. Request 2 checks: `findByUsername("admin")` → null ✓ (before #1 commits)
3. Request 1 saves → SUCCESS
4. Request 2 saves → `DataIntegrityViolationException`

**Only 1 succeeds.** Others get exception.

**Better approach - proper handling:**
```java
try {
    staffRepo.save(form.toStaffMember(encoder));
} catch (DataIntegrityViolationException ex) {
    errors.rejectValue("username", "username.exists", 
        "Username already taken");
    return "registration";
}
```

---

## Step 9: Web Request Security Configuration

### SecurityFilterChain: The Authorization Blueprint

**Define which URLs require which authorities:**

```java
@Configuration
@EnableWebSecurity
public class SecurityConfig {
    
    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
        return http
            .authorizeHttpRequests(auth -> auth
                // Public endpoints (no authentication)
                .requestMatchers("/", "/home", "/about").permitAll()
                .requestMatchers("/register").permitAll()
                .requestMatchers("/css/**", "/js/**", "/images/**").permitAll()
                
                // Role-based access
                .requestMatchers("/patients/**").hasRole("DOCTOR")
                .requestMatchers("/prescriptions/**").hasRole("DOCTOR")
                .requestMatchers("/admin/**").hasRole("ADMIN")
                
                // All other requests require authentication
                .anyRequest().authenticated()
            )
            .formLogin(Customizer.withDefaults())
            .build();
    }
}
```

### Request Matcher Types

**1. Ant Patterns (String matching):**
```java
.requestMatchers("/patients/**")       // /patients/123, /patients/list
.requestMatchers("/api/*/records")     // /api/doctor/records, /api/nurse/records
.requestMatchers("/files/*.pdf")       // /files/report.pdf, not /files/x/y.pdf
```

**Wildcards:**
- `?` - Single character
- `*` - Zero or more characters (within one path segment)
- `**` - Zero or more path segments

**2. HTTP Method-specific:**
```java
.requestMatchers(HttpMethod.POST, "/patients").hasRole("DOCTOR")
.requestMatchers(HttpMethod.GET, "/patients").hasAnyRole("DOCTOR", "NURSE")
.requestMatchers(HttpMethod.DELETE, "/patients/**").hasRole("ADMIN")
```

**3. MVC Matchers (Spring MVC aware):**
```java
.mvcMatchers("/patients").hasRole("DOCTOR")
// Matches: /patients, /patients/, /patients.html (Spring MVC semantics)
```

### Authorization Methods

| Method | Checks | Example |
|--------|--------|---------|
| **permitAll()** | No restriction | Public pages |
| **denyAll()** | Always denies | Disabled features |
| **authenticated()** | Any authenticated user | Generic logged-in content |
| **hasRole("DOCTOR")** | Specific role | ROLE_DOCTOR authority |
| **hasAnyRole("DOCTOR", "NURSE")** | One of multiple roles | Multiple authorized roles |
| **hasAuthority("READ_PATIENTS")** | Specific authority | Fine-grained permission |
| **hasAnyAuthority(...)** | One of authorities | Multiple permissions |
| **access(SpEL)** | Custom expression | Complex rules |

### Rule Precedence: Order Matters!

**Wrong order (broken):**
```java
.authorizeHttpRequests(auth -> auth
    .anyRequest().authenticated()        // ← This matches EVERYTHING
    .requestMatchers("/admin/**").hasRole("ADMIN")  // ← NEVER CHECKED
)
```

**Correct order (specific → general):**
```java
.authorizeHttpRequests(auth -> auth
    .requestMatchers("/admin/**").hasRole("ADMIN")   // Most specific first
    .requestMatchers("/api/**").hasRole("DOCTOR")
    .requestMatchers("/public/**").permitAll()
    .anyRequest().authenticated()                    // Catch-all last
)
```

**Rule:** First matching rule wins. Subsequent rules ignored for that request.

### SpEL Expressions for Complex Rules

**Time-based access:**
```java
.requestMatchers("/admin/reports").access(
    new WebExpressionAuthorizationManager(
        "hasRole('ADMIN') and " +
        "T(java.time.LocalTime).now().hour >= 9 and " +
        "T(java.time.LocalTime).now().hour <= 17"
    )
)
```

**IP-based restrictions:**
```java
.access("hasRole('ADMIN') and hasIpAddress('192.168.1.0/24')")
```

**Custom security expressions:**
```java
.access("@securityService.canAccessPatient(authentication, #patientId)")
```

### MediSecure Example: Comprehensive Rules

```java
@Bean
public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
    return http
        .authorizeHttpRequests(auth -> auth
            // Public pages
            .requestMatchers("/", "/home", "/about", "/contact").permitAll()
            .requestMatchers("/register").permitAll()
            .requestMatchers("/error").permitAll()
            
            // Static resources
            .requestMatchers("/css/**", "/js/**", "/images/**").permitAll()
            
            // Patient records (doctors and nurses read, only doctors write)
            .requestMatchers(HttpMethod.GET, "/patients/**")
                .hasAnyRole("DOCTOR", "NURSE")
            .requestMatchers(HttpMethod.POST, "/patients/**")
                .hasRole("DOCTOR")
            .requestMatchers(HttpMethod.PUT, "/patients/**")
                .hasRole("DOCTOR")
            
            // Prescriptions (doctors only)
            .requestMatchers("/prescriptions/**").hasRole("DOCTOR")
            
            // Lab results (lab technicians)
            .requestMatchers("/lab/**").hasRole("LAB_TECH")
            
            // Administrative functions
            .requestMatchers("/admin/**").hasRole("ADMIN")
            
            // API endpoints (require specific authorities)
            .requestMatchers("/api/records/create")
                .hasAuthority("WRITE_MEDICAL_RECORDS")
            
            // Everything else requires authentication
            .anyRequest().authenticated()
        )
        .formLogin(form -> form
            .loginPage("/login").permitAll()
            .defaultSuccessUrl("/dashboard")
        )
        .logout(logout -> logout
            .logoutSuccessUrl("/").permitAll()
        )
        .build();
}
```

### Understanding the Filter Chain

**Request flow:**
```
HTTP Request: GET /patients/12345
    ↓
SecurityFilterChain
    ↓
1. SecurityContextPersistenceFilter
   - Load user from session (if exists)
    ↓
2. UsernamePasswordAuthenticationFilter
   - Skip (not a login request)
    ↓
3. AnonymousAuthenticationFilter
   - Create anonymous user if none authenticated
    ↓
4. FilterSecurityInterceptor
   - Check: Does "/patients/**" matcher apply? YES
   - Check: Does user have ROLE_DOCTOR or ROLE_NURSE? 
   - YES → Proceed to controller
   - NO → AccessDeniedException → Redirect to login
    ↓
Controller method executes
    ↓
HTTP Response
```

### Checkpoint Questions

**Q1: Your config has `.requestMatchers("/admin/**").hasRole("ADMIN")` but you pass "ROLE_ADMIN" in authorities. Does it work?**

**Answer:** **YES - hasRole() adds ROLE_ prefix automatically:**

**Under the hood:**
```java
// Your code:
.hasRole("ADMIN")

// Spring Security converts to:
.hasAuthority("ROLE_ADMIN")
```

**Authority stored:** `"ROLE_ADMIN"`
**hasRole("ADMIN") checks:** `"ROLE_ADMIN"` ← Match! ✓

**Common mistake:**
```java
.hasRole("ROLE_ADMIN")  // ← Checks for "ROLE_ROLE_ADMIN"! ✗
```

**Q2: Config rules in this order. What happens when accessing /api/public?**
```java
.requestMatchers("/api/**").hasRole("DOCTOR")
.requestMatchers("/api/public").permitAll()
```

**Answer:** **First rule matches, second rule ignored:**

**Request:** GET /api/public
1. Check rule 1: `/api/**` matches `/api/public` → Require ROLE_DOCTOR
2. Rule 2 never evaluated (already matched)
3. Unauthenticated user → Redirect to login

**Fix:** Swap order (specific before general):
```java
.requestMatchers("/api/public").permitAll()
.requestMatchers("/api/**").hasRole("DOCTOR")
```

**Q3: A nurse tries to POST to /patients/create. What happens in the security filter chain?**

**Answer:** **Authorization denied at FilterSecurityInterceptor:**

**Flow:**
1. **Request received:** POST /patients/create
2. **Authentication loaded:** User = nurse.smith, Authorities = [ROLE_NURSE]
3. **Matcher evaluation:**
   - Public matchers? No
   - GET /patients/**? No (wrong method)
   - POST /patients/**? YES → Requires ROLE_DOCTOR
4. **Authority check:** 
   - User has: ROLE_NURSE
   - Required: ROLE_DOCTOR
   - Match? NO
5. **AccessDeniedException thrown**
6. **ExceptionTranslationFilter catches**
7. **Response:** HTTP 403 Forbidden (or redirect to access denied page)

**Controller never reached.** Security enforced at filter level, before Spring MVC.

---

## Step 10: Custom Login and OAuth2/OIDC

### Custom Login Page Configuration

**Default login page is functional but generic. Replace it:**

```java
@Bean
public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
    return http
        .authorizeHttpRequests(auth -> auth
            .requestMatchers("/login", "/register").permitAll()
            .anyRequest().authenticated()
        )
        .formLogin(form -> form
            .loginPage("/login")                    // Custom login page URL
            .loginProcessingUrl("/authenticate")    // Where form submits to
            .usernameParameter("employeeId")        // Form field name (default: username)
            .passwordParameter("pwd")               // Form field name (default: password)
            .defaultSuccessUrl("/dashboard", true)  // Redirect after login
            .failureUrl("/login?error=true")        // Redirect on failure
        )
        .build();
}
```

### Login View Controller

```java
@Configuration
public class WebConfig implements WebMvcConfigurer {
    @Override
    public void addViewControllers(ViewControllerRegistry registry) {
        registry.addViewController("/login");
    }
}
```

### Custom Login Template

```html
<!DOCTYPE html>
<html xmlns:th="http://www.thymeleaf.org">
<head>
    <title>MediSecure Login</title>
</head>
<body>
    <h1>Staff Login</h1>
    
    <!-- Error message -->
    <div th:if="${param.error}">
        <p style="color: red;">Invalid credentials. Please try again.</p>
    </div>
    
    <!-- Success message after registration -->
    <div th:if="${param.registered}">
        <p style="color: green;">Registration successful! Please log in.</p>
    </div>
    
    <!-- Logout message -->
    <div th:if="${param.logout}">
        <p>You have been logged out.</p>
    </div>
    
    <form method="POST" th:action="@{/authenticate}">
        <div>
            <label for="employeeId">Employee ID:</label>
            <input type="text" 
                   id="employeeId" 
                   name="employeeId" 
                   required 
                   autofocus />
        </div>
        
        <div>
            <label for="pwd">Password:</label>
            <input type="password" 
                   id="pwd" 
                   name="pwd" 
                   required />
        </div>
        
        <div>
            <button type="submit">Login</button>
        </div>
    </form>
    
    <p>New staff member? <a th:href="@{/register}">Register here</a></p>
</body>
</html>
```

**Critical:** Field names must match `usernameParameter()` and `passwordParameter()`.

### Logout Configuration

```java
.logout(logout -> logout
    .logoutUrl("/logout")                // URL to trigger logout
    .logoutSuccessUrl("/login?logout")   // Redirect after logout
    .invalidateHttpSession(true)         // Clear session
    .deleteCookies("JSESSIONID")         // Remove cookies
    .clearAuthentication(true)           // Clear SecurityContext
)
```

**Logout button:**
```html
<form method="POST" th:action="@{/logout}">
    <button type="submit">Logout</button>
</form>
```

### OAuth2/OIDC: Third-Party Authentication

**Why OAuth2 for authentication?**
- Users don't create yet another password
- Leverage existing trusted identity providers
- Social login convenience
- Enterprise SSO integration

### OAuth2 Authorization Code Flow

```
1. User clicks "Sign in with Google"
    ↓
2. Redirect to Google's authorization page
   URL: https://accounts.google.com/o/oauth2/auth
   Parameters: client_id, redirect_uri, scope
    ↓
3. User logs into Google (if not already)
    ↓
4. User grants consent for your app to access profile
    ↓
5. Google redirects back to your app with authorization code
   URL: http://yourapp.com/login/oauth2/code/google?code=AUTH_CODE
    ↓
6. Your app exchanges code for access token
   (Spring Security handles this automatically)
    ↓
7. Your app uses token to fetch user info from Google
    ↓
8. User authenticated in your app
```

### OAuth2 Configuration

**Add dependency:**
```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-oauth2-client</artifactId>
</dependency>
```

**application.yml:**
```yaml
spring:
  security:
    oauth2:
      client:
        registration:
          google:
            client-id: ${GOOGLE_CLIENT_ID}
            client-secret: ${GOOGLE_CLIENT_SECRET}
            scope:
              - email
              - profile
          
          facebook:
            client-id: ${FACEBOOK_CLIENT_ID}
            client-secret: ${FACEBOOK_CLIENT_SECRET}
            scope:
              - email
              - public_profile
```

**Obtaining credentials:**
- **Google:** https://console.developers.google.com
- **Facebook:** https://developers.facebook.com
- **GitHub:** https://github.com/settings/developers

### Security Configuration with OAuth2

```java
@Bean
public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
    return http
        .authorizeHttpRequests(auth -> auth
            .requestMatchers("/", "/login", "/oauth2/**").permitAll()
            .anyRequest().authenticated()
        )
        .formLogin(form -> form
            .loginPage("/login")
        )
        .oauth2Login(oauth2 -> oauth2
            .loginPage("/login")  // Use same login page
            .defaultSuccessUrl("/dashboard")
        )
        .build();
}
```

### Login Page with OAuth2 Links

```html
<!-- Traditional login form -->
<form method="POST" th:action="@{/authenticate}">
    <!-- ... form fields ... -->
    <button type="submit">Login</button>
</form>

<hr>

<!-- OAuth2 login options -->
<p>Or sign in with:</p>
<div>
    <a th:href="@{/oauth2/authorization/google}">
        <button type="button">Sign in with Google</button>
    </a>
    
    <a th:href="@{/oauth2/authorization/facebook}">
        <button type="button">Sign in with Facebook</button>
    </a>
</div>
```

**Magic URL:** `/oauth2/authorization/{registrationId}`
- Spring Security intercepts this URL
- Initiates OAuth2 flow automatically
- No controller needed!

### Custom OAuth2 User Service

**Problem:** OAuth2 user not in your database. How to create account automatically?

```java
@Service
public class CustomOAuth2UserService 
        extends DefaultOAuth2UserService {
    
    @Autowired
    private StaffRepository staffRepo;
    
    @Override
    public OAuth2User loadUser(OAuth2UserRequest userRequest) 
            throws OAuth2AuthenticationException {
        
        // Load user from OAuth2 provider (Google, Facebook, etc.)
        OAuth2User oauth2User = super.loadUser(userRequest);
        
        String email = oauth2User.getAttribute("email");
        String name = oauth2User.getAttribute("name");
        
        // Check if user exists in database
        StaffMember staff = staffRepo.findByEmail(email);
        
        if (staff == null) {
            // Auto-register new user
            staff = new StaffMember(
                email,                          // username = email
                "{oauth2}",                     // no password needed
                "ROLE_USER",                    // default role
                name,
                email,
                "General",                      // default department
                null
            );
            staffRepo.save(staff);
        }
        
        // Return OAuth2User (Spring Security manages session)
        return oauth2User;
    }
}
```

**Wire it in SecurityConfig:**
```java
.oauth2Login(oauth2 -> oauth2
    .userInfoEndpoint(userInfo -> userInfo
        .userService(customOAuth2UserService)
    )
)
```

### Checkpoint Questions

**Q1: You configure `loginProcessingUrl("/authenticate")` but form posts to `/login`. What happens?**

**Answer:** **Form bypasses Spring Security authentication:**

**Flow:**
1. Form submits to `/login` (not `/authenticate`)
2. Spring Security filters don't intercept `/login` POST
3. Request hits your controller or 404 (no mapping)
4. Authentication never occurs

**Fix:** Match form action with configuration:
```html
<form method="POST" th:action="@{/authenticate}">
```
OR
```java
.loginProcessingUrl("/login")  // Use default
```

**Q2: OAuth2 login works, but user loses session on server restart. Why?**

**Answer:** **Default session storage is in-memory:**

**Problem:**
- HTTP session stored in JVM heap
- Server restart = heap cleared = sessions lost
- Users must re-authenticate

**Solutions:**

1. **Spring Session with Redis:**
```xml
<dependency>
    <groupId>org.springframework.session</groupId>
    <artifactId>spring-session-data-redis</artifactId>
</dependency>
```

2. **Spring Session with JDBC:**
```xml
<dependency>
    <groupId>org.springframework.session</groupId>
    <artifactId>spring-session-jdbc</artifactId>
</dependency>
```

3. **Stateless JWT tokens** (for APIs)

**Q3: A doctor logs in with Google. How do you enforce that they must have ROLE_DOCTOR in your system?**

**Answer:** **Separate OAuth2 identity from application authorization:**

**Two-phase approach:**

1. **OAuth2 login (authentication):**
   - User authenticates with Google
   - Auto-created with ROLE_USER (temporary)

2. **Admin approval (authorization):**
   - Admin reviews new OAuth2 registrations
   - Manually updates role: `ROLE_USER` → `ROLE_DOCTOR`
   - Until approved, user sees "Pending approval" page

**Implementation:**
```java
@GetMapping("/dashboard")
public String dashboard(@AuthenticationPrincipal OAuth2User oauth2User) {
    String email = oauth2User.getAttribute("email");
    StaffMember staff = staffRepo.findByEmail(email);
    
    if (staff.getRole().equals("ROLE_USER")) {
        return "pending-approval";  // Not yet authorized
    }
    
    return "dashboard";  // Full access
}
```

---

## Step 11: CSRF Protection and Method Security

### Cross-Site Request Forgery (CSRF) Attack

**Attack scenario:**
```
1. User logs into MediSecure.com (legitimate site)
   Browser stores session cookie
    ↓
2. User visits Evil.com (attacker's site)
    ↓
3. Evil.com contains hidden form:
   <form action="https://medisecure.com/patients/delete/12345" 
         method="POST" id="evil">
   </form>
   <script>document.getElementById('evil').submit();</script>
    ↓
4. Form auto-submits in user's browser
   Browser automatically includes MediSecure session cookie
    ↓
5. MediSecure receives authenticated request
   Thinks it's legitimate from the logged-in doctor
    ↓
6. Patient record 12345 deleted!
```

**Victim never knew the request was made.**

### CSRF Token Defense

**How it works:**
```
1. Server generates unique token per session
   Token: "a1b2c3d4-e5f6-7890-abcd-ef1234567890"
    ↓
2. Token embedded in every form
   <input type="hidden" name="_csrf" value="a1b2c3d4...">
    ↓
3. Form submitted with token
    ↓
4. Server validates: 
   - Token in form matches token in session? ✓
   - Request allowed
   
   - Token missing or wrong? ✗
   - Request rejected (403 Forbidden)
```

**Evil.com cannot get the token** because it's:
- Different origin (CORS blocks it)
- Unique per session
- Never exposed via cookie (only in HTML)

### Spring Security CSRF Configuration

**CSRF enabled by default in Spring Security!**

```java
@Bean
public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
    return http
        .csrf(Customizer.withDefaults())  // Enabled by default
        // Or explicitly disable (NOT RECOMMENDED):
        // .csrf(csrf -> csrf.disable())
        .build();
}
```

### Thymeleaf Automatic Token Inclusion

**Thymeleaf automatically adds CSRF token when form has `th:action`:**

```html
<!-- Your code -->
<form method="POST" th:action="@{/patients/create}">
    <input type="text" name="patientName" />
    <button type="submit">Create</button>
</form>

<!-- Rendered HTML -->
<form method="POST" action="/patients/create">
    <input type="text" name="patientName" />
    <input type="hidden" name="_csrf" value="a1b2c3d4-e5f6-7890..." />
    <button type="submit">Create</button>
</form>
```

**No manual work required!**

### Manual CSRF Token (if needed)

```html
<form method="POST" action="/patients/create">
    <input type="hidden" 
           name="${_csrf.parameterName}" 
           value="${_csrf.token}" />
    <!-- form fields -->
</form>
```

### CSRF and REST APIs

**Problem:** Stateless APIs don't use sessions/cookies.

**Solution:** Disable CSRF for API endpoints:

```java
@Bean
public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
    return http
        .csrf(csrf -> csrf
            .ignoringRequestMatchers("/api/**")  // Disable for API
        )
        .build();
}
```

**Alternative:** Use JWT tokens (bearer authentication) which are immune to CSRF.

### Method-Level Security

**Why method security?**
- URL security can be bypassed (internal calls, scheduled jobs)
- Business logic layer needs protection
- Multiple controllers call same service method

### Enable Method Security

```java
@Configuration
@EnableMethodSecurity  // Spring Security 6+
public class SecurityConfig {
    // ... SecurityFilterChain bean
}
```

**Old way (deprecated):**
```java
@EnableGlobalMethodSecurity(prePostEnabled = true)  // Before Spring Security 6
```

### @PreAuthorize: Before Method Execution

**Guard method execution:**

```java
@Service
public class PatientService {
    
    @PreAuthorize("hasRole('DOCTOR')")
    public void deletePatient(Long patientId) {
        patientRepo.deleteById(patientId);
    }
    
    @PreAuthorize("hasAnyRole('DOCTOR', 'NURSE')")
    public Patient getPatient(Long patientId) {
        return patientRepo.findById(patientId)
            .orElseThrow(() -> new PatientNotFoundException(patientId));
    }
    
    @PreAuthorize("hasAuthority('PRESCRIBE_MEDICATION')")
    public void prescribeMedication(Long patientId, Medication med) {
        // ... prescription logic
    }
}
```

**If expression evaluates to `false`:**
- Method not invoked
- `AccessDeniedException` thrown
- Can be caught or let bubble to global exception handler

### @PostAuthorize: After Method Execution

**Check return value:**

```java
@PostAuthorize("returnObject.doctor.username == authentication.name")
public Patient getPatient(Long patientId) {
    return patientRepo.findById(patientId).orElseThrow();
}
```

**Flow:**
1. Method executes (patient loaded)
2. Spring Security evaluates expression
3. Check: Does returned patient belong to authenticated doctor?
4. YES → Return patient to caller
5. NO → Throw AccessDeniedException

**Use case:** Data-level authorization (user owns the resource).

### SpEL in Security Annotations

**Available variables:**
- `authentication` - Current Authentication object
- `principal` - Current user (authentication.principal)
- `returnObject` - Method return value (@PostAuthorize only)
- `#paramName` - Method parameter by name

**Examples:**

```java
@PreAuthorize("#patientId == principal.assignedPatientId")
public void treatPatient(Long patientId) { }

@PreAuthorize("@patientSecurity.canAccess(authentication, #patientId)")
public Patient getPatient(Long patientId) { }

@PostAuthorize("hasRole('ADMIN') or returnObject.username == principal.username")
public User getUserProfile(Long userId) { }
```

### Custom Security Service

```java
@Service("patientSecurity")
public class PatientSecurityService {
    
    @Autowired
    private PatientRepository patientRepo;
    
    public boolean canAccess(Authentication auth, Long patientId) {
        String username = auth.getName();
        Patient patient = patientRepo.findById(patientId).orElse(null);
        
        if (patient == null) return false;
        
        // Check if doctor is assigned to this patient
        return patient.getAssignedDoctor().getUsername().equals(username);
    }
}
```

**Use in @PreAuthorize:**
```java
@PreAuthorize("@patientSecurity.canAccess(authentication, #patientId)")
public void updatePatient(Long patientId, Patient updates) { }
```

### Method Security vs URL Security

| Aspect | URL Security | Method Security |
|--------|-------------|-----------------|
| **Layer** | Filter (before controller) | AOP (around method) |
| **Scope** | HTTP requests only | Any method call |
| **Granularity** | Endpoint-level | Method-level |
| **Parameters** | URL patterns | Method arguments |
| **Best for** | Coarse-grained web auth | Fine-grained business logic |

**Best practice:** Use both!
- URL security: First line of defense
- Method security: Defense in depth

### Checkpoint Questions

**Q1: Your app has CSRF enabled. An AJAX POST request fails with 403. What's missing?**

**Answer:** **CSRF token not included in AJAX headers:**

**Problem:**
```javascript
// Missing CSRF token
fetch('/api/patients', {
    method: 'POST',
    body: JSON.stringify(patientData)
});
```

**Solution 1: Include token in header:**
```javascript
const token = document.querySelector('meta[name="_csrf"]').content;
const header = document.querySelector('meta[name="_csrf_header"]').content;

fetch('/api/patients', {
    method: 'POST',
    headers: {
        [header]: token,
        'Content-Type': 'application/json'
    },
    body: JSON.stringify(patientData)
});
```

**Solution 2: Add meta tags to HTML:**
```html
<meta name="_csrf" th:content="${_csrf.token}"/>
<meta name="_csrf_header" th:content="${_csrf.headerName}"/>
```

**Q2: A scheduled job calls `patientService.deletePatient()` which has `@PreAuthorize("hasRole('ADMIN')")`. The job fails. Why?**

**Answer:** **No authentication context in scheduled threads:**

**Problem:**
```java
@Scheduled(cron = "0 0 2 * * ?")  // 2 AM daily
public void cleanupExpiredRecords() {
    patientService.deleteExpiredPatients();  // ← No user authenticated!
}
```

**Scheduled tasks run in background threads with no SecurityContext.**

**Solutions:**

1. **Bypass method security for system tasks:**
```java
@PreAuthorize("hasRole('ADMIN') or hasRole('SYSTEM')")
```

2. **Set system authentication:**
```java
@Scheduled(cron = "0 0 2 * * ?")
public void cleanupExpiredRecords() {
    Authentication auth = new UsernamePasswordAuthenticationToken(
        "system", null, List.of(new SimpleGrantedAuthority("ROLE_SYSTEM"))
    );
    SecurityContextHolder.getContext().setAuthentication(auth);
    
    try {
        patientService.deleteExpiredPatients();
    } finally {
        SecurityContextHolder.clearContext();
    }
}
```

3. **Separate internal methods:**
```java
@Service
public class PatientService {
    
    // External (secured)
    @PreAuthorize("hasRole('ADMIN')")
    public void deleteExpiredPatients() {
        deleteExpiredPatientsInternal();
    }
    
    // Internal (no security)
    void deleteExpiredPatientsInternal() {
        // ... actual logic
    }
}
```

**Q3: Both URL security and method security require `ROLE_DOCTOR`. Which executes first?**

**Answer:** **URL security (filter) → Method security (AOP):**

**Request flow:**
```
HTTP POST /patients/create
    ↓
1. SecurityFilterChain (URL security)
   - Check: .requestMatchers("/patients/**").hasRole("DOCTOR")
   - User has ROLE_NURSE
   - Result: AccessDeniedException → 403 response
   - STOP HERE (controller never reached)

[If passed URL security:]
    ↓
2. Controller method invoked
    ↓
3. Method Security AOP (method security)
   - Check: @PreAuthorize("hasRole('DOCTOR')")
   - Evaluate expression
   - Result: Allow or deny
    ↓
4. Actual method body executes
```

**URL security is outer layer, method security is inner layer.**

---

## Contextual Lab: MediSecure EHR System

### Project Overview

**MediSecure** - Electronic Health Records system for hospital staff with role-based access control.

**Roles:**
- **ROLE_DOCTOR** - View/edit patient records, prescribe medications
- **ROLE_NURSE** - View patient records, update vitals
- **ROLE_LAB_TECH** - Access lab results, upload reports
- **ROLE_ADMIN** - User management, system configuration

### VS Code Setup from Scratch

**Prerequisites:**
- Java 21 JDK installed
- VS Code with extensions:
  - Extension Pack for Java (Microsoft)
  - Spring Boot Extension Pack (VMware)
  - Lombok Annotations Support

**Step 1: Create Project Structure**

Open terminal in VS Code (Ctrl+`):

```powershell
# Create project directory
mkdir medisecure
cd medisecure

# Create Maven project structure
mkdir -p src/main/java/com/medisecure
mkdir -p src/main/resources/templates
mkdir -p src/main/resources/static/css
mkdir -p src/test/java/com/medisecure
```

**Step 2: Create pom.xml**

Create `pom.xml` in root with Spring Boot 3.3.0, Spring Security, Spring Data JPA, Thymeleaf, H2 database, Lombok, and validation dependencies.

**Step 3: Application Configuration**

Create `src/main/resources/application.yml` with H2 in-memory database, JPA configuration, and Thymeleaf settings.

**Step 4: Main Application Class**

Create `MediSecureApplication.java` with `@SpringBootApplication` annotation.

**Step 5-13: Complete Implementation**

Full implementation includes:
- StaffMember entity (UserDetails implementation)
- Patient entity with doctor relationships
- Repositories (StaffRepository, PatientRepository)
- SecurityConfig with role-based rules
- StaffUserDetailsService
- Controllers (Home, Registration, Patient)
- RegistrationForm DTO
- Thymeleaf templates (home, login, registration, dashboard)

**Running:**
```powershell
mvn spring-boot:run
```

Access at http://localhost:8080/

---

## Internal View: Under the Hood with Mermaid Diagram

### Complete Authentication & Authorization Flow

```mermaid
sequenceDiagram
    participant Browser
    participant SecurityFilter as Security Filter Chain
    participant AuthFilter as UsernamePasswordAuthenticationFilter
    participant AuthManager as AuthenticationManager
    participant UserService as UserDetailsService
    participant DB as Database
    participant PasswordEnc as PasswordEncoder
    participant SecurityContext as SecurityContextHolder
    participant Controller
    participant MethodSec as Method Security AOP
    participant Service

    Note over Browser,Service: 1. Initial Request (Unauthenticated)
    Browser->>SecurityFilter: GET /patients
    SecurityFilter->>SecurityFilter: Check authentication
    SecurityFilter-->>Browser: Redirect to /login (302)

    Note over Browser,Service: 2. Login Form Display
    Browser->>SecurityFilter: GET /login
    SecurityFilter->>Controller: Forward request
    Controller-->>Browser: login.html with CSRF token

    Note over Browser,Service: 3. Login Submission
    Browser->>AuthFilter: POST /login<br/>(username, password, _csrf)
    AuthFilter->>AuthFilter: Validate CSRF token
    AuthFilter->>AuthManager: authenticate()
    
    Note over AuthManager,DB: 4. User Loading
    AuthManager->>UserService: loadUserByUsername("dr.johnson")
    UserService->>DB: SELECT * FROM staff_members<br/>WHERE username = ?
    DB-->>UserService: StaffMember(username, password, ROLE_DOCTOR)
    UserService-->>AuthManager: UserDetails object

    Note over AuthManager,PasswordEnc: 5. Password Verification
    AuthManager->>PasswordEnc: matches(rawPassword, encodedPassword)
    PasswordEnc->>PasswordEnc: BCrypt.checkpw()<br/>(Hash input + compare)
    PasswordEnc-->>AuthManager: true/false

    alt Password Valid
        Note over AuthManager,SecurityContext: 6. Authentication Success
        AuthManager->>SecurityContext: setAuthentication(authObject)
        SecurityContext->>SecurityContext: Store in ThreadLocal
        AuthFilter->>Browser: Redirect to /dashboard (302)
        Browser->>SecurityFilter: GET /dashboard
        
        Note over SecurityFilter,SecurityContext: 7. Load from Session
        SecurityFilter->>SecurityContext: getAuthentication()
        SecurityContext-->>SecurityFilter: Authentication(dr.johnson, ROLE_DOCTOR)
        SecurityFilter->>SecurityFilter: Check authorization:<br/>authenticated() ✓
        SecurityFilter->>Controller: Forward request
        Controller-->>Browser: dashboard.html (Welcome Dr. Johnson)
    else Password Invalid
        AuthManager-->>Browser: Redirect /login?error
    end

    Note over Browser,Service: 8. Protected Resource Request
    Browser->>SecurityFilter: GET /patients/123
    SecurityFilter->>SecurityContext: getAuthentication()
    SecurityContext-->>SecurityFilter: Authentication(dr.johnson, ROLE_DOCTOR)
    
    Note over SecurityFilter: 9. URL Authorization
    SecurityFilter->>SecurityFilter: Check rule:<br/>/patients/** requires<br/>ROLE_DOCTOR or ROLE_NURSE
    SecurityFilter->>SecurityFilter: User has ROLE_DOCTOR ✓
    
    SecurityFilter->>Controller: Forward to handler
    Controller->>Controller: @AuthenticationPrincipal injection
    
    Note over Controller,Service: 10. Method Security Check
    Controller->>Service: updatePatient(123, data)
    Service->>MethodSec: @PreAuthorize("hasRole('DOCTOR')")
    MethodSec->>SecurityContext: getAuthentication()
    SecurityContext-->>MethodSec: Authentication(ROLE_DOCTOR)
    MethodSec->>MethodSec: Evaluate SpEL: hasRole('DOCTOR') ✓
    MethodSec->>Service: Proceed to method body
    
    Service->>DB: UPDATE patients SET ...
    DB-->>Service: Success
    Service-->>Controller: Patient updated
    Controller-->>Browser: Redirect /patients

    Note over Browser,Service: 11. Logout Flow
    Browser->>SecurityFilter: POST /logout (with CSRF)
    SecurityFilter->>SecurityFilter: Validate CSRF token
    SecurityFilter->>SecurityContext: clearContext()
    SecurityFilter->>SecurityFilter: Invalidate HTTP session
    SecurityFilter->>SecurityFilter: Delete JSESSIONID cookie
    SecurityFilter-->>Browser: Redirect to / (302)

    Note over Browser,Service: Application Context During Request
    Note over SecurityContext: ThreadLocal Storage:<br/>- Authentication object<br/>- Principal (StaffMember)<br/>- Authorities (ROLE_DOCTOR)<br/>- Cleared after response
```

### Key Components Explained

**1. Security Filter Chain (15+ Filters)**
- Intercepts every HTTP request
- Ordered execution: authentication → authorization → CSRF → etc.
- First line of defense

**2. UsernamePasswordAuthenticationFilter**
- Listens on POST /login
- Extracts username/password from form
- Delegates to AuthenticationManager

**3. AuthenticationManager**
- Coordinates authentication process
- Delegates to AuthenticationProvider (DaoAuthenticationProvider)
- Creates final Authentication object

**4. UserDetailsService**
- Your custom implementation (StaffUserDetailsService)
- Loads user from database
- Returns UserDetails (StaffMember entity)

**5. PasswordEncoder**
- BCrypt hashing
- matches() compares raw password with encoded
- Intentionally slow (defense against brute force)

**6. SecurityContextHolder**
- ThreadLocal storage (per-request isolation)
- Holds Authentication object for entire request
- Accessible via static method anywhere in code

**7. Method Security AOP**
- Intercepts @PreAuthorize/@PostAuthorize methods
- Evaluates SpEL expressions
- Throws AccessDeniedException if false

**8. Session Management**
- SecurityContext serialized to HTTP session
- Retrieved on subsequent requests (no re-authentication)
- JSESSIONID cookie tracks session

### JVM Memory Layout During Request

```
JVM Heap:
├─ ApplicationContext (Singleton)
│   ├─ SecurityFilterChain bean
│   ├─ UserDetailsService bean
│   ├─ PasswordEncoder bean
│   └─ All Controllers, Services, Repositories
│
├─ HTTP Session Storage (Per User)
│   ├─ Session ID: ABC123
│   │   └─ SecurityContext (serialized)
│   │       └─ Authentication(dr.johnson, ROLE_DOCTOR)
│   │
│   └─ Session ID: XYZ789
│       └─ SecurityContext (serialized)
│           └─ Authentication(nurse.smith, ROLE_NURSE)
│
└─ ThreadLocal Storage (Per Request Thread)
    ├─ Thread-1: SecurityContext → Authentication(dr.johnson)
    ├─ Thread-2: SecurityContext → Authentication(nurse.smith)
    └─ Thread-3: SecurityContext → null (anonymous)
```

### Request Timeline

```
0ms:   Request arrives
1ms:   SecurityContextPersistenceFilter loads from session
2ms:   Authentication available in SecurityContext
5ms:   FilterSecurityInterceptor checks authorization
10ms:  Controller method invoked
12ms:  Method security AOP intercepts
15ms:  Service method executes
50ms:  Database query completes
55ms:  Response generated
56ms:  SecurityContext saved to session
57ms:  SecurityContext cleared from ThreadLocal
58ms:  Response sent
```

---

## Socratic Drill: Senior Java Engineer Interview Checkpoints

### Question 1: Architecture & Design Decisions

**Scenario:** Your team is building a microservices-based healthcare platform. Each service (Patient Service, Billing Service, Lab Service) needs authentication. One developer proposes implementing security at the API Gateway only, while another wants each service to validate tokens independently.

**Part A:** What are the security implications of each approach?

**Part B:** How would you implement JWT-based authentication across services?

**Part C:** What happens to SecurityContext when a service calls another service via RestTemplate?

---

**Answer:**

**Part A: Security implications**

**API Gateway Only (Perimeter Security):**
- ✅ Pros: Centralized authentication, simpler service code, single point of enforcement
- ❌ Cons: Services trust gateway blindly, vulnerable to internal threats, no defense in depth, compromised internal network = full access

**Each Service Validates (Defense in Depth):**
- ✅ Pros: Zero-trust architecture, services don't trust caller, compromised service limited damage, audit trail per service
- ❌ Cons: Duplicate validation logic, slight performance overhead, token must be propagated

**Recommendation:** **Both layers** - Gateway for initial authentication, services for authorization. "Trust but verify."

**Part B: JWT Implementation**

```java
// 1. Authentication Service (Login)
@PostMapping("/auth/login")
public ResponseEntity<TokenResponse> login(@RequestBody LoginRequest req) {
    Authentication auth = authManager.authenticate(
        new UsernamePasswordAuthenticationToken(req.getUsername(), req.getPassword())
    );
    
    String jwt = jwtService.generateToken(auth);
    // JWT contains: username, roles, expiry
    return ResponseEntity.ok(new TokenResponse(jwt));
}

// 2. Each Microservice (Validation Filter)
public class JwtAuthenticationFilter extends OncePerRequestFilter {
    
    @Override
    protected void doFilterInternal(HttpServletRequest request, ...) {
        String token = extractToken(request);
        
        if (token != null && jwtService.validateToken(token)) {
            String username = jwtService.getUsername(token);
            List<String> roles = jwtService.getRoles(token);
            
            // Recreate Authentication without DB call
            Authentication auth = new UsernamePasswordAuthenticationToken(
                username, null, mapToAuthorities(roles)
            );
            SecurityContextHolder.getContext().setAuthentication(auth);
        }
        
        filterChain.doFilter(request, response);
    }
}

// 3. Service-to-Service Propagation
@Configuration
public class RestTemplateConfig {
    
    @Bean
    public RestTemplate restTemplate() {
        RestTemplate template = new RestTemplate();
        template.getInterceptors().add((request, body, execution) -> {
            // Copy JWT from current request to outgoing request
            String token = getCurrentJwt();
            request.getHeaders().add("Authorization", "Bearer " + token);
            return execution.execute(request, body);
        });
        return template;
    }
}
```

**Part C: SecurityContext in service-to-service calls**

**Problem:** SecurityContext is ThreadLocal - doesn't propagate to outgoing requests automatically.

**Solution:**
1. Extract token from incoming request (stored in ThreadLocal)
2. Manually add to outgoing RestTemplate request headers
3. Receiving service validates and creates new SecurityContext

**Alternative:** Use Spring Cloud Sleuth or similar for automatic propagation.

---

### Question 2: Password Security & Incident Response

**Scenario:** Your security team discovers that 6 months ago, a junior developer accidentally committed code that logged plaintext passwords to a file during failed login attempts. The log file was backed up daily to cloud storage accessible by your ops team (12 people).

**Part A:** What's the full scope of the security breach?

**Part B:** What immediate actions would you take?

**Part C:** How would you prevent this in the future (technical + process)?

---

**Answer:**

**Part A: Breach Scope**

**Compromised:**
- All user passwords attempted during 6-month period
- Assuming users reuse passwords: email, banking, other sites
- User identities (username → password mapping)
- Failed login patterns reveal valid usernames

**Exposed to:**
- 12 ops team members (insider threat)
- Anyone with access to backup storage
- Potential lateral movement if backup system compromised
- Log aggregation systems (if logs forwarded)

**Compliance:**
- GDPR: Reportable breach (72 hours)
- HIPAA (if healthcare): Major violation, potential fines
- PCI-DSS: Failed compliance audit

**Part B: Immediate Actions (Incident Response)**

**Hour 0-1: Contain**
1. Disable log file writing immediately
2. Revoke access to backup storage (isolate)
3. Force password reset for ALL users
4. Enable MFA requirement (no exceptions)

**Hour 1-24: Investigate**
5. Identify which passwords were logged (timestamp analysis)
6. Audit ops team access logs (who accessed backups?)
7. Check for lateral movement (were logs accessed?)
8. Preserve evidence (forensic copy of logs)

**Day 1-7: Remediate**
9. Notify affected users (legal/compliance approved message)
10. Report to regulatory bodies (GDPR 72hr, state AGs)
11. Offer identity theft protection
12. Document timeline and root cause

**Part C: Prevention (Defense in Depth)**

**Technical Controls:**
```java
// 1. Sanitize logs - never log sensitive fields
@Slf4j
public class LoginController {
    
    @PostMapping("/login")
    public String login(@RequestBody LoginRequest request) {
        // ❌ NEVER: log.info("Login: {}", request);  // Logs password field!
        
        // ✅ CORRECT: 
        log.info("Login attempt for user: {}", request.getUsername());
        
        try {
            authenticate(request);
        } catch (BadCredentialsException e) {
            log.warn("Failed login for user: {} (reason: invalid credentials)", 
                request.getUsername());
            // Password never mentioned in logs
        }
    }
}

// 2. Automatic PII scrubbing in logs
public class SensitiveDataMaskingConverter extends MessageConverter {
    private static final Pattern PASSWORD_PATTERN = 
        Pattern.compile("(password|pwd|passwd)[\"']?\\s*[:=]\\s*[\"']?([^,\"'\\s}]+)");
    
    @Override
    public String convert(ILoggingEvent event) {
        String message = event.getFormattedMessage();
        return PASSWORD_PATTERN.matcher(message)
            .replaceAll("$1=***REDACTED***");
    }
}

// 3. Static analysis - block commits with password patterns
// .git/hooks/pre-commit
#!/bin/bash
if git diff --cached | grep -i "password.*log"; then
    echo "ERROR: Potential password logging detected!"
    exit 1
fi
```

**Process Controls:**
- Code review checklist: "Are sensitive fields masked in logs?"
- Security training: PII handling, logging best practices
- Automated scanning: Git hooks, SonarQube rules
- Principle of least privilege: Ops team doesn't need log access
- Encryption: Logs encrypted at rest
- Retention: Delete old logs (minimize exposure window)

---

### Question 3: OAuth2 Integration & Token Management

**Scenario:** Your MediSecure app adds "Sign in with Hospital SSO" using OAuth2. After integration, doctors complain:
1. They're logged out after 10 minutes (SSO session is 8 hours)
2. Revoking a doctor's hospital access doesn't immediately revoke app access
3. SSO goes down → entire app unusable

**Part A:** Diagnose why each issue occurs at the protocol level.

**Part B:** How would you implement a hybrid authentication system?

**Part C:** Explain token lifecycle: access token vs refresh token vs session.

---

**Answer:**

**Part A: Root Cause Analysis**

**Issue 1: Logged out after 10 minutes**

**Cause:** Mismatched session timeouts
- App's HTTP session timeout: 10 minutes (Spring Boot default)
- OAuth2 access token expiry: 1 hour
- Hospital SSO session: 8 hours

**What happens:**
```
1. User logs in via SSO → Access token received (valid 1hr)
2. App creates HTTP session (10min timeout)
3. 10 minutes pass → HTTP session expires
4. SecurityContext lost → User appears logged out
5. OAuth2 token still valid, but app doesn't know!
```

**Fix:** Extend session timeout or implement token refresh:
```yaml
server:
  servlet:
    session:
      timeout: 8h
```

**Issue 2: Revoked hospital access doesn't propagate**

**Cause:** OAuth2 access tokens are **self-contained** (JWT) and **stateless**

**Flow:**
```
1. Doctor logs in → Access token issued (expires in 1hr)
2. Admin revokes doctor's hospital access
3. Authorization server updates DB: access_revoked = true
4. Doctor's token still valid until expiry (1hr)
5. App validates token signature (valid) → Access granted!
```

**Problem:** Token is a "bearer token" - anyone with it has access until expiry.

**Solutions:**
1. **Short-lived tokens** (5-15 min) + refresh token
2. **Token introspection** - Validate with auth server on each request
3. **Revocation list** - Check token against blacklist
4. **User info endpoint** - Fetch current status on critical operations

**Issue 3: SSO down → App unusable**

**Cause:** **Single point of failure** - App fully dependent on SSO

**Flow:**
```
1. User attempts login → Redirect to SSO
2. SSO is down → No redirect back
3. User stuck at broken login page
4. Already-logged-in users: OK (session-based)
5. New logins: Completely blocked
```

**Part B: Hybrid Authentication System**

**Design: Multiple authentication providers with fallback**

```java
@Configuration
public class HybridSecurityConfig {
    
    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) {
        return http
            .authorizeHttpRequests(auth -> auth
                .anyRequest().authenticated()
            )
            // Option 1: Hospital SSO (OAuth2)
            .oauth2Login(oauth2 -> oauth2
                .loginPage("/login")
                .userInfoEndpoint(userInfo -> userInfo
                    .userService(customOAuth2UserService)
                )
            )
            // Option 2: Local username/password (fallback)
            .formLogin(form -> form
                .loginPage("/login")
                .defaultSuccessUrl("/dashboard")
            )
            .build();
    }
}
```

**Login page:**
```html
<h2>Sign In</h2>

<!-- Primary: Hospital SSO -->
<a href="/oauth2/authorization/hospital-sso">
    <button>Sign in with Hospital SSO</button>
</a>

<!-- Fallback: Local credentials -->
<details>
    <summary>Or use local account</summary>
    <form method="POST" action="/login">
        <input type="text" name="username" />
        <input type="password" name="password" />
        <button type="submit">Login</button>
    </form>
</details>
```

**Benefits:**
- SSO down? Use local accounts (emergency access)
- Local accounts for admins (don't depend on SSO)
- Gradual migration (not all users need SSO)

**Part C: Token Lifecycle Explained**

**1. Access Token (Short-lived)**
- **Purpose:** Proves authentication/authorization
- **Lifetime:** 5-60 minutes
- **Storage:** Memory only (never localStorage - XSS risk)
- **Usage:** Sent with every API request
- **Format:** JWT (self-contained) or opaque (random string)

**2. Refresh Token (Long-lived)**
- **Purpose:** Obtain new access tokens without re-authentication
- **Lifetime:** Days/weeks/months
- **Storage:** HttpOnly secure cookie or secure storage
- **Usage:** Sent to token endpoint when access token expires
- **One-time use:** Rotated on each refresh (security)

**3. HTTP Session (Server-managed)**
- **Purpose:** Server-side state storage
- **Lifetime:** Configured timeout (inactivity-based)
- **Storage:** Server memory/Redis/database
- **Usage:** JSESSIONID cookie links to session data
- **Traditional:** Username/password authentication

**Flow Comparison:**

**Traditional Session-Based:**
```
Login → Server creates session → JSESSIONID cookie → 
Session stores SecurityContext → All requests send cookie →
Server validates session → Logout destroys session
```

**OAuth2 Token-Based:**
```
Login → Redirect to SSO → User consents → 
Authorization code returned → Exchange for tokens →
Access token (15min) + Refresh token (30days) →
API requests send access token → Token expires →
Use refresh token to get new access token → Repeat
```

**Hybrid (Best of both):**
```
OAuth2 login → App receives tokens → 
Creates HTTP session, stores tokens in session →
Subsequent requests use session (no token in every request) →
When access token expires, refresh in background →
User never sees expiration
```

**Security comparison:**

| Aspect | Session | Access Token | Refresh Token |
|--------|---------|--------------|---------------|
| **Revocable?** | Yes (delete session) | No (until expiry) | Yes (blacklist) |
| **Stateless?** | No (server storage) | Yes (self-contained) | No (requires validation) |
| **XSS Risk?** | Low (HttpOnly cookie) | High (if in localStorage) | Low (HttpOnly) |
| **CSRF Risk?** | High (automatic cookie) | Low (manual header) | High (if cookie) |

---

### Question 4: CSRF Edge Cases & API Security

**Scenario:** Your MediSecure app has both:
- Traditional web UI (Thymeleaf templates)
- REST API for mobile app

A mobile developer complains: "Every API call returns 403 Forbidden with 'CSRF token not found'."

**Part A:** Why does the mobile app fail while the web app works?

**Part B:** You disable CSRF for /api/**. A security auditor flags this. Justify your decision or propose alternatives.

**Part C:** Explain why SPAs (React/Angular) need different CSRF handling than traditional forms.

---

**Answer:**

**Part A: Why Mobile Fails**

**Root cause:** CSRF protection designed for browser-based cookie authentication, not bearer token authentication.

**Traditional web flow (works):**
```
1. User visits login page
2. Server generates CSRF token, stores in session
3. Token included in form as hidden field
4. Form submits with:
   - JSESSIONID cookie (automatic)
   - _csrf field (explicit)
5. Server validates: session token == form token ✓
```

**Mobile API flow (fails):**
```
1. Mobile app sends: POST /api/login
2. Receives: JWT token
3. Next request: GET /api/patients
   Headers: Authorization: Bearer <JWT>
4. Spring Security's CsrfFilter checks for CSRF token
5. No _csrf field in request (not a form!)
6. No CSRF token in session (stateless JWT!)
7. Response: 403 Forbidden ✗
```

**Why CSRF not needed for APIs:**
- **No cookies:** JWT in Authorization header (not automatically sent)
- **Manual inclusion:** Code explicitly adds header (browser doesn't)
- **CORS protection:** API rejects requests from evil.com (different origin)

CSRF attack requires **automatic** credential inclusion (cookies). Bearer tokens are **manual** → no CSRF risk.

**Part B: Disabling CSRF for APIs - Justification**

**Configuration:**
```java
.csrf(csrf -> csrf
    .ignoringRequestMatchers("/api/**")
)
```

**Justification:**

✅ **Secure IF:**
1. **No cookies for /api/*** - Authentication via JWT in Authorization header
2. **Stateless** - No session cookies (JSESSIONID)
3. **CORS configured** - Prevents browser-based cross-origin attacks
4. **HTTPS only** - Token interception prevented

❌ **Insecure IF:**
- API uses session cookies (JSESSIONID)
- Mixed authentication (some endpoints use cookies, some JWT)
- CORS misconfigured (allows all origins)

**Security auditor's concern:** "What if API starts using cookies later?"

**Solution 1: Separate security configs**
```java
@Configuration
@Order(1)
public class ApiSecurityConfig {
    @Bean
    public SecurityFilterChain apiFilterChain(HttpSecurity http) {
        return http
            .securityMatcher("/api/**")
            .csrf(csrf -> csrf.disable())  // Explicit: API is stateless
            .sessionManagement(session -> 
                session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
            .build();
    }
}

@Configuration
@Order(2)
public class WebSecurityConfig {
    @Bean
    public SecurityFilterChain webFilterChain(HttpSecurity http) {
        return http
            .csrf(Customizer.withDefaults())  // CSRF enabled for web
            .build();
    }
}
```

**Solution 2: Custom CSRF strategy (advanced)**
```java
.csrf(csrf -> csrf
    .requireCsrfProtectionMatcher(request -> {
        String uri = request.getRequestURI();
        String authHeader = request.getHeader("Authorization");
        
        // Skip CSRF for JWT-authenticated API requests
        if (uri.startsWith("/api/") && authHeader != null && authHeader.startsWith("Bearer ")) {
            return false;  // No CSRF needed
        }
        
        // Require CSRF for cookie-based requests
        return true;
    })
)
```

**Documentation requirement:**
```java
/**
 * CSRF Protection Strategy:
 * - WEB UI (/): Session-based auth → CSRF ENABLED
 * - REST API (/api/**): JWT bearer auth → CSRF DISABLED
 * 
 * IMPORTANT: If API changes to use cookies, re-enable CSRF!
 * 
 * Security controls:
 * - API uses stateless JWT (no cookies)
 * - CORS restricts origins
 * - HTTPS enforced
 */
```

**Part C: SPAs vs Traditional Forms**

**Traditional Forms (SSR):**
```html
<!-- Server-rendered HTML -->
<form method="POST" action="/patients">
    <input type="hidden" name="_csrf" value="token123" />
    <button>Submit</button>
</form>

<!-- Automatic CSRF token inclusion by Thymeleaf -->
```

**SPAs (CSR - Client-Side Rendering):**
```javascript
// React/Angular - Manual AJAX
fetch('/api/patients', {
    method: 'POST',
    headers: {
        'Content-Type': 'application/json',
        // ❌ No CSRF token! How to get it?
    },
    body: JSON.stringify(patientData)
});
```

**Problem:** SPA has no server-rendered form to embed token.

**Solutions:**

**1. Meta tag approach:**
```html
<!-- index.html -->
<meta name="_csrf" content="${_csrf.token}"/>
<meta name="_csrf_header" content="${_csrf.headerName}"/>
```

```javascript
// React component
const token = document.querySelector('meta[name="_csrf"]').content;
const header = document.querySelector('meta[name="_csrf_header"]').content;

fetch('/api/patients', {
    method: 'POST',
    headers: {
        [header]: token,
        'Content-Type': 'application/json'
    },
    body: JSON.stringify(patientData)
});
```

**2. Cookie-to-header approach (Double Submit Cookie):**
```java
// Spring Security config
.csrf(csrf -> csrf
    .csrfTokenRepository(CookieCsrfTokenRepository.withHttpOnlyFalse())
)
```

```javascript
// React - Read CSRF cookie, send as header
function getCsrfToken() {
    return document.cookie
        .split('; ')
        .find(row => row.startsWith('XSRF-TOKEN='))
        ?.split('=')[1];
}

fetch('/api/patients', {
    method: 'POST',
    headers: {
        'X-XSRF-TOKEN': getCsrfToken(),
        'Content-Type': 'application/json'
    },
    body: JSON.stringify(patientData)
});
```

**3. JWT-based (no CSRF needed):**
```javascript
// Token from login response, stored in memory
const jwt = localStorage.getItem('token');  // Or better: memory only

fetch('/api/patients', {
    method: 'POST',
    headers: {
        'Authorization': `Bearer ${jwt}`,
        'Content-Type': 'application/json'
    },
    body: JSON.stringify(patientData)
});
```

**Comparison:**

| Approach | CSRF Protection | Session Management | Complexity |
|----------|----------------|-------------------|------------|
| **SSR + Session** | Required (token in form) | Server session | Low |
| **SPA + Session** | Required (token in header) | Server session | Medium |
| **SPA + JWT** | Not required | Stateless | Medium-High |

---

### Question 5: Performance, Scalability & Caching

**Scenario:** MediSecure has 10,000 concurrent users. Monitoring shows:
- Database queries spiking (UserDetailsService called on every request)
- Login taking 800ms (acceptable) but subsequent requests taking 200ms (slow)
- Horizontal scaling doesn't help (session affinity required)

**Part A:** Why is UserDetailsService being called repeatedly? Isn't SecurityContext cached?

**Part B:** Design a caching strategy for user details without compromising security.

**Part C:** How would you implement stateless authentication for horizontal scalability?

---

**Answer:**

**Part A: Diagnosis - Why Repeated Calls?**

**Expected flow (working correctly):**
```
Request 1: Login
  → UserDetailsService.loadUserByUsername("dr.johnson")
  → DB query
  → SecurityContext populated
  → Saved to HTTP session

Request 2-N: Subsequent requests
  → SecurityContextPersistenceFilter loads from session
  → NO database query
  → UserDetails from session
```

**Bug scenarios causing repeated calls:**

**1. Session not persisting (most common):**
```java
// Incorrect configuration
@Bean
public SecurityFilterChain filterChain(HttpSecurity http) {
    return http
        .sessionManagement(session -> 
            session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))  // ← BUG!
        // STATELESS = no session created = no caching!
        .build();
}
```

**Fix:** Remove STATELESS if using session-based auth.

**2. UserDetailsService called unnecessarily:**
```java
// Anti-pattern in controller
@GetMapping("/profile")
public String profile(@AuthenticationPrincipal StaffMember staff) {
    // ❌ BAD: Re-loading from DB
    StaffMember fresh = staffRepo.findByUsername(staff.getUsername());
    
    // ✅ GOOD: Use injected principal (from session)
    model.addAttribute("staff", staff);
}
```

**3. Session invalidation on every request:**
```java
// Bug: SessionManagementFilter misconfigured
.sessionManagement(session -> 
    session.maximumSessions(1)
           .maxSessionsPreventsLogin(true)
           .expiredSessionStrategy(...)  // Check logic here
)
```

**4. Load balancer without sticky sessions:**
```
Request 1 → Server A → Session created on A
Request 2 → Server B → No session on B → Re-authenticate
Request 3 → Server A → Session found → OK
Request 4 → Server B → No session → Re-authenticate
```

**Part B: Caching Strategy**

**Level 1: Session-based caching (already built-in)**
```yaml
# Default Spring Boot session config
server:
  servlet:
    session:
      timeout: 30m  # SecurityContext cached for 30 minutes
```

**User details live in session for duration. No additional caching needed.**

**Level 2: Distributed session (for scaling)**
```xml
<dependency>
    <groupId>org.springframework.session</groupId>
    <artifactId>spring-session-data-redis</artifactId>
</dependency>
```

```yaml
spring:
  session:
    store-type: redis
  redis:
    host: localhost
    port: 6379
```

**Now sessions shared across all servers:**
```
Request 1 → Server A → Session in Redis
Request 2 → Server B → Reads from Redis → No DB query
```

**Level 3: User details caching (defensive)**

```java
@Service
@CacheConfig(cacheNames = "staffMembers")
public class CachedUserDetailsService implements UserDetailsService {
    
    private final StaffRepository staffRepo;
    
    @Override
    @Cacheable(key = "#username")
    public UserDetails loadUserByUsername(String username) {
        // Only called if NOT in cache
        return staffRepo.findByUsername(username);
    }
    
    // Evict when user updated
    @CacheEvict(key = "#staff.username")
    public void updateStaff(StaffMember staff) {
        staffRepo.save(staff);
    }
    
    // Evict when password changed
    @CacheEvict(key = "#username")
    public void changePassword(String username, String newPassword) {
        // ...
    }
}
```

**Configuration:**
```java
@Configuration
@EnableCaching
public class CacheConfig {
    
    @Bean
    public CacheManager cacheManager() {
        return new ConcurrentMapCacheManager("staffMembers");
        
        // Or use Redis for distributed caching:
        // return RedisCacheManager.builder(redisConnectionFactory)
        //     .cacheDefaults(RedisCacheConfiguration.defaultCacheConfig()
        //         .entryTtl(Duration.ofMinutes(30)))
        //     .build();
    }
}
```

**Security considerations:**

⚠️ **Cache invalidation critical:**
- User role changed → Must evict cache
- User disabled → Must evict cache
- Password changed → Must evict cache

**Without eviction:** User retains old permissions until cache expires.

**Part C: Stateless Authentication**

**JWT-based stateless design:**

**1. Token generation:**
```java
@Service
public class JwtService {
    
    @Value("${jwt.secret}")
    private String secret;
    
    public String generateToken(Authentication auth) {
        StaffMember staff = (StaffMember) auth.getPrincipal();
        
        return Jwts.builder()
            .setSubject(staff.getUsername())
            .claim("role", staff.getRole())
            .claim("fullName", staff.getFullName())
            .claim("department", staff.getDepartment())
            .setIssuedAt(new Date())
            .setExpiration(new Date(System.currentTimeMillis() + 3600000))  // 1 hour
            .signWith(SignatureAlgorithm.HS512, secret)
            .compact();
    }
    
    public boolean validateToken(String token) {
        try {
            Jwts.parser().setSigningKey(secret).parseClaimsJws(token);
            return true;
        } catch (JwtException e) {
            return false;
        }
    }
    
    public String getUsername(String token) {
        return Jwts.parser()
            .setSigningKey(secret)
            .parseClaimsJws(token)
            .getBody()
            .getSubject();
    }
}
```

**2. JWT filter:**
```java
public class JwtAuthenticationFilter extends OncePerRequestFilter {
    
    private final JwtService jwtService;
    
    @Override
    protected void doFilterInternal(HttpServletRequest request, ...) {
        String token = request.getHeader("Authorization");
        
        if (token != null && token.startsWith("Bearer ")) {
            token = token.substring(7);
            
            if (jwtService.validateToken(token)) {
                String username = jwtService.getUsername(token);
                String role = jwtService.getRole(token);
                
                // No DB call! All info in token
                Authentication auth = new UsernamePasswordAuthenticationToken(
                    username, null, List.of(new SimpleGrantedAuthority(role))
                );
                
                SecurityContextHolder.getContext().setAuthentication(auth);
            }
        }
        
        filterChain.doFilter(request, response);
    }
}
```

**3. Security config:**
```java
@Bean
public SecurityFilterChain filterChain(HttpSecurity http) {
    return http
        .csrf(csrf -> csrf.disable())  // Not needed for stateless
        .sessionManagement(session -> 
            session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
        .addFilterBefore(jwtAuthenticationFilter, 
            UsernamePasswordAuthenticationFilter.class)
        .build();
}
```

**Benefits:**
- ✅ No server-side session storage
- ✅ Horizontally scalable (no sticky sessions)
- ✅ No database query per request (user info in token)
- ✅ Works across multiple apps (microservices)

**Trade-offs:**
- ❌ Cannot revoke tokens before expiry (use short TTL + refresh tokens)
- ❌ Token size larger than session ID (more bandwidth)
- ❌ Secret key management critical (leaked key = security breach)

**Performance comparison:**

| Approach | Session Lookup | DB Query | Scalability |
|----------|---------------|----------|-------------|
| **Session-based** | Redis: 1-2ms | No (cached) | Needs Redis/sticky sessions |
| **JWT stateless** | No lookup | No query | Infinite horizontal scaling |

**Recommendation for MediSecure:**
- **Internal web app:** Session-based (simpler, revocable)
- **Mobile API:** JWT (scales, works offline)
- **Hybrid:** Both (session for web, JWT for API)

---

**End of Socratic Drill**



