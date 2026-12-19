# Deliberately insecure. Never apply. The policy tests expect Checkov to fail every resource here.
resource "aws_s3_bucket" "untagged" {
  bucket = "insecure-sample"
}

resource "aws_s3_bucket_public_access_block" "open" {
  bucket                  = aws_s3_bucket.untagged.id
  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

resource "aws_iam_access_key" "ci" {
  user = "ci"
}

resource "azurerm_storage_account" "public" {
  name                            = "insecuresample"
  resource_group_name             = "rg"
  location                        = "eastus"
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  allow_nested_items_to_be_public = true
}

resource "google_storage_bucket" "public" {
  name                     = "insecure-sample"
  location                 = "US"
  public_access_prevention = "inherited"
}
