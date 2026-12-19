# The one address plan across on-premises, AWS, Azure and GCP, so nothing ever overlaps.
# Each cloud's /11 splits into a /13 per region (a fourth held for a new region), and each
# region into a /15 per environment. Each cloud hands out ranges from its block at vending.
locals {
  plan = {
    for cloud, block in var.cloud_blocks : cloud => {
      for ri, region in var.regions : region => {
        block = cidrsubnet(block, 2, ri)
        environments = {
          for ei, env in var.environments : env => cidrsubnet(cidrsubnet(block, 2, ri), 2, ei)
        }
      }
    }
  }

  # Every range in the plan, as start and end addresses, for the overlap check.
  all_ranges = concat(
    [for r in var.onprem_ranges : { name = "onprem:${r}", cidr = r }],
    [for cloud, block in var.cloud_blocks : { name = "${cloud}", cidr = block }],
  )
  bounds = [
    for r in local.all_ranges : {
      name  = r.name
      cidr  = r.cidr
      start = sum([for i, o in split(".", split("/", r.cidr)[0]) : tonumber(o) * pow(256, 3 - i)])
      size  = pow(2, 32 - tonumber(split("/", r.cidr)[1]))
    }
  ]
  overlaps = flatten([
    for i, a in local.bounds : [
      for j, b in local.bounds : "${a.name} overlaps ${b.name}"
      if j > i && a.start < b.start + b.size && b.start < a.start + a.size
    ]
  ])
}
