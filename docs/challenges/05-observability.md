# Challenge 05 — Observability under blindness

**Scenario:** users report "the site is slow" — and without good telemetry you have no idea why.

## What to implement

- Application Insights connected (connection string / Managed Identity reference) with distributed tracing
  across Front Door -> API -> DB/Redis.
- Alerts: p95 latency > threshold, 5xx rate > threshold, Container Apps replica count at max, queue depth, DB DTU.
- One dashboard (Azure Workbook) + an **error-budget** calculation exported to `docs/evidence/`.
- Structured logs with request id correlation; sampling tuned so a spike does not blow Log Analytics cost.

## Failure test

1. Throttle Redis / add artificial latency and confirm alerts fire and the dashboard shows which dependency
   is slow (not just "it is slow").
2. Record the time from fault injection -> alert -> diagnosis, and the query used.

## Done when

- `runbooks/05-observability.md` contains the alert -> diagnosis -> fix flow, with the actual alert names.
