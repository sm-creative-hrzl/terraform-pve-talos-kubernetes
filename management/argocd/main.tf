# Argo CD: GitOps controller that syncs everything else from k8s-management.
terraform {
  required_providers {
    helm = { source = "hashicorp/helm" }
  }
}

variable "chart_version" { type = string }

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

  values = [file("${path.module}/values.yaml")]
}
