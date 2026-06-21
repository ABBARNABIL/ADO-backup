# Official Microsoft Documentation Reference

A curated list of official Microsoft Learn (and official Git) documentation covering:
Azure Repos (Git), repository backup/mirroring, Azure Pipelines setup, Azure Storage
account & container creation, storage security, encryption, and disaster recovery.

All links below were verified against the live Microsoft Learn site.

---

## 1. Azure Repos (Git)

| Topic | Official documentation |
| --- | --- |
| Azure Repos Git documentation (landing) | https://learn.microsoft.com/en-us/azure/devops/repos/git/?view=azure-devops |
| What is Azure Repos? | https://learn.microsoft.com/en-us/azure/devops/repos/get-started/what-is-repos?view=azure-devops |
| Clone an existing repository | https://learn.microsoft.com/en-us/azure/devops/repos/git/clone?view=azure-devops |
| Create a new repository | https://learn.microsoft.com/en-us/azure/devops/repos/git/create-new-repo?view=azure-devops |
| Authentication overview | https://learn.microsoft.com/en-us/azure/devops/repos/git/auth-overview?view=azure-devops |
| Use SSH key authentication | https://learn.microsoft.com/en-us/azure/devops/repos/git/use-ssh-keys-to-authenticate?view=azure-devops |

---

## 2. Backing up / mirroring a Git repository

Repository backup is typically done with a **mirror clone** plus periodic `git fetch`,
or with **git bundle** for a single-file snapshot. These are core Git features
(official Git documentation).

| Topic | Official documentation |
| --- | --- |
| `git clone --mirror` (clone reference) | https://git-scm.com/docs/git-clone |
| `git fetch` (refresh a mirror) | https://git-scm.com/docs/git-fetch |
| `git bundle` (single-file repo backup) | https://git-scm.com/docs/git-bundle |
| `git push --mirror` (push a mirror to another remote) | https://git-scm.com/docs/git-push |
| Git internals – maintenance and data recovery | https://git-scm.com/book/en/v2/Git-Internals-Maintenance-and-Data-Recovery |

**Typical mirror backup commands:**

```bash
# Create a full mirror (all branches, tags, and refs)
git clone --mirror https://dev.azure.com/<org>/<project>/_git/<repo> repo.git

# Refresh the mirror later
cd repo.git
git fetch --prune origin

# Or create a single-file bundle snapshot
git bundle create repo-backup.bundle --all
```

---

## 3. Setting up an Azure Pipeline (CI / scheduled automation)

| Topic | Official documentation |
| --- | --- |
| Create your first pipeline | https://learn.microsoft.com/en-us/azure/devops/pipelines/create-first-pipeline?view=azure-devops |
| YAML schema reference | https://learn.microsoft.com/en-us/azure/devops/pipelines/yaml-schema/?view=azure-pipelines |
| Configure schedules to run pipelines (cron / scheduled triggers) | https://learn.microsoft.com/en-us/azure/devops/pipelines/process/scheduled-triggers?view=azure-devops |
| Predefined variables (incl. `System.AccessToken`) | https://learn.microsoft.com/en-us/azure/devops/pipelines/build/variables?view=azure-devops |
| Use the OAuth token (`System.AccessToken`) to access the REST API | https://learn.microsoft.com/en-us/azure/devops/pipelines/scripts/powershell?view=azure-devops |
| Microsoft-hosted agents | https://learn.microsoft.com/en-us/azure/devops/pipelines/agents/hosted?view=azure-devops |
| Self-hosted agents | https://learn.microsoft.com/en-us/azure/devops/pipelines/agents/agents?view=azure-devops |
| Connect to Azure (service connections / workload identity federation) | https://learn.microsoft.com/en-us/azure/devops/pipelines/library/connect-to-azure?view=azure-devops |

**Key facts (from the docs above):**
- Cron schedule time zone is **UTC**. You cannot use pipeline variables in schedules.
- To let a script push/pull within the pipeline, enable **"Allow scripts to access the
  OAuth token"** so `System.AccessToken` is available and the credential is set in Git.
- Limits: ~1000 scheduled runs per pipeline per week; 10 runs per pipeline per 15 minutes.

---

## 4. Create an Azure Storage account and a blob container

| Topic | Official documentation |
| --- | --- |
| Create a storage account | https://learn.microsoft.com/en-us/azure/storage/common/storage-account-create |
| Storage account overview | https://learn.microsoft.com/en-us/azure/storage/common/storage-account-overview |
| Quickstart: create a container & upload blobs (portal) | https://learn.microsoft.com/en-us/azure/storage/blobs/storage-quickstart-blobs-portal |
| Manage block blob containers | https://learn.microsoft.com/en-us/azure/storage/blobs/blob-containers-portal |
| Copy data with AzCopy | https://learn.microsoft.com/en-us/azure/storage/common/storage-use-azcopy-v10 |

---

## 5. Securing the storage account

| Topic | Official documentation |
| --- | --- |
| Security recommendations for Blob Storage | https://learn.microsoft.com/en-us/azure/storage/blobs/security-recommendations |
| Authorize access to data in Azure Storage | https://learn.microsoft.com/en-us/azure/storage/common/authorize-data-access |
| Authorize with Microsoft Entra ID | https://learn.microsoft.com/en-us/azure/storage/blobs/authorize-access-azure-active-directory |
| Assign an Azure RBAC role for data access | https://learn.microsoft.com/en-us/azure/storage/blobs/assign-azure-role-data-access |
| Prevent Shared Key authorization | https://learn.microsoft.com/en-us/azure/storage/common/shared-key-authorization-prevent |
| Configure firewalls and virtual networks | https://learn.microsoft.com/en-us/azure/storage/common/storage-network-security |
| Connect privately using a Private Endpoint | https://learn.microsoft.com/en-us/azure/private-link/tutorial-private-endpoint-storage-portal |
| Require secure transfer (HTTPS) | https://learn.microsoft.com/en-us/azure/storage/common/storage-require-secure-transfer |
| Configure minimum TLS version | https://learn.microsoft.com/en-us/azure/storage/common/transport-layer-security-configure-minimum-version |
| Prevent anonymous read access | https://learn.microsoft.com/en-us/azure/storage/blobs/anonymous-read-access-prevent |
| Apply a resource lock to a storage account | https://learn.microsoft.com/en-us/azure/storage/common/lock-account-resource |
| Microsoft Defender for Storage | https://learn.microsoft.com/en-us/azure/storage/common/azure-defender-storage-configure |

**Recommended hardening baseline (from the docs above):**
- Authorize access with **Microsoft Entra ID + Azure RBAC** (least privilege); avoid account keys.
- Set **"Enable storage account key access" = Disabled** to block Shared Key authorization.
- **Require secure transfer (HTTPS)** and set **minimum TLS to 1.2**.
- **Disable anonymous access** to containers/blobs.
- Restrict networking with **firewall rules / VNet service endpoints / Private Endpoints**.
- Apply a **Resource Manager lock** to protect against accidental deletion.

---

## 6. How the data is secured (encryption)

| Topic | Official documentation |
| --- | --- |
| Azure Storage encryption for data at rest | https://learn.microsoft.com/en-us/azure/storage/common/storage-service-encryption |
| Customer-managed keys with Azure Key Vault | https://learn.microsoft.com/en-us/azure/storage/common/customer-managed-keys-overview |
| Infrastructure (double) encryption | https://learn.microsoft.com/en-us/azure/storage/common/infrastructure-encryption-enable |
| Client-side encryption for blobs | https://learn.microsoft.com/en-us/azure/storage/blobs/client-side-encryption |
| Azure encryption overview (platform) | https://learn.microsoft.com/en-us/azure/security/fundamentals/encryption-overview |
| Store business-critical data in immutable (WORM) blobs | https://learn.microsoft.com/en-us/azure/storage/blobs/immutable-storage-overview |

**Key facts:**
- All data is **encrypted at rest by default** using Microsoft-managed 256-bit AES keys.
- Encryption in transit is enforced via **HTTPS/TLS** (enable *Require secure transfer*).
- Optionally bring **customer-managed keys (CMK)** or add **infrastructure encryption**.

---

## 7. Disaster recovery, redundancy & data protection

| Topic | Official documentation |
| --- | --- |
| Azure Storage redundancy (LRS / ZRS / GRS / GZRS) | https://learn.microsoft.com/en-us/azure/storage/common/storage-redundancy |
| Disaster recovery planning and failover | https://learn.microsoft.com/en-us/azure/storage/common/storage-disaster-recovery-guidance |
| Data protection overview (Blob Storage) | https://learn.microsoft.com/en-us/azure/storage/blobs/data-protection-overview |
| Soft delete for blobs | https://learn.microsoft.com/en-us/azure/storage/blobs/soft-delete-blob-overview |
| Soft delete for containers | https://learn.microsoft.com/en-us/azure/storage/blobs/soft-delete-container-overview |
| Blob versioning | https://learn.microsoft.com/en-us/azure/storage/blobs/versioning-overview |
| Point-in-time restore for block blobs | https://learn.microsoft.com/en-us/azure/storage/blobs/point-in-time-restore-overview |
| Use geo-redundancy to design highly available apps | https://learn.microsoft.com/en-us/azure/storage/common/geo-redundant-design |
| Azure Backup for blobs | https://learn.microsoft.com/en-us/azure/backup/blob-backup-overview |

**Key facts:**
- **LRS** (3 copies, 1 datacenter), **ZRS** (3 availability zones), **GRS/GZRS**
  (async copy to a secondary region hundreds of miles away). Microsoft recommends
  **RA-GZRS** for maximum availability and durability.
- Geo-redundant accounts support **customer-managed planned/unplanned failover**.
- Recommended data-protection baseline: enable **blob soft delete**, **container soft
  delete**, and **versioning** (minimum 7-day retention).

---

## 8. Securing Azure DevOps (organization, project, repo)

| Topic | Official documentation |
| --- | --- |
| Make your Azure DevOps secure (best practices) | https://learn.microsoft.com/en-us/azure/devops/organizations/security/security-best-practices?view=azure-devops |
| Data protection overview | https://learn.microsoft.com/en-us/azure/devops/organizations/security/data-protection?view=azure-devops |
| Permissions, security groups & service accounts reference | https://learn.microsoft.com/en-us/azure/devops/organizations/security/permissions?view=azure-devops |
| Set Git repository permissions | https://learn.microsoft.com/en-us/azure/devops/repos/git/set-git-repository-permissions?view=azure-devops |
| Set branch permissions | https://learn.microsoft.com/en-us/azure/devops/repos/git/branch-permissions?view=azure-devops |
| Git branch policies and settings | https://learn.microsoft.com/en-us/azure/devops/repos/git/branch-policies?view=azure-devops |
| Use personal access tokens (PATs) | https://learn.microsoft.com/en-us/azure/devops/organizations/accounts/use-personal-access-tokens-to-authenticate?view=azure-devops |
| Microsoft Entra tokens (modern auth) | https://learn.microsoft.com/en-us/azure/devops/integrate/get-started/authentication/entra?view=azure-devops |
| Service principals & managed identities | https://learn.microsoft.com/en-us/azure/devops/integrate/get-started/authentication/service-principal-managed-identity?view=azure-devops |
| Pipelines security overview | https://learn.microsoft.com/en-us/azure/devops/pipelines/security/overview?view=azure-devops |

**Key facts:**
- Apply **least privilege**: use **security groups**, disable permission inheritance where
  appropriate, and keep groups small.
- Protect important branches with **branch policies** (required reviewers, build
  validation, comment resolution, linked work items) — required policies block direct
  pushes and force pull requests.
- Prefer **Microsoft Entra tokens / service principals / managed identities** over PATs.
- Enable **auditing** and review audit logs/streams regularly.

---
