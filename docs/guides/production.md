# Taking it to production

This repo is a reference design for Reef Financial Group, a fictional financial group, so every ID, domain, range and vendor principal is a placeholder. Prove it in a sandbox organisation first (sections 6 and 7), because quotas, permissions and existing policies differ in every organisation. This guide is the path from a fork to a landing zone you'd run for real. Plan for weeks, not days: most of the time goes on decisions and sign-offs, not Terraform.

## 1. Fork it and make it yours

1. Fork or copy the repo into your organisation as a **private** repo. Keep the history if you want the decision trail.
2. Read [docs/intent.md](../intent.md) and the decision records with your architects and risk team. Where you disagree, write a new record that supersedes the old one (AGENTS.md explains how). Rewrite `intent.md` for your organisation through a pull request your owner approves.
3. Delete what you won't use: a cloud you don't run, the Singapore region, the requests under `requests/teams/` and their `tenants/`.

## 2. Replace the placeholders

Search for the `reef` name prefix, `reef.example.com`, `reef.internal` and the fictional IDs, and replace each with yours. The main places:

| What | Where |
| --- | --- |
| Organisation, tenant, billing and project IDs, domain, prefixes | `modules/azure/platform-config`, `modules/gcp/platform-config`, and the variables of `platform/aws/00-bootstrap` and `10-org` (including `email_domain`) |
| Org structure (OUs, management groups, folders) | `platform/aws/10-org`, `modules/azure/platform-config` and the ALZ library in `platform/azure/lib`, `modules/gcp/platform-config` |
| IP ranges | `modules/shared/ip-plan` (one plan for all clouds and on-premises; its overlap check must still pass) |
| Identity provider | `platform/shared/entra` and each cloud's `20-identity`. The repo assumes Microsoft Entra ID; with another IdP, keep the group model and swap the federation |
| Regions | Each cloud's platform-config and the GR-01 and GR-08 policies in `policies/guardrails/` |
| Approved services and AI models | GR-11 and GR-13 in `policies/guardrails/<cloud>/` |
| Vendor connectors | `policies/tooling/connectors.yaml`: each vendor's real principal, app ID or service account, from its onboarding page |
| GitHub owner and blueprint source | `GITHUB_OWNER` and `SOURCE` in `scripts/vend.py`, and `github_repository` in each `00-bootstrap` |
| Contacts and mailboxes | `secops_email`, `platform_email` and similar variables in each `40-security` |
| Hybrid links | Interconnect, Direct Connect and ExpressRoute locations, VLANs and peer addresses in each `50-network` region file |

Then run the full checks. The tests use their own mock data, so update the fixtures in `tests/modules/mocks/` and the test variables where you changed shapes, not just values.

```sh
scripts/check.sh && scripts/policy-test.sh && scripts/tflint.sh
```

## 3. Real state backends and pipeline credentials

1. Run each cloud's `00-bootstrap` once by hand, from a locked-down admin workstation, with local state. It creates the state store (versioned, encrypted with your key, locked against deletion) and two pipeline identities: a read-only plan identity and a deploy identity, both trusted only by your repo through GitHub OIDC.
2. Migrate the bootstrap state into the store it just created (`terraform init -migrate-state` with the settings from `scripts/pipeline/backend.sh`).
3. Azure needs a first build by hand, because its state and key vaults are private and the network that reaches them doesn't exist yet. From the same workstation:
   1. Set `setup_ips` to the workstation's public address from step 1 on, and apply `10-org` to `40-security` in order once the state is moved.
   2. In `50-network/sydney`, apply the link secrets vault first (`-target=azurerm_key_vault.links`), have the network team load its secrets, then apply the rest. Repeat for Melbourne and Singapore.
   3. Put your runners in the runner subnet, give them the outbound access they need through the hub firewall (GitHub, the Terraform registry, Microsoft Entra and Azure Resource Manager), and set `LZ_AZURE_RUNNER`.
   4. Empty `setup_ips` and apply each layer again from a runner. Check that the workstation can no longer read state.
4. Remove the admin credential you used. From here people can't write outside Sandbox (GR-05): changes go through the pipeline's deploy identities. Writes are still possible by break-glass, by the vending execution roles and by the clouds' own service roles, and in Azure by anyone holding an inherited Owner or a privileged Entra role, so alert on and review each of those (guardrails.md section 3).
5. Set the repository variables listed in [the switch-on runbook](../runbooks/switch-on-guardrails.md#repository-variables-and-secrets-for-plan-and-apply). The only stored secrets are the vending GitHub App key and the Infracost key.
6. Install the vending GitHub App on your organisation with only the permissions the `apply` workflow asks for.
7. Run `terraform providers lock -platform=linux_amd64 -platform=linux_arm64 -platform=darwin_arm64` in every root you deploy (platform layers and tenants) against the real registry, and commit the lock files. Deployable roots should always have verified lock files, so a provider can't change between plan and apply or between runs. This repo doesn't ship them only because its build sandbox couldn't reach the registry to verify the hashes.

## 4. Switch on the guardrails

Follow [docs/runbooks/switch-on-guardrails.md](../runbooks/switch-on-guardrails.md) in order, one piece per pull request, fixing what each finds before the next: hooks, repo security settings, checks, then plan and apply, Dependabot, the main ruleset with required checks, and environments with required reviewers. From the ruleset on, a person approves every merge, including the agents' pull requests.

Cloud guardrails go the same way: each GR starts in the policy staging area in audit, moves to enforced there, then goes live (`guardrail_stages` in each `40-security`). All 14 are in place from day one. GR-10, GR-11, GR-12 and GR-14 start in audit and move to blocking once their findings are clean; the others block from the start.

## 5. Risk review

Before anything touches production, take the design through your risk and compliance teams. For an Australian bank that means at least:

- **APRA CPS 234** (information security): the guardrail catalogue, key custody, logging and incident response map onto its requirements. `policies/controls/` has the control mapping and `docs/runbooks/` the incident runbooks; check both against your own control library.
- **APRA CPS 230** (operational risk and resilience): DR tiers, tested restores and the material service provider gates in the placement policy. Whether a cloud provider, or a service run on it, is a material arrangement is your own assessment: run your materiality assessment for each provider and each critical operation it supports, and record exit plans and APRA notifications for the ones that are.
- **CPG 235** and your data classification: confirm the data class rules (GR-08, the VPC Service Controls perimeter, external keys for restricted data) match your policy.
- **ASD Essentials for enterprise IT**: patching, MFA, admin privilege, logging and backups as configured.
- **Privacy Act and OAIC** notification duties, wired into the incident runbooks.

Record the outcome as decision records and exceptions (`policies/exceptions/`), so the reasoning stays next to the code.

## 6. A low-cost first deployment

To learn the design before committing to it, start much smaller than the staged rollout below. Use a personal or training organisation, not the group's.

1. **One cloud, one region.** Pick the cloud your team knows best and Sydney only. Set `regions` to the one region where a layer takes a list.
2. **Apply the cheap layers.** `00-bootstrap`, `10-org`, `20-identity`, `30-logging` (home region) and `40-security` give you the org structure, identity, logging and guardrails, and most of what's worth learning. Most of their cost is per-account security services (Security Hub, GuardDuty, Defender for Cloud, Security Command Center) and log storage.
3. **Leave out the expensive pieces.** Don't apply `50-network` (firewalls, hubs and hybrid links bill by the hour) or `60-transitional`. In `40-security`, remove what needs dedicated hardware or premium tiers before you apply: external key stores and HSMs, Audit Manager, Macie and `reef_controls.tf` where there is one. Azure Managed HSM, Apigee, API Management Premium and dedicated interconnects each cost more in a day than the rest does in a month.
4. **Vend one sandbox tenant.** A request with `environments: [sbx]` and no AI services gets an account, subscription or project in the Sandbox area, a repo and OIDC roles. Check its plan doesn't reach for the hub network you left out.
5. **Set a budget alert first,** at a figure you'd be happy to lose, and destroy everything when you're done. Sandbox is the one place destroy is expected.

Expect to fix the odd thing on a first apply, and record it in `docs/lessons.md`.

## 7. Staged rollout

Never start with production. A sensible order:

1. **Sandbox organisation.** Apply everything to a throwaway organisation, tenant or account set first. Prove the layers apply cleanly in order, the pipeline works end to end, and destroy works too.
2. **Non-production.** In the real organisation, apply the platform layers, then vend one non-production tenant for a friendly team. Run it for a few weeks with guardrails in audit where they're new.
3. **First production tenant.** One low-risk production app, with its DR test run before go-live.
4. **Brownfield intake.** Bring existing accounts in through `60-transitional`, a wave at a time, in audit until each is clean.
5. **Phase two guardrails and tools**, each through staging, as the teams are ready.

Each stage runs its rows of [First deploy checks](../runbooks/first-deploy-checks.md), the controls only a live cloud can prove, and records the evidence before the next stage starts.

Keep a person on every apply to production, and keep the first months of change small.

## 8. Keep it current

Switch on Dependabot for providers, modules and actions, and re-check vendor module and ALZ library releases each quarter. Bump blueprint pins in `scripts/vend.py` deliberately, regenerate tenants, and roll changes out team by team. Lessons go in `docs/lessons.md` with the change that taught them.
