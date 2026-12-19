# Registers every OU except Transitional with Control Tower; brownfield accounts enrol when they move out.
data "aws_partition" "current" {}

locals {
  baseline_arn = "arn:${data.aws_partition.current.partition}:controltower:${var.home_region}::baseline/17BSJV3IGJ2QSGA2"
}

resource "aws_controltower_baseline" "ou" {
  for_each            = { for k, v in local.ou_arns : k => v if k != "transitional" }
  baseline_identifier = local.baseline_arn
  baseline_version    = var.control_tower_baseline_version
  target_identifier   = each.value
}
