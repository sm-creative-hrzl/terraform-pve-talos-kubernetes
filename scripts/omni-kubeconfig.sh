#!/usr/bin/env bash
###############################################################################
# omni-kubeconfig.sh <cluster> <user> <out-path>
#
# Waits (up to ~20 min) until Omni reports the cluster's Kubernetes API as
# ready, then fetches a service-account kubeconfig. The cluster won't be fully
# "Ready" yet (no CNI until Cilium is installed) — only the API has to answer. Needs OMNI_ENDPOINT + OMNI_SERVICE_ACCOUNT_KEY.
###############################################################################
set -euo pipefail
cluster="$1" user="$2" out="$3"

# TEMP: 2 min timeout for debugging (was 40 attempts / ~20 min)
for i in $(seq 1 4); do
  # stderr stays visible so auth/permission errors show up in the log.
  if omnictl get clusterstatus "$cluster" -o yaml | grep -q 'kubernetesAPIReady: true' &&
     omnictl kubeconfig "$out" --cluster "$cluster" --service-account --user "$user" --force; then
    chmod 600 "$out"
    exit 0
  fi
  echo "waiting for Omni cluster ${cluster} (attempt ${i}/4)..." >&2
  sleep 30
done
omnictl get clusterstatus "$cluster" -o yaml >&2 || true
echo "timed out waiting for kubeconfig of ${cluster}" >&2
exit 1
