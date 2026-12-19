# Register every OU with Control Tower by enabling the AWSControlTowerBaseline on it, so the
# OU and the accounts in it are governed and drift is reported. Security is registered by
# the landing zone itself.
data "aws_partition" "current" {}

locals {
  baseline_arn = "arn:${data.aws_partition.current.partition}:controltower:${var.home_region}::baseline/17BSJV3IGJ2QSGA2"
}

resource "aws_controltower_baseline" "ou" {
  for_each            = local.ou_arns
  baseline_identifier = local.baseline_arn
  baseline_version    = var.control_tower_baseline_version
  target_identifier   = each.value
}
