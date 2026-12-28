# LifeTrack skills

The canonical source for all five skills is `.agents/skills/<skill-name>/SKILL.md` in this workspace. Keep reusable workflow guidance there; link to service-owned documentation instead of copying service standards or architecture details.

| Skill | Purpose | Invocation |
|---|---|---|
| `feature-discovery` | Turn an early idea into a structured, evidence-aware feature specification. | Ask: “Use the feature-discovery skill.” |
| `cross-repo-impact-analysis` | Trace repository impact, producers/consumers, contracts, and risks from evidence. | Ask: “Use the cross-repo-impact-analysis skill.” |
| `implementation-planning` | Turn an approved specification into sequenced repository tasks without starting implementation. | Ask: “Use the implementation-planning skill.” |
| `repository-evolution` | Improve an existing service through discovery, proposal, approval, implementation, and verification. | Ask: “Use the repository-evolution skill.” |
| `frontend-design` | Create a distinctive UI design plan and implementation guidance grounded in the product brief. | Ask: “Use the frontend-design skill.” |

Codex can also select a skill when a request clearly matches its description; naming the skill explicitly requests that workflow. The `frontend-design` instructions and Apache 2.0 license are preserved under `.agents/skills/frontend-design/`, with source and retrieval date in `SOURCE.md`.

Use `scripts/install-codex-context.ps1` to review synchronization into the user's Codex home. It is report-only by default. `-Apply` copies all canonical workspace skills, preserves unrelated installed skills, and reports conflicts without overwriting them. Do not maintain duplicate skill copies elsewhere in the workspace.
