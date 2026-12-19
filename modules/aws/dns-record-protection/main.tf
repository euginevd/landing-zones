# Route 53 record set protection for prod records; the provider has no resource yet, so CloudFormation carries it.

resource "aws_cloudformation_stack" "this" {
  name = var.name
  template_body = jsonencode({
    Resources = {
      for i, r in var.records : "Protection${i}" => {
        Type = "AWS::Route53::RecordSetProtection"
        Properties = {
          HostedZoneId = r.zone_id
          RecordName   = r.name
          RecordType   = r.type
          Comment      = "Prod record, protected by landing-zones"
        }
      }
    }
  })
}
