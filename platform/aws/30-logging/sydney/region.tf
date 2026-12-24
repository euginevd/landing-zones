# The only file that differs between region folders.
locals {
  region        = "ap-southeast-2"
  region_code   = "syd"
  create_global = true # IAM roles for Security Lake are global: created once, from Sydney.
  replicate_to  = ["ap-southeast-4"]
  central_for   = ["ap-southeast-1"] # Singapore has no log archive: its logs land here (decision 0084).
}
