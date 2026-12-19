output "role_name" {
  description = "Break-glass role name in every account. SCPs exempt it."
  value       = var.role_name
}

output "user_arns" {
  description = "The two break-glass users."
  value       = [for u in aws_iam_user.break_glass : u.arn]
}

output "assume_event_pattern" {
  description = "EventBridge pattern for break-glass role use, for the central alarm in sec-security-tooling."
  value       = local.assume_pattern
}

output "alarm_topic_arn" {
  description = "SNS topic for break-glass sign-in alarms."
  value       = aws_sns_topic.alarm.arn
}
