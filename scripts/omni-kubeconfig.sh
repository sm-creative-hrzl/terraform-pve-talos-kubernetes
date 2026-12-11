#!/usr/bin/env bash
###############################################################################
# omni-kubeconfig.sh <cluster> <user> <out-path>
#
# Fetches a service-account kubeconfig from Omni, retrying until the cluster's
# control plane is reachable through Omni's Kubernetes proxy (up to ~20 min).
# The cluster won't be "Ready" yet (no CNI until Cilium is installed) — only
# the API has to answer. Needs OMNI_ENDPOINT + OMNI_SERVICE_ACCOUNT_KEY.
###############################################################################
set -euo pipefail
cluster="$1" user="$2" out="$3"

for i in $(seq 1 40); do
  if omnictl kubeconfig "$out" --cluster "$cluster" --service-account --user "$user" --force 2>/dev/null; then
    chmod 600 "$out"
    exit 0
  fi
  echo "waiting for Omni cluster ${cluster} (attempt ${i}/40)..." >&2
  sleep 30
done
echo "timed out waiting for kubeconfig of ${cluster}" >&2
exit 1
