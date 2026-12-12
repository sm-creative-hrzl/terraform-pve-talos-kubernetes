###############################################################################
# input.tfvars — template values
#
# A ready-to-edit variable file with placeholder values. Fill in the items
# marked REPLACE-ME for your environment, then apply with:
#
#   terraform apply -var-file=input.tfvars
#
# SECURITY: do NOT commit real tokens. Prefer environment variables for secrets:
#   export TF_VAR_pve_token_id="root@pam!terraform"
#   export TF_VAR_pve_token_secret="xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
###############################################################################

# --- Proxmox connection ------------------------------------------------------
# pve_api_url      = "https://10.10.20.20:8006/" # TF_VAR_PVE_API_URL
# pve_token_id     = "root@pam!terraform" # better: TF_VAR_pve_token_id
# pve_token_secret = "REPLACE-ME"         # better: TF_VAR_pve_token_secret

pve_node = "pve-nzxt"

# --- Talos boot image --------------------------------------------------------
# VMs boot from the Talos nocloud ISO already present on Proxmox (managed by
# the pve-vm module). Override iso_datastore_id if your ISO lives elsewhere.
# iso_datastore_id = "local"

# --- Networking --------------------------------------------------------------
network_bridge = "vmbr0"

node_network = "10.10.20.0/24"
gateway      = "10.10.20.1"
dns_servers  = ["10.10.20.1", "1.1.1.1"]

# Shared control-plane VIP — must be free and outside the MetalLB pool.
cluster_endpoint = "10.10.20.108"

# --- Cluster identity & sizing ----------------------------------------------
cluster_name = "homelab"

control_plane_count = 3
worker_count        = 3

# --- MetalLB LoadBalancer pool ----------------------------------------------
metallb_pool_start = "10.10.20.200"
metallb_pool_end   = "10.10.20.220"

###############################################################################
# Optional overrides — defaults are usually fine. Uncomment to tune.
###############################################################################
# vm_datastore_id    = "local-lvm"
# install_disk       = "/dev/sda"
# talos_version      = "v1.14.7"
# kubernetes_version = "v1.36.8"
# worker_cpu         = 4
# worker_memory      = 16384
# worker_disk_size   = 100

# --- Ingress hostnames -------------------------------------------------------
# argocd.<domain>, hubble.<domain>, traefik.<domain>. Covered by the *.apps.smcreative.ch
# wildcard cert in k8s-management (argocd/wildcard-cert.yaml). Needs a Cloudflare record: *.apps -> 10.10.20.200.
ingress_domain = "apps.smcreative.ch"

# --- Add-on toggles / versions ----------------------------------------------
# enable_cilium       = true
# enable_metallb      = true
# enable_traefik      = true
# enable_cert_manager = true
# enable_sealed_secrets = true
# traefik_version     = "43.2.0"
