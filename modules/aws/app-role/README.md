# aws/app-role

An IAM role for a team's app, inside the account's vended permissions boundary (decision [aws/0021](../../../docs/decisions/aws/0021-app-roles.md)). Team repos create every role through this module: the vended deploy role can only create roles named `<app>-<env>-*` with the boundary attached, and an SCP refuses any other role, so a raw `aws_iam_role` fails at apply and the `CKV_LZ_5` check fails it in the pull request.

```hcl
module "role_tools" {
  source                   = "git::https://github.com/euginevd/landing-zones.git//modules/aws/app-role?ref=<commit>"
  prefix                   = "amla-dev"                   # the account name
  name                     = "tools"                      # the role is amla-dev-tools
  permissions_boundary_arn = var.permissions_boundary_arn # from the PERMISSIONS_BOUNDARY_ARN repository variable
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "lambda.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
  inline_policies = { tools = data.aws_iam_policy_document.tools.json }
}
```

Use `module.role_tools.name` and `module.role_tools.arn` wherever you'd use the role's. More policies can go on the role with `aws_iam_role_policy` too; the boundary caps them either way.

The boundary allows the services an agent workload uses, only on resources in its own account, plus the approved models. It allows no IAM changes and no `sts:AssumeRole`. If a role needs something it doesn't allow, ask the platform team through an issue: the boundary is theirs.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `prefix` | The account name, app-env (for example amla-dev). Every role name starts with it. | `string` | n/a | yes |
| `name` | What the role is for, in lowercase words with dashes (tools, agent-triage). The role is named prefix-name. | `string` | n/a | yes |
| `assume_role_policy` | Trust policy JSON: who may assume the role, usually one AWS service. | `string` | n/a | yes |
| `permissions_boundary_arn` | The vended boundary, from the PERMISSIONS_BOUNDARY_ARN repository variable. | `string` | n/a | yes |
| `description` | One line on what uses the role. | `string` | `null` | no |
| `inline_policies` | Policy name => policy JSON, attached inline. The boundary still caps what they grant. | `map(string)` | `{}` | no |
| `managed_policy_arns` | Managed policies to attach. The boundary still caps what they grant. | `list(string)` | `[]` | no |
| `max_session_duration` | Longest session in seconds. | `number` | `3600` | no |

## Outputs

| Name | Description |
| --- | --- |
| `name` | Role name, prefix-name. |
| `arn` | Role ARN. |
<!-- END_TF_DOCS -->
