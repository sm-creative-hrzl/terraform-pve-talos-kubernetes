###############################################################################
# Omni-managed Talos cluster
#
# Terraform creates the VMs (booted from the Omni-generated ISO). Omni owns the
# Talos lifecycle: it picks up each VM by its SMBIOS UUID, which Terraform pins
# so the cluster template can name the machines before they ever boot.
#
#   VMs -> cluster-template.yaml -> `omnictl cluster template sync`
#       -> `omnictl kubeconfig` -> add-ons (management/)
###############################################################################

# Stable machine identity: becomes the VM's SMBIOS UUID == the Omni machine ID.
resource "random_uuid" "machine" {
  for_each = local.all_nodes
}

locals {
  machine_uuids = { for k, u in random_uuid.machine : k => u.result }

  omni_machine_docs = [
    for k, n in local.all_nodes : {
      kind    = "Machine"
      name    = local.machine_uuids[k]
      install = { disk = var.install_disk }
      patches = [{
        name = "hostname"
        # Talos 1.14: typed doc; `auto: off` because the default doc sets auto=stable.
        inline = { apiVersion = "v1alpha1", kind = "HostnameConfig", auto = "off", hostname = n.name }
      }]
    }
  ]

  omni_extra_patches = [
    for i, p in var.extra_machine_config_patches : { name = "extra-${i}", inline = yamldecode(p) }
  ]

  omni_template_docs = concat(
    [
      {
        kind       = "Cluster"
        name       = var.cluster_name
        kubernetes = { version = var.kubernetes_version }
        talos      = { version = var.talos_version }
        # Talos 1.14 typed documents; mixing them with the v1alpha1 equivalents
        # (.cluster.network / .cluster.proxy / .cluster.apiServer / hostname)
        # fails validation. Cilium replaces kube-proxy and the CNI.
        patches = concat([
          {
            name   = "cilium-san"
            inline = { machine = { certSANs = [var.cluster_endpoint] } }
          },
          {
            name = "pod-service-subnets"
            inline = {
              apiVersion     = "v1alpha1"
              kind           = "KubeNetworkConfig"
              podSubnets     = [var.cluster_network_cidr]
              serviceSubnets = [var.service_network_cidr]
            }
          },
          {
            # Flannel is deployed iff this doc exists; deleting it == cni: none.
            name   = "no-flannel"
            inline = { apiVersion = "v1alpha1", kind = "KubeFlannelCNIConfig", "$patch" = "delete" }
          },
        ], local.omni_extra_patches)
      },
      {
        kind     = "ControlPlane"
        machines = [for k in keys(local.control_plane_nodes) : local.machine_uuids[k]]
        patches = concat(
          [
            {
              name = "control-plane-vip"
              inline = {
                machine = {
                  network = var.talos_vip_enabled ? {
                    interfaces = [{
                      deviceSelector = { physical = true }
                      dhcp           = false
                      vip            = { ip = var.cluster_endpoint }
                    }]
                  } : {}
                }
              }
            },
            {
              name   = "no-kube-proxy"
              inline = { apiVersion = "v1alpha1", kind = "KubeProxyConfig", enabled = false }
            },
            {
              name   = "apiserver-sans"
              inline = { apiVersion = "v1alpha1", kind = "KubeAPIServerConfig", certExtraSANs = [var.cluster_endpoint] }
            },
          ],
          # ponytail: legacy field; Talos 1.14 moved this to KubeNodeConfig but no
          # verified syntax for removing the CP taint. Omitted when false (default),
          # because even `false` counts as "already set" and fails validation.
          var.allow_scheduling_on_control_planes ? [{
            name   = "schedule-on-cp"
            inline = { cluster = { allowSchedulingOnControlPlanes = true } }
          }] : [],
        )
      },
      {
        kind     = "Workers"
        name     = "workers"
        machines = [for k in keys(local.worker_nodes) : local.machine_uuids[k]]
      },
    ],
    local.omni_machine_docs,
  )
}

resource "local_file" "omni_cluster_template" {
  filename        = var.omni_cluster_template_path
  file_permission = "0644"
  content         = join("---\n", [for d in local.omni_template_docs : yamlencode(d)])
}

# Idempotent: re-runs whenever the rendered template changes.
resource "terraform_data" "omni_sync" {
  triggers_replace = local_file.omni_cluster_template.content_sha256

  provisioner "local-exec" {
    command = "omnictl cluster template sync --file ${local_file.omni_cluster_template.filename}"
  }

  depends_on = [module.control_plane, module.worker]
}

# Delete-only: removes the cluster from Omni before the VMs are destroyed.
# Kept separate from omni_sync so a template change never triggers a delete.
resource "terraform_data" "omni_cluster" {
  input = local_file.omni_cluster_template.filename

  provisioner "local-exec" {
    when    = destroy
    command = "omnictl cluster template delete --file ${self.input}"
  }

  depends_on = [terraform_data.omni_sync, module.control_plane, module.worker]
}

resource "terraform_data" "omni_kubeconfig" {
  # timestamp(): re-fetch every run. State is remote and the file is local, so
  # without it a fresh runner plans with the file missing and the data read fails.
  triggers_replace = [var.cluster_name, var.omni_service_account_user, timestamp()]

  provisioner "local-exec" {
    command = "${path.module}/scripts/omni-kubeconfig.sh ${var.cluster_name} ${var.omni_service_account_user} ${var.kubeconfig_path}"
  }

  depends_on = [terraform_data.omni_sync]
}

# Read at apply time (deferred by depends_on) so providers get static creds.
data "local_sensitive_file" "kubeconfig" {
  filename   = var.kubeconfig_path
  depends_on = [terraform_data.omni_kubeconfig]
}

locals {
  kubeconfig = yamldecode(data.local_sensitive_file.kubeconfig.content)
  kube = {
    host = local.kubeconfig.clusters[0].cluster.server
    # Omni's proxy usually serves a publicly trusted cert, so the kubeconfig
    # has no CA data; null makes the providers fall back to system roots.
    ca    = try(base64decode(local.kubeconfig.clusters[0].cluster["certificate-authority-data"]), null)
    token = local.kubeconfig.users[0].user.token
  }
}
