# The only file that differs between region folders.
locals {
  region        = "ap-southeast-1"
  region_code   = "sgp"
  create_global = false # IAM roles for Security Lake are global: created once, from Sydney.
  replicate_to  = []
}
