mock_provider "aws" {
  source = "../../../../tests/modules/mocks/aws"
}
mock_provider "github" {}

override_data {
  target = module.base.data.terraform_remote_state.bootstrap
  values = {
    outputs = { core_account_ids = { "sec-log-archive" = "200000000001" } }
  }
}

override_data {
  target = module.base.data.terraform_remote_state.network[0]
  values = {
    outputs = {
      core = {
        env_pool_ids     = { "sydney-prod" = "ipam-pool-0mockprod", "sydney-nonprod" = "ipam-pool-0mocknonprod" }
        core_network_id  = "core-network-0mock0000000000001"
        core_network_arn = "arn:aws:networkmanager::200000000011:core-network/core-network-0mock0000000000001"
      }
      hub = { dns_profile_id = "rp-mocksydney", execute_api_id = "vpce-mocksydney" }
    }
  }
}

variables {
  account_name  = "amla-prod"
  repo          = "amla"
  github_owner  = "reef"
  environment   = "prod"
  region        = "sydney"
  regions       = ["sydney", "melbourne"]
  account_level = true
  owns_repo     = true
  environments  = ["dev", "prod"]
  backup_tier   = "tier-critical"
  team_slug     = "amla"
  tags = {
    app-code            = "amla", environment = "prod", owner = "amla-owners", cost-centre = "cc-4521"
    data-classification = "restricted", criticality = "critical", repo = "amla", commit = "abc123"
  }
  template_values = {
    repo  = "amla", app = "amla", ticket = "RITM0012345"
    cloud = "aws", environments = "dev, prod", cost_centre = "cc-4521", data_class = "restricted"
  }
}
# Issue 215 done when (part): a web-app request vends an image registry and a cluster under the account's key.
run "registry_and_cluster" {
  command = apply
  assert {
    condition     = output.web.repository == "amla" && output.web.cluster == "amla-prod-sydney"
    error_message = "The account gets a repository named after the app and a cluster per region."
  }
  assert {
    condition     = aws_ecr_repository.app[0].image_tag_mutability == "IMMUTABLE" && aws_ecr_repository.app[0].image_scanning_configuration[0].scan_on_push && aws_ecr_repository.app[0].encryption_configuration[0].encryption_type == "KMS"
    error_message = "Images are scanned on push, tags can't move, and the account's key encrypts them."
  }
  assert {
    condition     = contains(output.repo.variables, "ECR_REPOSITORY") && contains(output.repo.variables, "ECS_CLUSTER")
    error_message = "The team repo gets the repository and cluster names."
  }
}

run "secondary_region_gets_a_cluster_only" {
  command = plan
  variables {
    region        = "melbourne"
    account_level = false
    owns_repo     = false
  }
  assert {
    condition     = output.web.repository == null && output.web.cluster == "amla-prod-melbourne"
    error_message = "Images come from the primary region's repository; each region runs its own cluster."
  }
}

run "optional_parts_are_off_by_default" {
  command = plan
  assert {
    condition     = length(aws_bedrock_model_invocation_logging_configuration.this) == 0 && length(local.ai_boundary) == 0 && length(aws_db_instance.postgres) == 0
    error_message = "A web app gets no AI and no database unless its request asks."
  }
}

# Decision aws/0031: Claude only, in Sydney and Melbourne only, with every call logged.
run "ai_switched_on" {
  command = plan
  variables {
    ai = true
  }
  assert {
    condition     = length(local.ai_boundary[0].Resource) == 6 && alltrue([for r in local.ai_boundary[0].Resource : can(regex("^arn:aws:bedrock:ap-southeast-[24]:[*]?:(foundation-model/anthropic\\.claude-|inference-profile/au\\.anthropic\\.claude-|application-inference-profile/)", r))])
    error_message = "App roles may call only Claude, in Sydney and Melbourne."
  }
  assert {
    condition     = aws_bedrock_model_invocation_logging_configuration.this[0].logging_config[0].s3_config[0].bucket_name == "lz-log-archive-syd-200000000001"
    error_message = "Every model call goes to the log archive."
  }
  assert {
    condition     = aws_iam_role_policy.deploy_model_profiles[0].role == "amla-prod-deploy"
    error_message = "Model profiles must carry the account's cost tags."
  }
}

run "ai_stays_in_australia" {
  command = plan
  variables {
    ai          = true
    region      = "singapore"
    regions     = ["singapore"]
    backup_tier = "tier-standard"
  }
  expect_failures = [var.ai]
}

# Decision aws/0032: private, encrypted, TLS only, and reachable only by its clients.
run "postgres" {
  command = apply
  variables {
    database = "postgres"
    network  = { vpc = true }
  }
  override_resource {
    target = aws_db_instance.postgres
    values = { address = "amla-prod-postgres.mock.ap-southeast-2.rds.amazonaws.com", master_user_secret = [{ secret_arn = "arn:aws:secretsmanager:ap-southeast-2:111111111111:secret:rds-mock", kms_key_id = "mock", secret_status = "active" }] }
  }
  assert {
    condition     = aws_db_instance.postgres[0].storage_encrypted && !aws_db_instance.postgres[0].publicly_accessible && aws_db_instance.postgres[0].multi_az && aws_db_instance.postgres[0].deletion_protection && aws_db_instance.postgres[0].manage_master_user_password
    error_message = "The prod database is encrypted, private, in two zones and locked against deletion, with no password in code."
  }
  assert {
    condition     = contains(aws_db_instance.postgres[0].enabled_cloudwatch_logs_exports, "postgresql") && aws_cloudwatch_log_group.postgres[0].kms_key_id != null
    error_message = "The database's logs are kept, under the account's key."
  }
  assert {
    condition     = aws_vpc_security_group_ingress_rule.database[0].referenced_security_group_id == aws_security_group.database_clients[0].id
    error_message = "Only the app's tasks reach the database."
  }
  assert {
    condition     = contains(output.repo.variables, "DATABASE_HOST") && contains(output.repo.variables, "DATABASE_SECRET_ARN") && contains(output.repo.variables, "DATABASE_CLIENT_SG_ID")
    error_message = "The team repo gets what it needs to connect."
  }
}

run "database_needs_a_vpc" {
  command = plan
  variables {
    database = "postgres"
  }
  expect_failures = [var.database]
}
