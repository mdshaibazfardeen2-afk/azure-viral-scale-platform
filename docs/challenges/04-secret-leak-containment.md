# Challenge 04 — Secret leak & blast-radius containment

**Scenario:** the app container is compromised. What can the attacker reach?

## What to implement

- **Managed Identity** for the app (no passwords in env vars). Roles only as needed (data-plane roles).
- VNet integration for the Container Apps environment; **Private Endpoints** for SQL / Redis / Key Vault
  (or a documented firewall restriction for the starter).
- Key Vault for any required secret, accessed via Managed Identity (reference, not value, in app config).
- No secrets in git: `.gitignore`, secret scanning (GitHub push protection), OIDC for Actions.
- Containment steps prepared: disable the identity / remove role assignments / isolate revision.

## Failure test

1. Simulate: run a command in the container that tries to reach the DB with no identity credential
   (metadata service blocked; no connection string in env) — show it fails.
2. Simulate a leaked token: revoke the identity assignment and show the app can no longer connect; restore.
3. Record the activity-log query used to audit the identity.

## Done when

- `runbooks/04-secret-leak-containment.md` lists contain -> rotate -> audit -> restore steps.
