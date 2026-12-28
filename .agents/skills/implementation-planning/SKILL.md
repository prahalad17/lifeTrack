---
name: implementation-planning
description: Convert an approved feature specification into a sequenced, repository-aware implementation plan without starting implementation.
---

# Implementation planning

Use this skill only after the feature requirements and scope have been approved for planning.

1. Read the approved feature specification, workspace and repository instructions, relevant service docs, and current implementation evidence.
2. Break work into repository-level tasks with concrete outcomes, owners when known, dependencies, and acceptance criteria. Include contract changes at both producer and consumer ends.
3. Sequence foundational schema/API/security decisions before dependent work. Mark safe parallel tasks and their integration checkpoints.
4. Identify developer approval gates for service boundaries, security, data ownership, deployment topology, or breaking contracts. Planning does not supply that approval.
5. List appropriate unit, integration, contract, accessibility, and end-to-end checks, based on the feature and repository standards. State prerequisites and environments without reading secrets.
6. Include documentation changes in the owning repositories and workspace, plus ADRs for approved significant decisions.
7. Define completion criteria: acceptance criteria met, both ends of integrations verified, documentation synchronized, and each affected worktree reviewed.

Deliver a plan with: goal and scope; repository tasks; dependency/sequence; parallel opportunities; approval gates; testing and integration checkpoints; documentation updates; risks/open questions; completion criteria. Do not edit files, run implementation steps, or begin coding during planning.
