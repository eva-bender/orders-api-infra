# Orders API infrastructure

Terraform for the Orders API: a containerized REST API running on the existing AKS clusters, exposed through API Management, with configuration in App Configuration and secrets in Key Vault.

The repository covers dev, QA and prod. The `secrets-config` module is implemented in full; the other modules are skeletons with real inputs and outputs and their planned resources listed as comments. Nothing here needs an Azure account to check locally: every environment passes `terraform init -backend=false` and `terraform validate` (init downloads the pinned modules from this GitHub repository).

## Repository layout

```
envs/
  dev/  qa/  prod/          one root module per environment: its own values, state and provider config
modules/
  secrets-config/           FULL: App Configuration, Key Vault, pod identity (Workload Identity), access, audit logs
  apim/                     skeleton: API Management, API v1 with versioning, Entra app registration, JWT + rate-limit policy
  storage/                  skeleton: Blob Storage for order documents (Bonus 1)
  monitoring/               skeleton: Application Insights and alerts
docs/
  kubernetes-example.yaml   how the module's outputs reach the pod
ASSUMPTIONS.md              assumptions and design decisions, with the reason for each
```

## How environments differ

Every environment runs the same code. `main.tf`, `variables.tf`, `providers.tf`, `versions.tf` and the lock file are identical in `envs/dev`, `envs/qa` and `envs/prod`; only two files differ:

- `terraform.tfvars`: the environment's values (subscription, existing cluster and network, APIM SKU, rate limit, who may write secrets and config). Non-secret only, so it is committed.
- `backend.hcl`: where the environment's state lives (`tfstate-dev`, `tfstate-qa`, `tfstate-prod` containers in the existing state storage account, accessed with Entra ID instead of storage keys).

| | dev | QA | prod |
|---|---|---|---|
| Subscription | dev | QA | prod |
| State container | `tfstate-dev` | `tfstate-qa` | `tfstate-prod` |
| APIM SKU | `Developer_1` | `Developer_1` | `Premium_1` |
| Partner rate limit (calls/min) | 100 | 100 | 600 |
| Config writers | pipeline + developers | pipeline | pipeline |

Existing infrastructure from the brief is read, never created: AKS and the private endpoint subnet through data sources, shared resources (Log Analytics, private DNS zones) by resource ID.

Environments consume modules through pinned git tags (`?ref=secrets-config/v1.0.0`), not local paths. A module change reaches an environment only when its ref is bumped, so it is promoted dev -> QA -> prod one PR at a time, and a rollback is reverting the ref.

To check an environment:

```
cd envs/dev
terraform init -backend=false
terraform validate
```

## Config and secrets

Today everything is in `appsettings.json`, so the secrets end up in Git history and in every container image built from it. The recommendation: split config from secrets, keep both out of Git and out of the container image, and let the pod fetch them at runtime with its own identity.

### Where config and secrets live, and how they reach the pod

| What | Where | Examples |
|---|---|---|
| Non-secret config | Azure App Configuration (one store per environment) | Log level, feature flags, URLs |
| Secrets | Azure Key Vault (one vault per environment), referenced from App Configuration | DB connection string, partner webhook secret |
| Bootstrap | Kubernetes ConfigMap | Only the App Configuration endpoint and the label to load |

```
ConfigMap (endpoint + label)
   │
Pod starts → Azure SDK with Workload Identity (no stored credentials)
   ├─► App Configuration: config keys + Key Vault references
   └─► Key Vault: secret values (the SDK resolves the references itself)
```

The pod's identity has read access to both stores and nothing else. Both stores are private-only (private endpoints, public access off, access keys off). See [docs/kubernetes-example.yaml](docs/kubernetes-example.yaml) for the ServiceAccount, ConfigMap and Deployment wiring.

Nothing secret is in Git, in the image, in environment variables or in Terraform state.

### Different values per environment from the same code

- Infrastructure: the same modules, different `terraform.tfvars`, so each environment gets its own stores.
- App: the same container image is built once and promoted; each environment's ConfigMap points to that environment's App Configuration store.
- Values: the code always reads the same key names (`LogLevel`, `Partner:WebhookSecret`); which store it reads decides the value (`Debug` in dev, `Warning` in prod).

Config keys are managed as code: one file per environment in the app repository (`config/dev.json`, `config/qa.json`, `config/prod.json`), with secrets only as Key Vault reference URIs. The app's pipeline imports them into the matching store. Terraform creates the stores and the access, not the keys.

### Who can read prod secrets

| Who | Prod secrets |
|---|---|
| The prod Orders API pod | Read (`Key Vault Secrets User`), only through its own service account in the prod cluster |
| Dev and QA workloads | No access: separate subscription, vault and identity |
| People | No standing access |
| Secret writers (small prod group) | Can set values (`Key Vault Secrets Officer`), separate from readers |
| Terraform / CI | Manage the vault, but have no data-plane role, so they cannot read secrets |

Every role is scoped to a single vault or store. The vault is reachable only from inside the VNet, and every read and write is audited in the shared Log Analytics workspace.

### Adding, promoting and rotating a secret

The reference is promoted; the value never is. Prod's database password must never be dev's.

1. Add: the developer adds code that reads the new key, and a PR adds a Key Vault reference for it to `config/dev.json`. A secret writer sets the dev value in the dev vault.
2. Promote: the same reference goes into `config/qa.json`, then `config/prod.json`, through PRs. Each environment's secret owner sets that environment's value. A missing value fails the deployment at startup, not later.
3. Rotate: add a new version of the secret in Key Vault. References are versionless, so the app picks up the new version on its next refresh or rolling restart, with no code or config change. For the partner webhook secret, accept the old and new values during an overlap window while the partner switches. Secrets can get expiry dates and alerts before they expire.

The best rotation is none: assuming the database supports Entra ID authentication (Azure SQL and PostgreSQL do), the target state is the pod connecting with its managed identity and no password at all.

### What changes for the developer

- `appsettings.json` keeps only safe local defaults.
- Config changes are PRs to `config/<env>.json`; developers may edit the dev store directly to experiment.
- Code reads config the same way as before (.NET configuration), with the App Configuration provider added at startup.

## Authentication flow

One app registration represents the API. Every caller has its own app registration and is granted access to it.

### Signed-in user

1. The user signs in to the frontend (its own app registration) with their company Entra ID account (authorization code flow with PKCE).
2. The frontend requests a token for the Orders API's delegated scope `Orders.ReadWrite`.
3. Entra issues an access token: `aud` = the Orders API, `scp` = `Orders.ReadWrite`, `oid` = the user.

### Partner app

1. Each partner has its own app registration in our tenant, assigned the app role `Orders.Partner`. Its credential (preferably a certificate) is issued at onboarding, never through Terraform.
2. The partner app authenticates as itself (client credentials flow), with no user involved.
3. Entra issues an access token: `aud` = the Orders API, `roles` = `Orders.Partner`, `azp` = the partner's client ID.

### What APIM checks

APIM is the front door: it checks every token, counts partner calls, and routes by version.

1. Check (`validate-jwt`): valid signature (Entra's public keys), issuer = our tenant, audience = the Orders API. Otherwise 401. The token must also carry the user scope (`scp` = `Orders.ReadWrite`) or the partner role (`roles` = `Orders.Partner`). Otherwise 403.
2. Count (`rate-limit-by-key`): only for partner tokens (`roles` contains `Orders.Partner`), keyed on the partner's client ID (`azp`). Over the limit: 429. Users are not rate-limited.
3. Route: `/orders/v1` goes to the v1 API in a version set (URL segment scheme), which forwards to the private AKS ingress. v2 is added later as a second API in the same version set. The AKS ingress is private, so callers can't bypass APIM.

### How the pod authenticates to Azure

AKS Workload Identity, with no stored credentials:

1. The pod runs as service account `orders-api` in namespace `orders-api`, annotated with the managed identity's client ID, and labeled `azure.workload.identity/use: "true"`.
2. The Workload Identity webhook injects the client ID, tenant ID and a short-lived Kubernetes service account token signed by the cluster.
3. The Azure SDK sends that token to Entra. Entra checks it against the identity's federated credential (issuer = the cluster's OIDC issuer, subject = `system:serviceaccount:orders-api:orders-api`) and returns an Azure access token.
4. The pod calls App Configuration and Key Vault with that token; Azure RBAC allows reads only.

Anyone who can create pods in a namespace can use any service account in it, so the Orders API gets its own namespace: the namespace is the identity boundary.

## Bonus 1: file uploads

A folder like `/app/uploads` on the pod's local disk would not work with 3 replicas:

- Pod disks are temporary: files are lost on every restart, rollout or rescheduling.
- Each replica has its own disk: a file uploaded through one pod is missing when the download hits another.
- An Azure Disk (persistent volume) doesn't fix it: a disk attaches to one node at a time (`ReadWriteOnce`), so 3 replicas on different nodes can't share it. Azure Files could be shared, but Blob Storage is the better fit for documents: built for objects, cheaper at scale, and accessed with the pod's identity instead of a mounted share.

Instead, I recommend the API stores files in Azure Blob Storage (the `storage` module):

- One private container for order documents, shared by every replica, durable, with versioning and soft delete.
- The pod uses the same Workload Identity, with `Storage Blob Data Contributor` scoped to that container only. Shared keys are disabled and the account is private-only.
- The API validates type (PDF, images) and size (up to 20 MB) before writing, and stores blobs under the order ID.
- Downloads are streamed through the API, which checks the caller's access on every request; the storage account stays private-only.

### Further considerations
- Retention: a lifecycle management policy moves old documents to a cheaper storage tier and deletes them after the business or legal retention period.
- Malware scanning: Microsoft Defender for Storage scans every upload, and the API serves only files marked clean.

## Bonus 2: GitOps deployment

Interview discussion only, per the brief. Short version: Argo CD pulls the desired state from a GitOps repository (one instance for dev and QA, one for prod), images are built once and promoted by PRs that bump the tag per environment, and rollback is a git revert in the GitOps repo or a custom CI/manual change to set the previous/older stable prod version of the image.

**Disclaimer:** I provide my answers based on a working implementation I already performed for a production-grade project across multiple environments. GitOps deployment strategies vary across companies and generally depends on the size of the project, components and company needs. 

## Assumptions and design decisions

Where the brief was unclear, I made assumptions and documented each design decision with its reason.

See [ASSUMPTIONS.md](ASSUMPTIONS.md).


## Next steps

- CI for this repository: `terraform fmt -check`, `validate`, `tflint` and a security scanner on every PR; `plan` posted to the PR; `apply` per environment with approval for prod. Run shellcheck if shell scripts are added.
- Implement the skeleton modules (`apim`, `storage`, `monitoring`) the same way as `secrets-config`.
- A composition module to remove the duplicated wiring across environments.
