# Documentation governance

## Evidence statuses

Use these labels to describe the state of a claim or capability. They do not silently settle which source is correct.

| Status | Meaning |
|---|---|
| Proposed | Suggested, not approved as a requirement or design. |
| Documented | Captured in a document; this alone does not prove implementation. |
| Implemented | Relevant code or configuration exists; this alone does not prove runtime behavior. |
| Verified | Checked against stated criteria with recorded evidence. |
| Deprecated | Retained for history or migration context but no longer current guidance; link to the replacement when known. |

An item can have more than one evidence status when clearly scoped, such as “documented contract; consumer implemented; producer unverified.” State what the status applies to.

## Lifecycle

Use this sequence for product-wide and cross-repository knowledge:

**Discovery → Analysis → Decision → Documentation → Implementation → Verification**

1. **Discovery:** gather current code, repository docs, configuration, and user requirements. Record evidence and uncertainty.
2. **Analysis:** compare sources, trace affected repositories and contract ends, and identify gaps and risks.
3. **Decision:** obtain developer approval for consequential architecture, security, API, scope, data ownership, or deployment choices. Record approved significant technical decisions as ADRs.
4. **Documentation:** document approved intent before or alongside implementation. Keep domain/API/platform detail in the owning repository; keep product-wide context and cross-service agreements in this workspace.
5. **Implementation:** make scoped changes in the owning repositories and update related documentation.
6. **Verification:** check the implementation against agreed criteria, record what was and was not checked, and update status/evidence.

## Conflicts and authority

- When documentation and implementation disagree, describe both sources and the exact conflict, with paths and evidence. Do not independently decide which source should change.
- Do not assume newer documents are authoritative. Check explicit authority statements, revision manifests, dependencies, and current implementation.
- Prefer links to service-owned domain/API/platform documents over copied detail. Shared docs may summarize responsibility and link to evidence, but must not become a competing contract.
- Mark stale or replaced guidance as Deprecated only through an approved documentation change; retain historical material when useful.
- Never include credentials, environment-file contents, or secret values in documentation.
