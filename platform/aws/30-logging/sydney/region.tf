# The only file that differs between region folders.
locals {
  region        = "ap-southeast-2"
  region_code   = "syd"
  create_global = true # IAM roles for Security Lake are global: created once, from Sydney.
  replicate_to  = ["ap-southeast-4"]
}
