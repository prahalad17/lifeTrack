# Development workflow

## Before changing code

1. Read workspace `AGENTS.md`, the relevant service instructions, and the service's current documentation.
2. Inspect the relevant code and current Git status in every affected repository. Preserve existing changes and identify the repository that owns each implementation.
3. For cross-service work, trace producer and consumer code, contract DTOs, authentication, persistence ownership, and integration status. Treat missing evidence as unverified.
4. State material assumptions, requirements, affected repositories, and compatibility risks. Obtain developer approval before significant changes to architecture, service boundaries, security, data ownership, deployment topology, or breaking contracts.

## During implementation

- Make the smallest coherent change in the owning repository. Do not modify unrelated repositories or stage nested repository contents in the workspace root.
- Keep service-specific API, domain, testing, and deployment guidance in that repository. Update shared docs only for product-wide or cross-repository information.
- Update relevant documentation alongside implementation. When sources disagree, report the conflict and ask for a decision rather than silently choosing a source.
- Do not automatically stage, commit, push, fetch, or switch branches. Preserve all pre-existing worktree changes.

## Verification and completion

- Run checks appropriate to the changed code and repository instructions. Report the exact checks run and any checks not run.
- For cross-service work, verify both contract ends and the integration checkpoint; a receiver or producer alone does not establish a working integration.
- Inspect Git status again in each affected repository. Summarize changed files, evidence, assumptions, decisions needed, and verification results.
