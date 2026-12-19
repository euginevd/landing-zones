output "accounts" {
  description = "Brownfield accounts: OU, status and what still blocks the move."
  value = {
    for n, a in local.accounts : n => {
      ou       = aws_organizations_account.brownfield[n].parent_id
      status   = a.status
      blockers = local.failures[n]
    }
  }
}
