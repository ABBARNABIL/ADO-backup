# Client Package — Azure DevOps Repository Backup

This folder contains everything you need to implement automated, secure backups of
your Azure DevOps Git repositories to Azure Storage. You can share or hand off this
folder as-is.

## Contents

| Item | Description |
| --- | --- |
| [repo-backup/](repo-backup/) | Ready-to-deploy solution: scheduled pipeline, backup script (Bash), and Bicep infrastructure. Start with its [README](repo-backup/README.md). |
| [OFFICIAL_DOCS_REFERENCE.md](OFFICIAL_DOCS_REFERENCE.md) | Curated, verified official Microsoft & Git documentation links covering Azure Repos, backups, pipelines, storage creation, security, encryption, and disaster recovery. |

## Where to start

1. Read [repo-backup/README.md](repo-backup/README.md) — it contains the full
   step-by-step setup (provision storage, create the service connection, add the
   pipeline, restore procedure).
2. Use [OFFICIAL_DOCS_REFERENCE.md](OFFICIAL_DOCS_REFERENCE.md) as the supporting
   documentation pack for each design decision.
