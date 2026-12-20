output "vpc_id" {
  description = "VPC ID."
  value       = aws_vpc.this.id
}

output "cidr" {
  description = "Range IPAM gave the VPC."
  value       = aws_vpc.this.cidr_block
}

output "subnet_ids" {
  description = "Private subnet IDs, one per availability zone."
  value       = aws_subnet.private[*].id
}

output "attachment_state" {
  description = "Cloud WAN attachment state. Prod waits on the network team's acceptance."
  value       = one(aws_networkmanager_vpc_attachment.this[*].state)
}
