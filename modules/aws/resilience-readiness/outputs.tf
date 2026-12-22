output "enabled" {
  description = "True when the tier is checked: critical and important."
  value       = local.enabled
}

output "resilience_hub" {
  description = "Resilience Hub registration: service, regions, policy targets and the tag it finds resources by (null when not registered here)."
  value = length(aws_resiliencehubv2_service.this) > 0 ? {
    service    = aws_resiliencehubv2_service.this[0].name
    regions    = aws_resiliencehubv2_service.this[0].regions
    approach   = one(aws_resiliencehubv2_policy.this[0].multi_region).disaster_recovery_approach
    rto_min    = one(aws_resiliencehubv2_policy.this[0].multi_region).rto_in_minutes
    rpo_min    = one(aws_resiliencehubv2_policy.this[0].multi_region).rpo_in_minutes
    backup_min = one(aws_resiliencehubv2_policy.this[0].data_recovery).time_between_backups_in_minutes
    tag        = one(one(aws_resiliencehubv2_input_source.tagged[0].resource_configuration).resource_tag)
  } : null
}

output "recovery_point_rules" {
  description = "Config rule name => managed rule and its parameters."
  value       = { for k, r in aws_config_config_rule.recovery_point : r.name => { source = one(r.source).source_identifier, parameters = jsondecode(r.input_parameters), frequency = r.maximum_execution_frequency } }
}
