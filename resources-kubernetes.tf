###############################################################################
# In-cluster base deployments (see management/)
#
# Cilium (CNI) first, then MetalLB, then Traefik (needs a MetalLB pool) and
# cert-manager, Sealed Secrets and Argo CD. Everything else belongs in the k8s-management repo.
###############################################################################

module "cilium" {
  source = "./management/cilium"
  count  = var.enable_cilium ? 1 : 0

  chart_version = var.cilium_version
  cluster_vip   = var.cluster_endpoint
  pod_subnet    = var.cluster_network_cidr
  domain        = local.ingress_domain

  # The Omni cluster (and its kubeconfig) must exist before add-ons install.
  depends_on = [data.local_sensitive_file.kubeconfig]
}

module "metallb" {
  source = "./management/metallb"
  count  = var.enable_metallb ? 1 : 0

  chart_version = var.metallb_version
  pool_start    = var.metallb_pool_start
  pool_end      = var.metallb_pool_end

  depends_on = [module.cilium]
}

module "traefik" {
  source = "./management/traefik"
  count  = var.enable_traefik ? 1 : 0

  chart_version = var.traefik_version
  domain        = local.ingress_domain
  lb_ip         = local.traefik_ip

  depends_on = [module.cilium, module.metallb]
}

module "cert_manager" {
  source = "./management/cert-manager"
  count  = var.enable_cert_manager ? 1 : 0

  chart_version = var.cert_manager_version

  depends_on = [module.cilium]
}

module "sealed_secrets" {
  source = "./management/sealed-secrets"
  count  = var.enable_sealed_secrets ? 1 : 0

  chart_version = var.sealed_secrets_version

  depends_on = [module.cilium]
}

module "argocd" {
  source = "./management/argocd"
  count  = var.enable_argocd ? 1 : 0

  chart_version = var.argocd_version
  domain        = local.ingress_domain

  depends_on = [module.cilium]
}

# Preserve state from the old kubernetes-addons module.
moved {
  from = module.kubernetes_addons.helm_release.cilium[0]
  to   = module.cilium[0].helm_release.cilium
}
moved {
  from = module.kubernetes_addons.kubectl_manifest.metallb_namespace[0]
  to   = module.metallb[0].kubectl_manifest.namespace
}
moved {
  from = module.kubernetes_addons.helm_release.metallb[0]
  to   = module.metallb[0].helm_release.metallb
}
moved {
  from = module.kubernetes_addons.kubectl_manifest.metallb_pool[0]
  to   = module.metallb[0].kubectl_manifest.pool
}
moved {
  from = module.kubernetes_addons.kubectl_manifest.metallb_l2[0]
  to   = module.metallb[0].kubectl_manifest.l2
}
moved {
  from = module.kubernetes_addons.helm_release.traefik[0]
  to   = module.traefik[0].helm_release.traefik
}
moved {
  from = module.kubernetes_addons.helm_release.cert_manager[0]
  to   = module.cert_manager[0].helm_release.cert_manager
}
