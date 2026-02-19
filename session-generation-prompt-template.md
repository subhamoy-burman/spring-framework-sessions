# 90-Minute Microservices Session Generation Prompt Template

## Context & Constraints

You are creating a 90-minute YouTube lecture for a **Spring Boot 3 Microservices series** targeting **senior engineers (8+ years experience)** working on production-grade, cloud-native systems.

### Reference Materials
**MANDATORY**: Review these files before generating content:
1. **#file:topics-already-covered.md** - Avoid duplicating already-covered Spring fundamentals
2. **#file:microservices-series-outline.md** - Understand the series north star and progression
3. **#file:session-microservices-combined-1-2.md** - Reference previous session for continuity and style
4. **[SPECIFY OTHER SESSION FILES]** - Any specific dependencies for this session

### Technology Requirements (2026-Friendly)
- ✅ **Use**: AWS services (EKS, ALB, Systems Manager Parameter Store, Secrets Manager, X-Ray, CloudWatch)
- ✅ **Use**: Kubernetes-native patterns (ConfigMaps, Secrets, Ingress, Service discovery via DNS)
- ✅ **Use**: Spring Boot 3.2+, Java 21, Project Reactor (for reactive) not required where we can do something through Virtual threads, Micrometer Tracing
- ✅ **Use**: Helm, Terraform, Testcontainers, Docker Compose
- ❌ **Avoid**: Spring Cloud Config Server, Eureka, Zuul, Hystrix, Sleuth (legacy)
- ⚠️ **Context**: Use Spring Cloud Gateway if needed, but prefer K8s Ingress + Istio for production
- ⚠️ **Combining Sessions**: Even we have sessions combined try to capture all the necessary essence go for brevity of not so important topics. 

### Target Audience Expectations
**Senior Engineers (8+ years) need**:
- **WHY** decisions matter in production (not just HOW to implement)
- **Trade-offs** between different approaches (e.g., ConfigMaps vs AWS Parameter Store)
- **Failure modes** and debugging strategies (not just happy path)
- **Operational concerns** (monitoring, security, cost optimization)
- **Architectural decision-making** frameworks (not prescriptive "do this")

**They do NOT need**:
- Basic Spring Boot setup tutorials
- Step-by-step IDE navigation
- Explanation of REST APIs, dependency injection, or Maven basics
- Copy-paste code without context

### Code Philosophy: AI-Assisted Era
**Given that coding assistants (GitHub Copilot, Cursor, etc.) handle implementation**:
- **Focus on**: Configuration decisions, architecture patterns, integration points
- **Show code for**: Critical logic, non-obvious patterns, failure scenarios
- **Skip**: Boilerplate generation, standard CRUD operations, entity definitions
- **Include**: AI prompt examples for generating scaffolding (teach engineers to use AI effectively)
- **Emphasize**: What to validate after AI generates code (the "human validation checklist")

---

## Session Details to Generate

### Session Title
**[SESSION X + Y COMBINED]: [DESCRIPTIVE TITLE]**

Example: "Session 3 + 4 Combined: OpenAPI Contracts & AWS EKS Deployment"

### Domain & Continuity
**Reference System**: [e.g., FinTech Transaction Platform from Session 1+2]
**Services Built So Far**: [List from previous sessions]
**What We're Adding**: [New capabilities in this session]

---

## Required Output Structure

### 1. Session Timing Breakdown (10 minutes)

Create a table like this:

| Section | Topic | Duration | Key Takeaways |
|---------|-------|----------|---------------|
| 1 | Opening Context | 5-7 min | [Why this matters beyond tutorials] |
| 2 | [Core Concept 1] | 15-20 min | [Main takeaway] |
| 3 | [Core Concept 2] | 15-20 min | [Main takeaway] |
| ... | ... | ... | ... |
| N | Closing & Forward Link | 5 min | [What's next] |

**Total**: ~90 minutes

---

### 2. Opening Context (5-7 minutes)

**Required Elements**:
- **Narrative Hook**: A production failure story or common misconception
- **The Gap**: What tutorials teach vs. what production demands
- **What This Session Builds**: Tangible outcomes, not abstract learning objectives
- **Continuity**: Quick recap of previous session (1-2 sentences max)

**Example Structure**:
```
> "You've built health checks and orchestration. But here's the problem: 
> **your API contracts are tribal knowledge in Slack threads**."

- Tutorial mindset: "Just document endpoints in a README"
- Production reality: Breaking changes deploy to prod, clients break silently
- This session: Machine-readable contracts + automated validation
```

---

### 3. Core Concept Sections (15-20 minutes each)

**For Each Major Concept, Include**:

#### A. Why This Matters in Production
- Real-world failure scenario (2-3 sentences)
- Cost of NOT doing this (outages, manual toil, security risk)

#### B. The Concept Explained
- Mental model or analogy
- Architecture diagram description (Excalidraw-friendly)
- Trade-offs vs alternatives

#### C. Code Example (Strategic, Not Comprehensive)
**Show code for**:
- Non-obvious configuration
- Integration between services/systems
- Failure handling patterns

**Code Structure**:
```java
// BAD (Naive Implementation - Explain why it fails)
[Show broken code with inline comments]

// GOOD (Production-Ready - Explain what changed)
[Show correct code with inline comments]
```

**Include**:
- File path/context (e.g., `account-service/src/main/java/...`)
- Minimal boilerplate (focus on the 20% that matters)
- Inline comments explaining NON-OBVIOUS decisions

#### D. Production Checkpoint/Use Case
**Create a scenario**:
```
Scenario: [Specific production situation]
1. Initial state: [What's deployed]
2. Change: [What happens - config change, service restart, traffic spike]
3. Without this pattern: [Failure mode]
4. With this pattern: [How it's handled]
5. Validation: [How to verify it worked]
```

#### E. Diagram (Excalidraw-Friendly Description)
- Provide ASCII art or structured description
- Label all components
- Show failure path vs success path
- Include timing/sequence if relevant

---

### 4. Production Knobs Checklist

**For each major concept, create a checklist**:
```
Production Configuration Checklist: [Concept Name]

✅ [Configuration item]: [Why it matters] (default: [value])
✅ [Configuration item]: [Why it matters] (default: [value])
⚠️ [Common mistake]: [How to avoid]
📊 [Monitoring point]: [What to alert on]
🔒 [Security concern]: [Mitigation]
```
---

### 5. AI-Assisted Coding Plan

**For each implementation section, provide**:

**AI-Generated (Low Risk)**:
```
Prompt: "Generate [specific artifact] with [requirements]"
Example: "Generate OpenAPI 3.1 spec for account-service with 
         GET /accounts/{id}, POST /accounts endpoints"
```

**Human-Validated (High Risk)**:
```
Why AI fails: [Specific reason - e.g., "AI uses deprecated annotations"]
Checklist:
- [ ] Verify [specific aspect]
- [ ] Check [specific configuration]
- [ ] Test [specific scenario]
```

**Manual Reasoning Required**:
```
Decision: [What needs human judgment]
Factors: [Trade-offs to consider]
Example: "Deciding between AWS Parameter Store vs ConfigMaps:
         - Parameter Store: Centralized, encrypted, audit trail (AWS cost)
         - ConfigMaps: Kubernetes-native, version-controlled with code (less secure)"
```

---

### 6. Failure Modes & Debugging Focus

**For 2-3 realistic failure scenarios**:

```
Failure: [What goes wrong]
Symptoms: [What engineers observe]
Root Cause: [Technical reason]
Debug Steps:
  1. [Check X using Y tool]
  2. [Verify Z configuration]
  3. [Look for pattern in logs]
Fix: [Solution + prevention]
```
---

### 7. Homework/Extension Challenge

**Create a practical challenge** that:
- Extends the session concepts
- Requires judgment, not just copy-paste
- Has a pull request structure

**Template**:
```
Challenge: [What to implement]
Why: [What concept this reinforces]
Acceptance Criteria:
  - [ ] [Functional requirement]
  - [ ] [Non-functional requirement - performance, security, etc.]
  - [ ] [Testing requirement]

Stretch Goal: [Advanced variation]
```

---

### 8. Forward Link to Next Session (5 minutes)

**Required Elements**:
- What we built today (tangible deliverables)
- The limitation/gap (what's missing)
- Next session preview (1-2 sentences)
- Teaser question or scenario

**Example**:
```
Today: API contracts + AWS EKS deployment
Gap: Services can still fail cascades (no circuit breakers yet)
Next: Resilience4j patterns + distributed tracing

Question: What happens when fraud-service is slow but not failing? 
          (Entire platform becomes slow - we'll fix this next time)
```

---

## Formatting Requirements

### Code Blocks
- Always include file path or context comment
- Use Java 21 idioms (records, text blocks, switch expressions)
- Show both wrong and right approaches
- Inline comments for non-obvious decisions only

### Diagrams
- ASCII art for simple flows
- Structured descriptions for complex diagrams
- Always include:
  - Component labels
  - Data flow direction
  - Timing/sequence if relevant
  - Failure path vs success path

### Emphasis
- 🎯 for key takeaways
- ⚠️ for common mistakes/warnings
- 📊 for monitoring/observability points
- 🔒 for security concerns
- ✅ for checkpoints/best practices

---

## Quality Criteria

**Before submitting the session content, verify**:

✅ **No duplication**: Cross-checked against topics-already-covered.md  
✅ **Production-focused**: Every concept tied to real operational concern  
✅ **2026-compliant**: No Spring Cloud Config Server, Eureka, or other deprecated tools  
✅ **Balanced code**: Strategic examples, not exhaustive boilerplate  
✅ **Diagram-rich**: Every major concept has visual representation  
✅ **Failure-aware**: 2-3 realistic failure scenarios with debugging  
✅ **Checkpoint-driven**: Use cases that solidify concepts  
✅ **AI-era mindset**: Shows what to validate, not just what to generate  
✅ **Senior-level**: Trade-offs, decisions, operational thinking  
✅ **Continuity**: Builds on previous session, sets up next  


---

## Output Deliverable

Generate a complete markdown file named:
`session-[X]-[Y]-combined-[descriptive-title].md`

Following the exact structure of `session-microservices-combined-1-2.md` but with content for the specified sessions.

### While generating the response make it 5 step process perform each step one by one, after each step ask for approval that whether something makes sense or not. Then upon my approval we will move into next.


**End of Prompt Template**
