# cert-manager.
terraform {
  required_providers {
    helm = { source = "hashicorp/helm" }
  }
}

variable "chart_version" { type = string }

resource "helm_release" "cert_manager" {
  name             = "cert-manager"
  repository       = "https://charts.jetstack.io"
  chart            = "cert-manager"
  version          = var.chart_version
  namespace        = "cert-manager"
  create_namespace = true
  # Adopt a release left behind by a failed install ("cannot re-use a name").
  upgrade_install = true

  wait    = true
  timeout = 300

  values = [file("${path.module}/values.yaml")]
}
