# A managed PostgreSQL database, only when the request asks for one (decision aws/0032). It runs in the primary region, in the
# app's private subnets, under the account's key. The app makes its own database users; the admin login stays in its secret.

locals {
  database      = var.database == "postgres" && var.account_level && module.base.has_vpc
  database_name = "${var.account_name}-postgres"
  database_tags = merge(var.tags, { backup = var.backup_tier })
  database_variables = local.database ? {
    DATABASE_HOST         = aws_db_instance.postgres[0].address
    DATABASE_NAME         = aws_db_instance.postgres[0].db_name
    DATABASE_SECRET_ARN   = aws_db_instance.postgres[0].master_user_secret[0].secret_arn
    DATABASE_CLIENT_SG_ID = aws_security_group.database_clients[0].id
  } : {}
}

resource "aws_db_subnet_group" "postgres" {
  count      = local.database ? 1 : 0
  region     = module.base.aws_region
  name       = local.database_name
  subnet_ids = module.base.subnet_ids
  tags       = local.database_tags
}

# Joined by the app's own tasks. It opens nothing by itself but the way to the database.
resource "aws_security_group" "database_clients" {
  count       = local.database ? 1 : 0
  region      = module.base.aws_region
  name        = "${local.database_name}-clients"
  description = "Tasks that may reach the database"
  vpc_id      = module.base.vpc_id
  tags        = var.tags
}

resource "aws_security_group" "database" {
  count       = local.database ? 1 : 0
  region      = module.base.aws_region
  name        = local.database_name
  description = "PostgreSQL, from its clients only"
  vpc_id      = module.base.vpc_id
  tags        = var.tags
}

resource "aws_vpc_security_group_egress_rule" "database_clients" {
  count                        = local.database ? 1 : 0
  region                       = module.base.aws_region
  security_group_id            = aws_security_group.database_clients[0].id
  referenced_security_group_id = aws_security_group.database[0].id
  description                  = "To the database"
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
  tags                         = var.tags
}

resource "aws_vpc_security_group_ingress_rule" "database" {
  count                        = local.database ? 1 : 0
  region                       = module.base.aws_region
  security_group_id            = aws_security_group.database[0].id
  referenced_security_group_id = aws_security_group.database_clients[0].id
  description                  = "From the app"
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
  tags                         = var.tags
}

resource "aws_db_parameter_group" "postgres" {
  count  = local.database ? 1 : 0
  region = module.base.aws_region
  name   = local.database_name
  family = "postgres17"
  parameter {
    name  = "rds.force_ssl"
    value = "1"
  }
  tags = local.database_tags
}

# RDS writes to this name. Made here first, so it has the account's key and an end date.
resource "aws_cloudwatch_log_group" "postgres" {
  count             = local.database ? 1 : 0
  region            = module.base.aws_region
  name              = "/aws/rds/instance/${local.database_name}/postgresql"
  retention_in_days = 90
  kms_key_id        = module.base.kms_key_arn
  tags              = var.tags
}

resource "aws_db_instance" "postgres" {
  count                           = local.database ? 1 : 0
  region                          = module.base.aws_region
  identifier                      = local.database_name
  engine                          = "postgres"
  engine_version                  = "17"
  instance_class                  = "db.t4g.medium"
  storage_type                    = "gp3"
  allocated_storage               = 20
  max_allocated_storage           = 200
  storage_encrypted               = true
  kms_key_id                      = module.base.kms_key_arn
  db_name                         = "app"
  username                        = "dbadmin"
  manage_master_user_password     = true
  master_user_secret_kms_key_id   = module.base.kms_key_arn
  db_subnet_group_name            = aws_db_subnet_group.postgres[0].name
  vpc_security_group_ids          = [aws_security_group.database[0].id]
  parameter_group_name            = aws_db_parameter_group.postgres[0].name
  publicly_accessible             = false
  multi_az                        = var.environment == "prod"
  auto_minor_version_upgrade      = true
  backup_retention_period         = 7
  copy_tags_to_snapshot           = true
  enabled_cloudwatch_logs_exports = ["postgresql"]
  performance_insights_enabled    = true
  performance_insights_kms_key_id = module.base.kms_key_arn
  # Decommissioning lifts the lock in step 2, so the database can go with the VPC after the hold.
  deletion_protection       = var.environment == "prod" && var.decommission == null
  skip_final_snapshot       = false
  final_snapshot_identifier = "${local.database_name}-final"
  tags                      = local.database_tags
  depends_on                = [aws_cloudwatch_log_group.postgres]
}
