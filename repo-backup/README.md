# Azure DevOps Repository Backup to Azure Storage

A ready-to-deploy solution that **automatically backs up all Git repositories** in an
Azure DevOps project to a secured Azure Storage account on a **scheduled basis**.

It uses a native Azure Pipeline (cron schedule) that:

1. Enumerates every Git repository in the project via the Azure DevOps REST API.
2. Creates a full **mirror** of each repo and packages it as a single `.bundle` file
   (a complete, restorable Git snapshot — all branches, tags and refs).
3. Uploads the bundles to an Azure Storage blob container using a secure, key-less
   Azure service connection (Microsoft Entra ID / workload identity).
4. Relies on storage-side **redundancy, encryption, versioning and soft-delete** for
   disaster recovery.

```
┌────────────────────┐   System.AccessToken    ┌──────────────────────┐
│  Azure Pipeline    │ ──────────────────────► │  Azure Repos (Git)   │
│  (cron schedule)   │   git clone --mirror     │  all project repos   │
└─────────┬──────────┘                          └──────────────────────┘
          │ git bundle --all
          ▼
   *.bundle files
          │ AzCopy / az storage (Entra ID, key-less)
          ▼
┌────────────────────────────────────────────────────────────┐
│  Azure Storage account (GZRS, HTTPS-only, TLS 1.2,          │
│  Shared Key disabled, versioning + soft-delete enabled)     │
└────────────────────────────────────────────────────────────┘
```

---

## Repository contents

| Path | Description |
| --- | --- |
| [azure-pipelines.yml](azure-pipelines.yml) | Scheduled backup pipeline (the entry point). |
| [scripts/backup-repos.sh](scripts/backup-repos.sh) | Backup logic for Linux agents (Bash + AzCopy). |
| [infra/main.bicep](infra/main.bicep) | Bicep template that provisions a hardened storage account + container. |
| [infra/main.parameters.json](infra/main.parameters.json) | Parameters for the Bicep deployment. |
| [.gitignore](.gitignore) | Excludes local backup artifacts from source control. |

---

## Prerequisites

- An **Azure subscription** and permission to create a storage account.
- An **Azure DevOps project** containing the Git repositories to back up.
- The **Azure CLI** (`az`) installed locally for the one-time infrastructure deployment.

---

## Setup — step by step

### 1. Provision the storage account (one time)

Deploy the hardened storage account and container with Bicep:

```bash
az login

# Create (or reuse) a resource group
az group create --name rg-ado-backup --location westeurope

# Deploy the storage account + container
az deployment group create \
  --resource-group rg-ado-backup \
  --template-file infra/main.bicep \
  --parameters infra/main.parameters.json
```

The template provisions, by default:

- **GZRS** redundancy (geo-redundant across regions) for disaster recovery.
- **HTTPS-only**, **minimum TLS 1.2**, **Shared Key access disabled** (Entra ID only).
- **Public blob (anonymous) access disabled**.
- **Blob versioning**, **blob soft-delete (14 days)** and **container soft-delete (14 days)**.
- A private container named `repo-backups`.

Note the storage account name and container name from the deployment output.

### 2. Create the Azure service connection

In Azure DevOps: **Project settings → Service connections → New service connection →
Azure Resource Manager → Workload identity federation (recommended)**.

- Scope it to the subscription / resource group that holds the storage account.
- Name it (e.g. `sc-ado-backup`) — you'll reference this name in the pipeline.
- Grant the connection's identity the **Storage Blob Data Contributor** role on the
  storage account:

  ```bash
  az role assignment create \
    --assignee <service-connection-app-id> \
    --role "Storage Blob Data Contributor" \
    --scope $(az storage account show -n <storageAccountName> -g rg-ado-backup --query id -o tsv)
  ```

### 3. Allow the pipeline to read the repositories

The pipeline uses the build identity's OAuth token (`System.AccessToken`) to list and
clone repos. Grant the build service **Read** access:

- **Project settings → Repositories → Security**, select
  **`<Project> Build Service (<org>)`**, set **Read** = *Allow*.
- The pipeline already sets `persistCredentials: true` so Git can authenticate.

### 4. Add the pipeline

1. Push this repository to Azure DevOps (or import it).
2. **Pipelines → New pipeline → Azure Repos Git →** select this repo →
   **Existing Azure Pipelines YAML file** → choose `/azure-pipelines.yml`.
3. Edit the pipeline **variables** at the top of `azure-pipelines.yml`:
   - `azureServiceConnection` → the service connection name from step 2.
   - `storageAccountName` → your storage account name.
   - `containerName` → `repo-backups` (or your chosen container).
4. Save and run once to validate, then let the schedule take over.

### 5. Review the schedule

The pipeline is scheduled via cron in `azure-pipelines.yml`:

```yaml
schedules:
  - cron: "0 2 * * *"      # every day at 02:00 UTC
    displayName: Daily repo backup
    branches:
      include:
        - main
    always: true            # run even with no new commits
```

> Cron times are **UTC**. Adjust the expression for your desired window. Azure DevOps
> allows up to ~1000 scheduled runs per pipeline per week.

---

## Restoring a repository from a backup

Each backup is a self-contained Git bundle. To restore:

```bash
# Download the desired bundle from the storage container, then:
git clone my-repo-2026-06-19.bundle restored-repo
cd restored-repo

# Point it at a new (empty) Azure DevOps repo and push everything
git remote set-url origin https://dev.azure.com/<org>/<project>/_git/<new-repo>
git push --mirror origin
```

A bundle created with `--all` contains every branch and tag, so the restored repository
is a faithful copy of the original.

---

## Security & compliance notes

- **No secrets in the pipeline.** Repo access uses the short-lived `System.AccessToken`;
  storage access uses a federated service connection — **no storage keys or PATs** are stored.
- Storage is **encrypted at rest** (AES-256) and **in transit** (TLS 1.2+). You can add
  customer-managed keys (Key Vault) by extending `infra/main.bicep` if required.
- Consider adding a **resource lock** and **Microsoft Defender for Storage** on the
  account, and restricting network access with **firewall rules / private endpoints**.

For the full list of official Microsoft documentation backing each of these choices, see
the reference at `../OFFICIAL_DOCS_REFERENCE.md`

---

## Customization

| Goal | What to change |
| --- | --- |
| Back up a different project | Set `System.TeamProject` is automatic; for cross-project use, parameterize the org/project in the script. |
| Keep backups longer / apply tiering | Add a **lifecycle management policy** to the storage account (move to Cool/Archive, delete after N days). |
| Back up multiple projects/orgs | Loop over a list of projects in the script and pass per-project PATs/identities. |
| Run on a self-hosted agent | Change `pool` in `azure-pipelines.yml` to your agent pool. |
