# ADR 0004 — Identity and secrets: GitHub OIDC + Managed Identity

**Status:** Accepted

## Context

The repo must contain no secrets, and a compromised container must not be able to read credentials or reach
data stores it does not need.

## Decision

1. **GitHub Actions → Azure: OIDC federation** (`azure/login@v2` with `id-token: write`). No service
   principal client secret is ever stored. The app registration trusts the GitHub issuer for
   `repo:<owner>/<repo>:ref:refs/heads/main`; the three IDs live in repository **variables**.
2. **App → Azure: User-Assigned Managed Identity** (`identity.bicep`). The Container App runs under this
   identity; RBAC/data-role access to Azure SQL / Storage / Key Vault is **planned** (not in the Bicep yet;
   Key Vault is not deployed yet) — no passwords in environment variables.
3. **Least privilege**: Contributor only on the target resource group for the deployment identity
   (not subscription owner); the app identity gets only the data-plane roles it needs.
4. **Blast-radius containment** (challenge 4 — **planned**): Container Apps environment in the VNet (defined
   in Bicep); data stores reachable via Private Endpoints (pe-subnet exists; no endpoint resources yet); Key
   Vault (not deployed yet); audit via Activity Log + App Insights.

## Consequences

- No secret rotation toil for CI/CD; federated credential scope can be tightened (branch/environment).
- Managed Identity requires RBAC role assignments in the template (or a bootstrap step) — `Contributor` does
  not imply data-plane access.
- During an incident, disabling the identity/role assignment is a fast containment step (runbook 04).

## Alternatives considered

| Option | Why not |
|---|---|
| Service principal secret in GitHub Secrets | A stored secret can leak; rotation overhead |
| SAS tokens / shared keys | Same problems; SAS leaks are hard to trace |
| SQL login + password in app settings | Password rotation, easy to expose in logs/env |
