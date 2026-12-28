---
name: feature-discovery
description: Turn an early LifeTrack product idea into an evidence-aware feature specification with requirements, acceptance criteria, edge cases, and open questions.
---

# Feature discovery

Use this skill when a product idea is vague, incomplete, or not yet ready for implementation planning.

1. Read workspace instructions and relevant product/service documentation. Inspect code only as needed to understand current behavior; do not treat a proposal as implementation.
2. Clarify the user problem, target user, desired outcome, scope, constraints, and what is explicitly out of scope. Ask focused questions when key requirements cannot be inferred.
3. Separate user-provided facts, evidence from repositories, assumptions, and proposals. Mark unresolved points and identify the decision owner when known.
4. Write testable functional requirements and relevant non-functional requirements (security, privacy, accessibility, performance, reliability, and maintainability).
5. Include normal and failure paths, boundary conditions, authorization, retries/duplicates, and partial cross-service failure where relevant.
6. Identify candidate repositories and integrations without claiming a dependency is operational. Link evidence and label each dependency as implemented, documented, proposed, or unverified.
7. Use `docs/features/FEATURE_TEMPLATE.md` when working in the LifeTrack workspace. Expected output headings: Problem and user outcome; Scope; Functional and non-functional requirements; Assumptions and evidence; Acceptance criteria; Edge cases and failure behavior; Repository and integration impact; Open questions and decisions; Implementation plan and verification; Completion notes.

Do not approve requirements or start implementation on the user's behalf. Preserve unresolved decisions as questions.
