output "groups" {
  description = "Groups given access to the account."
  value       = keys(var.assignments)
}
