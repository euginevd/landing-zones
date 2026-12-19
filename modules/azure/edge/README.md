# azure/edge

Azure's single front door for public apps (docs/spec/azure.md section 7), applied once from `platform/azure/50-network/sydney`:

- Front Door Premium in infra-connectivity with a WAF in Prevention mode (Default Rule Set 2.1, Bot Manager 1.1, a per-client rate limit), a shared endpoint and diagnostic logs. Teams add custom domains and Private Link origins, so their apps stay private.
- Policies at the bank root: WAF must be on for Front Door and Application Gateway, and public IPs in the critical tier without DDoS Network Protection are flagged. In Online, a public IP is refused unless it is tagged as an approved Application Gateway exception.
