# gcp/github-wif

A Workload Identity Federation pool and GitHub OIDC provider that accepts only the bank's GitHub owners, and service accounts that each trust exact subjects (`repo:<owner>/<name>:environment:<env>` or `pull_request`), granted as `roles/iam.workloadIdentityUser` on the exact principal. No service account keys exist.
