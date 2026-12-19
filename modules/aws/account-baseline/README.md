# account-baseline

Runs inside a newly vended account, through `AWSControlTowerExecution`: a state bucket for the team repo, GitHub OIDC provider and the plan and deploy roles (trusting only the team's repo and environment), a workload KMS key (multi-Region when the account spans regions), EBS encryption by default and S3 Block Public Access for the account.
