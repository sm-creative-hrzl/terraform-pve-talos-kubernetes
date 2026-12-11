# Traefik ingress controller.
terraform {
  required_providers {
    helm = { source = "hashicorp/helm" }
  }
}

variable "chart_version" { type = string }

resource "helm_release" "traefik" {
  name             = "traefik"
  repository       = "https://traefik.github.io/charts"
  chart            = "traefik"
  version          = var.chart_version
  namespace        = "traefik"
  create_namespace = true

  wait    = true
  timeout = 300

  values = [file("${path.module}/values.yaml")]
}
