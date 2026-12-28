# Integration status

This is an evidence snapshot, not an architecture decision. “Implemented” means relevant code or configuration exists; it does not mean the integration was exercised in a running environment.

| Producer | Consumer | Mechanism / contract evidence | Status | Limits and open points |
|---|---|---|---|---|
| UI | Keycloak | UI Keycloak JS service; local Compose publishes host port 8180 to container 8080. | Implemented; runtime unverified | Realm, client, and deployment configuration were not established from checked-in files. |
| EMS, GMS, PLTS | Keycloak | Spring OAuth2 resource-server JWT validation and method security in each service. | Implemented; runtime unverified | Actual issuer, audience, roles/scopes, and runtime connectivity were not verified. |
| Active UI | EMS | Active pages use `LifeTrackDataService` with local in-memory data. Legacy clients target singular action-plan/action-entry paths. | Unverified as a live integration | EMS current routes are plural. Legacy files are not proof of active consumption or compatibility. |
| UI | GMS | Goal screens are present in UI planning and routes. | Documented/proposed | No active GMS API consumer was found. |
| UI | PLTS | PLTS docs mention future journal UI integration. | Proposed | No active PLTS UI client or journal screen was found. |
| EMS | PLTS | PLTS `POST /api/v1/integrations/ems/action-events`; request DTO includes action/user, status, completion time, optional score/pillar and source/event version fields. Endpoint requires `SCOPE_plts.ems.write`. | Implemented contract only | No EMS producer or outbound client was found; current EMS code lacks score/pillar fields. Service identity and delivery behavior remain unresolved. |
| GMS | EMS | Domain documents distinguish goal planning from execution. | Documented only as a boundary | No direct client, API contract, or event flow was found. Similar “Action” wording does not imply a dependency. |
| PLTS | GMS | PLTS V1 material states no GMS integration in V1. | Documented as out of current PLTS V1 | No implementation was found. Revisit only through an approved scope decision. |
| Service databases | Other services | Platform documentation describes separate service persistence and disallows cross-database foreign keys. | No direct integration found | Static inspection is not a runtime network/database trace. |

## Contract ownership

Service controllers and DTOs are the strongest evidence for current endpoint shapes. No checked-in OpenAPI JSON/YAML specification was found for EMS, GMS, or PLTS. Keep concrete API specifications in their owning repositories; use this page to track cross-repository ownership, status, and unresolved decisions. Do not label a receiver-only API as an operational producer/consumer integration.
