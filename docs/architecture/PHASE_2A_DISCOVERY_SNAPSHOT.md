# Phase 2A discovery snapshot

This concise snapshot preserves the Phase 2A evidence for later work. It is not a finalized architecture and should not be used to silently resolve inconsistencies.

- Five child directories are independent Git repositories; the workspace is their coordination layer.
- The active Angular UI uses local in-memory sample data. Keycloak JS and route guards exist, and older API client files remain, but those files do not prove active backend integration.
- EMS owns Action Plans and Action Entries in its current domain vocabulary. Its domain specifications, entities, DTOs, and migration disagree on fields and lifecycle details.
- GMS's revised Goal/Plan/Phase/Action model is present in current code and migration. The revision manifest has a stale note that it was not applied; the revised database document also conflicts with the PostgreSQL/UUID implementation.
- PLTS documentation describes daily tracking, mood, journal, pillars, manual metrics, and aggregation. PLTS implements an EMS event receiver, but no matching EMS producer was found; EMS code lacks the optional score/pillar fields in the receiver contract.
- UI, EMS, GMS, PLTS, and Keycloak authentication code paths exist, but no runtime integration was tested. No checked-in OpenAPI JSON/YAML contracts or Keycloak realm export was found.
- EMS/GMS MS Base platform architecture/audit files are historical scaffold material and do not describe the current services accurately.

Evidence sources include service READMEs; EMS `docs/domain/` and implementation; GMS `docs/domain/README_REVISION_MANIFEST.md`, revised design, migration, and entities; PLTS `docs/ARCHITECTURE.md`, `docs/PLTS_V1_IMPLEMENTATION.md`, V1 reference specification, controller and DTO; UI route/data/auth code; and `life-track-infra/keycloak/compose.yaml`.

The full Phase 2A report remains in the conversation. This snapshot intentionally records only findings needed to orient Phase 2B/2C.
