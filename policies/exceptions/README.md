# Exceptions register

One YAML file per exception, named `EXC-nnnn-short-name.yaml`, raised from the Exception issue template. Every exception has an owner and an expiry date; an expired exception fails the policy tests and must be renewed or removed.

```yaml
id: EXC-0001
control: GR-02            # guardrail or network pattern
scope: fincrime-aml-agents-prod / subnet-ingress
reason: Direct ingress for a partner API; WAF still forced on by Firewall Manager
owner: fincrime
approved_by: [platform, security]
issue: 123
expires: 2027-06-30
```
