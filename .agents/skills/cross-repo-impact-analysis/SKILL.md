---
name: cross-repo-impact-analysis
description: Trace a LifeTrack feature across repositories, code, documentation, API/event contracts, authentication, and persistence with evidence-based status labels.
---

# Cross-repository impact analysis

Use this skill before planning work that may cross service or workspace boundaries.

1. Locate the enclosing LifeTrack workspace and read its `AGENTS.md`, repository catalogue, and relevant shared docs. Read local instructions and documentation in each candidate repository.
2. Inspect Git status before work and preserve existing changes. Identify the repositories actually involved; do not assume all repositories need changes.
3. Trace each relevant producer and consumer in code. Inspect controllers, clients, DTOs, event models, auth configuration, persistence, and tests where present.
4. Compare code with service docs and revision manifests. Report contradictions rather than deciding which source should change.
5. For each integration, record producer, consumer, mechanism, contract, authentication, data owner, and evidence. Classify it as implemented, documented only, proposed, or unverified; distinguish an implemented endpoint from an operating end-to-end integration.
6. Identify compatibility, security, data ownership, availability, ordering, versioning, idempotency, and deployment risks that are supported by the evidence. Label inference and unknowns.
7. Summarize affected repositories, evidence paths, likely sequencing, approval-required decisions, and checks needed. Do not modify code or docs during analysis unless separately requested.

Never call an undocumented or unimplemented integration operational. A receiver, producer, shared noun, or UI mock alone is not proof of a working dependency.
