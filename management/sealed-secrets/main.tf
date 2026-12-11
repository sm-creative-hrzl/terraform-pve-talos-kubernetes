# Sealed Secrets controller (encrypted secrets that are safe to keep in git).
terraform {
  required_providers {
    helm = { source = "hashicorp/helm" }
  }
}

variable "chart_version" { type = string }

resource "helm_release" "sealed_secrets" {
  name       = "sealed-secrets"
  repository = "https://bitnami.github.io/sealed-secrets"
  chart      = "sealed-secrets"
  version    = var.chart_version
  namespace  = "kube-system"

  wait    = true
  timeout = 300

  values = [file("${path.module}/values.yaml")]
}
