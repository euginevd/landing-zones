# Exceptions register

One YAML file per exception, named `EXC-nnnn-short-name.yaml`, raised from the Exception issue template. Every exception names one control and one scope (never a wildcard), an owner, platform and security approval, the approval date, the tracking issue and an expiry no more than 12 months after approval. `scripts/check-exceptions.py` refuses anything else, and an expired exception fails the policy tests until it's renewed or removed. Deleting the file through a pull request revokes it.

```yaml
id: EXC-0001
control: GR-02            # guardrail or network pattern
scope: aml-agents-prod / subnet-ingress
reason: Direct ingress for a partner API; WAF still forced on by Firewall Manager
owner: aml-agents
approved_by: [platform, security]
approved_on: 2026-12-19
issue: 123
expires: 2027-06-30
```
