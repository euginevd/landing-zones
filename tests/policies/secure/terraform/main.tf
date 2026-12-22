# The secure counterpart to tests/policies/insecure/terraform. Never apply.
locals {
  tags = {
    "app-code"            = "amla", environment = "prod", owner = "amla-owners", company = "bank", "cost-centre" = "cc-4521",
    "data-classification" = "restricted", criticality = "critical", repo = "amla", commit = "0123456789abcdef0123456789abcdef01234567"
  }
}

resource "aws_s3_bucket" "data" {
  bucket = "amla-prod-syd-bucket"
  tags   = local.tags
}

resource "aws_s3_bucket_public_access_block" "data" {
  bucket                  = aws_s3_bucket.data.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "azurerm_storage_account" "data" {
  name                            = "fincamlprodsyd"
  resource_group_name             = "rg"
  location                        = "australiaeast"
  account_tier                    = "Standard"
  account_replication_type        = "ZRS"
  allow_nested_items_to_be_public = false
  tags                            = local.tags
}

resource "google_storage_bucket" "data" {
  name                     = "amla-prod-syd-bucket"
  location                 = "AUSTRALIA-SOUTHEAST1"
  public_access_prevention = "enforced"
  labels                   = local.tags
}

# A narrow managed policy passes CKV_LZ_6.
resource "aws_iam_role_policy_attachment" "vpc_access" {
  role       = "amla-dev-tools"
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
}
