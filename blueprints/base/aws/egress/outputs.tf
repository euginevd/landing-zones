output "destinations" {
  description = "Destinations the app's network can reach."
  value       = sort(keys(aws_ec2_managed_prefix_list_entry.app))
}
