###############################################################################
# Proxmox VM provisioning
#
# Control-plane and worker VMs are created from the same module via for_each
# over the node maps in locals.tf. Scaling worker_count up/down adds/removes
# map entries, which cleanly adds/destroys the corresponding VMs.
###############################################################################

module "control_plane" {
  source   = "github.com/sm-creative-hrzl/pve-vm-module//pve-vm?ref=v2.1.0"
  for_each = local.control_plane_nodes

  pve_node      = var.pve_node
  vm_type       = "talos"
  workload_name = each.value.name
  vmid          = each.value.vmid
  description   = "Talos ${each.value.role} node — managed by Terraform"
  tags          = concat(var.common_tags, ["controlplane"])

  # Pinned SMBIOS UUID == Omni machine ID (see resources-omni.tf).
  smbios_uuid = random_uuid.machine[each.key].result

  iso_datastore_id = var.iso_datastore_id
  iso_file_name    = "talos-${var.talos_version}-nocloud-amd64.iso"

  cpu       = each.value.cpu
  memory    = each.value.memory
  disk_size = each.value.disk_size

  datastore_id           = var.vm_datastore_id
  cloudinit_datastore_id = var.cloudinit_datastore_id

  network_bridge = var.network_bridge
  vlan_id        = var.vlan_id
  ip_address     = each.value.ip_address
  network_prefix = local.network_prefix
  gateway        = var.gateway
  dns_servers    = var.dns_servers
}

module "worker" {
  source   = "github.com/sm-creative-hrzl/pve-vm-module//pve-vm?ref=v2.1.0"
  for_each = local.worker_nodes

  pve_node      = var.pve_node
  vm_type       = "talos"
  workload_name = each.value.name
  vmid          = each.value.vmid
  description   = "Talos ${each.value.role} node — managed by Terraform"
  tags          = concat(var.common_tags, ["worker"])

  # Pinned SMBIOS UUID == Omni machine ID (see resources-omni.tf).
  smbios_uuid = random_uuid.machine[each.key].result

  iso_datastore_id = var.iso_datastore_id
  iso_file_name    = "talos-${var.talos_version}-nocloud-amd64.iso"

  cpu       = each.value.cpu
  memory    = each.value.memory
  disk_size = each.value.disk_size

  datastore_id           = var.vm_datastore_id
  cloudinit_datastore_id = var.cloudinit_datastore_id

  network_bridge = var.network_bridge
  vlan_id        = var.vlan_id
  ip_address     = each.value.ip_address
  network_prefix = local.network_prefix
  gateway        = var.gateway
  dns_servers    = var.dns_servers
}
