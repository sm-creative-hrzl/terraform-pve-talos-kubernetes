# MetalLB: LoadBalancer IPs for bare metal (L2 mode).
terraform {
  required_providers {
    helm    = { source = "hashicorp/helm" }
    kubectl = { source = "gavinbunney/kubectl" }
  }
}

variable "chart_version" { type = string }
variable "pool_start" { type = string }
variable "pool_end" { type = string }

# Speakers use hostNetwork + NET_ADMIN/NET_RAW; PSA needs the privileged label.
resource "kubectl_manifest" "namespace" {
  yaml_body = <<-YAML
    apiVersion: v1
    kind: Namespace
    metadata:
      name: metallb-system
      labels:
        pod-security.kubernetes.io/enforce: privileged
        pod-security.kubernetes.io/audit: privileged
        pod-security.kubernetes.io/warn: privileged
  YAML
}

resource "helm_release" "metallb" {
  name             = "metallb"
  repository       = "https://metallb.github.io/metallb"
  chart            = "metallb"
  version          = var.chart_version
  namespace        = "metallb-system"
  create_namespace = false

  wait          = true
  wait_for_jobs = true
  timeout       = 900

  values = [file("${path.module}/values.yaml")]

  depends_on = [kubectl_manifest.namespace]
}

resource "kubectl_manifest" "pool" {
  yaml_body = templatefile("${path.module}/ipaddresspool.yaml.tftpl", {
    pool_start = var.pool_start
    pool_end   = var.pool_end
  })

  depends_on = [helm_release.metallb]
}

resource "kubectl_manifest" "l2" {
  yaml_body = file("${path.module}/l2advertisement.yaml")

  depends_on = [kubectl_manifest.pool]
}
