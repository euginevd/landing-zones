output "lists" {
  description = "Hub firewall lists the app's network is on: approved destinations by name, and on-premises."
  value       = sort(keys(aws_ec2_managed_prefix_list_entry.app))
}
