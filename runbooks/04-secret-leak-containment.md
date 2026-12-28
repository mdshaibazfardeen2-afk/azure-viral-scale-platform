# Runbook 04 — Secret leak & blast-radius containment

**Symptoms:** secret in git/commit, leaked token, unknown sign-in/activity, container compromise.

## Containment (minutes)
1. **Revoke** the exposed credential: disable the managed identity role assignment or rotate the secret in Key Vault.
   `az role assignment delete --assignee <identity-object-id> --role <role> --scope <scope>`
2. If a GitHub OIDC trust is suspected: delete the federated credential (breaks CI until fixed).
3. Isolate the workload: scale the Container App to 0 or route traffic away (Front Door).
4. Check activity log for the identity: `az monitor activity-log list --caller <object-id> --start-time <ts>`.

## Diagnosis
- Which secret? Where exposed (commit/branch, logs, image)? Use `git log -p` / GitHub secret scanning alerts.
- Blast radius: what could that identity reach? (`az role assignment list --assignee ...`).

## Rotation
- Create new credential, update Key Vault/env references; verify app works; delete old.
- Purge the secret from git history if committed (`git filter-repo`) and force-push; tell collaborators to re-clone.

## Validation
- Old credential rejected; new one works; no unknown activity in the log.

## Post-incident
- Enable GitHub push protection; add scanning; document the time-to-contain.
