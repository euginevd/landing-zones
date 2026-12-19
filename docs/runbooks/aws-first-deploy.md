# AWS first deploy

For a bank adopting this repo. This is the order the code expects. Run it in a sandbox organisation first.

1. **00-bootstrap**, with a local backend the first time, then migrate state into the bucket it creates. This creates the organisation, Security OU, core accounts and the Control Tower landing zone.
2. In the Control Tower console or with `UpdateLandingZone`, switch on **automatic account enrolment**. The provider has no argument for it (decision aws/0015).
3. **10-org**, **20-identity**, **30-logging** (sydney, then melbourne and singapore), **40-security**.
4. **50-network/sydney** first (it creates IPAM, Cloud WAN, the DX gateway and the delegations), then melbourne and singapore. Order the Direct Connect cross-connects and AWS Interconnect - multicloud separately (decision aws/0014).
5. **60-transitional**.
6. Tenants. The `apply` workflow creates a new tenant's account first, then applies the whole folder. By hand, do the same: `-target=module.account`, then a full apply. Then run `scripts/aws/delete-default-vpcs.sh` with the account's execution role. If the request asked for a VPC, a prod account's Cloud WAN attachment waits until the network team accepts it in Network Manager (infra-network). If its routes fail before then, accept it and apply again.

Each layer reads the ones before it through remote state, so a later layer fails to plan until the earlier ones are applied.
