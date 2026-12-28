# Challenge 01 — Auth & signup stampede

**Scenario:** a viral campaign drives 500k signups/min, mixed with credential-stuffing bots.

## What to implement

- WAF (Front Door) rate limiting per IP on `/api/login` and `/api/signup` + managed bot rules.
- App-side idempotency key on signup (Redis `SETNX`, 24 h TTL) so retries do not double-create accounts.
- Signup handler writes the user + enqueues the welcome email to Service Bus (`signup-emails`) and returns 201.
- Cache-aside for user profile reads; sessions in Redis.
- CAPTCHA / Turnstile integration notes (where it would go; decision + trade-off).
- Password-hash cost note: bcrypt/Argon2 work factor vs CPU budget per replica.

## Failure test

1. Run `load-tests/k6-viral-spike.js` with the signup scenario (e.g. 500 VUs x 60 s).
2. Confirm: no 5xx; idempotent duplicate requests create one user; queue depth grows and drains;
   WAF rate limit returns 429 for the abusing source; autoscale adds replicas.
3. Capture: p95 latency, error rate, replica count timeline, queue depth chart.

## Done when

- Runbook `runbooks/01-auth-signup-stampede.md` filled with numbers.
- A config artifact exists in `infra/` (WAF rate-limit rule, autoscale rule) — not just a note.
