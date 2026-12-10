output "vpc_id" {
  description = "VPC ID."
  value       = aws_vpc.this.id
}

output "vpc_cidr_block" {
  description = "VPC CIDR block."
  value       = aws_vpc.this.cidr_block
}

output "subnet_ids_by_tier" {
  description = "Subnet IDs grouped by tier: public, app, data."
  value = {
    for tier in keys(local.tiers) : tier => [
      for key, s in local.subnets : aws_subnet.this[key].id if s.tier == tier
    ]
  }
}
