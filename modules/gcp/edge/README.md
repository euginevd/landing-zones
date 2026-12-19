# gcp/edge

Central ingress for GCP (docs/spec/gcp.md section 7), in infra-network.

- A global external Application Load Balancer with Google-managed certificates and a modern TLS 1.2 policy. Each public app gets a host rule and a backend that reaches the team's service through a Private Service Connect NEG, so team projects never take traffic directly.
- Cloud Armor on every backend: OWASP preconfigured rules, rate limiting per client IP, and Adaptive Protection.
- A Security Health Analytics custom module flags any external backend service without Cloud Armor as a high finding, which reaches Sentinel. Direct ingress is an approved exception that still needs Cloud Armor.
