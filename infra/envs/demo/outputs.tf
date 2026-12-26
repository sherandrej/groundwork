output "instance_id" {
  description = "Target for SSM sessions and the Ansible inventory."
  value       = module.host.instance_id
}
