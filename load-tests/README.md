# Load tests (k6)

`k6-viral-spike.js` runs two scenarios in parallel:

| Scenario | What it does |
|---|---|
| `browse` | constant read traffic (`GET /health`) — the steady baseline |
| `spike` | ramping arrival rate: 10/s → 50/s → 200/s → **500/s** → cool-down, each iteration signs up, logs in and reads |

Thresholds (the run fails if broken): `http_req_failed < 5 %`, `p(95) < 800 ms`, `errors < 5 %`.

## Run

```bash
# Install k6:  https://k6.io/docs/get-started/installation/

# Full run (3 min 30 s) against the Front Door endpoint
k6 run load-tests/k6-viral-spike.js -e BASE_URL=https://<frontdoor-endpoint>

# Quick smoke run (35 s)
k6 run load-tests/k6-viral-spike.js -e BASE_URL=https://<frontdoor-endpoint> -e QUICK=1

# Save results for the repo (summary + raw JSON)
k6 run load-tests/k6-viral-spike.js -e BASE_URL=https://<frontdoor-endpoint> \
  --out json=docs/evidence/k6-$(date +%Y%m%d-%H%M).json | tee docs/evidence/k6-summary.txt
```

## What to capture as evidence

- `k6-summary.txt` — p95/p99 latency, error rate, max VUs.
- A screenshot of Container Apps replica count during the run (autoscale timeline).
- Application Insights query: p95 by operation for the spike window.
- App Insights dependency failures (SQL/Redis) during the spike, if any.

Record the numbers in [`docs/cost-report.md`](../docs/cost-report.md) and the challenge runbooks.
