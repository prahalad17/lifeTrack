# LifeTrack product overview

## Purpose and confidence

LifeTrack is an evolving product intended to help a person plan goals, record execution, and reflect on day-to-day life. This overview is a shared orientation assembled from the current workspace handoff, UI planning, service documentation, and implementation observed during the Phase 2A audit. It is not an approved product requirements document and does not resolve service inconsistencies.

Use these distinctions when reading this page:

- **Business intent** is what product and domain documents say should happen.
- **Documented design** is a proposed or recorded technical/domain model.
- **Implementation evidence** is behavior or structure found in code or configuration. Static inspection does not establish that a running system works.

## Product areas

| Area | Intended responsibility | Current evidence and limits |
|---|---|---|
| Goal planning (GMS) | Organize goals into plans, phases, and actions, including optional relationships between a plan and another goal. | The revised GMS design and current code describe this model. The database design document conflicts with the PostgreSQL/UUID implementation; see the [repository catalogue](../architecture/REPOSITORY_CATALOGUE.md). |
| Execution management (EMS) | Express intended action through Action Plans and record execution/outcomes through Action Entries. | EMS documentation and API code establish these concepts, but entity, DTO, migration, and domain documents disagree on fields and lifecycle details. |
| Life tracking (PLTS) | Support daily records, mood, journal, pillars, manually entered metrics, and summaries/aggregates. | PLTS V1 materials describe this scope and the service contains corresponding implementation. Its inclusion in the current unified UI V1 scope is unresolved. |
| User interface | Provide a user-facing workspace for authentication, dashboard, goal, and execution flows. | The Angular route structure and UI planning document show these screens. The active prototype uses local in-memory sample data; it is not currently evidence of backend integration. |
| Identity and local infrastructure | Provide authentication and backend token validation through Keycloak. | UI and backend configuration plus the Keycloak Compose file show intended/implemented code paths. Realm/client setup and runtime behavior were not verified. |

## Domain language

- An **EMS Action Plan** represents an intention. An **EMS Action Entry** records execution or an outcome. These are separate domain concepts.
- A **GMS Goal** is stable; it can have Plans. A GMS **Plan** can contain Phases and Actions and may have a Plan-to-Goal membership relationship. A GMS Action is not an EMS Action Entry.
- **PLTS** owns its daily records, journals, moods, pillars, and manual metric records. PLTS documentation describes aggregation of eligible EMS-supplied action contributions, but current EMS code does not provide a matching producer contract.

## Boundaries

Each service owns its own implementation and persistence. Shared product documents describe cross-repository responsibilities and decisions; they do not replace service-owned specifications, API contracts, or platform standards. Do not infer a live dependency from a proposal, a receiver endpoint, or similar terminology. See [integration status](../architecture/INTEGRATION_STATUS.md) for the evidence snapshot.
