mock_provider "aws" {
  source = "../../../tests/modules/mocks/aws"
}

variables {
  bucket_name            = "arcvault-tfstate-syd"
  admin_role_arns        = ["arn:aws:iam::111111111111:role/lz-deploy"]
  state_reader_role_arns = ["arn:aws:iam::111111111111:role/lz-plan", "arn:aws:iam::111111111111:role/lz-deploy"]
}

run "state_bucket_is_locked_down" {
  command = apply
  assert {
    condition     = aws_s3_bucket_versioning.state.versioning_configuration[0].status == "Enabled"
    error_message = "State bucket must be versioned."
  }
  assert {
    condition     = one(aws_s3_bucket_server_side_encryption_configuration.state.rule).apply_server_side_encryption_by_default[0].sse_algorithm == "aws:kms"
    error_message = "State must be encrypted with KMS."
  }
  assert {
    condition = alltrue([
      aws_s3_bucket_public_access_block.state.block_public_acls,
      aws_s3_bucket_public_access_block.state.block_public_policy,
      aws_s3_bucket_public_access_block.state.ignore_public_acls,
      aws_s3_bucket_public_access_block.state.restrict_public_buckets,
    ])
    error_message = "State bucket must block all public access."
  }
  assert {
    condition     = aws_kms_key.state.enable_key_rotation
    error_message = "State key must rotate."
  }
  assert {
    condition     = output.backend_config.use_lockfile
    error_message = "Backend must use S3 native locking."
  }
  assert {
    condition     = strcontains(aws_s3_bucket_policy.state.policy, "aws:SecureTransport")
    error_message = "State bucket must refuse plain HTTP."
  }
}
