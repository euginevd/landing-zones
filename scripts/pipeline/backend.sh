#!/usr/bin/env bash
# Prints -backend-config flags for a root folder: one state file per folder, named after its path.
set -euo pipefail
dir=${1:?usage: backend.sh <root folder>}
case "$dir" in
  platform/aws/*|tenants/*/aws/*)
    echo "-backend-config=bucket=arcvault-lz-tfstate-syd -backend-config=key=$dir.tfstate -backend-config=region=ap-southeast-2 -backend-config=use_lockfile=true -backend-config=encrypt=true" ;;
  platform/azure/*|platform/shared/*|tenants/*/azure/*)
    echo "-backend-config=resource_group_name=rg-lz-tfstate-syd -backend-config=storage_account_name=arcvaultlztfstatesyd -backend-config=container_name=tfstate -backend-config=key=$dir.tfstate -backend-config=use_azuread_auth=true -backend-config=use_oidc=true" ;;
  platform/gcp/*|tenants/*/gcp/*)
    echo "-backend-config=bucket=arcv-lz-tfstate-syd -backend-config=prefix=$dir" ;;
  *) echo "unknown root: $dir" >&2; exit 1 ;;
esac
