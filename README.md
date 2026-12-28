# LifeTrack workspace

This parent repository holds product-level knowledge and coordination files for LifeTrack. The Angular UI, EMS, GMS, PLTS, and infrastructure projects remain independent Git repositories with their own histories, remotes, branches, and working trees.

## Repository catalogue

| Repository | Local path | Configured branch | Synchronization |
|---|---|---|---|
| UI | `life-track-ui` | `main` | Enabled; branch observed locally, remote state not freshly verified |
| EMS | `execution-management-service` | `release/V1` | Enabled; branch observed locally, remote state not freshly verified |
| GMS | `goal-management-service` | `master` | Enabled; branch observed locally, remote state not freshly verified |
| PLTS | `life-tracking-system` | `master` | Enabled; branch observed locally, remote state not freshly verified |
| Infrastructure | `life-track-infra` | Pending verification | Disabled until a remote branch is confirmed |

Exact remotes and synchronization metadata are recorded in `config/repositories.json`. Application branches reflect local branch and upstream inspection. The infrastructure checkout has an unborn local `main` branch and no upstream, so no infrastructure branch is asserted in the manifest.

## Repository boundaries

The workspace Git root is this directory. The five application and infrastructure directories are separately initialized Git roots and are excluded from this repository by the root `.gitignore`. Do not add them as submodules or stage their contents in the workspace repository. Make service changes inside the corresponding repository and review that repository's own status before and after work.

## Shared knowledge and AI workflows

- Product context and unresolved scope: `docs/product/`
- Repository and integration snapshots: `docs/architecture/`
- Shared workflow and documentation rules: `docs/engineering/`
- Feature planning template: `docs/features/FEATURE_TEMPLATE.md`
- Canonical workspace skills: `.agents/skills/`; see `ai/skills/README.md`
- Optional global Codex context installation: `scripts/install-codex-context.ps1` (report-only unless run with `-Apply`)

## Initialization

1. Open this directory as the workspace root and inspect its Git status.
2. Run `powershell -NoProfile -File .\scripts\workspace-status.ps1`.
3. Run `powershell -NoProfile -File .\scripts\setup-workspace.ps1` to see what is present or would need cloning. The script is report-only by default.
4. Use `-Apply` only when a repository is missing, its configured branch is verified, and the target path does not already exist. Setup never replaces an existing directory.

The current local workspace repository has no commit or upstream. Confirm its remote branch state before creating a first commit or changing workspace history.

## Synchronization

Run `workspace-status.ps1` to inspect local state. `update-workspace.ps1` is report-only by default. It skips dirty repositories, repositories without a valid `HEAD`, branch mismatches, disabled entries, and repositories without the configured upstream. Review its report, then use `-Apply` only when the listed repositories are safe to update. Apply mode fetches the configured branch and uses fast-forward-only merges; it never switches branches, resets, rebases, stashes, commits, or pushes.

## Current limitations

- Remote branch state for the parent and infrastructure remotes could not be checked during preflight because of a network/DNS/proxy failure.
- Infrastructure synchronization remains disabled until its intended remote branch is verified.
- UI, EMS, and PLTS have existing uncommitted changes. Scripts report and skip dirty repositories.
- This workspace does not replace repository-specific API, domain, security, or deployment documentation. Shared architecture notes should distinguish intended, documented, and implemented behavior.
- Four initial instruction-only skills are maintained in `.agents/skills/`. They do not replace repository-specific instructions or standards.
