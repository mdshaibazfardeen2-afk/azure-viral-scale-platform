# Architecture Decision Records

| # | Decision | Status |
|---|---|---|
| [0001](0001-database-choice.md) | Azure SQL as the primary database (not Cosmos DB) | Accepted |
| [0002](0002-compute-platform.md) | Azure Container Apps for the API (not App Service / AKS) | Accepted |
| [0003](0003-edge-caching-and-rate-limiting.md) | Front Door + Redis + Service Bus for the spike | Accepted |
| [0004](0004-identity-and-secrets.md) | GitHub OIDC for CI/CD; Managed Identity for the app | Accepted |

Format: **Status · Context · Decision · Consequences · Alternatives considered**. Add a new ADR for every
significant change (never edit an accepted one — supersede it).
