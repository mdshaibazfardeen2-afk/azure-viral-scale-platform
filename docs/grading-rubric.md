# Grading rubric

## Pass (the minimum bar)

- [ ] The app runs on Azure and is reachable over HTTPS.
- [ ] The platform is deployed from **Infrastructure as Code** in the repo (reproducible from an empty
      resource group).
- [ ] GitHub Actions CI/CD deploys cleanly through **OIDC** — no secrets in the repository.
- [ ] Basic monitoring exists (App Insights / Log Analytics connected; at least one alert).
- [ ] README says what the project is and how to deploy it.

## Strong hire

- [ ] **Viral-spike design:** CDN/Front Door caching, Redis cache-aside, queue-backed slow writes,
      bounded connection pools, autoscale on HTTP concurrency + CPU with pre-warmed minimum replicas.
- [ ] **Working load-test scripts** (k6/JMeter) with recorded results: baseline → spike; p95 latency,
      error rate and autoscale timeline shown.
- [ ] **All five challenges** delivered: artifact + failure test + runbook each.
- [ ] **Honest RPO/RTO** and **cost trade-offs** written up (baseline vs spike), with budget alerts.
- [ ] **Chaos drill log**: one intentional failure (kill replica / throttle Redis) with alert firing and
      recovery time measured.
- [ ] **ADRs** explain the "why" behind SQL/NoSQL, compute choice, caching/rate-limiting, identity.
- [ ] Least-privilege identity: Managed Identity for the app, no passwords in environment variables,
      no long-lived secrets for CI.

## Red flags

- Secrets, connection strings, SAS tokens or `.pfx` files committed to the repo.
- Manual portal changes not reflected in IaC.
- Claims ("handles 10M users") with no load-test or evidence.
- Copy-pasted architecture with no explanation of failure modes or cost.
- Deployments that need someone to click through the Azure portal.

## Scoring guide (1–5 each)

| Area | 1 | 3 | 5 |
|---|---|---|---|
| IaC quality | portal-only | one big template | modular, parameterised dev/prod, no secrets |
| CI/CD | manual deploy | Actions deploy with secret | OIDC, validate + deploy + rollback |
| Scale design | none | autoscale rules | edge cache + Redis + queue + pool limits + tested |
| Resilience | none | backup noted | failover / read replica, RPO/RTO, tested drill |
| Security | secrets in repo | some RBAC | Managed Identity, least privilege, VNet/PE, WAF |
| Observability | none | App Insights | traces, dashboards, p95/p99 alerts, error budget |
| Communication | bare README | README + diagrams | ADRs, runbooks, cost report, demo video |

**Strong hire = 28+/35 with no red flags.**
