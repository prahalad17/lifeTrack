> **Historical handoff.** This initial brief is superseded by current workspace documentation. Use the product, architecture, engineering, and governance documents under `docs/` as the current coordination references.

# LifeTrack AI Development Workspace — Handoff Brief

**Purpose:** Use this document to begin implementing the agreed AI-assisted development environment for LifeTrack with Codex.

**Status:** Planning decisions are agreed. Implementation has not yet started.

---

## 1. What we are building

LifeTrack is one product developed across multiple independently versioned Git repositories. The goal is to create a reliable workspace and AI-assisted engineering workflow that lets the developer move between computers, give AI agents accurate product and architecture context, coordinate cross-repository features, and delegate implementation safely.

The intended division of responsibility is:

- **Developer:** Product owner, final requirements approver, and architectural decision-maker.
- **ChatGPT:** Brainstorming partner for product requirements, feature definition, architecture discussions, and reviewing plans.
- **Codex:** Engineering agent for repository investigation, implementation planning, coding, testing, and documentation updates.
- **IntelliJ IDEA:** Primary backend development and debugging environment.
- **VS Code:** Primary Angular/frontend development environment.
- **GitHub:** Source control, pull requests, issues, and project execution tracking.

Do not treat the multiple repositories as a monorepo. They must retain their independent Git histories and remotes.

## 2. Current application landscape

The developer currently has a local parent folder called `LiveTrack` (confirm its exact spelling/capitalization and actual path before making changes). It contains the application repositories and a separate infrastructure repository.

Known repositories/components:

| Component | Technology / responsibility | Git arrangement |
|---|---|---|
| LifeTrack UI | Angular frontend | Separate GitHub repository |
| Execution Management System (EMS) | Java / Spring Boot execution functionality | Separate GitHub repository |
| Goal Management System (GMS) | Java / Spring Boot goal functionality | Separate GitHub repository |
| Personal Life Tracking System (PLTS) | Java / Spring Boot life-tracking functionality | Separate GitHub repository |
| Infrastructure | Separate repository containing Keycloak infrastructure setup, including Docker Compose/configuration (the repository contains a folder named `infra`, according to the developer) | Separate GitHub repository |

The exact local directory names, GitHub URLs, default branches, and whether local changes are present are not yet known. Inspect and record them; do not guess.

The services are related. For example, GMS may depend on EMS capabilities such as action plans and action entries. PLTS may consume execution-related information. The actual dependencies and contracts must be discovered from existing source code and documentation rather than assumed from this example.

There is already documentation in at least one microservice repository, including platform/API standards and other architecture, security, audit, health, and development documentation. **Audit existing documentation before creating new documentation. Avoid duplicate or conflicting sources of truth.**

## 3. Decisions already agreed

### 3.1 Workspace and repositories

1. Create a new parent/workspace Git repository, provisionally named `lifetrack-workspace`.
2. Keep all five existing repositories independent.
3. The workspace repository stores shared product knowledge, cross-service architecture documentation, AI instructions, skills, scripts, configuration, and feature-level planning artifacts.
4. The application/infrastructure repository directories are excluded from the workspace Git repository using exact `.gitignore` entries for their actual local paths.
5. Do not use Git submodules initially.
6. Use a manifest to describe each repository's remote URL, local path, and configured branch.
7. Use branch-based synchronization initially: fetch/update the configured branch for each repository. Exact commit pinning can be considered later.
8. Provide safe PowerShell commands/scripts for initializing, updating, and checking the workspace repositories.
9. Never overwrite or discard uncommitted work during synchronization. Dirty repositories must be reported and skipped. Prefer fast-forward-only updates; stop and report divergence rather than reset/rebase automatically.
10. Never assume branch names such as `main` or `develop`; inspect the current repository and remotes, then ask the developer to resolve ambiguity.

### 3.2 Codex project organization

Use a hybrid working model:

- A central **LifeTrack orchestration context** for product-level understanding, architecture, cross-service impact analysis, and feature coordination.
- Separate repository-specific Codex working contexts for substantial implementation in UI, EMS, GMS, PLTS, and infrastructure.
- Use Codex Desktop/CLI/IDE integration according to the currently installed product capabilities. Confirm current behavior rather than assuming a specific UI feature exists.
- Use IntelliJ for backend work and VS Code for Angular work.
- Use repository-specific Git branches/worktrees for parallel implementation. Do not let multiple agents independently edit the same working tree/branch.

### 3.3 AI instruction and knowledge architecture

Use layered context rather than one enormous instruction file:

- Global Codex instructions for general developer preferences and safe working behavior.
- Workspace `AGENTS.md` for LifeTrack-wide product/repository rules and cross-repository workflows.
- Repository-level `AGENTS.md` files for repository-specific instructions.
- Product/architecture/engineering documentation for system knowledge.
- Architecture Decision Records (ADRs) for significant decisions and their rationale.
- Skills for repeatable workflows.

Important: A nested application repository is its own Git root. Do not assume its Codex session automatically inherits the parent workspace's `AGENTS.md` or discovers arbitrary parent-level documents/skills. Repository-level instructions should explicitly point to shared documentation, and Codex should read the relevant documents for each task. Verify the instruction and skill discovery rules against the installed Codex version.

### 3.4 Architectural governance: controlled autonomy

Codex can make routine implementation decisions within existing architecture. It may investigate and propose architectural improvements, but it must not unilaterally change established architectural direction.

Require developer approval before:

- Changing service responsibilities or service boundaries.
- Overriding an accepted ADR.
- Introducing breaking API/contract changes.
- Changing authentication/security architecture.
- Making consequential cross-service data ownership or schema decisions.
- Introducing a substantial new platform dependency or changing deployment topology.

For a proposed architectural change, Codex must explain the current decision, problem, alternatives, recommendation, affected repositories, risks, and migration implications, then wait for approval.

### 3.5 Skills strategy

Use a hybrid strategy:

1. Audit credible official and community skills.
2. Reuse suitable, well-maintained general-purpose skills after inspecting their instructions and scripts.
3. Build custom LifeTrack skills for workflows unique to this project.
4. Keep a version-controlled master copy in the workspace repository and provide a reliable way to install/synchronize them into the Codex-supported skills directory.
5. Verify the current Codex skill format and discovery locations before implementation. Do not assume a path without checking current documentation/version.

Initial custom skill priorities:

1. Feature Discovery — turn an idea or vague request into clear requirements, scope, assumptions, and acceptance criteria.
2. Cross-Service Impact Analysis — inspect relevant repositories and identify affected services, API consumers, data ownership, dependencies, and risks.
3. Feature Implementation Planning — decompose an approved feature into ordered, repository-level tasks with dependencies and verification criteria.
4. API Contract Review — assess API compatibility, consumer impact, error semantics, security, and contract documentation.
5. Architecture Governance — check work against existing ADRs and prepare approval requests for proposed deviations.
6. Integration Verification — plan and run appropriate cross-service and end-to-end verification.

Potential later skills include Spring Boot development, Angular development, UI/UX review, database engineering, code review, testing strategy, documentation maintenance, Keycloak, Docker, and Git workflow. Do not duplicate repository standards inside skills; skills define workflows, while repository documentation defines local standards.

### 3.6 MCP and external integrations

Planned integrations, introduced only when useful:

- **GitHub MCP:** first candidate; begin with least-privilege/read-oriented access. Expand to issue/PR writes only when the developer explicitly enables them.
- **IntelliJ MCP:** evaluate during backend setup; not a blocker.
- **Playwright MCP:** introduce when browser-based Angular end-to-end verification becomes useful.
- **Figma MCP:** only if the developer adopts Figma as a design source.
- **Database MCP:** defer; avoid direct database write access initially.

MCP is an integration mechanism, not a substitute for service APIs or the workspace repository.

### 3.7 Work tracking

Use a hybrid model:

- Workspace documentation is the durable knowledge base: product requirements, architecture, ADRs, feature specifications, implementation plans, and technical decisions.
- A GitHub Project tracks execution across the independent repositories.
- For a feature spanning services, create a parent/umbrella issue in the workspace repository and link repository-specific implementation issues to it.
- Keep GitHub Issues/Projects as execution tracking, not the only home of product/architecture knowledge.

### 3.8 Development workflow and delegation

Use milestone-based delegation (not approval after every small task):

1. Idea and requirements discovery.
2. Feature specification and acceptance criteria.
3. Repository and cross-service impact analysis.
4. Implementation plan with tasks, dependencies, risks, and test strategy.
5. Developer approves the plan and any architectural decisions.
6. Codex executes the approved milestone, coordinating tasks and agents.
7. Integration, testing, code review, and documentation update.
8. Developer reviews final changes and approves merges/completion.

Codex should stop and report when requirements are ambiguous, an approval-gated decision is needed, a repository is dirty/diverged in a way that prevents safe work, or an important test cannot be run. It should not claim completion when tests were not executed.

Start with one orchestrator, one or two implementation agents, and one reviewer/QA role. Increase parallelism gradually. Agents must have clearly separated tasks and isolated branches/worktrees.

## 4. Proposed workspace repository layout

This is a target structure, not permission to create every file immediately. First inspect existing folders and documentation, then adapt this structure to avoid duplication.

```text
<LifeTrack-parent-folder>/
│
├── .git/                              # Workspace Git repository only
├── .gitignore                         # Excludes the five nested repositories
├── README.md
├── AGENTS.md                          # Workspace-wide Codex instructions
│
├── docs/
│   ├── product/
│   │   ├── product-overview.md
│   │   ├── product-vision.md
│   │   └── roadmap.md
│   ├── architecture/
│   │   ├── system-context.md
│   │   ├── service-catalogue.md
│   │   ├── service-dependencies.md
│   │   ├── integration-map.md
│   │   └── domain-model.md
│   ├── engineering/
│   │   ├── development-workflow.md
│   │   └── testing-strategy.md
│   ├── decisions/
│   │   └── adr/
│   └── features/
│       └── <feature-name>/
│           ├── requirements.md
│           ├── impact-analysis.md
│           ├── implementation-plan.md
│           └── verification-plan.md
│
├── ai/
│   ├── instructions/
│   │   └── global-AGENTS.md            # Source copy for global instructions
│   ├── skills/                         # Version-controlled skill source
│   └── agents/                         # Agent definitions, if supported/useful
│
├── config/
│   └── repositories.json              # Or YAML if an existing parser is justified
│
├── scripts/
│   ├── setup-workspace.ps1
│   ├── update-workspace.ps1
│   └── workspace-status.ps1
│
├── <actual-ui-repository-folder>/      # Nested repo; ignored by workspace Git
├── <actual-ems-repository-folder>/     # Nested repo; ignored by workspace Git
├── <actual-gms-repository-folder>/     # Nested repo; ignored by workspace Git
├── <actual-plts-repository-folder>/    # Nested repo; ignored by workspace Git
└── <actual-infrastructure-folder>/     # Nested repo; ignored by workspace Git
```

Use actual repository directory names discovered locally. The manifest should store the exact remote URLs and intended branches, without credentials or access tokens.

Prefer JSON for the initial manifest if that avoids adding a YAML parsing dependency to PowerShell. This file-format detail can be chosen during implementation.

## 5. First implementation sequence

### Phase 0 — Safe discovery and audit (inspect-only)

Before editing anything, Codex must:

1. Confirm the current parent folder path and exact product/repository folder names.
2. Check whether the parent folder already contains a `.git` directory or other important files.
3. For each of the five nested repositories, collect:
   - local path;
   - Git remote URL(s), with credentials stripped from displayed output;
   - current branch;
   - upstream tracking branch;
   - working-tree status (modified, staged, untracked);
   - latest local commit and whether it is ahead/behind its upstream, where safely detectable.
4. Never print secrets from config files, environment files, remote URLs, or local settings.
5. Inventory existing docs, `AGENTS.md`, skills, scripts, Docker/Keycloak files, and repository conventions.
6. Identify existing product/architecture documentation that should remain authoritative.
7. Produce a discovery report with proposed workspace paths, actual repository manifest values, branch uncertainties, dirty working trees, documentation inventory, and risks.
8. Make no edits, commits, branch changes, pulls, resets, cleans, or remote changes during Phase 0.

**Stop after the discovery report and ask the developer to review it before Phase 1.**

### Phase 1 — Workspace Git foundation

After the developer approves the discovery report:

1. Confirm whether the workspace Git repository already exists. Do not nest another `.git` accidentally.
2. Prepare exact `.gitignore` entries for the five actual nested repository paths before staging workspace files.
3. Verify that `git status --short --ignored` shows the nested repositories as ignored and that the workspace does not stage their source files or embedded Git repositories.
4. Create README and workspace skeleton only for confirmed shared content.
5. Prepare a repository manifest with actual remotes/branches.
6. Implement safe PowerShell setup/update/status scripts.
7. Add validation for missing Git, invalid manifest entries, inaccessible remotes, branch mismatch, dirty working trees, diverged branches, and fast-forward-only updates.
8. Scripts must not delete folders, run `git reset --hard`, run `git clean`, force-push, or overwrite uncommitted changes.
9. Test scripts first in dry-run/report mode. Do not push to GitHub unless the developer explicitly asks and confirms the target remote.

### Phase 2 — Documentation and AI context

1. Audit and map existing documentation to proposed shared documentation categories.
2. Identify authoritative sources and duplication/conflicts.
3. Draft workspace `AGENTS.md` with concise, actionable rules.
4. Draft repository-level `AGENTS.md` files based on the actual technology and standards found in each repository.
5. Add explicit pointers from repository instructions to relevant shared workspace documents. Do not assume parent instructions are inherited.
6. Create only genuinely missing product-level documentation; use `TBD` for unknown facts instead of inventing architecture.
7. Record accepted architectural decisions as ADRs only after the developer confirms them.
8. Keep global instruction source in the workspace and create a safe synchronization/copy mechanism only after verifying Codex's supported global instruction path.

### Phase 3 — Skills and agents

1. Verify current Codex skill format, discovery locations, and agent configuration support using official documentation for the installed version.
2. Audit candidate skills, their source, maintenance, instructions, scripts, dependencies, and permissions.
3. Propose which skills to reuse; do not install unreviewed skills automatically.
4. Build the six initial LifeTrack-specific skills listed above.
5. Make skills reference authoritative docs rather than duplicate them.
6. Add a validation procedure for skill metadata and installation/synchronization.
7. Define agent roles only where they add value. Begin with orchestrator, implementer(s), and reviewer/QA.

### Phase 4 — Tool integrations

1. Evaluate official GitHub MCP server and required scopes; start read-oriented/least-privilege.
2. Document setup steps, but do not place tokens in the repository.
3. Evaluate IntelliJ MCP with the installed IntelliJ version.
4. Add Playwright MCP when browser testing is in scope.
5. Defer Figma/database integrations until there is a concrete requirement.

### Phase 5 — Trial feature and operating workflow

Use one small, representative feature to validate the process end to end:

- requirements and acceptance criteria;
- impact analysis across repositories;
- implementation plan and linked GitHub issues;
- approved implementation milestone;
- isolated Codex implementation;
- tests and integration verification;
- documentation updates;
- human review and merge.

Do not choose a high-risk or architecture-changing feature for the first trial.

## 6. Required safety and quality rules for Codex

- Start with inspect-only discovery.
- Do not modify application code during workspace setup unless a later approved task explicitly requires it.
- Do not assume repository names, paths, remotes, branches, Java/Node versions, build commands, API contracts, service dependencies, or deployment architecture. Inspect them.
- Do not stage nested repository contents in the workspace Git repository.
- Do not make destructive Git changes or discard local work.
- Do not commit, push, create/modify remote repositories, or open/merge PRs without explicit developer authorization.
- Do not store API keys, passwords, OAuth tokens, private keys, `.env` files, or production secrets in the workspace repository or manifest.
- Do not grant broad MCP permissions by default.
- Do not silently change accepted architecture or ADRs.
- Report what was inspected, what changed, tests executed, tests not executed, and unresolved risks.
- Separate verified facts from assumptions and recommendations.

## 7. First prompt to paste into Codex

Use the following as the first Codex task. Open Codex with the existing LifeTrack parent folder as the working folder, then paste this prompt. Do not ask Codex to implement the whole blueprint in one pass.

> You are helping establish the AI-assisted development workspace for the LifeTrack product. Read the attached `LifeTrack_AI_Development_Handoff.md` completely before acting.
>
> **Task: Phase 0 — Safe Discovery and Audit only.**
>
> Inspect the current parent folder and its five independent Git repositories (Angular UI, EMS, GMS, PLTS, and infrastructure/Keycloak). Confirm actual paths, remotes, branches/upstreams, dirty working-tree states, and existing documentation/instructions/skills/scripts. Inventory the existing architecture and API documentation without assuming the examples in the handoff are accurate.
>
> Do not edit, create, delete, move, stage, commit, push, pull, checkout, reset, clean, or otherwise mutate any repository or file. Do not expose secrets or credentials in your report. Strip credentials from any remote URLs displayed.
>
> Produce a concise but complete discovery report containing:
> 1. Actual workspace path and whether it is already a Git repository.
> 2. A table of the five repositories: folder, remote, current branch, upstream, working-tree status, and ahead/behind status if safely available.
> 3. Existing documentation and instruction files, grouped by repository.
> 4. Existing infrastructure/Keycloak layout.
> 5. Confirmed cross-service dependencies and their evidence; label anything uncertain.
> 6. Proposed exact workspace `.gitignore` entries.
> 7. Proposed repository manifest using actual remote URLs and branches; do not invent missing values.
> 8. Risks, branch ambiguities, dirty working trees, and decisions that require developer input.
> 9. A recommended Phase 1 implementation plan.
>
> Stop after presenting the report. Wait for developer review and approval before making any changes.

## 8. What to bring back after Phase 0

Bring the Codex discovery report back to the ChatGPT planning conversation. Use it to validate:

- actual repository directory names and remotes;
- selected branch for each repository;
- whether the workspace parent is already a Git repository;
- local modifications that must be preserved;
- current documentation locations and sources of truth;
- confirmed service dependencies;
- any issues that change the proposed layout.

Then approve Phase 1 only. Continue phase by phase; do not implement the entire blueprint in one unreviewed pass.

---

## 9. Expected end state

Once the setup is complete, the developer should be able to:

1. Clone the workspace repository on a new computer.
2. Run a safe setup script to clone the five configured repositories at their configured branches.
3. Run status/update commands to inspect and synchronize clean repositories without overwriting local work.
4. Open a central Codex context for cross-service planning and separate repository contexts for implementation.
5. Give Codex consistent global, workspace, and repository-level instructions.
6. Invoke reviewed general-purpose skills and LifeTrack-specific skills.
7. Track feature-level knowledge in workspace documentation and implementation tasks in GitHub Projects/Issues.
8. Delegate approved implementation milestones to Codex while retaining control over product and architectural decisions.
