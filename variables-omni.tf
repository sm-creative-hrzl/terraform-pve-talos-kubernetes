###############################################################################
# Sidero Omni (SaaS) variables
#
# omnictl authenticates through the environment, never through Terraform state:
#   export OMNI_ENDPOINT="https://<account>.omni.siderolabs.io"
#   export OMNI_SERVICE_ACCOUNT_KEY="<key from `omnictl serviceaccount create`>"
###############################################################################

variable "talos_version" {
  description = "Talos Linux version (cluster template + ISO filename). Must be offered by Omni."
  type        = string
  default     = "v1.14.7"
}

variable "kubernetes_version" {
  description = "Kubernetes version Omni installs."
  type        = string
  default     = "v1.36.8"
}

variable "install_disk" {
  description = "Disk Talos installs onto. scsi0 presents as /dev/sda; virtio-blk presents as /dev/vda."
  type        = string
  default     = "/dev/sda"
}

variable "talos_vip_enabled" {
  description = "Enable the Talos shared control-plane VIP at cluster_endpoint (recommended for HA)."
  type        = bool
  default     = true
}

variable "allow_scheduling_on_control_planes" {
  description = "Allow workloads to schedule on control-plane nodes (useful for single-node / tiny clusters)."
  type        = bool
  default     = false
}

variable "extra_machine_config_patches" {
  description = "Extra Talos config patches (YAML strings) applied to every machine through the cluster template."
  type        = list(string)
  default     = []
}

variable "omni_cluster_template_path" {
  description = "Where the rendered Omni cluster template is written (commit it if you want it in git)."
  type        = string
  default     = "./cluster-template.yaml"
}

variable "omni_service_account_user" {
  description = "User name embedded in the service-account kubeconfig fetched from Omni."
  type        = string
  default     = "terraform"
}

variable "kubeconfig_path" {
  description = "Local path where the Omni kubeconfig is written."
  type        = string
  default     = "./kubeconfig"
}
