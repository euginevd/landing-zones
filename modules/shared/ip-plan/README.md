# shared/ip-plan

The one IP address plan across on-premises, AWS, Azure and GCP (docs/spec/network.md section 1), with an overlap check. Each cloud's /11 splits into a /13 per region and a /15 per environment. Every cloud's network layer reads it, so the plan lives in one place.
