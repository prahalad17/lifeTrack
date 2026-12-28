# V1 scope and open questions

This page separates documented or implemented capabilities from unconfirmed product scope. It is an initial snapshot, not a product approval. “Implemented” means code/configuration was found; runtime behavior is not thereby verified.

## Current evidence

| Capability | Evidence status | What is established |
|---|---|---|
| Angular authentication and workspace screens | Implemented in UI code; runtime unverified | Routes and Keycloak JS integration exist. Active workspace pages use local in-memory data. |
| Goal and plan management | Implemented in GMS code | Current routes/entities include goals, plans, memberships, phases, and actions. Persistence documentation conflicts with implementation. |
| Action plans and entries | Implemented in EMS code | Controllers, DTOs, entities, and a migration exist. Their field and lifecycle definitions are inconsistent across sources. |
| Daily tracking, mood, journal, pillars, and metrics | Documented and implemented in PLTS | PLTS V1 materials and code describe these service capabilities. Exact product/UI inclusion and final pillar vocabulary remain unresolved. |
| EMS contributions to PLTS | Documented and consumer contract implemented | PLTS has an event receiver. No active EMS producer was found; the end-to-end integration is not established. |
| Cross-service user experience | Proposed/documented in parts | UI planning describes screens and flows, but the active UI does not establish live EMS/GMS/PLTS integration. |

## Open product and architecture questions

1. Is PLTS part of the same user-facing V1 release as the current UI, EMS, and GMS, or a separate service milestone?
2. Which UI screens and workflows are committed V1 requirements, and which remain prototypes or proposals?
3. Which dashboard metrics and calculations are approved, and which service owns each source value and aggregation?
4. Should GMS Actions ever link to EMS Action Plans or Entries? Existing terminology and documentation do not establish such a contract.
5. Is EMS-to-PLTS event delivery in V1? If so, what producer, event fields, identity, delivery/retry behavior, and version/idempotency rules are required?
6. What are the final PLTS pillar codes/names and the allowed mapping from execution contributions?
7. Which EMS and GMS schema/domain definitions are intended where current docs, entities, DTOs, and migrations conflict?
8. What Keycloak realm, clients, scopes, and service identity configuration are intended for local and deployed environments?

Resolve consequential product, service-boundary, security, data ownership, or breaking-contract questions with developer approval. Record approved cross-repository decisions as ADRs under `docs/decisions/`.
