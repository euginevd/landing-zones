# Names from docs/standards/naming.md, the same in every cloud.
locals {
  region_codes = {
    sydney    = "syd"
    melbourne = "mel"
    singapore = "sgp"
  }
  # Cloud region for each region folder, per cloud.
  cloud_regions = {
    aws   = { sydney = "ap-southeast-2", melbourne = "ap-southeast-4", singapore = "ap-southeast-1" }
    azure = { sydney = "australiaeast", melbourne = "australiasoutheast", singapore = "southeastasia" }
    gcp   = { sydney = "australia-southeast1", melbourne = "australia-southeast2", singapore = "asia-southeast1" }
  }

  base         = join("-", compact([var.business_unit, var.app]))
  full_account = "${local.base}-${var.environment}"
  # Cut long names at a dash and add a 4-character hash of the full name, so they stay unique.
  hash    = substr(sha1(local.full_account), 0, 4)
  cut     = trimsuffix(substr(local.full_account, 0, var.max_length - 5), "-")
  account = length(local.full_account) <= var.max_length ? local.full_account : "${local.cut}-${local.hash}"

  region_code = var.region == null ? null : local.region_codes[var.region]
  prefix      = var.region == null ? local.full_account : "${local.full_account}-${local.region_code}"
}
