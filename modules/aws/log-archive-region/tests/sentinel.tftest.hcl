mock_provider "aws" {
  source = "../../../tests/modules/mocks/aws"
}

variables {
  account_id                  = "200000000001"
  region                      = "ap-southeast-2"
  region_code                 = "syd"
  org_id                      = "o-reef000001"
  meta_store_manager_role_arn = "arn:aws:iam::200000000001:role/AmazonSecurityLakeMetaStoreManagerV2"
}

run "sentinel_unset_builds_nothing_new" {
  command = apply
  assert {
    condition = (
      length(aws_iam_role.sentinel) + length(aws_iam_role_policy.sentinel) + length(aws_iam_openid_connect_provider.sentinel)
      + length(aws_sqs_queue.sentinel) + length(aws_sqs_queue.sentinel_dlq) + length(aws_sqs_queue_policy.sentinel) + length(aws_s3_bucket_notification.logs)
    ) == 0 && output.sentinel == null
    error_message = "With sentinel unset, the module must not create a role, provider, queue or notification."
  }
  assert {
    condition     = length(jsondecode(aws_s3_bucket_policy.logs.policy).Statement) == 3 && length(jsondecode(aws_kms_key.logs.policy).Statement) == 2
    error_message = "With sentinel and GuardDuty export unset, the bucket and key policies must keep their existing statements only."
  }
}

run "role_trusts_only_the_sentinel_session_and_audience" {
  command = apply
  variables {
    sentinel = {
      workspace_id      = "00000000-0000-0000-0000-00000000a001"
      oidc_provider_arn = "arn:aws:iam::200000000001:oidc-provider/sts.windows.net/33e01921-4d64-4f8c-a055-5bdaffd5e33d/"
    }
  }
  assert {
    condition     = startswith(aws_iam_role.sentinel[0].name, "OIDC_")
    error_message = "Sentinel's connector only works with a role whose name starts with OIDC_."
  }
  assert {
    condition = (
      length(jsondecode(aws_iam_role.sentinel[0].assume_role_policy).Statement) == 1
      && one(jsondecode(aws_iam_role.sentinel[0].assume_role_policy).Statement).Action == "sts:AssumeRoleWithWebIdentity"
      && one(jsondecode(aws_iam_role.sentinel[0].assume_role_policy).Statement).Principal == { Federated = "arn:aws:iam::200000000001:oidc-provider/sts.windows.net/33e01921-4d64-4f8c-a055-5bdaffd5e33d/" }
    )
    error_message = "The role must trust only web identity from the Sentinel OIDC provider."
  }
  assert {
    condition = one(jsondecode(aws_iam_role.sentinel[0].assume_role_policy).Statement).Condition == {
      StringEquals = {
        "sts.windows.net/33e01921-4d64-4f8c-a055-5bdaffd5e33d/:aud" = "api://1462b192-27f7-4cb9-8523-0f4ecb54b47e"
        "sts:RoleSessionName"                                       = "MicrosoftSentinel_00000000-0000-0000-0000-00000000a001"
      }
    }
    error_message = "The trust must pin Sentinel's audience and this workspace's session name, nothing looser."
  }
  assert {
    condition     = length(aws_iam_openid_connect_provider.sentinel) == 0
    error_message = "With an existing provider ARN, the module must not create a second provider."
  }
}

run "creates_the_provider_when_none_is_given" {
  command = apply
  variables {
    sentinel = { workspace_id = "00000000-0000-0000-0000-00000000a001" }
  }
  assert {
    condition     = aws_iam_openid_connect_provider.sentinel[0].url == "https://sts.windows.net/33e01921-4d64-4f8c-a055-5bdaffd5e33d/" && aws_iam_openid_connect_provider.sentinel[0].client_id_list == toset(["api://1462b192-27f7-4cb9-8523-0f4ecb54b47e"])
    error_message = "The provider must be Microsoft's commercial issuer with Sentinel's audience."
  }
  assert {
    condition     = one(jsondecode(aws_iam_role.sentinel[0].assume_role_policy).Statement).Principal.Federated == aws_iam_openid_connect_provider.sentinel[0].arn
    error_message = "The role must trust the provider the module created."
  }
}

run "role_reads_only_the_configured_prefixes_and_queues" {
  command = apply
  variables {
    sentinel = {
      workspace_id      = "00000000-0000-0000-0000-00000000a001"
      oidc_provider_arn = "arn:aws:iam::200000000001:oidc-provider/sts.windows.net/33e01921-4d64-4f8c-a055-5bdaffd5e33d/"
    }
  }
  assert {
    condition = (
      one([for s in jsondecode(aws_iam_role_policy.sentinel[0].policy).Statement : s if strcontains(jsonencode(s.Action), "s3:")]).Action == "s3:GetObject"
      && toset(one([for s in jsondecode(aws_iam_role_policy.sentinel[0].policy).Statement : s if strcontains(jsonencode(s.Action), "s3:")]).Resource) == toset(["arn:aws:s3:::mock-bucket/vpcflowlogs/*", "arn:aws:s3:::mock-bucket/guardduty/*"])
    )
    error_message = "The role may only get objects under the configured prefixes, not the whole bucket."
  }
  assert {
    condition = alltrue([
      for s in jsondecode(aws_iam_role_policy.sentinel[0].policy).Statement : !strcontains(jsonencode(s.Resource), "\"*\"") && !strcontains(jsonencode(s.Action), "*")
    ])
    error_message = "No wildcard actions or resources in the connector role."
  }
  assert {
    condition     = one([for s in jsondecode(aws_iam_role_policy.sentinel[0].policy).Statement : s if s.Sid == "ReadFeedQueues"]).Resource == [for q in values(aws_sqs_queue.sentinel) : q.arn] && one([for s in jsondecode(aws_iam_role_policy.sentinel[0].policy).Statement : s if s.Sid == "DecryptFeeds"]).Resource == [aws_kms_key.logs.arn]
    error_message = "The role may only use the Sentinel queues and decrypt with the archive key."
  }
  assert {
    condition     = output.sentinel.role_arn == aws_iam_role.sentinel[0].arn && keys(output.sentinel.sqs_urls) == ["guardduty", "vpc_flow"]
    error_message = "The module must hand the connector its role and one queue per log type."
  }
}

run "queues_are_encrypted_with_a_dead_letter_queue_and_only_the_bucket_sends" {
  command = apply
  variables {
    sentinel = {
      workspace_id      = "00000000-0000-0000-0000-00000000a001"
      oidc_provider_arn = "arn:aws:iam::200000000001:oidc-provider/sts.windows.net/33e01921-4d64-4f8c-a055-5bdaffd5e33d/"
    }
  }
  assert {
    condition     = alltrue([for k, q in aws_sqs_queue.sentinel : q.kms_master_key_id == aws_kms_key.logs.arn && aws_sqs_queue.sentinel_dlq[k].kms_master_key_id == aws_kms_key.logs.arn])
    error_message = "Queues and their dead-letter queues must be encrypted with the archive key."
  }
  assert {
    condition     = alltrue([for k, q in aws_sqs_queue.sentinel : jsondecode(q.redrive_policy).deadLetterTargetArn == aws_sqs_queue.sentinel_dlq[k].arn])
    error_message = "Every queue must redrive to its own dead-letter queue."
  }
  assert {
    condition = alltrue([for k, p in aws_sqs_queue_policy.sentinel :
      one([for s in jsondecode(p.policy).Statement : s if s.Effect == "Allow"]).Condition.ArnEquals["aws:SourceArn"] == aws_s3_bucket.logs.arn
      && one([for s in jsondecode(p.policy).Statement : s if s.Effect == "Allow"]).Principal == { Service = "s3.amazonaws.com" }
    ])
    error_message = "Only the log archive bucket may send to the queues."
  }
  assert {
    condition     = { for q in aws_s3_bucket_notification.logs[0].queue : q.filter_prefix => q.queue_arn } == { "vpcflowlogs/" = aws_sqs_queue.sentinel["vpc_flow"].arn, "guardduty/" = aws_sqs_queue.sentinel["guardduty"].arn }
    error_message = "Each prefix must notify its own queue."
  }
}

run "cloudtrail_is_opt_in_and_leaves_control_towers_bucket_alone" {
  command = apply
  variables {
    sentinel = {
      workspace_id      = "00000000-0000-0000-0000-00000000a001"
      oidc_provider_arn = "arn:aws:iam::200000000001:oidc-provider/sts.windows.net/33e01921-4d64-4f8c-a055-5bdaffd5e33d/"
      log_types         = ["guardduty"]
      cloudtrail = {
        bucket_arn  = "arn:aws:s3:::aws-controltower-logs-200000000001-ap-southeast-2"
        prefix      = "o-reef000001/AWSLogs/"
        kms_key_arn = "arn:aws:kms:ap-southeast-2:100000000001:key/00000000-0000-0000-0000-000000000c71"
      }
    }
  }
  assert {
    condition     = keys(aws_sqs_queue.sentinel) == ["cloudtrail", "guardduty"] && jsondecode(aws_sqs_queue_policy.sentinel["cloudtrail"].policy).Statement[0].Condition.ArnEquals["aws:SourceArn"] == "arn:aws:s3:::aws-controltower-logs-200000000001-ap-southeast-2"
    error_message = "CloudTrail gets its own queue that only Control Tower's bucket may send to."
  }
  assert {
    condition     = [for q in aws_s3_bucket_notification.logs[0].queue : q.filter_prefix] == ["guardduty/"]
    error_message = "The module must not add notifications for a bucket it doesn't own."
  }
  assert {
    condition     = contains(one([for s in jsondecode(aws_iam_role_policy.sentinel[0].policy).Statement : s if s.Sid == "ReadFeedPrefixes"]).Resource, "arn:aws:s3:::aws-controltower-logs-200000000001-ap-southeast-2/o-reef000001/AWSLogs/*")
    error_message = "The role reads CloudTrail's prefix only when CloudTrail is opted in."
  }
}

run "guardduty_may_write_only_under_its_prefix" {
  command = apply
  variables {
    guardduty_account_id = "200000000002"
  }
  assert {
    condition     = one([for s in jsondecode(aws_s3_bucket_policy.logs.policy).Statement : s if s.Sid == "GuardDutyPutFindings"]).Resource == "arn:aws:s3:::mock-bucket/guardduty/*"
    error_message = "GuardDuty may only write under guardduty/."
  }
  assert {
    condition     = one([for s in jsondecode(aws_kms_key.logs.policy).Statement : s if s.Sid == "GuardDutyFindingsExport"]).Condition.StringEquals["aws:SourceAccount"] == "200000000002"
    error_message = "Only the GuardDuty admin account's detectors may encrypt findings with the archive key."
  }
}

# Decision 0084: Sydney's archive also takes Singapore's logs, and only for the regions it's told to.
run "archive_stands_in_for_singapore" {
  command = apply
  variables {
    guardduty_account_id = "200000000002"
    central_for_regions  = ["ap-southeast-1"]
  }
  assert {
    condition     = one([for s in jsondecode(aws_s3_bucket_policy.logs.policy).Statement : s if s.Sid == "GuardDutyPutFindings"]).Condition.ArnLike["aws:SourceArn"] == ["arn:aws:guardduty:ap-southeast-2:200000000002:detector/*", "arn:aws:guardduty:ap-southeast-1:200000000002:detector/*"]
    error_message = "Detectors in Sydney and Singapore may export here, and no others."
  }
  assert {
    condition     = one([for s in jsondecode(aws_kms_key.logs.policy).Statement : s if s.Sid == "CentralLogGroups"]).Condition.ArnLike["kms:EncryptionContext:aws:logs:arn"] == "arn:aws:logs:ap-southeast-2:200000000001:log-group:/lz/central/*" && aws_kms_key.logs.tags["LogsManaged"] == "true"
    error_message = "CloudWatch may use the archive key for the copied log groups only."
  }
}
