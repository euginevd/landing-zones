# 0033. Approved way out

**Status:** Accepted, 25 December 2026

Partly supersedes [aws/0020](0020-team-vpc.md) (`none` is the only choice for internet access).

## Context

Staff sign in to arch-desk with their work login, so it has to reach Microsoft's sign-in service, and it reads the group's designs from GitHub. Team networks had no way out to the internet at all.

## Risks

A way out for one app becomes a way out for data, or for every app.

## Decision

A request can ask for `internet: approved` and name its destinations. Everything else stays shut.

| Destination | Hosts, on 443 only |
| --- | --- |
| `microsoft-sign-in` | `login.microsoftonline.com` |
| `github` | `api.github.com` |

- **The route:** the team VPC gets a default route to the hub. It still has no internet gateway or NAT, so GR-02 holds.
- **The rule:** the hub firewall has one list of app networks per destination. It passes TLS from a network on the list to that destination's exact hosts, and drops the rest.
- **The approval:** placement asks the network team and security engineering to sign off on the pull request. Vending then adds the app's network to the lists, and decommissioning takes it off.
- **The hosts:** kept once, in `modules/aws/network-hub`. A new destination is a pull request there and in the request schema, and a test keeps the two in step.

The hub's own wide list of domains is now tied to the hub's inspection network in code, so it can't cover a team network.

## Rationale

The hub already had the firewall and NAT. The app gets two hosts, and each is written down next to the rule that allows it.

## Alternatives

- Let every team VPC use the hub's list: it allows all of `github.com` and `microsoft.com` to every app.
- A proxy: can check the path as well as the host, but it's one more thing to run for two hosts.
- Private endpoints: neither service offers one for these hosts.

## Implications

- **What's left:** the firewall sees the host name and not the page. An app that's been broken into could write to someone else's GitHub account through `api.github.com`, or fake the host name to reach another server. The app's own read-only GitHub access and the firewall logs are what's left to catch it.
- Vending writes to the network account, with the same kind of role it already uses for the identity account.
- Palo Alto as the hub firewall needs its own rule first. Vending refuses the option there until then.
- A rule group takes five destinations. More need a second one.
- Built for web apps on AWS so far.
- Only a live firewall can prove it, so it has a row in [first deploy checks](../../runbooks/first-deploy-checks.md).

## Review

When a third destination is asked for, or if an app needs a host that can't be named exactly.
