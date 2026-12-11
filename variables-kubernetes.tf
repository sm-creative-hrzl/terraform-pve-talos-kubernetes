###############################################################################
# Kubernetes add-on variables (Cilium, MetalLB, Traefik, cert-manager, Argo CD)
###############################################################################

# --- Toggles ----------------------------------------------------------------

variable "enable_cilium" {
  description = "Install Cilium CNI (required — Talos is configured with cni=none and kube-proxy disabled)."
  type        = bool
  default     = true
}

variable "enable_metallb" {
  description = "Install MetalLB for bare-metal LoadBalancer services."
  type        = bool
  default     = true
}

variable "enable_traefik" {
  description = "Install the Traefik ingress controller."
  type        = bool
  default     = true
}

variable "enable_cert_manager" {
  description = "Install cert-manager."
  type        = bool
  default     = true
}

variable "enable_sealed_secrets" {
  description = "Install Sealed Secrets."
  type        = bool
  default     = true
}

variable "enable_argocd" {
  description = "Install Argo CD."
  type        = bool
  default     = true
}

# --- Chart versions ---------------------------------------------------------

variable "cilium_version" {
  description = "Cilium Helm chart version."
  type        = string
  default     = "1.20.5"
}

variable "metallb_version" {
  description = "MetalLB Helm chart version."
  type        = string
  default     = "0.16.2"
}

variable "traefik_version" {
  description = "Traefik Helm chart version."
  type        = string
  default     = "43.2.0"
}

variable "cert_manager_version" {
  description = "cert-manager Helm chart version."
  type        = string
  default     = "v1.21.3"
}

variable "sealed_secrets_version" {
  description = "Sealed Secrets Helm chart version (sealed-secrets)."
  type        = string
  default     = "2.22.0"
}

variable "argocd_version" {
  description = "Argo CD Helm chart version (argo-cd)."
  type        = string
  default     = "10.20.9"
}

# --- MetalLB address pool ----------------------------------------------------

variable "metallb_pool_start" {
  description = "First address of the MetalLB LoadBalancer pool. Must be outside the node IP range."
  type        = string
  default     = "10.10.20.200"
}

variable "ingress_domain" {
  description = "Base domain for the Traefik-routed UIs (argocd.<domain>, hubble.<domain>, traefik.<domain>). Null = <metallb_pool_start>.nip.io, which resolves without DNS."
  type        = string
  default     = null
}

variable "metallb_pool_end" {
  description = "Last address of the MetalLB LoadBalancer pool."
  type        = string
  default     = "10.10.20.220"
}
