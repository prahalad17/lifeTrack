# Repository catalogue

LifeTrack is a multi-repository product. Each entry below is an independent Git repository; the parent workspace coordinates product-wide knowledge and must not absorb nested repository contents as ordinary files.

| Repository | Workspace path | Configured remote | Local branch snapshot | Responsibility snapshot | Notes |
|---|---|---|---|---|---|
| UI | `life-track-ui` | `https://github.com/prahalad17/life-track-ui.git` | `main` | Angular user interface and Keycloak JS authentication. | Active prototype uses in-memory data; old API client files are not evidence of active integration. |
| EMS | `execution-management-service` | `https://github.com/prahalad17/execution-management-service.git` | `release/V1` | Action Plans and Action Entries for execution intent and records. | Domain/entity/DTO/migration sources disagree. |
| GMS | `goal-management-service` | `https://github.com/prahalad17/goal-management-service.git` | `master` | Goals, Plans, Plan-to-Goal membership, Phases, and Actions. | Revised model exists in code; revised database design conflicts with implementation. |
| PLTS | `life-tracking-system` | `https://github.com/prahalad17/life-tracking-system.git` | `master` | Daily records, mood, journal, pillars, manual metrics, and reports/aggregates. | Contains a PLTS-side EMS event receiver, not a verified EMS producer. |
| Infrastructure | `life-track-infra` | `https://github.com/prahalad17/life-track-infra.git` | `main` (unborn at preflight) | Keycloak and its PostgreSQL service in Compose. | Manifest sync is disabled; remote branch state was not established. No realm export was found. |

Remote values and configured branches are recorded in [`config/repositories.json`](../../config/repositories.json). Branch observations are local workspace snapshots, not a claim that remote branches were freshly checked. Consult service-local READMEs and domain documents for implementation details; this catalogue does not supersede them.

## Service-owned starting points

- UI: [`life-track-ui/README.md`](../../life-track-ui/README.md) and [`docs/LifeTrack_V1_UI_Planning_and_Decisions.md`](../../life-track-ui/docs/LifeTrack_V1_UI_Planning_and_Decisions.md).
- EMS: [`execution-management-service/README.md`](../../execution-management-service/README.md) and its `docs/domain/` specifications.
- GMS: [`goal-management-service/README.md`](../../goal-management-service/README.md), `docs/domain/README_REVISION_MANIFEST.md`, and revised consolidated design.
- PLTS: [`life-tracking-system/README.md`](../../life-tracking-system/README.md), `docs/ARCHITECTURE.md`, `docs/PLTS_V1_IMPLEMENTATION.md`, and the V1 reference specification.
- Infrastructure: `life-track-infra/keycloak/compose.yaml`. Do not put environment values or credentials in workspace documentation.
