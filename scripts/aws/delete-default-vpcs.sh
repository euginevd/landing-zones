#!/usr/bin/env bash
# Deletes the default VPC in each governed region of a newly vended account (decision aws/0012).
# Run by the vending pipeline after the workload baseline, with the account's execution role.
set -euo pipefail
regions=${REGIONS:-"ap-southeast-2 ap-southeast-4 ap-southeast-1"}
for r in $regions; do
  vpc=$(aws ec2 describe-vpcs --region "$r" --filters Name=is-default,Values=true --query 'Vpcs[0].VpcId' --output text)
  [[ "$vpc" == "None" ]] && continue
  for igw in $(aws ec2 describe-internet-gateways --region "$r" --filters Name=attachment.vpc-id,Values="$vpc" --query 'InternetGateways[].InternetGatewayId' --output text); do
    aws ec2 detach-internet-gateway --region "$r" --internet-gateway-id "$igw" --vpc-id "$vpc"
    aws ec2 delete-internet-gateway --region "$r" --internet-gateway-id "$igw"
  done
  for subnet in $(aws ec2 describe-subnets --region "$r" --filters Name=vpc-id,Values="$vpc" --query 'Subnets[].SubnetId' --output text); do
    aws ec2 delete-subnet --region "$r" --subnet-id "$subnet"
  done
  aws ec2 delete-vpc --region "$r" --vpc-id "$vpc"
  echo "deleted default VPC $vpc in $r"
done
