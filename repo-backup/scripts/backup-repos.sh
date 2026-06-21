#!/usr/bin/env bash
# =============================================================================
# backup-repos.sh
# -----------------------------------------------------------------------------
# Enumerates every Git repository in the current Azure DevOps project, creates a
# full mirror bundle of each, and uploads the bundles to an Azure Storage
# container. Designed to run inside an AzureCLI@2 pipeline task (Entra ID auth).
#
# Required environment variables (set by azure-pipelines.yml):
#   SYSTEM_ACCESSTOKEN      - OAuth token for the Azure DevOps REST API / git
#   STORAGE_ACCOUNT_NAME    - target storage account
#   CONTAINER_NAME          - target blob container
# Provided automatically by the agent:
#   SYSTEM_COLLECTIONURI    - e.g. https://dev.azure.com/<org>/
#   SYSTEM_TEAMPROJECT      - current project name
#   BUILD_ARTIFACTSTAGINGDIRECTORY - staging dir for the manifest artifact
# =============================================================================
set -euo pipefail

: "${SYSTEM_ACCESSTOKEN:?SYSTEM_ACCESSTOKEN is required}"
: "${STORAGE_ACCOUNT_NAME:?STORAGE_ACCOUNT_NAME is required}"
: "${CONTAINER_NAME:?CONTAINER_NAME is required}"
: "${SYSTEM_COLLECTIONURI:?SYSTEM_COLLECTIONURI is required}"
: "${SYSTEM_TEAMPROJECT:?SYSTEM_TEAMPROJECT is required}"

ORG_URI="${SYSTEM_COLLECTIONURI%/}"
PROJECT="${SYSTEM_TEAMPROJECT}"
TIMESTAMP="$(date -u +%Y-%m-%d_%H%M%SZ)"
WORK_DIR="$(mktemp -d)"
STAGING_DIR="${BUILD_ARTIFACTSTAGINGDIRECTORY:-$WORK_DIR}"
MANIFEST="${STAGING_DIR}/backup-manifest_${TIMESTAMP}.txt"

echo "Organization : ${ORG_URI}"
echo "Project      : ${PROJECT}"
echo "Timestamp    : ${TIMESTAMP}"
echo "Work dir     : ${WORK_DIR}"
echo

# Auth header for the Azure DevOps REST API (Basic with empty user + token).
AUTH_HEADER="Authorization: Basic $(printf ':%s' "${SYSTEM_ACCESSTOKEN}" | base64 -w0)"

# 1. List all Git repositories in the project.
REPOS_JSON="$(curl -sf -H "${AUTH_HEADER}" \
  "${ORG_URI}/${PROJECT}/_apis/git/repositories?api-version=7.1")"

REPO_COUNT="$(echo "${REPOS_JSON}" | jq -r '.count')"
echo "Found ${REPO_COUNT} repositories to back up."
echo "# Backup manifest ${TIMESTAMP}" > "${MANIFEST}"

# 2. For each repo: mirror-clone, bundle, upload.
echo "${REPOS_JSON}" | jq -r '.value[] | [.name, .remoteUrl] | @tsv' \
| while IFS=$'\t' read -r REPO_NAME REMOTE_URL; do
    echo "-----------------------------------------------------------------"
    echo "Backing up: ${REPO_NAME}"

    # Inject the OAuth token into the clone URL. The Azure DevOps REST API returns
    # remoteUrl with the org embedded as userinfo (https://<org>@dev.azure.com/...),
    # so strip any existing "user@" to avoid producing a double '@' (bad hostname).
    AUTH_URL="$(echo "${REMOTE_URL}" | sed -E "s#https://([^@/]+@)?#https://pat:${SYSTEM_ACCESSTOKEN}@#")"

    MIRROR_DIR="${WORK_DIR}/${REPO_NAME}.git"
    BUNDLE_FILE="${WORK_DIR}/${REPO_NAME}_${TIMESTAMP}.bundle"

    # Full mirror = all branches, tags and refs.
    git clone --mirror "${AUTH_URL}" "${MIRROR_DIR}"

    # Package the entire repo into a single restorable bundle.
    git -C "${MIRROR_DIR}" bundle create "${BUNDLE_FILE}" --all

    # Upload to Azure Storage using Entra ID auth (no account keys).
    BLOB_PATH="${PROJECT}/${REPO_NAME}/${REPO_NAME}_${TIMESTAMP}.bundle"
    az storage blob upload \
      --account-name "${STORAGE_ACCOUNT_NAME}" \
      --container-name "${CONTAINER_NAME}" \
      --name "${BLOB_PATH}" \
      --file "${BUNDLE_FILE}" \
      --auth-mode login \
      --overwrite true

    SIZE="$(stat -c%s "${BUNDLE_FILE}")"
    echo "Uploaded ${BLOB_PATH} (${SIZE} bytes)"
    echo "${BLOB_PATH}	${SIZE} bytes" >> "${MANIFEST}"

    # Free disk space between repos.
    rm -rf "${MIRROR_DIR}" "${BUNDLE_FILE}"
done

echo "-----------------------------------------------------------------"
echo "Backup complete. Manifest: ${MANIFEST}"
cat "${MANIFEST}"

# Clean up the temporary work directory.
rm -rf "${WORK_DIR}"
