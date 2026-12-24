# This folder's region. It has no log archive, so it isn't a copy of Sydney's and Melbourne's folders.
locals {
  region        = "ap-southeast-1"
  region_code   = "sgp"
  create_global = false # The StackSet that links accounts to each region's sink is created once, from Sydney.
}
