mock_provider "aws" {
  source = "../../../tests/modules/mocks/aws"
}

variables {
  name    = "fincrime-aml-agents-prod-dns"
  records = [{ zone_id = "Z0MOCK000000000000001", name = "aml.bank.example.com", type = "A" }]
}

run "prod_records_protected" {
  command = plan
  assert {
    condition     = jsondecode(aws_cloudformation_stack.this.template_body).Resources.Protection0.Type == "AWS::Route53::RecordSetProtection"
    error_message = "Each prod record gets a protection."
  }
}
