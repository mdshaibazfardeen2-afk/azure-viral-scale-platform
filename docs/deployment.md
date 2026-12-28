# Deployment — Azure + GitHub OIDC (no stored Azure credentials; the SQL admin password is a GitHub secret)

## 1. Prerequisites

- Azure subscription where you can create a resource group and role assignments.
- Azure CLI (`az`) with Bicep: `az bicep install`.
- GitHub CLI (`gh`) or the GitHub web UI.
- k6 for load tests: <https://k6.io/docs/get-started/installation/>

## 2. First manual deploy (checkpoint)

```bash
az login
az group create -n rg-viral-dev -l uksouth
export SQL_ADMIN_PASSWORD='<strong-password>'

az deployment group create \
  --resource-group rg-viral-dev \
  --template-file infra/bicep/main.bicep \
  --parameters infra/bicep/environments/dev.bicepparam \
  --parameters sqlAdminPassword="$SQL_ADMIN_PASSWORD"
```

The template creates: Log Analytics + App Insights, managed identity, VNet + subnet, service bus queue,
Azure SQL server + database, Container Apps environment + app, Front Door profile/endpoint/origin/route - plus Azure Managed Redis **only when `deployRedis = true`** (off by default in dev; Balanced_B0 when enabled).
Outputs (`az deployment group show -g rg-viral-dev -n main --query properties.outputs`) give the Front Door
endpoint URL and the Container App FQDN.

## 3. GitHub OIDC federation (so Actions deploy without secrets)

Create an app registration with a federated credential for the `main` branch, give it Contributor on the
resource group (or subscription), and put the three IDs as **repository variables** (not secrets).

```bash
# 3a. app registration + service principal
APP_ID=$(az ad app create --display-name "gh-viral-scale" --query appId -o tsv)
az ad sp create --id "$APP_ID"

# 3b. federated credential for pushes to main
az ad app federated-credential create --id "$APP_ID" --parameters '{
  "name": "github-main",
  "issuer": "https://token.actions.githubusercontent.com",
  "subject": "repo:<GITHUB_OWNER>/<REPO_NAME>:ref:refs/heads/main",
  "audiences": ["api://AzureADTokenExchange"]
}'

# 3c. role assignment on the resource group
SUB_ID=$(az account show --query id -o tsv)
az role assignment create --assignee "$APP_ID" --role Contributor \
  --scope "/subscriptions/$SUB_ID/resourceGroups/rg-viral-dev"
```

Add GitHub **variables** (`Settings → Secrets and variables → Actions → Variables`):

| Variable | Value |
|---|---|
| `AZURE_CLIENT_ID` | `$APP_ID` |
| `AZURE_TENANT_ID` | `az account show --query tenantId -o tsv` |
| `AZURE_SUBSCRIPTION_ID` | `$SUB_ID` |
| `AZURE_RESOURCE_GROUP` | `rg-viral-dev` |
| `AZURE_LOCATION` | `uksouth` |

Add **one secret** for the SQL admin password used by the deployment:
`SQL_ADMIN_PASSWORD` (Settings → Secrets → Actions → Secrets).

## 4. Workflows

| Workflow | Trigger | What it does |
|---|---|---|
| `validate.yml` | PR / push | Bicep build (`az bicep build`) + `node --check` of the starter API |
| `deploy.yml` | push to `main`, manual | OIDC login (`azure/login@v2`) → `az deployment group create` with `dev.bicepparam` → smoke `GET /health` |
| `rollback.yml` | manual | Points Container App traffic to the last good revision (`az containerapp revision list` → `az containerapp ingress traffic set`) |

## 5. Prod environment

Copy `environments/dev.bicepparam` → `prod.bicepparam` (already included) and deploy to `rg-viral-prod`
with a GitHub **environment** named `prod` requiring reviewers. The prod parameters file changes:
`minReplicas = 2`, `maxReplicas = 30`, Azure Managed Redis Balanced_B1 with high availability, SQL higher SKU, Container Apps CPU/memory per replica.

## 6. Never commit

- `.pfx`, `.pem`, `.key`, `.env`, connection strings, SAS tokens, service principal passwords.
- If a secret leaks: rotate it, revoke the credential, check Azure Activity Log (see runbook 04).
