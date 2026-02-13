# Session 4 Plan: Securing Spring (Chapter 5)

## Overview
Chapter 5 covers Spring Security - authentication, authorization, web security, and user management for Spring Boot 3.x applications.

---

## 12-Step Execution Plan

### Step 1: The Blueprint - Foundational Concepts Map
**Scope:** Table of contents with .NET equivalents
- Spring Security → ASP.NET Core Identity + Authorization middleware
- @Bean SecurityFilterChain → Startup.cs ConfigureServices + Configure
- UserDetailsService → UserManager<IdentityUser>
- PasswordEncoder → IPasswordHasher<TUser>
- @Configuration → Startup.cs or Program.cs (Minimal APIs)
- HttpSecurity → IApplicationBuilder UseAuthentication/UseAuthorization
- @PreAuthorize → [Authorize(Roles = "...")] attribute
- Authentication object → ClaimsPrincipal/HttpContext.User
- OAuth2/OIDC → Microsoft.AspNetCore.Authentication.OAuth/OpenIdConnect
- CSRF tokens → AntiForgeryToken in ASP.NET Core
- Deprecation notes and Spring Boot 3.3+/Jakarta EE 10 patterns

**Output:** Concept map with modern approach indicators

---

### Step 2: Foundation - What is Application Security?
**Scope:** Security fundamentals from first principles
- Authentication vs Authorization (identity vs permissions)
- Security threats: unauthorized access, CSRF, session hijacking
- Defense layers: network, application, data
- Spring Security architecture overview
- Filter chain concept
- Real-world scenario: Healthcare portal security requirements

**Checkpoint Q&A:**
- Q: Why can't we just check passwords manually?
- Q: What happens if we skip authentication on one endpoint?

**Output:** Core security concepts with medical records example

---

### Step 3: Spring Security Autoconfiguration Deep Dive
**Scope:** How Spring Boot enables security automatically
- Dependency addition mechanism
- Autoconfiguration detection process
- Default security behavior (all endpoints secured)
- Generated password mechanism
- In-memory authentication setup
- Under the hood: SecurityAutoConfiguration class

**Checkpoint Q&A:**
- Q: How does Spring Boot detect the security starter?
- Q: Where does the random password get generated?

**Output:** Autoconfiguration internals with dependency scanning flow

---

### Step 4: Password Encoding - Cryptographic Protection
**Scope:** Password hashing and encoding strategies
- Plain text danger
- Hashing vs encryption (one-way vs two-way)
- BCrypt algorithm and work factor
- Salt generation
- PasswordEncoder interface
- Modern alternatives: Argon2, SCrypt
- Password matching process

**Checkpoint Q&A:**
- Q: Why can't we decrypt BCrypt passwords?
- Q: What's the security issue with NoOpPasswordEncoder?

**Output:** Password security deep dive with logistics company example

---

### Step 5: UserDetailsService Contract
**Scope:** User loading interface and implementation patterns
- UserDetailsService functional interface
- UserDetails contract (authorities, account states)
- loadUserByUsername() workflow
- UsernameNotFoundException handling
- Built-in implementations overview

**Checkpoint Q&A:**
- Q: Why return UserDetails instead of User entity directly?
- Q: What happens when username is not found?

**Output:** Interface contract explanation with payment system scenario

---

### Step 6: In-Memory User Store
**Scope:** Simplest authentication setup
- InMemoryUserDetailsManager usage
- User object creation
- GrantedAuthority and SimpleGrantedAuthority
- Role vs Authority distinction (ROLE_ prefix)
- When to use in-memory store (testing, demos)
- Limitations for production

**Checkpoint Q&A:**
- Q: How are in-memory users stored at runtime?
- Q: Can we add users after application starts?

**Output:** In-memory authentication with streaming service example

---

### Step 7: Custom User Entity and Repository
**Scope:** Database-backed user storage
- User entity implementing UserDetails
- JPA annotations for persistence
- UserRepository with Spring Data
- Custom finder methods (findByUsername)
- Account state methods (isEnabled, isAccountNonLocked)
- Entity vs DTO separation

**Checkpoint Q&A:**
- Q: Why implement UserDetails in entity?
- Q: How does Spring Data generate findByUsername implementation?

**Output:** Custom user persistence with e-commerce platform example

---

### Step 8: User Registration Flow
**Scope:** New user creation process
- RegistrationController setup
- RegistrationForm DTO pattern
- Password encoding before save
- Form validation
- View controller configuration
- Redirect after registration

**Checkpoint Q&A:**
- Q: Why encode password in controller vs entity?
- Q: What prevents duplicate username registration?

**Output:** Complete registration flow with shipping company scenario

---

### Step 9: Web Request Security Configuration
**Scope:** URL-based authorization rules
- SecurityFilterChain bean declaration
- HttpSecurity builder pattern
- authorizeRequests() API
- Ant matchers and patterns
- hasRole() vs hasAuthority()
- permitAll() for public endpoints
- Rule precedence and ordering

**Checkpoint Q&A:**
- Q: What happens if rules are in wrong order?
- Q: How does antMatcher("/admin/**") work?

**Output:** Request authorization with hospital management system

---

### Step 10: Custom Login and OAuth2/OIDC
**Scope:** Authentication UI and third-party login
- formLogin() configuration
- Custom login page setup
- loginProcessingUrl() and field names
- defaultSuccessUrl() behavior
- oauth2Login() configuration
- Facebook/Google OAuth2 setup
- Client ID and secret management
- Logout configuration

**Checkpoint Q&A:**
- Q: How does OAuth2 redirect flow work?
- Q: Why provide both username/password and OAuth2?

**Output:** Login customization with social media integration example

---

### Step 11: CSRF Protection and Method Security
**Scope:** Cross-site attack prevention and method-level guards
- CSRF attack explanation
- Token generation and validation
- Thymeleaf automatic token inclusion
- @PreAuthorize annotation
- @PostAuthorize for return value checks
- SpEL expressions in security
- @EnableGlobalMethodSecurity

**Checkpoint Q&A:**
- Q: Why does CSRF token prevent attacks?
- Q: When to use @PreAuthorize vs URL security?

**Output:** CSRF and method security with banking application scenario

---

### Step 12: Accessing Authenticated User Context
**Scope:** Retrieving current user information
- Principal injection in controllers
- Authentication object access
- @AuthenticationPrincipal annotation
- SecurityContextHolder usage
- Associating entities with users (e.g., Order → User)
- User context in service layer

**Checkpoint Q&A:**
- Q: Which approach is cleanest for controllers?
- Q: How to access user in non-controller classes?

**Output:** User context patterns with order processing example

---

## Contextual Lab: Medical Records System (MediSecure)

**Scenario:** Electronic Health Records (EHR) system with role-based access
- Public: Hospital information pages
- Patient: View own records, book appointments
- Doctor: View assigned patient records, add prescriptions
- Admin: Manage users, system configuration

**Implementation Phases:**
1. Project setup in VS Code
2. User entity with roles (PATIENT, DOCTOR, ADMIN)
3. Custom UserDetailsService
4. Registration for patients
5. Login page with OAuth2 (Google Health)
6. Secure endpoints by role
7. Method security on sensitive operations
8. CSRF protection on forms
9. User context in medical record service

**Mermaid Diagram:** Complete authentication/authorization flow through Application Context

---

## Socratic Drill: Senior Java Engineer Interview

### Question 1: Architecture
**Scenario:** Your team debates whether to use URL-based or method-level security for a microservices API.
- What are the trade-offs?
- When would you choose each approach?
- How do they interact if both are used?

### Question 2: Password Security
**Scenario:** A security audit reveals your app uses SHA-256 for passwords. Management asks if it's "good enough."
- What vulnerabilities exist?
- How would you explain BCrypt's advantages?
- What migration strategy would you propose?

### Question 3: OAuth2 Integration
**Scenario:** Users complain they must re-authenticate to your app after logging into Google.
- What's likely misconfigured?
- Explain OAuth2 token flow and session management
- How would you debug this issue?

### Question 4: CSRF Edge Cases
**Scenario:** Your SPA frontend calls REST APIs. QA reports CSRF validation errors.
- Why does CSRF not apply to stateless APIs?
- How should you configure security?
- What about mobile app clients?

### Question 5: Performance and Scalability
**Scenario:** Database queries spike during login. Each authentication hits UserRepository.
- What's causing the issue?
- Explain Spring Security's session management
- What caching strategies could help?

---

## Key Deliverables per Step
- Conceptual explanation with real-world example
- Checkpoint Q&A with immediate answers
- Code snippets showing pattern
- Under-the-hood behavior notes
- Modern Spring Boot 3.3+ approaches

## Execution Notes
- Each step < 1200 characters in session-4.md
- Use MediSecure EHR scenario consistently
- NO reactive/WebFlux content (not in chapter)
- Highlight deprecated patterns (XML config, WebSecurityConfigurerAdapter)
- VS Code setup instructions included in lab
- Mermaid sequence diagram for complete flow

---

**Ready to execute:** Awaiting confirmation to begin writing session-4.md step by step.
