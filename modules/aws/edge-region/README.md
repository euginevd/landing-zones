# edge-region

Firewall Manager policies for one region, run from sec-security-tooling and scoped to the org root so accounts vended later are covered: WAF on ALBs and API Gateway, Shield Advanced on the critical tier, a security group audit that flags anything open to the internet, a common baseline group, and DNS Firewall (block list plus DNS Firewall Advanced) on every VPC. With `include_cloudfront`, it also adds the CloudFront WAF and Shield policies in us-east-1.

Palo Alto Cloud NGFW rulestacks are managed from Panorama (docs/spec/tooling.md), not here.
