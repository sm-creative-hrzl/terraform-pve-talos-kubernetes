###############################################################################
# Root outputs
###############################################################################

output "control_plane_ips" {
  description = "IP addresses of the control-plane nodes."
  value       = local.control_plane_ips
}

output "worker_ips" {
  description = "IP addresses of the worker nodes."
  value       = local.worker_ips
}

output "cluster_endpoint" {
  description = "Kubernetes API endpoint (VIP)."
  value       = var.cluster_endpoint
}

output "kubeconfig_path" {
  description = "Local path to the Omni kubeconfig."
  value       = var.kubeconfig_path
}

output "omni_cluster_template_path" {
  description = "Rendered Omni cluster template."
  value       = local_file.omni_cluster_template.filename
}

output "node_inventory" {
  description = "Map of node name => IP address."
  value       = { for k, n in local.all_nodes : n.name => n.ip_address }
}

output "machine_uuids" {
  description = "Node name => SMBIOS UUID / Omni machine ID."
  value       = { for k, n in local.all_nodes : n.name => local.machine_uuids[k] }
}
