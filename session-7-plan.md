# Session 7 Plan: Securing REST APIs with OAuth 2

## Overview
Deep dive into OAuth 2 authorization for REST APIs - covering Authorization Server, Resource Server, and Client implementation with Spring Security.

## 12-Step Execution Plan

### Step 1: Foundation - REST Security Landscape
- HTTP Basic vs Token-based authentication
- The trust problem in distributed systems
- Why OAuth 2 for API security
- .NET comparisons: IdentityServer, ASP.NET Core Identity, JWT Bearer
- Character limit: ~800

### Step 2: OAuth 2 Core Concepts - The Authorization Dance
- OAuth 2 actors: Resource Owner, Client, Authorization Server, Resource Server
- Authorization Code Grant flow breakdown
- Other grant types: Implicit, Password, Client Credentials
- Token types: Access Token vs Refresh Token
- Character limit: ~1000

### Step 3: JWT (JSON Web Token) Internals
- JWT structure: Header, Payload, Signature
- JWK (JSON Web Key) and signing mechanism
- Token validation and verification
- Token expiration and refresh strategy
- Character limit: ~900

### Step 4: Spring Security OAuth 2 Architecture
- Spring Authorization Server (experimental project)
- Spring Security OAuth 2 Resource Server
- Spring Security OAuth 2 Client
- Component interaction and separation of concerns
- Character limit: ~800

### Step 5: Authorization Server Setup - Project Structure
- Maven/Gradle dependencies breakdown
- Project initialization and folder structure
- Port configuration (9000)
- UserDetailsService and repository setup
- Character limit: ~1000

### Step 6: Authorization Server - Security Configuration
- SecurityFilterChain for OAuth 2
- RegisteredClientRepository - client registration details
- Client ID, Client Secret, Redirect URIs, Scopes
- User consent requirement configuration
- Character limit: ~1100

### Step 7: Authorization Server - JWK and Token Generation
- RSA key pair generation (2048-bit)
- JWKSource bean configuration
- JwtDecoder setup
- Private key signing, public key verification
- Character limit: ~900

### Step 8: Resource Server Implementation
- Adding OAuth 2 Resource Server dependency
- Configuring endpoint security with scopes
- hasAuthority() with SCOPE_ prefix
- JWT token validation and JWK Set URI
- Character limit: ~1000

### Step 9: OAuth 2 Client Development - Configuration
- OAuth 2 Client starter dependency
- SecurityFilterChain for client-side OAuth
- application.yml: registration and provider setup
- Client credentials and redirect URI configuration
- Character limit: ~1100

### Step 10: OAuth 2 Client - Token Acquisition & Usage
- RestTemplate with Bearer token interceptor
- OAuth2AuthorizedClientService integration
- Extracting access token from SecurityContext
- Request-scoped bean pattern for token handling
- Character limit: ~1000

### Step 11: Complete OAuth 2 Flow - Authorization Code Grant
- Browser redirect sequence step-by-step
- Login and consent pages
- Authorization code exchange for access token
- Making authenticated API requests with token
- Refresh token usage when access token expires
- Character limit: ~1100

### Step 12: Modern OAuth 2 Patterns & Production Readiness
- Spring Boot 3.3+ considerations
- PKCE (Proof Key for Code Exchange) for enhanced security
- Token introspection and revocation
- Multi-tenancy and external authorization providers (Okta, Auth0)
- HTTPS requirement in production
- Character limit: ~1100

## Implementation Scenario
**Domain:** Healthcare Patient Portal System
- Patient (Resource Owner) authorizes Medical Dashboard (Client)
- To access Medical Records API (Resource Server)
- Via Hospital Auth Server (Authorization Server)

## VS Code Setup Requirements
- Extensions: Spring Boot Extension Pack, Java Extension Pack
- Three separate Spring Boot projects structure
- Terminal commands for running multiple services
- REST Client extension for testing endpoints

## Key Learning Checkpoints
- OAuth 2 vs OpenID Connect distinction
- Scope-based authorization vs role-based
- Token storage best practices
- Security vulnerabilities and mitigations

## Mermaid Diagrams Planned
1. OAuth 2 Authorization Code Grant sequence
2. JWT token validation flow between Resource Server and Auth Server
3. Spring Security filter chain with OAuth 2 components
4. Complete request flow from Client through all components

## Deprecation Alerts
- Spring Security OAuth (old) vs Spring Security native OAuth 2 support
- Implicit grant flow (deprecated, use Auth Code + PKCE)
- Password grant (avoid, use Auth Code for user credentials)

---
**Estimated Total Characters:** ~12,000 (avg 1,000 per step)
**Next:** Execute step-by-step in session-7.md upon request
