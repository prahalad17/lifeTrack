# LifeTrack workspace instructions

- LifeTrack is one evolving product composed of multiple independent Git repositories. Each application and infrastructure project keeps its own history and working tree.
- Distinguish business intent, documented design, and actual implementation. Inspect relevant repositories and evidence before proposing implementation; identify every affected repository for cross-service work.
- Use controlled architectural autonomy: make routine choices within accepted direction, and get developer approval before significant changes to service boundaries, security, API compatibility, data ownership, or deployment topology.
- Preserve existing user changes. Do not modify unrelated repositories. Never automatically stage, commit, or push.
- Keep service-specific documentation in its owning repository and product-wide/cross-repository knowledge here. Update relevant documentation with implementation changes and report conflicts rather than silently resolving them.
- When working inside a nested repository, locate the enclosing LifeTrack workspace and consult its relevant instructions and shared documentation, as well as the nested repository's own instructions.
