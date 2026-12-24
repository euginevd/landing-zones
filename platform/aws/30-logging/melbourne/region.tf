# The only file that differs between region folders.
locals {
  region        = "ap-southeast-4"
  region_code   = "mel"
  create_global = false # IAM roles for Security Lake are global: created once, from Sydney.
  replicate_to  = []
  central_for   = []
}
