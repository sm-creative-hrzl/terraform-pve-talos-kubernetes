# Argo CD: GitOps controller that syncs everything else from k8s-management.
terraform {
  required_providers {
    helm = { source = "hashicorp/helm" }
  }
}

variable "chart_version" { type = string }
variable "domain" { type = string }

resource "helm_release" "argocd" {
  name             = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = var.chart_version
  namespace        = "argocd"
  create_namespace = true
  # Adopt a release left behind by a failed install ("cannot re-use a name").
  upgrade_install = true

  wait    = true
  timeout = 600

  values = [
    file("${path.module}/values.yaml"),
    yamlencode({
      global = { domain = "argocd.${var.domain}" }
      # Root app: syncs k8s-management/argocd/ (AppProject + ApplicationSet), which then
      # generates one Application per apps/*/values.yaml. Public repo, so no credentials.
      extraObjects = [{
        apiVersion = "argoproj.io/v1alpha1"
        kind       = "Application"
        metadata   = { name = "k8s-management", namespace = "argocd" }
        spec = {
          project = "default"
          source = {
            repoURL        = "https://github.com/sm-creative-hrzl/k8s-management.git"
            targetRevision = "main"
            path           = "argocd"
          }
          destination = { server = "https://kubernetes.default.svc", namespace = "argocd" }
          syncPolicy  = { automated = { prune = true, selfHeal = true } }
        }
      }]
      server = {
        ingress = {
          enabled          = true
          ingressClassName = "traefik"
          annotations = {
            "traefik.ingress.kubernetes.io/router.entrypoints" = "websecure"
            "traefik.ingress.kubernetes.io/router.tls"         = "true"
          }
        }
      }
    }),
  ]
}
