# Cilium (CNI, kube-proxy replacement). Must be up before anything can schedule.
terraform {
  required_providers {
    helm = { source = "hashicorp/helm" }
  }
}

variable "chart_version" { type = string }
variable "cluster_vip" { type = string }
variable "pod_subnet" { type = string }
variable "domain" { type = string }

resource "helm_release" "cilium" {
  name       = "cilium"
  repository = "https://helm.cilium.io"
  chart      = "cilium"
  version    = var.chart_version
  namespace  = "kube-system"

  wait          = true
  wait_for_jobs = true
  timeout       = 600

  values = [
    templatefile("${path.module}/values.yaml.tftpl", {
      k8s_service_host = var.cluster_vip
      pod_cidr         = var.pod_subnet
      domain           = var.domain
    })
  ]
}
