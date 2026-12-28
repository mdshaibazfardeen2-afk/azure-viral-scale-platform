# Runbooks

Incident playbooks for the five challenges. Every runbook follows the same structure:
**symptom -> detection -> immediate mitigation -> diagnosis -> rollback / recovery -> validation -> post-incident.**

| # | Playbook |
|---|---|
| 1 | [01-auth-signup-stampede.md](01-auth-signup-stampede.md) |
| 2 | [02-database-failover.md](02-database-failover.md) |
| 3 | [03-bad-deploy-rollback.md](03-bad-deploy-rollback.md) |
| 4 | [04-secret-leak-containment.md](04-secret-leak-containment.md) |
| 5 | [05-observability.md](05-observability.md) |

Keep them short and executable during an incident. Replace every `<fill-in>` with the real command/name once
tested.
