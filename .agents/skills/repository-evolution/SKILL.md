---
name: repository-evolution
description: Improve an existing LifeTrack microservice incrementally through evidence-led discovery, human approval, implementation, and verification.
---

# Repository evolution

Follow this workflow:

**Discover → Understand → Challenge → Propose → Approve → Document → Implement → Verify**

1. **Discover:** locate the service repository and enclosing LifeTrack workspace. Read both instruction sets, Git status, README, architecture/domain/API docs, revision manifests, and relevant code.
2. **Understand:** describe current behavior and separate business intent, documented design, and implementation evidence. Preserve user changes.
3. **Challenge:** compare requirements, docs, code, migrations, DTOs, tests, and integrations. Identify conflicts and gaps; do not assume the implementation or documentation is correct.
4. **Propose:** give scoped improvement options, affected files/repositories, compatibility and security risks, tests, and documentation needs. Do not redesign autonomously.
5. **Approve:** get developer approval for the selected material architecture or contract changes before implementing them.
6. **Document:** record approved intent and significant decisions in the correct service/workspace locations before or alongside implementation. Report source conflicts instead of silently reconciling them.
7. **Implement:** make incremental changes only in the owning repository and any explicitly approved dependent repositories. Preserve unrelated changes; never commit or push automatically.
8. **Verify:** run appropriate checks, inspect status again, confirm contract ends where relevant, and synchronize docs. Report evidence, unrun checks, and remaining uncertainty.

Do not introduce autonomous architectural redesign or begin implementation during discovery, analysis, or planning.
