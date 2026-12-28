# ADR 0002 — Azure Container Apps for the API

**Status:** Accepted

## Context

The API must run cheaply when idle (10k users baseline) and scale out fast when a 10M-user spike hits,
without a cluster team to operate.

## Decision

**Azure Container Apps** (Consumption plan) runs the containerised API:

- **Dev:** `minReplicas = 0` (scale to zero), `maxReplicas = 3`, 0.25 vCPU / 0.5 GiB.
- **Prod:** `minReplicas = 2` (pre-warmed — cold starts hurt the first minutes of virality),
  `maxReplicas = 30`.
- Autoscale rules: **HTTP concurrent requests** (KEDA `http` scaler) + **CPU utilisation, custom type `cpu`, 70%** — the CPU rule is only added when `minReplicas > 0` (prod); dev is HTTP-only because a CPU rule cannot scale from zero.
- The app is stateless (design): sessions in Redis, uploads in Blob Storage (**planned** — not in the Bicep yet), slow work on Service Bus (queue defined; consumer **planned**).

## Consequences

- No cluster to patch or upgrade; billed per second of consumption.
- Revision-based deployments enable traffic splitting (canary) and instant rollback.
- Container image must be small and start fast (< 5 s target).
- The subnet must be delegated to `Microsoft.App/environments` when using VNet integration.

## Alternatives considered

| Option | Why not |
|---|---|
| App Service (P1v3) | Simple and familiar, but baseline cost is higher (no true scale-to-zero) and scaling is slower |
| AKS | Most control, but the operational overhead (nodes, upgrades, networking) does not fit a 2-week solo delivery |
| Azure Functions | Good for event handlers (queue consumer) but not the primary HTTP API |
| VM + nginx | Cheapest per vCPU on paper, but no autoscale, health management or zero-downtime deploys; the classic failure in the brief |
